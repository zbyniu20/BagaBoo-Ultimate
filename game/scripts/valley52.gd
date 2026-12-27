extends RefCounted
# The archipelago streams one district and its four neighbours. Distances are
# in metres. Interaction tests use horizontal coordinates, never headset height.
const ART=preload("res://scripts/atelier52.gd")
const WORKS=preload("res://scripts/works.gd")
const NAMES=["Sól|Salt","Korzenie|Roots","Latarnie|Beacons","Popiół|Cinders","Cisza|Silence","Zegary|Clocks","Szron|Frost","Przypływ|Flood"]
const PLACES=["Przekaźnik|Transmitter","Archiwum|Archive","Stocznia|Shipyard","Źródło|Spring","Przystań|Dock"]
const JOBS=[
"Rozgrzej obwód|Prime circuit","Połącz przewody|Splice wires","Napraw maszt|Repair mast",
"Ocal sadzonki|Rescue saplings","Zszyj korę|Stitch bark","Zbierz miód|Harvest honey",
"Zapal światła|Ignite lamps","Wymień lustra|Replace mirrors","Złap błysk|Catch light",
"Usuń popiół|Clear ash","Zbuduj filtr|Build filter","Wygaszacz|Cool furnace",
"Obudź głos|Wake voice","Ocal taśmy|Rescue tapes","Nastrój dzwon|Tune bell",
"Nakręć zegar|Wind clock","Napraw tryby|Repair gears","Zwolnij czas|Slow time",
"Rozbij lód|Break ice","Odmroź linę|Thaw rope","Rozwiń żagiel|Unfurl sail",
"Zamknij śluzę|Seal floodgate","Odzyskaj listy|Retrieve letters","Nadaj sygnał|Transmit signal"]
const EVENTS=["Mgła|Mist","Zwarcie|Short circuit","Przypływ|Tide","Szept|Whisper","Zaćmienie|Eclipse","Zorza|Aurora","Prąd|Current","Szkwał|Squall","Kryształy|Crystals","Chór|Choir","Cisza|Silence","Burza|Storm"]
const ORES=["Sól|Salt","Len|Flax","Cyna|Tin","Wosk|Wax","Pył|Dust","Szkło|Glass","Miedź|Copper","Olej|Oil","Bursztyn|Amber","Lód|Ice","Żywica|Resin"]
const PRODUCTS=["Kabel|Cable","Iskra|Spark","Igła|Needle","Lep|Glue","Bateria|Cell","Lustro|Mirror","Maska|Mask","Filtr|Filter","Fala|Wave","Bęben|Drum","Klucz|Key","Smary|Grease","Palnik|Torch","Lina|Rope","Korek|Plug","Antena|Aerial"]
const TOOLS=["Lina|Rope","Sprężyna|Spring","Lotnia|Glider","Gwizdek|Whistle","Bęben|Drum","Kotwica|Anchor","Balon|Balloon","Latarka|Light","Flara|Flare","Tarcza|Shield","Metronom|Metronome","Zegar|Clock","Bumerang|Boomerang","Bańka|Bubble","Siatka|Net","Pióro|Feather","Soczewka|Lens","Rękawica|Glove","Kompas|Compass","Magnes|Magnet","Chmura|Cloud","Kreda|Chalk","Farba|Paint","Aparat|Camera"]
const BEASTS=["Szept|Murmur","Stuk|Knocker","Widmo|Spectre","Ćma|Moth","Kruk|Raven","Ryś|Lynx","Pająk|Spider","Chmura|Cloud","Lis|Fox","Dzwon|Bell","Meduza|Jelly","Cień|Shade","Żółw|Turtle","Krab|Crab","Rój|Swarm","Dubler|Double","Echo|Echo"]
const COLORS=["315575","21483f","70442f","643143","393254","58403d","376380","234664"]
const SPOTS=[Vector3(0,0,-14),Vector3(-19,0,-2),Vector3(19,0,-2),Vector3(-12,0,17),Vector3(12,0,17)]
var cache:={}
var tile:=-1
var clock:=0.
var event:=0
var cooldown:=0.
var effect:=0.
var equipped:=0
var station:=-1
var aimed:=0
var tint:OmniLight3D
var actor:Node3D
var beacon:Node3D
var mark:Node3D
var home:=Vector3.ZERO
var status:=""
var alert:=0.
var previous:=false
var path:=[]
var stored:={}
var cooldown_contact:=0.
var critter:=0
var creature_time:=0.
var cloud:Node3D
var mission:=0
var last_grip:=[true,true]

static func word(t:String,en:bool)->String: return t.get_slice("|",int(en))
static func center(k:int)->Vector3: return Vector3((k%4)*64,0,(k/4)*64)
static func region(at:Vector3)->int: return clampi(roundi(at.x/64),0,3)+4*clampi(roundi(at.z/64),0,1)
static func item(id:int,en:bool)->String:
	if id>=44: return word(PRODUCTS[id-44],en)
	return word(ORES[id%11],en)+" "+str(1+id/11)
static func recipe(i:int)->Array: return [i*2,i*2+1]
static func inside(i:int)->bool: return i%5<3 and i!=37
static func recipe_for(k:int,j:int)->int: return k*2+mini(j,1)

func load_inventory(a):
	stored={}
	var bag=a.journal.data.get("cargo52",{})
	if bag is Dictionary:
		for i in 60:
			var n=bag.get(str(i),0)
			if typeof(n) in [TYPE_INT,TYPE_FLOAT] and n>0 and n<=99: stored[str(i)]=int(n)

func open(a,root,k:int):
	load_inventory(a)
	a.rig.position=center(k)+Vector3.UP*a.offset
	a.rig.rotation=Vector3.ZERO
	tint=OmniLight3D.new()
	root.add_child(tint)
	tint.omni_range=7.
	tint.light_color=Color("f8c679")
	actor=Node3D.new()
	root.add_child(actor)
	beacon=a.island.shape(root,Vector3.ZERO,Vector3(.41,.8,.41),ART.JADE,"roof")
	mark=a.island.shape(root,Vector3.ZERO,Vector3(.23,.18,.23),ART.LIT,"gem")
	cloud=a.island.shape(root,Vector3.ZERO,Vector3(2.4,.05,2.4),"72bdff","pole")
	cloud.hide()
	mark.hide()
	for i in 46:
		var r=i*TAU/46
		var h=15.+34.*absf(sin(1.64*i))
		var p=Vector3(96.+sin(r)*191.,.33*h-8.,32.+cos(r)*134.)
		root.block(p,Vector3(43.,h,32.),"324b66" if i%2 else "293952","roof")
		if i%3==0: root.block(p+Vector3.UP*h*.36,Vector3(12.,.27*h,10.),"aecbde","roof")
	root.block(Vector3(96,-.63,32),Vector3(440,.3,330),"21435b")
	root.bake()
	stream(a,root,k)

var current_skin:=-1
var gates:={}
var pearls:={}
static func hollow(k:int,j:int)->Vector3:
	var r=(j+.5)*TAU/3.+k*.74
	return Vector3(sin(r)*23.,1.14,cos(r)*23.)

func seek(a,pos:Vector3)->bool:
	for i in 3:
		var gem=pearls[tile][i]
		if not gem.visible or (pos-center(tile)-hollow(tile,i)+Vector3.UP*(1.14-a.offset)).length()>1.85: continue
		var key="secret52_"+str(tile*3+i)
		if a.journal.mark52(key):
			gem.hide()
			status=word("Tajemnice|Secrets",a.english)+"  %d / 24"%a.journal.total52("secret52_")
			alert=2.
			a.sound.ring(3,gem.global_position)
		return true
	return false
func model(a):
	if current_skin==critter: return
	current_skin=critter
	for child in actor.get_children(): child.free()
	var base=COLORS[critter%8]
	var accent=ART.COLORS[(critter/2)%6]
	var span=.24+.055*(critter%4)
	var height=.35+.05*(critter%5)
	a.island.shape(actor,Vector3.ZERO,Vector3(span*2,height,.48),base,"gem")
	for s in [-1,1]:
		a.island.shape(actor,Vector3(.108*s,.04,.22),Vector3(.085,.116,.067),ART.LIT,"gem")
		match critter:
			3,4,7,14:
				for j in 2:
					a.island.shape(actor,Vector3(s*(span+.09),.16-j*.29,0),Vector3(.29,.62-j*.17,.13),accent,"gem").rotation.z=s*(j-.55)
			6,10,13:
				for j in 4:
					a.island.shape(actor,Vector3(s*span*.91,-.21,.13*j-.2),Vector3(.061,.48,.06),accent,"pole").rotation.z=s*(.2+j*.24)
			5,8,12:
				a.island.shape(actor,Vector3(s*.18,.29,0),Vector3(.17,.33,.16),accent,"roof").rotation.z=-.36*s
				a.island.shape(actor,Vector3(s*.18,-.21,.08),Vector3(.13,.21,.23),accent,"gem")
			_:
				a.island.shape(actor,Vector3(span*s,.09,0),Vector3(.22,.6,.21),accent,"roof").rotation.z=-.42*s
	if critter in [1,9,11,15,16]:
		for i in 3: a.island.shape(actor,Vector3(0,.29+i*.09,0),Vector3(.48-i*.12,.063,.48-i*.12),accent,"pole")
	a.island.combine(actor,"signal52-beast-"+str(critter))

func restored(a,k:int)->bool:
	for j in 3:
		if not a.journal.has52("repair52_"+str(k*3+j)): return false
	return true

func transit(a,root):
	var k=(tile+1)%8
	a.rig.position=center(k)+Vector3.UP*a.offset
	stream(a,root,k)
	last_grip=[true,true]
	previous=true
	status="→ "+word(NAMES[k],a.english)
	alert=1.6
	a.sound.ring(3,a.rig.position)

func build(a,root,k:int):
	var w=WORKS.new()
	w.ink=a.island
	root.add_child(w)
	w.position=center(k)
	cache[k]=w
	w.region=k%6
	var ring=Node3D.new()
	w.add_child(ring)
	gates[k]=ring
	pearls[k]=[]
	for i in 3:
		var gem=a.island.shape(w,hollow(k,i),Vector3.ONE*.245,ART.LIT,"gem")
		pearls[k].append(gem)
		gem.visible=not a.journal.has52("secret52_"+str(k*3+i))
		ART.arc(w,hollow(k,i)-Vector3.UP*1.1,.64,10,ART.GOLD,.033,1.,true)
	ring.position=SPOTS[0]+Vector3(0,1.76,-1.34)
	for j in 16:
		var r=j*TAU/16.
		a.island.shape(ring,Vector3(cos(r),sin(r),0)*1.32,Vector3(.11,.46,.092),ART.JADE if j%2 else ART.LIT).rotation.z=r
	a.island.combine(ring,"signal52-transit")
	ring.visible=restored(a,k)
	w.block(Vector3.DOWN*.16,Vector3(58,.3,58),COLORS[k])
	# Boardwalks across the shallow channels. The same spans are used by clear().
	for axis in 2:
		var spin=Vector3(0,PI/2*axis,0)
		for side in [-1,1]:
			var edge=Vector3(0,0,side*30.5).rotated(Vector3.UP,spin.y)
			for n in 9:
				w.block(edge+Vector3(0,0,(n-4)*.33).rotated(Vector3.UP,spin.y),Vector3(6.,.09,.314),"844937" if n%2 else "aa6741","box",spin)
			for s in [-1,1]:
				var q=edge+Vector3(2.94*s,0,0).rotated(Vector3.UP,spin.y)
				ART.rod(w,q,q+Vector3.UP*1.27,.14,ART.GOLD)
				ART.lamp(w,q+Vector3.UP*1.43,ART.LIT)
				w.block(q+Vector3.UP*.68,Vector3(.09,.08,3.),ART.GOLD,"box",spin)
	for i in 25:
		var a1=i*2.39+k
		var v=Vector3(sin(a1),0,cos(a1))
		var p=v*(8.7+6.*absf(cos(i*11.)))
		if absf(p.x)<2. or absf(p.z)<2.: continue
		for j in 4:
			var q=p+Vector3(.23*sin(j*2.3),.12,.21*cos(j*2.3))
			w.block(q,Vector3(.12,.37+.15*sin(j+i),.13),hue_for(k) if j==2 else "346854","roof",Vector3(.23,0,.34*cos(i+j)))
	preload("res://scripts/districts53.gd").new(w).paths(SPOTS,k)
	for j in 5:
		var p:Vector3=SPOTS[j]
		var t=k*5+j
		var hue=ART.COLORS[(k+j)%6]
		ART.arc(w,p+Vector3.UP*.025,2.7,14,ART.GOLD,.055,1.,true)
		if inside(t):
			w.block(p+Vector3(0,1.81,-2.36),Vector3(5.15,3.62,.21),ART.INK)
			w.block(p+Vector3(0,3.73,0),Vector3(5.28,.25,5.25),ART.INK)
			for s in [-1,1]:
				for z in [-2.27,2.27]:
					w.block(p+Vector3(2.39*s,1.8,z),Vector3(.32,3.6,.32),ART.GOLD,"pole")
				for h in [2.78,3.35]:
					w.block(p+Vector3(2.39*s,h,0),Vector3(.18,.22,4.78),ART.GOLD)
				ART.lamp(w,p+Vector3(2.39*s,2.31,2.47),hue)
			var roof=["367087","215b45","944837","6a2c39","5b3766","774433","6097bd","26697b"][k]
			var ridge=p+Vector3.UP*3.84
			if k in [1,3,4,6]:
				for side in [-1,1]:
					w.block(ridge+Vector3(1.46*side,.61,0),Vector3(3.53,.21,6.11),roof,"box",Vector3(0,0,-side*.5))
					ART.rod(w,ridge+Vector3(3.*side,-.17,3.05),ridge+Vector3(0,1.47,3.05),.13,ART.GOLD)
				ART.rod(w,ridge+Vector3(0,1.47,3.07),ridge+Vector3(0,1.47,-3.07),.13,ART.GOLD)
			else:
				for h in 3:
					w.block(ridge+Vector3.UP*h*.51,Vector3(5.78-h*1.32,.66,5.78-h*1.32),roof if h%2==0 else ART.GOLD,"box" if k==5 else "pole")
			for s in [-1,1]:
				for t2 in range(1,5):
					w.block(p+Vector3(s*2.39,3.07,t2*.91-2.27),Vector3(.068,.58,.071),ART.GOLD)
				w.block(p+Vector3(s*1.89,2.79,2.34),Vector3(.11,1.42,.12),ART.GOLD,"box",Vector3(0,0,-s*.75))
				w.block(p+Vector3(s*2.39,.14,2.27),Vector3(.64,.36,.64),ART.INK,"pole")
			for n in 8:
				w.block(p+Vector3((n-3.5)*.57,3.44,2.44),Vector3(.52,.56+.21*sin(n),.049),hue if n%2 else roof)
			ART.arc(w,p+Vector3(0,3.5,2.54),.43,11,ART.GOLD,.061)
			w.block(p+Vector3(0,3.5,2.54),Vector3(.29,.52,.094),ART.LIT,"gem")
			if j==1: ART.stacks(w,p+Vector3(0,0,-1.89),t)
			else: ART.dial(w,p+Vector3(0,2.1,-2.11),1.05,1.+k)
		else:
			ART.arc(w,p+Vector3(0,1.9,-1),2.16,12,hue,.11,.5)
			for s in [-1,1]:
				w.block(p+Vector3(s*2.15,.96,-1),Vector3(.24,2.2,.24),ART.GOLD,"pole")
				ART.lamp(w,p+Vector3(s*2.15,2.02,-1),ART.LIT)
		w.block(p+Vector3.UP*.56,Vector3(1.3,1.12,1.3),ART.INK,"pole")
		w.block(p+Vector3.UP*1.17,Vector3(1.38,.13,1.38),hue,"pole")
		w.block(p+Vector3.UP*1.52,Vector3.ONE*.45,ART.LIT,"gem")
	for j in 12:
		var p=Vector3(sin(j*.5236),0,cos(j*.5236))*27.
		if j%3==0: continue
		preload("res://scripts/districts53.gd").new(w,p,j*.5236+PI).isle(k,j)
	preload("res://scripts/rooms64.gd").island(w,k,SPOTS)
	w.bake()

func hue_for(k:int): return ART.COLORS[k%6]

func stream(a,root,k:int):
	if k==tile: return
	tile=k
	var wanted=[k]
	for d in [-4,-1,1,4]:
		var neighbor=k+d
		if neighbor in range(8) and center(neighbor).distance_to(center(k))<65: wanted.append(neighbor)
	for i in cache.keys():
		if not i in wanted:
			cache[i].free()
			cache.erase(i)
			gates.erase(i)
			pearls.erase(i)
	for i in wanted:
		if not cache.has(i): build(a,root,i)
	actor.position=center(k)+Vector3(4,1,-7)
	home=actor.position
	critter=(k*3+int(clock/16.))%17
	model(a)
	aimed=0
	mission=0
	station=-1

func change(i:int,n:int):
	stored[str(i)]=clampi(stored.get(str(i),0)+n,0,99)
func amount(i:int)->int: return stored.get(str(i),0)
func record(a,flags:Array)->bool:
	var before=a.journal.snapshot()
	a.journal.data.cargo52=stored.duplicate()
	for flag in flags: a.journal.flags52()[flag]=true
	if a.journal.commit(before): return true
	stored=before[0].get("cargo52",{}).duplicate()
	return false

func collect(a,j:int):
	for i in 2: change(4*tile+2*(j-3)+i,1)
	change(32+(tile*2+j-3)%12,1)
	if event==8: change(32+tile,1)
	if event==5: change(4*tile+2*(j-3),1)
	record(a,["find52_"+str(tile*5+j)])
	status="+ "+item(4*tile+2*(j-3),a.english)
	alert=1.6
func make(a,id:int)->bool:
	var pair=recipe(id)
	if amount(pair[0])<1 or amount(pair[1])<1 or amount(id+44)>=99: return false
	for i in pair: change(i,-1)
	change(id+44,1)
	return record(a,["craft52_"+str(id)])

func work(a,j:int,route:bool):
	var i=tile*3+j
	var key="repair52_"+str(i)
	if a.journal.has52(key): return
	var recipe_id=recipe_for(tile,j)
	if route and amount(44+recipe_id)==0: make(a,recipe_id)
	if route and amount(44+recipe_id)>0:
		change(44+recipe_id,-1)
		mission=4
	elif not route: mission+=1
	else:
		status=word(PLACES[3+mini(j,1)],a.english)+" → "+item(44+recipe_id,a.english)
		alert=2.
	if mission>=4:
		if record(a,[key,"find52_"+str(tile*5+j)]):
			a.sound.ring(3,a.rig.position)
			status="✓ "+word(JOBS[i],a.english)
			gates[tile].visible=restored(a,tile)
			aimed=0 if gates[tile].visible else (j+1)%5
			alert=2.
		mission=0

func activate(a):
	if cooldown>0: return
	cooldown=11. if event==1 else (5. if event==9 else 8.)
	effect=5.
	var pos=a.rig.position
	match equipped:
		0,12,19:
			if equipped==0:
				pos=pos.move_toward(center(tile)+SPOTS[aimed],minf(4.,pos.distance_to(center(tile)+SPOTS[aimed])*.6))
				pos.y=a.offset
				if clear(pos): a.rig.position=pos
			elif equipped==12: collect(a,3+aimed%2)
			else:
				for j in [3,4]:
					if pos.distance_to(center(tile)+SPOTS[j])<14: collect(a,j)
		3,4,8: home=pos-a.rig.basis.z*(8 if equipped==3 else 14)
		7: tint.light_energy=3.1
		10,11: effect=6.
		13,14,20,22:
			cloud.position=Vector3(pos.x,.049,pos.z)
			cloud.visible=true
		18: aimed=(aimed+1)%5
		21:
			mark.position=pos+Vector3.UP*(.35-a.offset)
			mark.visible=true
		23:
			if pos.distance_to(actor.position)<9: record(a,["beast52_"+str(critter)])
	a.sound.ring(1,pos)

func clear(at:Vector3)->bool:
	var k=region(at)
	var d0=(at-center(k)).abs()
	if d0.x>28.8 and d0.z>2.65 or d0.z>28.8 and d0.x>2.65: return false
	for j in 5:
		var d=at-center(k)-SPOTS[j]
		if Vector2(d.x,d.z).length()<.83: return false
		if inside(k*5+j):
			if j==1 and absf(d.z+1.89)<.67 and absf(d.x)<1.76: return false
			if absf(d.z+2.36)<.42 and absf(d.x)<2.78: return false
			if absf(absf(d.x)-2.39)<.4 and absf(absf(d.z)-2.27)<.4: return false
		elif absf(absf(d.x)-2.15)<.42 and absf(d.z+1)<.45: return false
	if (at-center(k)).length()>25.:
		for j in [1,2,4,5,7,8,10,11]:
			var q=at-center(k)-Vector3(sin(j*.5236),0,cos(j*.5236))*27.
			if absf(q.x)<1.12 and absf(q.z)<1.12: return false
	return true

func fauna(a,dt:float,pos:Vector3,fast:bool):
	var t=clock
	var target=home+Vector3(sin(t*.47)*4,0,cos(t*.39)*4)
	var eye=-a.cam.global_basis.z
	var towards=pos+Vector3.UP*1.15
	var distance=actor.position.distance_to(towards)
	var watched=eye.dot(towards.direction_to(actor.position))>.81
	var speed=1.36
	match critter:
		0,16:
			if fast: target=towards
		1: speed=2.5 if int(t)%2==1 else 0.
		2: speed=0. if watched else 2.2; target=towards
		3: target=mark.position if mark.visible else target
		4: target=towards if mission else target
		5: speed=4. if distance<6 else 1.
		6: target.y=2.+sin(t*2.)
		7: target=pos+Vector3(sin(t)*6,2.,cos(t)*6)
		8: target=home if watched else towards
		9: target=towards if alert>0 else target
		10: target.y=1.5+sin(t*.7)
		11: target=home if effect>0 and equipped==7 else towards
		12: speed=.65
		13: target=center(tile)+SPOTS[aimed]+Vector3.UP
		14: target=home if fast else towards
		15:
			if path.size()>=30: target=path.front()+Vector3.UP
	if event==3 and fast: target=towards
	if event==10: speed*=.48
	if event==11: speed*=1.33
	if effect>0 and equipped in [3,4,8]: target=home
	if effect>0 and equipped in [10,23]: speed=0.
	actor.position=actor.position.move_toward(target,dt*speed)
	if distance>.2: actor.rotation.y=atan2(towards.x-actor.position.x,towards.z-actor.position.z)
	if distance<1.38 and cooldown_contact<=0:
		if critter in [12,14]:
			change(32+tile,1)
			record(a,["beast52_"+str(critter)])
		elif not (effect>0 and equipped in [9,13,14,20]):
			mission=maxi(0,mission-1)
			status=word(BEASTS[critter],a.english)
			alert=1.4
		cooldown_contact=6.

func step(a,root,dt:float,axis:Vector2,grips:Array,accept:bool):
	clock+=dt*(.5 if effect>0 and equipped==11 else 1.)
	event=(int(clock/25.)+tile)%12
	alert-=dt
	effect-=dt
	cooldown-=dt
	cooldown_contact-=dt
	creature_time+=dt
	if creature_time>.12:
		creature_time=0.
		path.append(a.rig.position)
		if path.size()>30: path.pop_front()
		if int(clock/16.)!=order52:
			order52=int(clock/16.)
			critter=(tile*3+order52)%17
			model(a)
	var active=effect>0
	if not active:
		tint.light_energy=.45 if event==4 else 1.
		cloud.hide()
	var speed=1.7 if a.setting("slow_walk") else 3.4
	if event in [2,6,7] and not (active and equipped in [5,22]): speed*=.63
	if active and equipped in [1,2,6,15]: speed*=[1.,1.4,1.5,1.,1.,1.,1.3,1.,1.,1.,1.,1.,1.,1.,1.,1.2][equipped]
	var move=a.rig.basis*Vector3(axis.x,0,-axis.y).limit_length()*speed*dt
	var pos:Vector3=a.rig.position
	pos.x=clampf(pos.x+move.x,-30.,222.)
	if not clear(pos): pos.x=a.rig.position.x
	pos.z=clampf(pos.z+move.z,-30.,94.)
	if not clear(pos): pos.z=a.rig.position.z
	a.rig.position=pos
	stream(a,root,region(pos))
	tint.position=pos+Vector3.UP*2.
	a.env.fog_density=.039 if event==0 else .016
	tint.light_color=Color("799cca" if event in [0,4,10] else ("ed8b72" if event in [1,3,11] else "fee8bc"))
	fauna(a,dt,pos,axis.length()>.55)
	var near=-1
	for i in 5:
		if pos.distance_to(center(tile)+SPOTS[i])<(4.8 if active and equipped in [16,17] else 2.95):
			near=i
			break
	if near!=station:
		mission=0
		station=near
		if near>=0:
			aimed=near
			a.journal.mark52("find52_"+str(tile*5+near))
	beacon.position=center(tile)+SPOTS[aimed]+Vector3.UP*(2.33+.13*sin(clock*2.))
	if accept and not previous:
		if near<0: aimed=(aimed+1)%5
		elif near==0 and gates[tile].visible:
			transit(a,root)
			return
		elif near>=3: collect(a,near)
		else: work(a,near,true)
	previous=accept
	var side=(mission+tile+near)%2
	for k in 2:
		var down=grips[k]>.56
		if down and not last_grip[k]:
			if near<0:
				if not seek(a,pos): activate(a)
			elif near<3 and k==side: work(a,near,false)
			elif near>=3: collect(a,near)
		last_grip[k]=down
var order52:=-1

func lines(a):
	var en=a.english
	var goal=center(tile)+SPOTS[aimed]
	var d=goal-a.rig.position
	var local=a.rig.basis.inverse()*d
	var dir="↑" if -local.z>absf(local.x) else ("↓" if local.z>absf(local.x) else ("→" if local.x>0 else "←"))
	var title=word(PLACES[aimed],en)+"  "+dir+"  %d m"%roundi(d.length())
	var guide=("A • Next   Grip • " if en else "A • Dalej   Chwyt • ")+word(TOOLS[equipped],en)+"  "+str(ceili(maxf(0.,cooldown)))
	if station==0 and gates[tile].visible: guide="A  •  →  "+word(NAMES[(tile+1)%8],en)
	elif station>=3: guide="A  •  "+("Collect" if en else "Zbierz")
	elif station>=0:
		var key=tile*3+station
		title=word(JOBS[key],en)
		guide="✓" if a.journal.has52("repair52_"+str(key)) else ("L" if (mission+tile+station)%2==0 else "R")+"  %d / 4   •   A  "%mission+item(44+recipe_for(tile,station),en)
	return [word(NAMES[tile],en)+"   •   "+word(EVENTS[event],en)+"  /  "+word(BEASTS[critter],en),title,"",status if alert>0 else guide,"B   •   "+("Return" if en else "Powrót")]
