extends RefCounted
const T=preload("res://scripts/wire_text.gd")
const Route=preload("res://scripts/harbor_map.gd")
const Series=preload("res://scripts/last_run.gd")
const PEOPLE:=["Mira","Oren","Vega"]
var task:=-1
var story=Series.new()
var picked:=false

# Keep earned marks from v22, but new read receipts are not collectibles.
func read_mail(j,i:int)->bool:
	return j.has("read22_"+str(i)) or j.data.get("mail23_"+str(i),false)==true

func unread(j)->int:
	var count:=0
	for k in 8: count+=int(not read_mail(j,k))
	return count

func recent(j)->Array:
	var list=j.data.get("recent22",[])
	if not list is Array or list.size()>5: return []
	for id in list:
		if typeof(id) not in [TYPE_FLOAT,TYPE_INT] or int(id) not in range(3): return []
	return list

func rows(os)->Array:
	var j=os.journal
	var out:=[]
	match os.page:
		10:
			for i in 8: out.append(("✓  " if read_mail(j,i) else "◆  ")+PEOPLE[i%3]+"   /   0"+str(i+1))
		11:
			out=PEOPLE.duplicate()
			for k in recent(j): out.append(T.t("recent")+"   /   "+PEOPLE[int(k)])
		12:
			out=[Series.chapter(j),"%d / 45"%os.total,"Undertow   %d / 10"%j.total("undertow"),T.t("clue")+"  ◈",T.t("clue")+"  →"]+([T.t("share")] if os.paired else [])
		13: out=story.choices(j,os.paired)
		14: out=[T.t("base")+"   /   GPS",T.t("park")]+os.SHOPS.map(func(x):return T.t("jobs")+"   /   "+x)
	return out

func detail(os,i:int)->String:
	match os.page:
		10:
			var suffix:=""
			if i in [5,7]:
				var reply=os.journal.data.get("signal22_5" if i==5 else "signal22_9")
				if typeof(reply) in [TYPE_INT,TYPE_FLOAT] and reply in [0,1]: suffix="   ↪ "+(PEOPLE[int(reply)] if i==5 else "FM "+str(88+5*int(reply)))
			return T.t("m"+str(i))+suffix
		11: return T.t("m"+str([7,5,1][i if i<3 else int(recent(os.journal)[i-3])]))+"   /   GPS"
		12:
			if i==0: return story.describe(os.journal)
			if i==3 and os.sample>=0:
				if os.sample in range(9,18): return os.trace(os.sample)
				return T.t("hint"+str(os.sample/9))
			if i==4 and os.sample>=0: return "GPS   /   "+os.district(os.ORDER[os.sample%9])
			if i==5: return "×" if story.pairing or os.sample<0 else T.t("hint"+str(os.sample/9))
			return T.t("clue")
		13: return story.describe(os.journal)+("   •   1 ↔ 2" if story.joined else "   •   × 2" if story.pairing else "")
		14: return T.t("base") if i<2 else ("GPS" if os.journal.has("lease"+str(i-2)) else "$"+str(os.price(i-2)))
	return ""

func choose(app,os,i:int):
	var j=os.journal
	var n:=Series.progress(j)
	match os.page:
		10:
			if not read_mail(j,i):
				var old=j.snapshot()
				j.data["mail23_"+str(i)]=true
				j.commit(old)
		11:
			var before=j.snapshot()
			var ids:=recent(j).duplicate()
			var id:int=i if i<3 else int(ids[i-3])
			ids.push_front(id)
			if ids.size()>5: ids.pop_back()
			j.data.recent22=ids
			if not j.commit(before): return
			os.pin([19,2,7][id])
			app.go("")
			return
		12:
			if i==0:
				os.page=13
				app.go("handset")
				return
			if i==5 and os.paired and not story.pairing and os.sample>=0:
				story.sharing=1+int(os.sample/9)
				story.share_until=Time.get_ticks_msec()+6000
				app.go("")
				return
			if i==4 and os.sample>=0 and os.discoverable(os.sample):
				os.pin(26+os.sample)
				app.go("")
				return
		13:
			if i==0 and n in [1,2,3]:
				os.pin(23+n-1)
				app.go("")
				return
			if i==1 and os.paired:
				story.pairing=not story.pairing
				story.pending=0
				story.confirm=0
			elif i==1+int(os.paired): story.set_channel(story.radio+1)
		14:
			if i==0: os.pin(19)
			elif i==1:
				if not app.city.foot or not os.idle(app) or app.city.pos.distance_to(Route.BASE)>3.: return
				app.city.parking=Route.BASE
				app.city.parked_yaw=0.
				app.sound.ring(4,app.city.pos)
			elif j.has("lease"+str(i-2)) and os.idle(app):
				task=i-2
				picked=false
				os.pin(19)
			else: return
			app.go("")
			return
	app.go("handset",i)

func arrive(app,os)->bool:
	var c=app.city
	var j=os.journal
	if os.target in [23,24,25] and c.pos.distance_to(os.destination())<3.:
		if story.use(app):
			var n:=Series.progress(j)
			os.pin(n+22 if n<4 else -1)
			os.whale.visible=j.has("wireWhale") or j.has("ferry22")
			os.lantern.visible=j.has("tower22")
		else: os.toast(app,story.describe(j)+"   /   ♫ "+str(story.radio+1))
		return true
	if task>=0 and not picked and c.pos.distance_to(Route.BASE)<2.6:
		picked=true
		os.pin(20+task)
		app.sound.ring(3,c.pos)
		return true
	if task>=0 and picked and c.pos.distance_to(Route.JOBS[task])<2.6:
		var before=j.snapshot(c)
		c.coins+=os.profit(task)*2
		j.data.marks["delivery22_"+str(task)]=true
		if j.commit(before,c):
			task=-1
			os.pin(-1)
			app.sound.ring(4,c.pos)
		return true
	if not os.paired and c.pos.distance_to(Route.MARKET)<2.5:
		c.speed=0
		app.dash.hide()
		app.world.hide()
		app.hunt=preload("res://scripts/market_hall.gd").new()
		app.hunt.open(app)
		app.go("")
		return true
	if not os.paired and c.pos.distance_to(Route.BASE)<2.5:
		c.speed=0
		app.dash.hide()
		app.world.hide()
		app.hunt=preload("res://scripts/loft.gd").new()
		app.hunt.hideout=true
		app.hunt.start(app,Route.BASE,5)
		app.go("")
		return true
	return false
