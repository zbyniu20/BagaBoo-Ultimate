extends RefCounted
const Coast=preload("res://scripts/coast.gd")
const Dive=preload("res://scripts/undertow.gd")
const Lang=preload("res://scripts/locale_book.gd")
const Screen=preload("res://scripts/night_screen.gd")
const Route=preload("res://scripts/harbor_map.gd")
const T=preload("res://scripts/wire_text.gd")
var navigation=Route.new()
var apps=preload("res://scripts/wire_apps.gd").new()
var lantern:Node3D
var last_tap:=-10.
var errors:={}
const ORDER:=[7,6,3,0,1,2,5,8,4]
const Quick=preload("res://scripts/dispatch31.gd")
var quick=Quick.new()
const APPS:=[
	"Night map|Mapa nocna|Nachtkarte|Mapa nocturno|Carte de nuit|Nachtkaart|Mappa notturna|Mapa noturno",
	"Dead letters|Martwe listy|Tote Briefe|Cartas perdidas|Lettres perdues|Dode brieven|Lettere perse|Cartas perdidas",
	"Signal scanner|Skaner sygnałów|Signalsuche|Escáner|Scanner|Scanner|Scanner|Scanner",
	"Underworld|Podziemia|Unterwelt|Submundo|Souterrains|Onderwereld|Sotterranei|Submundo",
	"Monster lab|Laboratorium|Monsterlabor|Laboratorio|Laboratoire|Monsterlab|Laboratorio|Laboratório",
	"Real estate|Nieruchomości|Immobilien|Inmuebles|Immobilier|Vastgoed|Immobili|Imóveis",
	"Identities|Tożsamości|Identitäten|Identidades|Identités|Identiteiten|Identità|Identidades",
	"Dispatch|Dyspozytornia|Leitstelle|Central|Centrale|Centrale|Centrale|Central",
	"Night radio|Nocne radio|Nachtradio|Radio nocturna|Radio de nuit|Nachtradio|Radio notturna|Rádio noturna",
	"Ghost dial|Telefon widmo|Geisterruf|Línea fantasma|Ligne fantôme|Spooklijn|Linea fantasma|Linha fantasma",T.BOOK.inbox,T.BOOK.calls,T.BOOK.cases,T.BOOK.last,T.BOOK.base,Quick.NAME]
const MAIL:=[
	"01   I mailed this tomorrow. Check the west pier.",
	"02   My shadow took the last tram. Follow the ash.",
	"03   A ticket survived the fire. It tastes of salt.",
	"04   The salt remembers a hull without a name.",
	"05   They auctioned the crew at midnight.",
	"06   A bell rang inside my wallet. Find the choir.",
	"07   The last note grew into a glass flower.",
	"08   Its roots wrap around the citadel.",
	"09   You sent the letters. Tune Night Radio to 00."]
const EGGS:=["The origami whale","Ticket for a ghost","A coin with two moons","Last shift siren","Clock without hands","The paper organ","Captain Cat","The tenth buoy","Glass moth"]
const CLUES:=["A letter is breathing","A strange echo answers","A memory is hiding","A bell has no shadow","A signal leaks through"]
const SHOPS:=["Anchor Café","Radio Repair","Night Ferries"]
const Designs=preload("res://scripts/monster_lab.gd")
const LAB:=["shell","stride","instinct"]
const LOOKS:=[["Thorns","Brine","Porcelain"],["Drift","Stalk","Rush"],["Echo","Gaze","Motion"]]
const SUITS:=["Civilian","Courier","Inspector"]
const PULSE:=[0,2,4,1,5,3,2,0,4]
var journal
var memory:Dictionary
var screen
var marker:Node3D
var whale:Node3D
var lights:=[]
var page:=-1
var target:=-1
var guiding_letter:=false
var focus:=-1
var nearby:=-1
var last_point:=Vector3.ZERO
var still:=0.
var taps:=0
var tune:=-1
var beat:=0
var interval:=0.
var team_status:=""
var paired:=false
var next_scan:=0.
var points:=PackedVector3Array()
var entrances:=PackedVector3Array()
var chapter:=0
var total:=0
var venue:=-1
var stamp:=0.
var last_action:=-1
var hint_time:=0.
var sample:=-1
var tip:=""
var skin:=0
var digits:=""
var secret_call:=false
const PHONE_KEYS:=["1","2","3","4","5","6","7","8","9","0","Call","Delete"]
const DIGITS:="395716248"
const RECORDS:=[
	"Whales fold the city in half",
	"An empty seat still has a fare",
	"One moon is a reflection",
	"The foundry clock runs backwards",
	"A minute went missing at midnight",
	"Paper pipes whistle before a storm",
	"The captain always lands on four feet",
	"Count the lights when the tide turns",
	"A moth can hear a silent phone"]


static func trn(s:String)->String:
	var fields:=s.split("|")
	return fields[Lang.index] if Lang.index<fields.size() else fields[0]

static func hub(i:int)->Vector3:
	return Vector3((i%3-1)*240,0,[-348,-192,-12][int(i/3)])

static func signal_at(i:int)->Vector3:
	var d:int=ORDER[i%9]
	var offset:Vector3=[Vector3.ZERO,Vector3(24,0,0),Vector3(-36,0,-12),Vector3(60,0,-36),Vector3(-72,0,24)][int(i/9)]
	if d!=7:
		offset.x*=1 if d%2==0 else -1
		offset.z-=12*(d%3)
		if i<9: offset.x=12*(d%3-1)
		if d==8 and i>=36: offset.z=0
	return hub(d)+offset

static func gate(i:int)->Vector3:
	return hub(i%9)+Vector3(48 if i<9 else -48,0,12)

func value(k:String,limit:int)->int:
	var n=journal.data.get("wire_"+k,0)
	return clampi(int(n),0,limit) if typeof(n) in [TYPE_INT,TYPE_FLOAT] and is_finite(n) else 0

func district(i:int)->String:
	return Lang.word(Coast.NAMES[i][int(Lang.index!=1)])

func build(w,app):
	journal=app.journal
	memory=app.signal_memory
	screen=Screen.new()
	app.cam.add_child(screen)
	screen.hide()
	while chapter<9 and journal.has("wire"+str(chapter)): chapter+=1
	for i in 45:
		points.append(signal_at(i))
		total+=int(journal.has("wire"+str(i)))
	skin=value("identity",2)
	marker=Node3D.new()
	w.add_child(marker)
	for i in 6:
		var theta:=i*TAU/6.
		w.ink.shape(marker,Vector3(.34*sin(theta),.34*cos(theta),0),Vector3(.09,.18,.09),"f8ba6e","gem").rotation.z=-theta
	w.ink.shape(marker,Vector3.ZERO,Vector3(.22,.42,.25),"69efcd","gem")
	w.ink.combine(marker,"night-dial")
	marker.hide()
	# A folded-paper whale answers the last call. It lives only on this device.
	whale=Node3D.new()
	w.add_child(whale)
	w.ink.shape(whale,Vector3.ZERO,Vector3(12,4,4.7),"709fc8","gem")
	w.ink.shape(whale,Vector3(1,-.82,0),Vector3(8,2.7,4.1),"a1ead9","gem")
	for side in [-1,1]:
		w.ink.shape(whale,Vector3(-6,0,1.52*side),Vector3(3.2,.64,4.4),"75c3d7","gem").rotation.y=-side*.71
		w.ink.shape(whale,Vector3(1,-1.15,2.5*side),Vector3(3.9,.55,2.8),"467bad","gem").rotation.y=-side*.54
		w.ink.shape(whale,Vector3(2.55,.18,1.4*side),Vector3(.5,.57,.45),"ffd992","gem")
	w.ink.combine(whale,"origami-whale")
	whale.position=Vector3(0,12,-19)
	whale.visible=journal.has("wireWhale") or journal.has("ferry22")
	navigation.build(w,journal)
	lantern=w.ink.shape(w,Route.MARKET+Vector3.UP*9,Vector3(1.7,7,1.7),"ffec91","gem")
	lantern.visible=journal.has("tower22")
	for i in 10:
		var arch:=Node3D.new()
		w.add_child(arch)
		arch.position=gate(i)
		entrances.append(arch.position)
		for s in [-1,1]:
			w.ink.shape(arch,Vector3(1.7*s,1.9,0),Vector3(.2,3.8,.24),Dive.COLORS[i])
			w.ink.shape(arch,Vector3(1.7*s,3.92,0),Vector3(.48,.62,.48),"f7cc85","gem")
		w.ink.shape(arch,Vector3(0,3.5,0),Vector3(3.4,.74,.15),"0d1730")
		navigation.facade(w,arch,i)
		w.ink.combine(arch,"night-gate"+str(i))
		var label:=Label3D.new()
		label.text=Dive.SITES[i]
		label.font_size=44
		label.pixel_size=.005
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.position=Vector3(0,2.52,.18)
		arch.add_child(label)
		lights.append(arch)
		arch.hide()

func idle(app)->bool:
	return not app.city.pair35 and not app.city.road35 and not app.city.busy34 and not app.city.reserved33 and not app.city.job and not app.city.load_mask and not app.world.strand.enabled and app.world.tour.mode<0 and app.phone.mode<0 and app.street.watch.mode<0 and app.street.traffic.guest<0

func destination()->Vector3:
	if guiding_letter and target==26+chapter and chapter<9:
		# Stop one street short, on the same sight line. Never route into Market Hall.
		return points[chapter]+Vector3(0,0,12 if chapter!=0 else -12)
	if target>=26: return points[target-26]
	if target>=23: return apps.Series.STOPS[target-23]
	if target>=20: return Route.JOBS[target-20]
	if target==19: return Route.BASE
	return hub(target) if target<9 else gate(target-9)

func active(app)->bool:
	return target>=0 and idle(app)

func toast(app,text:String):
	app.notice(text,text)

func discoverable(i:int)->bool:
	return (i>=9 or i==chapter) and not journal.has("wire"+str(i))

func radius(i:int)->float:
	return 30. if ORDER[i%9] in [6,7] else 16.+(i%4)*2.

func visible_signal(i:int,p:Vector3)->bool:
	return p.distance_squared_to(points[i])<=radius(i)*radius(i) and Coast.sight(p,points[i])

func scan(app):
	var p:Vector3=app.city.pos
	var best:=31.*31.
	var found:=-1
	for i in 45:
		if not discoverable(i) or memory.seen.has(i): continue
		var distance:=points[i].distance_squared_to(p)
		if distance<best and visible_signal(i,p):
			found=i
			best=distance
			if i==chapter: break
	if found<0: return
	memory.seen[found]=true
	memory.wait=25.
	hint_time=60.
	sample=found
	tip=T.t("warm")+"  "+T.t("hint"+str(int(found/9)))
	toast(app,tip)
	if not app.setting("quiet_effects"):
		app.sound.ring(4,p)
		if app.xr and app.controllers[1].get_is_active():
			app.controllers[1].trigger_haptic_pulse("haptic",0.,.16,.065,0.)

func tick(app,dt:float):
	var p:Vector3=app.city.pos
	stamp+=dt
	for prop in navigation.props: prop.visible=prop.position.distance_squared_to(p)<10000.
	if whale.visible and not app.setting("quiet_effects"):
		whale.position=Vector3(18.*sin(.17*stamp),13.+sin(.47*stamp),-16.-18.*cos(.17*stamp))
		whale.rotation.y=-.17*stamp
	memory.wait=maxf(0.,memory.wait-dt)
	hint_time=maxf(0.,hint_time-dt)
	if tune>=0 and not app.setting("quiet_effects"):
		interval-=dt
		if interval<=0:
			interval=.46+.11*tune
			app.sound.ring(posmod(PULSE[beat]+tune,6),p)
			beat=posmod(beat+(-1 if tune==3 else 1),PULSE.size())
	venue=-1
	for i in 10:
		var dist:=entrances[i].distance_squared_to(p)
		lights[i].visible=dist<78*78
		if dist<2.6*2.6 and not paired: venue=i
	if active(app) and (target<20 or target>=26) and p.distance_to(destination())<2.6:
		if not guiding_letter: target=-1
		elif app.city.foot and chapter<9 and visible_signal(chapter,p):
			# Preserve a visual clue even during the global audio cooldown.
			sample=chapter
			if not value("silent",1):
				tip=T.t("hint0")
				hint_time=60.
			pin(-1)
	still=still+dt if p.distance_to(last_point)<.004 else 0.
	last_point=p
	nearby=-1
	focus=-1
	marker.hide()
	if not idle(app) or not app.city.foot:
		taps=0
		return
	if stamp>=next_scan and dt>0:
		next_scan=stamp+.5
		if memory.wait<=0 and value("silent",1)==0: scan(app)
	var nearest:=9.*9.
	for i in 45:
		var dist:=p.distance_squared_to(points[i])
		if dist<nearest and discoverable(i) and visible_signal(i,p):
			nearest=dist
			nearby=i
	if nearby>=0:
		marker.position=signal_at(nearby)+Vector3.UP*1.16
		marker.rotation.y=0. if app.setting("quiet_effects") else stamp
		marker.show()
		if nearest<2.15*2.15: focus=nearby
	if focus!=last_action:
		taps=0
		last_action=focus

func trace(i:int)->String:
	var n:=i%9
	var guide:=["× 3","♫ 88","↑ N","↓ S","◷ 3s","♫ 93","× 2   Δ 1–3s","♫ ×","◷ 2s   +   ♫ FM"]
	return guide[n] if errors.get(i,0)>0 else RECORDS[n]

func egg(app)->bool:
	var n:=focus%9
	var front:Vector3=-app.cam.global_basis.z
	var elapsed:=stamp-last_tap
	last_tap=stamp
	taps+=1
	var ok:bool=[taps>=3,tune==0,front.z<-.65,front.z>.65,still>=3.,tune==2,taps>=2 and elapsed>=1 and elapsed<=3,tune<0,still>=2. and tune==1][n]
	if not ok:
		errors[focus]=int(errors.get(focus,0))+1
		toast(app,trace(focus))
		app.sound.ring(taps%6,app.city.pos)
	return ok

func hint(app)->String:
	if not idle(app): return ""
	if target>=23 and target<26: return apps.story.help(journal)+"   ♫ "+str(apps.story.radio+1)+("   A" if app.city.foot else "   "+T.t("foot"))
	if paired and apps.story.incoming>0 and not value("silent",1): return "2   •   "+T.t("hint"+str(apps.story.incoming-1))
	if apps.task>=0: return "A   /   "+(SHOPS[apps.task] if apps.picked else T.t("base")+"   ↑   "+SHOPS[apps.task])
	if not paired and app.city.pos.distance_to(Route.MARKET)<2.5: return "A   /   "+district(2)
	if not paired and app.city.pos.distance_to(Route.BASE)<2.5: return "A   /   "+T.t("base")
	if venue>=0: return ("A / SPACE   " if app.city.foot else "On foot   ")+Dive.SITES[venue]
	if focus>=0:
		if focus in range(9,18): return "A   "+trace(focus)
		return "A / SPACE    "+["Open letter","Echo %d/3"%taps,"Stay still %.1fs"%maxf(0.,2.-still),"Face north ↑","Face south ↓"][int(focus/9)]
	if nearby>=0 and value("silent",1)==0: return "◈  "+T.t("hint"+str(int(nearby/9)))+"    %dm"%ceili(app.city.pos.distance_to(signal_at(nearby)))
	if guiding_letter and active(app) and app.city.pos.distance_to(destination())<3.: return T.t("foot")
	if active(app) and target>=19: return "GPS   /   "+T.t("base" if target==19 else "clue")
	if active(app): return "GPS    "+(district(target) if target<9 else Dive.SITES[target-9])
	return ""

func use(app)->bool:
	if not app.city.foot or not idle(app): return false
	if apps.arrive(app,self): return true
	if venue>=0:
		dive(app,venue,false)
		return true
	if focus<0: return false
	var kind:=int(focus/9)
	if kind==1 and not egg(app):
		sample=focus
		return true
	if kind==2 and still<2.: return true
	var facing:float=-app.cam.global_basis.z.z
	if (kind==3 and facing>-.65) or (kind==4 and facing<.65):
		toast(app,"Turn around   •   "+("N" if kind==3 else "S"))
		return true
	var text:String=MAIL[focus] if kind==0 else EGGS[focus%9] if kind==1 else CLUES[kind]+"   +$18"
	if kind==1: text+="   /   "+str(focus-8)+" → "+DIGITS[focus-9]
	var before=journal.snapshot(app.city)
	app.city.coins=mini(100000000,app.city.coins+18)
	journal.data.marks["wire"+str(focus)]=true
	if not journal.commit(before,app.city): return true
	if kind==0:
		if guiding_letter: pin(-1)
		chapter+=1
	total+=1
	if total==45: text="45 / 45    •    Aurora theme unlocked"
	if sample==focus: hint_time=0.
	marker.hide()
	focus=-1
	app.sound.ring(5,app.city.pos)
	toast(app,text)
	return true

func dive(app,id:int,training:bool):
	app.city.speed=0
	app.dash.hide()
	app.world.hide()
	app.hunt=Dive.new()
	app.hunt.training=training
	app.hunt.begin(app,id,randi())
	app.go("")

func price(i:int)->int:
	return [110,220,350][i]

func profit(i:int)->int:
	return [12,25,40][i]

func yield_income():
	for i in 3:
		if journal.has("lease"+str(i)): journal.data["wire_due"+str(i)]=mini(9999,value("due"+str(i),9999)+profit(i))

func rows(app)->Array:
	if page==15: return quick.rows(self)
	var out:=[]
	match page:
		-1:
			for label in APPS: out.append(trn(label))
			out[10]+="   "+str(apps.unread(journal))
		0:
			for i in 9: out.append(district(i))
			out.append(T.t("clear23"))
		1:
			out.append("Case 09   •   %d/9"%chapter)
			for i in chapter: out.append("Letter %02d"%(i+1))
		2:
			out=["Hints   "+app.on_off(not value("silent",1)),"Last message","Collection   %d/45"%total]
			for i in 9:
				if journal.has("wire"+str(i+9)): out.append(EGGS[i])
		3:
			for i in 10: out.append(("✓  " if journal.has("undertow"+str(i)) else "")+Dive.SITES[i])
		4: return Designs.rows(journal,true)
		5:
			for i in 3:
				out.append(SHOPS[i]+("   +$%d"%value("due"+str(i),9999) if journal.has("lease"+str(i)) else "   $%d"%price(i)))
		6:
			for i in 3: out.append(("✓  " if skin==i else "")+SUITS[i])
		7:
			out=[T.t("jobs23"),T.t("scanner23"),T.t("rep23")]
			if not paired: out.append(app.line("Fabuła • zlecenia • broń","Story • contracts • weapons"))
		8: out=["Mute","Docks 88","Salt FM","Neon 93"]+(["00   /   Tomorrow"] if chapter==9 else [])
		9:
			out=PHONE_KEYS.duplicate()
			out[10]=trn("Call|Dzwoń|Anruf|Llamar|Appel|Bel|Chiama|Ligar")
			out[11]="⌫"
		_: return apps.rows(self)
	return out

func pin(i:int):
	guiding_letter=false
	target=i
	if target!=apps.task+20 and target!=19: apps.task=-1

func detail(app,i:int)->String:
	if page==15: return quick.detail(self,i)
	if page>=10: return apps.detail(self,i)
	if page<0 and i>=10: return trn(APPS[i])
	var watch=app.street.watch
	match page:
		-1: return ["Nine districts   /   GPS","The postmark says tomorrow","%d/45    •    Local only"%total,"Ten doors   /   On foot","Design the next encounter","Buy a shop and earn dividends","Change cover out of sight","Work, heat and reputation","Local synthesizer","Nine echoes hide a number"][i]
		0: return tip if hint_time>0 else "A   /   Place or clear a pin"
		1: return MAIL[i-1] if i>0 else (T.t("search23")+"   /   "+district(ORDER[chapter]) if chapter<9 else "Night radio   /   00")
		2:
			if i==0: return "One ping per site"
			if i==1: return tip if hint_time>0 else "No recent signal"
			if i==2: return "Walk close and follow the chime"
			var egg:=EGGS.find(rows(app)[i])
			return "%d → %s    %s"%[egg+1,DIGITS[egg],RECORDS[egg]]
		3: return T.t("task23_"+str(i))+"   /   GPS"
		4: return T.t(["stop","look","move"][Designs.design(journal,true)[4]])
		5: return "Collect after district jobs   +$%d/job"%profit(i)
		6: return "One change per chase   /   Break sight"
		7:
			if i==3: return app.line("Otwórz tablicę zleceń","Open the job board")
			return ["Work on foot","HEAT   %d/5    •    %s"%[watch.rank(),("Seen" if watch.seen and watch.pursuit else "Clear")],"Trust   %d    /    Risk   %d"%[watch.number(app,"duty"),watch.number(app,"rep3")]][i]
		8: return "A   /   Play in the streets" if i!=4 else "Your reply reached yesterday"
		9:
			if secret_call: return "Tomorrow calling   /   Look above the Port"
			return (digits+"·".repeat(9-digits.length()))+"    /    Signal scanner"
	return ""

func choose(app,i:int):
	var watch=app.street.watch
	if page==-1:
		secret_call=false
		page=i
		app.go("handset")
		return
	if page==15:
		quick.choose(app,self,i)
		return
	if page>=10:
		apps.choose(app,self,i)
		return
	var result:=""
	match page:
		0,3,1:
			if page==1 and (i>0 or chapter>=9): return
			if page==3 and paired:
				toast(app,"Leave co-op to enter a door")
				return
			pin((i if i<9 else -1) if page==0 else i+9 if page==3 else 26+chapter)
			guiding_letter=page==1
			app.go("")
			if target>=0 and not idle(app): toast(app,"GPS paused during activity")
			return
		2:
			if i!=0: return
			journal.data.wire_silent=1-value("silent",1)
			hint_time=0.
		4:
			Designs.choose(app,i,true)
			return
		5:
			var before=journal.snapshot(app.city)
			var id:="lease"+str(i)
			if not journal.has(id):
				if app.city.coins<price(i):
					app.city_message("funds")
					return
				app.city.coins-=price(i)
				journal.data.marks[id]=true
				result="Purchased"
			else:
				var amount:=value("due"+str(i),9999)
				app.city.coins=mini(100000000,app.city.coins+amount)
				journal.data["wire_due"+str(i)]=0
				result="+$%d"%amount
			if not journal.commit(before,app.city):
				app.redraw()
				return
			app.go("handset",i)
			toast(app,result)
			return
		6:
			if i==skin: return
			if watch.pursuit and (watch.seen or watch.changed):
				toast(app,"Break sight   /   One change only")
				return
			skin=i
			journal.data.wire_identity=i
			if watch.pursuit:
				watch.changed=true
				watch.hidden+=2.
				watch.alarm=maxf(0.,watch.alarm-12.)
			result=SUITS[i]
		7:
			if i==3 and not paired: app.go("cases33",1)
			elif i==0 and not app.city.reserved33: app.go("district")
			return
		9:
			secret_call=false
			if i<10 and digits.length()<9: digits+=PHONE_KEYS[i]
			elif i==11: digits=digits.left(maxi(0,digits.length()-1))
			elif i==10:
				var complete:=true
				for e in 9:
					if not journal.has("wire"+str(9+e)): complete=false
				secret_call=complete and digits==DIGITS
				digits=""
				if secret_call:
					if not journal.has("wireWhale") and not journal.mark("wireWhale"): return
					whale.show()
					app.sound.ring(4,app.city.pos)
				else: result="Static   /   Find all nine echoes"
			if result=="":
				app.go("handset",i)
				return
		8:
			tune=i-1
			interval=0.
			beat=0
			if i==4:
				journal.mark("wireTomorrow")
				beat=8
			app.go("")
			return
	journal.save()
	app.go("handset",i)
	if result!="": toast(app,result)
