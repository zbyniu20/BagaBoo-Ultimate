extends RefCounted

# Six walk-in businesses. Floor and roofs share the same coordinates.
const Txt=preload("res://scripts/phrases.gd")
const GOLD:="ffbf57"
const BLUE:="37eed1"
const DARK:="1b2540"
const RED:="ff6162"
var pos:=Vector3.ZERO
var palms:=[null,null]
var online:=false
var clock:=0.
var people:=[]
var cars:=[]
var faces:=[]
var targets:=[]
var walls:Array[AABB]=[]
var ladder:=[]
var handoff:=0.
var previous_pos:=Vector3.ZERO
var pickup:Node3D
var actor:Node3D
var rotor:Node3D
var beam:Node3D
var van:Node3D
var journal
var task:=-1
var timer:=0.
var heat:=0.
var stage:=0
var hazard:=0
var weather:=0.
var storm:Node3D
var day:=0
var safe:=false
var site:=-1
var message:=0.
var last:=""
var climb:=-1
var progress:=0.

func wall(w,p:Vector3,d:Vector3,c:String):
	w.solid(p,d,c)
	walls.append(AABB(p-d*.5,d).grow(.19))

func citizen(w,i:int,local_role:=false):
	var n:=Node3D.new()
	w.add_child(n)
	var color:String=[BLUE,GOLD,"ed89ac","73aafb"][i%4]
	w.ink.shape(n,Vector3(0,.84,0),Vector3(.51,.68,.38),color,"pole")
	w.ink.shape(n,Vector3(0,1.31,0),Vector3(.54,.56,.47),"836381","gem")
	w.ink.shape(n,Vector3(0,1.54,0),Vector3(.67,.1,.61),DARK,"pole")
	w.ink.shape(n,Vector3(0,1.65,0),Vector3(.47,.29,.45),color,"roof")
	for s in [-1,1]:
		w.ink.shape(n,Vector3(.1*s,1.32,.207),Vector3(.08,.105,.05),"fff2ce","gem")
	w.ink.shape(n,Vector3(0,1.132,0),Vector3(.56,.115,.468),DARK,"pole")
	w.ink.shape(n,Vector3(0,1.478,.094),Vector3(.47,.043,.454),GOLD)
	for side in [-1,1]:
		w.ink.shape(n,Vector3(.101*side,1.328,.234),Vector3(.045,.065,.037),DARK)
		w.ink.shape(n,Vector3(.196*side,.99,.14),Vector3(.042,.307,.037),GOLD).rotation.z=side*-.24
	if local_role:
		match i%4:
			0: # courier, reflective pack
				w.ink.shape(n,Vector3(0,.88,-.25),Vector3(.58,.55,.31),GOLD)
				w.ink.shape(n,Vector3(0,.89,-.42),Vector3(.61,.12,.04),BLUE)
			1: # first aid team
				for z in [-.2,.2]:
					w.ink.shape(n,Vector3(0,.89,z),Vector3(.11,.38,.04),RED)
					w.ink.shape(n,Vector3(0,.89,z),Vector3(.38,.11,.04),RED)
			2: # dock mechanic
				w.ink.shape(n,Vector3(0,1.56,0),Vector3(.73,.18,.63),GOLD,"pole")
				w.ink.shape(n,Vector3(0,1.52,.33),Vector3(.23,.18,.11),"fff6ac")
			3: # night photographer
				w.ink.shape(n,Vector3(0,.95,.25),Vector3(.45,.32,.18),DARK)
				w.ink.shape(n,Vector3(0,.95,.38),Vector3(.21,.16,.21),BLUE,"pole").rotation.x=PI*.5
	w.ink.combine(n,("resident34" if local_role else "walker")+color)
	for s in [-1,1]:
		w.ink.shape(n,Vector3(.13*s,.34,0),Vector3(.17,.57,.21),DARK)
		w.ink.shape(n,Vector3(.3*s,.85,0),Vector3(.12,.49,.18),color)
	people.append(n)

func setup(w,app):
	journal=app.journal
	w.light("ffca9b")
	w.block(Vector3(0,-.2,-11),Vector3(26,.38,38),"393c59")
	w.block(Vector3(0,.001,-11),Vector3(6,.015,38),DARK)
	for i in 19: w.block(Vector3(0,.012,7-2*i),Vector3(.09,.01,1),GOLD)
	for i in 6:
		var s:=1 if i%2 else -1
		var p:=Vector3(s*8,0,-10*(i/2))
		var color:String=[GOLD,BLUE,"f29390","879ffc","db80cd","77c0dd"][i]
		targets.append(p)
		ladder.append(p+Vector3(-3.52*s,0,2.38))
		w.block(p+Vector3.UP*3.1,Vector3(6.6,.2,7.2),color)
		wall(w,p+Vector3(3*s,1.5,0),Vector3(.21,3,7),DARK)
		for edge in [-1,1]:
			wall(w,p+Vector3(0,1.5,3.4*edge),Vector3(6,3,.18),"525377")
			wall(w,p+Vector3(-3*s,1.5,2.2*edge),Vector3(.18,3,2.47),"37526a")
			w.block(p+Vector3(-3.16*s,1.56,2.22*edge),Vector3(.06,1.13,1.58),color)
			for k in 3: w.block(p+Vector3(-3.24*s,1.57,2.2*edge+(k-1)*.52),Vector3(.08,1.28,.05),DARK)
			w.block(ladder[i]+Vector3(0,1.75,edge*.44),Vector3(.09,3.5,.075),GOLD)
		for j in 10: w.block(ladder[i]+Vector3.UP*(.24+j*.32),Vector3(.13,.05,.95),GOLD)
		if i<4: w.block(p+Vector3(0,3.1,-5),Vector3(1.62,.2,3.2),"6a7b98")
		for j in 5: w.block(p+Vector3(-3.49*s,2.58,(j-2)*.48),Vector3(1.24,.17,.48),color if j%2 else "fceec9","box",Vector3(0,0,.22*s))
		wall(w,p+Vector3(1.66*s,.45,0),Vector3(.8,.87,3.5),"8a5357")
		for j in 5: w.block(p+Vector3(1.63*s,1.09,(j-2)*.57),Vector3(.28,.39,.27),color,"gem")
		w.block(p+Vector3.UP*2.83,Vector3(1.2,.12,1.2),"ffe4b2","pole")
		w.block(p+Vector3(0,.02,0),Vector3(1.89,.03,1.89),color,"pole")
		var frame=preload("res://scripts/scenography53.gd").new(w,p+Vector3(-3.42*s,0,0),-PI*.5*s)
		frame.put(0,3.66,0,4.11,.76,.12,"182537")
		for u in [-1,1]:
			frame.put(0,3.66+u*.36,.068,4.17,.052,.082,"b57348")
			frame.disk(u*1.98,3.66,.08,.105,.05,"e0c49c")
			frame.put(u*.99,1.36,-.28,.071,2.51,.085,"b57348")
		for j in 5: frame.disk((j-2)*.48,2.46,.659,.18,.081,color if j%2 else "e0c49c")
		var sign:=Label3D.new()
		w.add_child(sign)
		sign.text=Txt.t(26+i)
		sign.position=p+Vector3(-3.56*s,3.67,0)
		sign.rotation.y=-PI*.5*s
		sign.pixel_size=.008
		sign.font_size=42
		sign.outline_size=9
		faces.append(sign)
		citizen(w,i)
		if i<2: cars.append(app.crew.vehicle(w,true,i+1))
	for i in 23:
		var h:=float(6+(i*7)%13)
		for s in [-1,1]:
			var p:=Vector3(s*16,h*.5,i*2-32)
			w.block(p,Vector3(5,h,1.98),"31324e")
			for j in int(h/2): w.block(p+Vector3(-s*2.53,-h*.5+2*j+1,0),Vector3(.05,.4,.83),"776e91" if j%2 else "dd9964")
		w.block(Vector3(i*2-22,h*.5,-33),Vector3(1.98,h,3),DARK)
	w.bake()
	pickup=w.ink.shape(w,Vector3.ZERO,Vector3(.54,.8,.54),GOLD,"gem")
	pickup.hide()
	actor=Node3D.new()
	w.add_child(actor)
	w.ink.shape(actor,Vector3.ZERO,Vector3(2,1.44,3.4),DARK,"gem")
	w.ink.shape(actor,Vector3(0,.08,-1.13),Vector3(1.53,.81,1.37),"5089ac","gem")
	w.ink.shape(actor,Vector3(0,0,2),Vector3(.38,.47,3),DARK)
	w.ink.shape(actor,Vector3(0,.4,3.42),Vector3(.18,1.12,.8),RED)
	rotor=w.ink.shape(actor,Vector3.UP*.94,Vector3(6,.09,.24),"a8bed7")
	beam=w.ink.shape(w,Vector3.ZERO,Vector3(4,.06,4),RED,"pole")
	van=app.crew.vehicle(w,false,0)
	storm=w.ink.shape(w,Vector3(0,-1,-11),Vector3(6.4,.08,38),"5999bb")
	weather=22.
	if journal.has("flat"): pos=targets[5]
	update_scene(0.)

func can(p:Vector3)->bool:
	if p.y>3.:
		for point in targets:
			if absf(point.x-p.x)<3.15 and absf(point.z-p.z)<3.47: return true
		return absf(absf(p.x)-8)<.73 and p.z>=-20 and p.z<=0
	if absf(p.x)>10.82 or p.z>6. or p.z< -28.: return false
	for box in walls:
		if box.has_point(p+Vector3.UP): return false
	return true

func turn(rig,cam,angle):
	var old:Vector3=cam.global_position
	rig.rotate_y(angle)
	var delta:Vector3=old-cam.global_position
	delta.y=0
	if delta.length()>.36 or not can(pos+delta): rig.rotate_y(-angle)
	else: pos+=delta
	palms.fill(null)

func balance()->int:
	var n=journal.data.get("brass",0)
	return clampi(int(n),0,10000) if typeof(n) in [TYPE_INT,TYPE_FLOAT] else 0

func locate():
	site=-1
	climb=-1
	safe=false
	for i in targets.size():
		var head:Vector3=targets[i]+Vector3.UP*3.2
		if pos.distance_to(targets[i])<1.38: site=i
		if pos.distance_to(ladder[i])<.97 or pos.distance_to(head+Vector3(-signf(head.x)*2.65,0,2.38))<1.: climb=i
		if absf(pos.x-targets[i].x)<2.78 and absf(pos.z-targets[i].z)<3.2 and pos.y<.1: safe=true

func destination()->Vector3:
	var t:int=[[3,5,0],[4,2,1],[1,5,2],[4,0,3]][task][stage]
	return targets[t]+Vector3.UP*(3.2 if stage==1 and task in [0,2,3] else 0.)

func say(i:int):
	last=Txt.t(i)
	message=2.4

func action(app):
	locate()
	if climb>=0:
		pos=ladder[climb] if pos.y>1. else ladder[climb]+Vector3(signf(pos.x)*.87,3.2,0)
		palms.fill(null)
		app.sound.ring(2,pos)
		return
	if task>=0:
		if pos.distance_to(destination())>1.42: return
		if task==1 and handoff<1.2: return
		if task==2 and stage==1 and not (sin(clock*1.6)>.2): return
		if task==3 and stage==1 and pos.distance_to(destination())>.6: return
		handoff=0.
		stage+=1
		app.sound.ring(stage,pos)
		if stage==3:
			journal.mark("quay"+str(task))
			journal.data.brass=min(10000,balance()+12+task*2)
			if task>=2:
				var key:="rep"+str(task)
				var n=journal.data.get(key,0)
				journal.data[key]=clampi(int(n),0,98)+1 if typeof(n) in [TYPE_INT,TYPE_FLOAT] else 1
			journal.save()
			finish()
			say(65 if journal.failed else 36)
		return
	if site<0:
		if pos.distance_to(Vector3(-8,3.2,-20))<1.45:
			journal.mark("roofnote")
			if journal.total("signal")==3: journal.mark("lostkeeper")
			say(51 if journal.has("lostkeeper") else 40)
		return
	if site<4:
		task=site
		stage=0
		timer=95. if task==1 else 140.
		say(34)
	elif site==4:
		if balance()>=8 and not journal.has("boots"):
			journal.data.brass=balance()-8
			journal.mark("boots")
			say(65 if journal.failed else 36)
		else: say(37)
	elif not journal.has("flat") and balance()>=26 and (journal.has("quay2") or journal.has("quay3")):
		journal.data.brass=balance()-26
		journal.mark("flat")
		say(65 if journal.failed else 36)
	else: say(38)

func finish():
	task=-1
	handoff=0.
	heat=0
	stage=0
	pickup.hide()

func update_scene(dt:float):
	clock+=dt
	weather-=dt
	message-=dt
	if weather<=0:
		day+=1
		hazard=(1+randi_range(0,1)) if day%2 else 0
		weather=14. if hazard else 26.
	storm.position.y=move_toward(storm.position.y,.13 if hazard==1 else -.25,dt*.35)
	for i in people.size():
		var n=people[i]
		n.position=Vector3(3.64 if i%2 else -3.64,0,-11+15*sin(clock*.103+i))
		n.rotation.y=0 if cos(clock*.103+i)>0 else PI
		for j in 4: n.get_child(j+1).rotation.x=.33*sin(clock*6+i+PI*(j/2+j%2))
	for i in cars.size():
		var car=cars[i]
		var direction:=1 if i==0 else -1
		if not car.has_meta("started"):
			car.set_meta("started",true)
			car.position=Vector3(1.53*direction,0,-11-14*direction)
			car.rotation.y=PI if i==0 else 0.
		var gap:Vector3=pos-car.position
		if absf(gap.x)<1.42 and pos.y<1 and gap.z*direction>=0 and gap.z*direction<4.2: continue
		car.position.z=-31+fposmod(car.position.z+31+direction*dt*4.4,40.)
	var watch:=task in [2,3]
	actor.visible=watch
	van.visible=watch
	beam.visible=watch
	if watch:
		var track:=Vector3(4.*sin(clock*.65),8.,-10.+13*cos(clock*.39))
		actor.position=track
		rotor.rotation.y=clock*6
		beam.position=Vector3(track.x,.05,track.z)
		van.position=Vector3(0,0,-10+14*sin(clock*.41))
		var caught:=not safe and (pos.distance_to(beam.position)<2.2 or pos.distance_to(van.position)<2.85)
		heat=clampf(heat+dt*(.56 if caught else (-.66 if safe else -.06)),0.,1.)
	if task>=0:
		timer-=dt
		handoff=handoff+dt if task==1 and pos.distance_to(destination())<1.42 and pos.distance_to(previous_pos)<.015 else 0.
		previous_pos=pos
		if task==2 and stage==1:
			pickup.material_override=pickup.get_parent().ink.paint(BLUE if sin(clock*1.6)>.2 else RED)
		else: pickup.material_override=pickup.get_parent().ink.paint(GOLD)
		pickup.visible=true
		pickup.position=destination()+Vector3.UP*(1.15+.09*sin(clock*3))
		if timer<=0 or heat>=1.:
			finish()
			say(39)

func tick(app,dt,axis,hands,grips,valid):
	dt=minf(dt,.08)
	var pace:=1.9 if app.setting("slow_walk") else 3.25
	if hazard==1 and absf(pos.x)<3.2 and not journal.has("boots"): pace*=.5
	if hazard==2 and pos.y>3.: pace*=.6
	var delta:Vector3=Vector3(axis.x,0,-axis.y).limit_length()*dt*pace
	if climb>=0:
		for i in 2:
			if valid[i] and grips[i]>.55:
				if palms[i]!=null and palms[i].distance_to(hands[i])<.23: progress+=maxf(0,palms[i].y-hands[i].y)
				palms[i]=hands[i]
			else: palms[i]=null
	else: palms.fill(null)
	if climb<0: progress=0.
	if progress>.6:
		action(app)
		progress=0.
	delta=app.rig.basis*delta.limit_length(dt*pace)
	for dir in [Vector3.RIGHT,Vector3.BACK]:
		if can(pos+dir*delta): pos+=dir*delta
	locate()
	update_scene(dt)
	app.rig.position=pos+Vector3.UP*app.offset

func info(app)->Array:
	var label:=Txt.t(32)
	if site>=0: label=Txt.t(26+site)
	if pos.y>3.: label=Txt.t(33)
	if task>=0:
		var d:Vector3=app.rig.basis.inverse()*(destination()-pos)
		label="%d/3   %ds   %s %s %dm %s   ⚠ %d%%"%[stage,ceili(timer),"←" if d.x< -1 else ("→" if d.x>1 else ""),"↑" if d.z<0 else "↓",roundi(d.length()),"▲" if d.y>1 else ("▼" if d.y< -1 else ""),roundi(100*heat)]
	var hint:=Txt.t(35) if climb>=0 else (Txt.t(37) if site==4 else (Txt.t(38) if site==5 else Txt.t(34)))
	if task<0 and site==4 and journal.has("boots"): hint="✓ "+Txt.t(30)
	if task<0 and site==5 and journal.has("flat"): hint="✓ "+Txt.t(31)
	if message>0: hint=last
	if task==1: hint="♥   ■   %.1f / 1.2 s   → A"%minf(handoff,1.2)
	if task==2 and stage==1: hint="A   "+("✓" if sin(clock*1.6)>.2 else "×")
	if task==3 and stage==1: hint="A   ≤ 0.6 m   •   %.1f m"%pos.distance_to(destination())
	var rep:="◈ %d   ◆ %s / %s   %s"%[balance(),str(journal.data.get("rep2",0)),str(journal.data.get("rep3",0)),["","≈","☁"][hazard]]
	return [Txt.t(32),label,rep,hint,"A / SPACE    •    B / ESC"]
