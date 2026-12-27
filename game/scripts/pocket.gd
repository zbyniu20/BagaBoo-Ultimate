extends RefCounted
# In-world viewfinder. Only a ghost ID is saved, never a camera image.
const Coast=preload("res://scripts/coast.gd")
const ORDER:=[7,8,5,2,1,0,3,6,4]
var mode:=-1
var target:=Vector3.ZERO
var subject:Node3D
var beacon:Node3D
var lens:Node3D
var hold:=0.
var album:=0
var clock:=0.
var next_event:=0.
var event:=-1
var clears:=0
var storm:=false
var next_sky:=0.
var framed:=false
var rng:=RandomNumberGenerator.new()

func build(w,j,cam):
	rng.randomize()
	while album<9 and j.has("film"+str(ORDER[album])): album+=1
	subject=Node3D.new()
	w.add_child(subject)
	var ink=w.ink
	ink.shape(subject,Vector3.ZERO,Vector3(.58,.8,.42),"a4e7e0","gem")
	for s in [-1,1]:
		ink.shape(subject,Vector3(.12*s,.06,.153),Vector3(.093,.14,.08),"151927","pole")
		ink.shape(subject,Vector3(.34*s,-.14,0),Vector3(.17,.48,.12),"ce9bff","gem").rotation.z=.62*s
	ink.combine(subject,"spectral-lens")
	beacon=Node3D.new()
	w.add_child(beacon)
	for i in 8:
		var a:=TAU*i/8
		ink.shape(beacon,Vector3(.52*sin(a),.52*cos(a),0),Vector3(.48,.085,.11),"ffbf57" if i%2 else "37eed1").rotation.z=-a
	ink.combine(beacon,"rescue-signal")
	lens=Node3D.new()
	cam.add_child(lens)
	lens.position.z=-.86
	for x in [-1,1]:
		for y in [-1,1]:
			ink.shape(lens,Vector3(.113*x,.094*y,0),Vector3(.039,.005,.005),"a4e7e0")
			ink.shape(lens,Vector3(.13*x,.078*y,0),Vector3(.005,.036,.005),"a4e7e0")
	ink.combine(lens,"viewfinder")
	stop()

func stop():
	mode=-1
	lens.hide()
	beacon.hide()
	subject.hide()
	hold=0.
	framed=false

func choose(i:int,c)->bool:
	if i==3 or mode==i:
		stop()
		return true
	if c.job or c.load_mask or (i==0 and album>=9): return false
	stop()
	mode=i
	if i==0: target=Coast.annex(ORDER[album])
	elif i==1:
		event=-1
		next_event=clock
	else: target=c.parking if c.foot else Vector3.ZERO
	return true

func tick(app,dt:float):
	var c=app.city
	clock+=dt
	var calm:bool=app.setting("quiet_effects")
	if clock>=next_sky:
		next_sky=clock+.25
		var day:=.5-.5*cos(clock*TAU/420.)
		storm=fmod(clock,157.)>=108.
		var light:=day*(.52 if storm else 1.)
		app.env.sky.sky_material.sky_top_color=Color("101127").lerp(Color("408dbb"),light)
		app.env.sky.sky_material.sky_horizon_color=Color("774b6c").lerp(Color("ffd8b1"),light)
		app.env.sky.sky_material.sky_cover_modulate=Color(1.,1.,1.,1.-.7*light)
		app.env.ambient_light_energy=.44+.45*light
		app.world.horizon.rest=Color(Coast.HAZE[app.world.coast.area]).lerp(Color("91a5b3" if storm else "95d7ef"),.34 if storm else .44*day)
	if mode<0: return
	if c.job or c.load_mask or app.room.seat or app.world.tour.mode>=0 or app.world.strand.enabled:
		stop()
		return
	if mode==2:
		target=c.parking if c.foot else Vector3.ZERO
		if c.pos.distance_to(target)<2.: stop()
		return
	if mode==1:
		if clock>=next_event:
			var start:Vector3=c.pos.snapped(Vector3(12,1,12))
			var options:=[]
			for step in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
				var p:Vector3=start+step*48.
				if Coast.road(p,false) and not Coast.basin(p): options.append(p)
			event=rng.randi_range(0,2)
			target=options[rng.randi_range(0,options.size()-1)]
			next_event=clock+36.
			hold=0.
			beacon.position=target+Vector3.UP*1.35
			beacon.show()
		if not calm: beacon.rotation.y=clock*1.45
		var close:bool=c.pos.distance_to(target)<2. and absf(c.speed)<.48
		hold=hold+dt if close else 0.
		if hold>=1.:
			clears+=1
			app.journal.mark("sos"+str(event))
			app.sound.ring(4,c.pos)
			next_event=clock
			hold=0.
		return
	var near:bool=c.foot and c.pos.distance_to(target)<1.76
	lens.visible=near
	subject.visible=near
	if near:
		subject.position=target+Vector3(.43*sin(2.4*album),1.42+(.0 if calm else .12*sin(clock*1.9)),-1.47)
		var ray:Vector3=subject.position-app.cam.global_position
		framed=ray.length()>.62 and -app.cam.global_basis.z.dot(ray.normalized())>.988
		hold=hold+dt if framed else 0.
		if hold>=.7:
			app.journal.mark("film"+str(ORDER[album]))
			album+=1
			app.sound.ring(4,c.pos)
			app.notice("Zdjęcie w albumie","Photo collected")
			stop()
	else: hold=0.
