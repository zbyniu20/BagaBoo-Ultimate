extends "res://scripts/quay.gd"
var chapter:=0
var finished:=false
var signals:=[]
var train:Node3D
var flood:Node3D
var track:=0
var arrival:=6.
var pattern:=[]
var warning:=false
var danger:=0.
var marker:Node3D
var keeper:Node3D
var wings:=[]
var anchors:=[]
var skin:=[]
var caught:=0

static func design(book)->Array:
	return preload("res://scripts/monster_lab.gd").design(book,false).slice(0,3)

func setup(w,app):
	chapter=app.zone-50
	journal=app.journal
	skin=design(journal)
	w.light(["ffc88e","c490f2","82eafa"][chapter])
	var tint:String=["425174","624060","285670"][chapter]
	w.block(Vector3(0,-.17,-10),Vector3(18,.32,30),tint)
	for i in 15:
		for s in [-1,1]:
			var p:=Vector3(s*8.15,0,4-2*i)
			w.block(p+Vector3.UP*2.9,Vector3(.66,6,.76),DARK,"pole")
			w.block(p+Vector3.UP*3.48,Vector3(1,.17,1),GOLD,"pole")
			w.block(p+Vector3.UP*5.72,Vector3(2,.42,2),tint)
			if chapter==1:
				w.block(p+Vector3.UP*2.6,Vector3(.24,5.3,1.98),"37243c")
				w.block(p+Vector3(-s*.45,2,0),Vector3(.07,1.52,1.38),"b78089")
		w.block(Vector3(0,.01,4-2*i),Vector3(16,.015,.075),DARK)
	if chapter==0:
		anchors=[Vector3(-4,0,-5),Vector3(4,0,-12),Vector3(0,0,-20)]
		for i in 18:
			var a:=i*TAU/18.
			var loc:=Vector3(sin(a)*3,0,-24+cos(a)*3)
			w.block(loc+Vector3.UP*6,Vector3(1.13,12,.53),"ddd8ca" if i%2 else "b55353","box",Vector3(0,a,0))
		w.block(Vector3(0,13,-24),Vector3(6,2,6),GOLD,"pole")
		w.block(Vector3(0,15,-24),Vector3(8,3,8),DARK,"roof")
		for i in 2: wall(w,Vector3(0,1.1,-7-i*8),Vector3(4,2.2,1.4),tint)
	elif chapter==1:
		w.block(Vector3(0,5.8,-10),Vector3(17,.28,30),DARK)
		for i in 7: w.block(Vector3(0,5.55,-4*i),Vector3(6,.12,.19),"ffe5c9")
		for i in 3:
			var x:=(i-1)*4.
			anchors.append(Vector3(x,0,-16))
			for s in [-1,1]: w.block(Vector3(x+s*.71,.04,-13),Vector3(.1,.09,23),"c4bcb0")
		train=Node3D.new()
		w.add_child(train)
		w.ink.shape(train,Vector3.UP*1.35,Vector3(2.65,2.62,4.2),"aa455b")
		w.ink.shape(train,Vector3(0,1.77,2.12),Vector3(2.32,1.1,.07),DARK)
		for s in [-1,1]: w.ink.shape(train,Vector3(.79*s,.73,2.14),Vector3(.37,.37,.14),GOLD,"gem")
		w.ink.combine(train,"tram")
		pattern=[randi_range(0,2)]
		for i in 2: pattern.append((pattern.back()+randi_range(1,2))%3)
	else:
		anchors=[Vector3(5,0,-6),Vector3(-5,0,-12),Vector3(4,0,-20)]
		flood=w.ink.shape(w,Vector3(0,-.1,-10),Vector3(18,.08,30),"418bad")
		for i in 3:
			var s:=1 if i%2 else -1
			wall(w,Vector3(s*2.8,1.1,-3-6*i),Vector3(10,2.2,1),tint)
			for j in 9: w.block(Vector3(s*2.8+j-4,2.42,-3-6*i),Vector3(.58,.8,.58),BLUE,"roof")
	for p in anchors:
		w.block(p+Vector3.UP*.1,Vector3(2,.18,2),DARK,"pole")
		w.block(p+Vector3.UP*.63,Vector3(.2,1.18,.2),GOLD,"pole")
		signals.append(w.ink.shape(w,p+Vector3.UP*1.42,Vector3(.86,.95,.86),GOLD,"gem"))
	# Station lamps, gallery ribs and a reflected path to each bell.
	for i in 7:
		var z:=2.-i*4.
		for side in [-1,1]:
			var p:=Vector3(7.5*side,2.52,z)
			w.block(p,Vector3(.34,.86,.34),GOLD if chapter!=2 else BLUE,"pole")
			for dy in [-.45,0.,.45]: w.block(p+Vector3.UP*dy,Vector3(.42,.055,.42),DARK,"pole")
			w.block(Vector3(side*6.92,.025,z),Vector3(.14,.022,2.82),"7898ac")
			if chapter==1:
				w.block(Vector3(side*6.65,4.4,z),Vector3(3.72,.27,.39),DARK,"box",Vector3(0,0,-.8*side))
				w.block(Vector3(side*4.75,5.26,z),Vector3(.13,.21,4),"efd3a1")
			if chapter==2:
				w.block(Vector3(side*7.72,1.56,z),Vector3(.32,.33,4),"6693a2","pole",Vector3(PI*.5,0,0))
				w.block(Vector3(side*7.72,1.56,z),Vector3(.55,.14,.55),GOLD,"pole",Vector3(PI*.5,0,0))
	for box in walls:
		var c:=box.get_center()
		for h in [.35,1.87]:
			w.block(Vector3(c.x,h,c.z),Vector3(box.size.x-.34,.058,box.size.z-.31),GOLD if chapter==0 else BLUE)
		for s in [-1,1]:
			w.block(c+Vector3(s*(box.size.x*.5-.34),0,0),Vector3(.18,2.25,box.size.z-.27),DARK)
	if chapter==0:
		for i in 24:
			var a:=i*TAU/24
			w.block(Vector3(3.25*sin(a),12.24,-24+3.25*cos(a)),Vector3(.15,1.6,.15),DARK)
		for i in 6:
			w.block(Vector3(0,2.+i*1.59,-20.88),Vector3(.53,.87,.09),GOLD)
	elif chapter==1:
		for i in 22: w.block(Vector3(0,.026,-2-i),Vector3(10,.04,.16),"8b6656")
	preload("res://scripts/districts53.gd").new(w).episode(chapter)
	preload("res://scripts/rooms64.gd").crest(w,["Diver","Reel","Valve"][chapter],6.82,-19.,4.51,tint)
	w.bake()
	marker=w.ink.shape(w,Vector3.ZERO,Vector3(.48,.54,.48),BLUE,"roof")
	marker.rotation.z=PI
	make_keeper(w)
	update_scene(0.)

func make_keeper(w):
	keeper=Node3D.new()
	w.add_child(keeper)
	var col:String=["7761b1","2ba7a0","cc546f"][skin[1]]
	w.ink.shape(keeper,Vector3.ZERO,Vector3(1.9,2,1.36),col,"gem")
	w.ink.shape(keeper,Vector3(0,0,.49),Vector3(1.46,1.46,.56),DARK,"gem")
	for s in [-1,1]:
		var arm=w.ink.shape(keeper,Vector3(s*.99,-.35,0),Vector3(.47,1.6,.64),col,"gem")
		wings.append(arm)
		w.ink.shape(keeper,Vector3(s*.48,1.,0),Vector3(.52,.63+skin[0]*.37,.59),GOLD,"roof").rotation.z=s*(skin[0]-.6)*.49
		for i in 4: w.ink.shape(keeper,Vector3(s*(.29+i*.15),-.96+i*.09,.15),Vector3(.39,.8,.35),col,"roof").rotation.z=PI+s*.31
	for i in 1+skin[2]:
		w.ink.shape(keeper,Vector3(.37*(i-skin[2]*.5),.09,.77),Vector3(.26,.41,.13),GOLD,"gem")
	keeper.position=Vector3(0,3,-17)

func can(p:Vector3)->bool:
	if absf(p.x)>7.51 or p.z>3.7 or p.z<(-1.35 if chapter==1 else -20.6): return false
	for box in walls:
		if box.has_point(p+Vector3.UP): return false
	return true

func action(app):
	if finished:
		app.enter(-1)
		return
	if chapter==1:
		track=(track+1)%3
		app.sound.ring(track,pos)
	elif pos.distance_to(anchors[stage])<1.6:
		danger=0.
		complete(app)

func complete(app):
	stage+=1
	app.sound.ring(stage,pos)
	if stage==3:
		finished=true
		journal.mark("signal"+str(chapter))
		if journal.has("roofnote") and journal.total("signal")==3: journal.mark("lostkeeper")
		if journal.failed: say(65)

func update_scene(dt:float):
	if finished: return
	clock+=dt
	keeper.position.y=3.35+.19*sin(clock*1.4)
	for i in 2: wings[i].rotation.z=(1 if i else -1)*(.5+.25*sin(clock*2))
	var current:int=pattern[stage] if chapter==1 else stage
	warning=chapter==0 and fmod(clock,5.)>=3.
	for i in 3:
		var tint:=GOLD if i==current else (BLUE if chapter!=1 and i<stage else DARK)
		if warning and i==current: tint=RED
		signals[i].material_override=keeper.get_parent().ink.paint(tint)
	marker.position=anchors[current]+Vector3.UP*2.71
	keeper.position.x=sin(clock*.65)*2.7
	if chapter==1:
		arrival-=dt
		train.position=Vector3((track-1)*4,0,-23+18*(1-arrival/6))
	elif chapter==2:
		danger+=dt/18.
		flood.position.y=danger*.96-.06

func tick(app,dt,axis,hands,grips,valid):
	if finished: return
	var before:=pos
	super.tick(app,dt,axis,hands,grips,valid)
	if chapter==1 and arrival<=0.:
		if track==pattern[stage]: complete(app)
		else:
			caught+=1
			say(39)
		arrival=6.
	if warning and pos.distance_to(before)>.005 and fmod(clock,5.)>3.36: danger+=dt*2.
	elif chapter==0: danger=maxf(0,danger-dt*.42)
	if danger>=1.:
		caught+=1
		danger=0.
		pos=Vector3.ZERO if stage==0 else anchors[stage-1]
		app.rig.position=pos+Vector3.UP*app.offset
		clock=0.
		say(39)

func info(_app)->Array:
	var hint:=Txt.t(44+chapter)
	var detail:="%d / 3    •    %d%%"%[stage,roundi(danger*100)]
	if chapter==1:
		detail="%d/3    %s  →  %s    %.1fs"%[stage,track+1,pattern[mini(stage,2)]+1,maxf(arrival,0.)]
	elif chapter==0: detail+="   "+("■" if warning else "▶")+" %.1fs"%[(5. if warning else 3.)-fmod(clock,5.)]
	if finished:
		hint=Txt.t(47)
		detail=Txt.t(51 if journal.has("lostkeeper") else 48+chapter)
	if message>0: hint=last
	return [Txt.t(52),Txt.t(41+chapter),detail,hint,"A / SPACE    •    B / ESC"]
