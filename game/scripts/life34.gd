extends RefCounted

const Coast=preload("res://scripts/coast.gd")
const Words=preload("res://scripts/words34.gd")
const Nav=preload("res://scripts/harbor_map.gd")
var blocks=preload("res://scripts/blocks34.gd").new()
var law=preload("res://scripts/patrol34.gd").new()
var event=preload("res://scripts/streets34.gd").new()
var nav=Nav.new()
var route:=-1
var enabled:=false
var paired:=false
var shift:=0

func build(w,app):
	blocks.build(w,app)
	law.build(w,app)
	event.build(w,app)

func progress(app,d:int):
	var j=app.journal
	j.data["trust34_"+str(d)]=mini(3,blocks.trust(j,d)+1)
	for i in 9:
		var t:int=blocks.tier(j,i)
		if t==0: continue
		var amount:=t*(15 if i==d else 5)
		if i==d and app.street.harbor.modes[i%3] in [3,4]: amount+=5*t
		j.data["rent34_"+str(i)]=mini(1200,blocks.number(j,"rent34_"+str(i),1200)+amount)

func idle(app)->bool:
	var s=app.street
	var c=app.city
	return not c.road35 and not s.night.paired and not c.online and not app.room.active and not c.job and not c.load_mask and not c.reserved33 and not app.world.strand.enabled and app.world.tour.mode<0 and app.phone.mode<0 and s.watch.mode<0 and s.traffic.guest<0 and s.night.apps.task<0

func tick(app,dt:float):
	var c=app.city
	shift=int(c.time/80.)%3
	enabled=idle(app)
	if app.street.night.paired!=paired:
		paired=app.street.night.paired
		blocks.refresh(app)
	blocks.tick(app,dt,enabled and not event.active)
	if not enabled:
		if event.kind>=0: event.reset(c)
		if law.level: law.clear()
		c.busy34=false
		route=-1
		return
	if not event.active: law.tick(app,dt)
	if law.level>0:
		if event.kind>=0: event.reset(c)
		c.busy34=true
		route=-1
		return
	if app.street.night.target>=0 and not c.busy34:
		route=-1
		return
	if route<0: event.tick(app,dt)
	if route==1 and at_bay(c):
		route=-1
		app.go("bay34")
	elif route==2 and at_home(c):
		route=-1
		app.go("house34")

func at_bay(c)->bool:
	return not c.foot and absf(c.speed)<.46 and c.pos.distance_to(blocks.bays[blocks.district])<=3.

func at_home(c)->bool:
	return c.foot and c.pos.distance_to(blocks.door(blocks.district))<2.42

func use(app)->bool:
	if not enabled: return false
	if law.level: return true
	if event.active:
		event.interact(app)
		return true
	return false

func destination(c)->Vector3:
	if route==1: return blocks.bays[blocks.district]
	if route==2: return blocks.door(blocks.district)
	if event.active and event.kind==event.RADAR and c.foot: return c.parking
	return event.target

func title()->String:
	if route==1: return Words.t("garage")
	if route==2: return Words.t("property")
	return event.name34()

func prompt(app)->String:
	if not enabled: return ""
	if law.level: return law.hint()
	if event.active: return event.hint(app.city)
	if route==1: return Words.t("stopbay") if not app.city.foot else event.controls(Words.t("drive"))
	if route==2: return Words.t("walkhome")
	if app.street.night.target>=0: return ""
	if event.kind>=0 and app.city.pos.distance_to(event.target)<8.: return event.name34()+" • "+event.controls(Words.t("join"))
	return ""

func rows(app,page:String)->Array:
	var c=app.city
	var j=app.journal
	var d:int=blocks.district
	var out:=[]
	match page:
		"life34":
			var job:=Words.t("abort") if event.active else event.name34()
			return [job,Words.t("skip"),Words.t("garage"),Words.t("property"),Words.t("atlas"),Words.t("alerts")+("  –" if event.muted else "  ✓"),Words.t("gps"),Words.t("law")]
		"atlas34":
			for i in 9:
				out.append(app.street.night.district(i)+"  "+"◆".repeat(blocks.trust(j,i))+"◇".repeat(3-blocks.trust(j,i))+"  "+("✓" if blocks.tier(j,i) else "$%d"%blocks.price(j,i)))
			return out
		"choice34": return [Words.t("turnin")+"  +$55",Words.t("keep")+"  +$155  ★★"]
		"house34":
			var t:int=blocks.tier(j,d)
			out.append(Words.t("maxed") if t==2 else Words.t("buy" if t==0 else "improve")+"  $%d"%blocks.price(j,d))
			if t: out.append_array([Words.t("rent")+"  +$%d"%blocks.number(j,"rent34_"+str(d),1200),Words.t("recall")])
			return out
		"bay34":
			for i in 7:
				var entry:=Words.t(["repair","sport","grip","shield","stock","dye","factory"][i])
				var cost:int=blocks.cost(c,j,i)
				if cost: entry+="   $%d"%cost
				if i in range(1,5) and i%4==c.setup34: entry+="  ✓"
				if i==5: entry+="  "+Words.t(["amber","mint","violet","rose"][c.paint34%4])
				out.append(entry)
	return out

func describe(app,page:String,i:int)->String:
	var c=app.city
	var j=app.journal
	match page:
		"bay34":
			return Words.t(["fix","fast","short","strong","original","preview","factory"][i])+"    "+Words.t("wear")+" %d/3"%c.damage34
		"house34": return Words.t("income")
		"choice34": return Words.t("risk")
		"atlas34": return Words.t("restore")+"   +$%d"%blocks.number(j,"rent34_"+str(i),1200)
		"life34":
			if law.level: return law.hint()
			if i==0 and event.kind>=0: return event.hint(c)
			return event.controls(Words.t(["join","skipinfo","stopbay","walkhome","restore","alertsinfo","gps","risks"][i]))
	return ""

func choose(app,page:String,i:int):
	var c=app.city
	if not idle(app):
		app.notice(Words.t("busy"),Words.t("busy"))
		return
	if law.level:
		app.go("")
		app.notice(law.hint(),law.hint())
		return
	if page=="choice34":
		if event.active and event.kind==event.STASH and c.foot and c.pos.distance_to(event.target)<2.06:
			app.go("")
			event.complete(app,i==1)
		return
	if event.active:
		if page=="life34" and i==0:
			event.reset(c)
			app.go("")
		else: app.notice(Words.t("busy"),Words.t("busy"))
		return
	if page=="house34":
		blocks.manage(app,i)
		return
	if page=="bay34":
		blocks.service(app,i)
		return
	if page=="atlas34":
		blocks.district=i
		i=3
	else: blocks.district=Coast.district(c.pos)
	match i:
		0:
			route=-1
			event.accept(app)
			app.go("")
		1:
			event.reset(c)
			event.offer(app)
			app.go("life34")
		2,3:
			app.street.night.pin(-1)
			route=i-1
			if i==2 and at_bay(c):
				route=-1
				app.go("bay34")
			elif i==3 and at_home(c):
				route=-1
				app.go("house34")
			else: app.go("")
		4: app.go("atlas34",blocks.district)
		5:
			event.muted=not event.muted
			if event.muted: event.reset(c)
			app.go("life34",5)
		6:
			route=-1
			app.go("")
		7:
			app.go("")
			app.notice(Words.t("risks"),Words.t("risks"))
