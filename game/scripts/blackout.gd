extends RefCounted

# Substation 13. Same collision boxes and floor pads as the room server.
const BOXES:=[Vector3(-5,0,-3),Vector3(5,0,-3),Vector3(-5,0,-13),Vector3(5,0,-13),Vector3(0,0,-8)]
const PADS:=[Vector3(-9,0,-3),Vector3(9,0,-9),Vector3(0,0,-18)]
var pos:=Vector3.ZERO
var palms:=[null,null]
var phase:=2
var round_id:=0
var keeper:=false
var hunter:=0
var step:=0
var caught:=[]
var seconds:=90
var winner:=0
var players:=[]
var grace:=5
var charge:=0
var elapsed:=0.
var progress:=0.
var retry:=0.
var enemy:=Vector3(-3,0,-17)
var ai
var nav:=AStarGrid2D.new()
var route:=PackedVector2Array()
var plan_at:=0.
var pads:=[]
var arrows:=[]
var online:=false
var frozen:=false
var pursuit:=false
var shade:Node3D
var reported:=-1
var ticking:=0.
var cue_at:=0.

static func free_at(p:Vector3)->bool:
	if absf(p.x)>10.98 or p.z>2.98 or p.z< -18.98: return false
	for q in BOXES:
		if absf(p.x-q.x)<1.57 and absf(p.z-q.z)<1.57: return false
	return true

func build(w,net:bool,emblem:=38):
	online=net
	if online: phase=0
	w.light("9bcce4")
	w.block(Vector3(0,-.17,-8),Vector3(23,.32,23),"46556b")
	for j in 12:
		w.block(Vector3(-11.+j*2.,.001,-8),Vector3(.034,.009,22.2),"b57348")
		w.block(Vector3(0,.002,3.-j*2.),Vector3(22.2,.009,.034),"b57348")
	for i in 4:
		var yaw:=PI*.5*i
		var d:=Vector3.FORWARD.rotated(Vector3.UP,yaw)
		var rot:=Vector3(0,yaw,0)
		var side:=d.cross(Vector3.UP)
		var wall:=Vector3(0,0,-8)+d*11.54
		w.solid(wall+Vector3.UP*2.7,Vector3(23.4,6.,.4),"3c3444","box",rot)
		for j in 11:
			var p:=wall+side*(j-5)*2.-d*.27
			w.block(p+Vector3.UP*2.8,Vector3(.19,5.6,.15),"33465b","box",rot)
			w.block(p+Vector3.UP*3.94,Vector3(1.94,.1,.18),["ff6162","72bdff","ffbf57","37eed1"][i],"box",rot)
			w.block(p+Vector3.UP*4.8,Vector3(1.38,1.17,.094),"11162b","box",rot)
		for k in 6:
			var p:=wall+side*(k-2.5)*3.6-d*.53
			w.block(p+Vector3.UP*1.6,Vector3(.34,3.2,.36),"905038","pole")
			w.block(p+Vector3.UP*3.22,Vector3(.41,.1,.42),"ffbf57","pole")
	for i in BOXES.size():
		var p:Vector3=BOXES[i]
		w.solid(p+Vector3.UP*1.46,Vector3(2.42,2.95,2.42),"182537")
		for j in 7: w.block(p+Vector3.UP*(.33+j*.4),Vector3(2.6,.067,2.6),"b57348")
		for x in [-1,1]:
			for z in [-1,1]:
				var q:=p+Vector3(.94*x,0,.94*z)
				w.block(q+Vector3.UP*3.57,Vector3(.33,1.4,.33),"33465b","pole")
				for k in 4: w.block(q+Vector3.UP*(3.25+k*.25),Vector3(.52,.11,.52),"ffe1ae","pole")
				w.block(q+Vector3.UP*4.36,Vector3(.3,.4,.3),"ff6162","gem")
	for i in PADS.size():
		var p:Vector3=PADS[i]
		for j in 20:
			var a:=TAU*j/20.
			w.block(p+Vector3(1.19*sin(a),.019,1.19*cos(a)),Vector3(.24,.044,.091),"c57947","box",Vector3(0,a,0))
		pads.append(w.ink.shape(w,p+Vector3.UP*.009,Vector3(2.16,.031,2.16),"ffbf57","pole"))
		arrows.append(w.ink.shape(w,p+Vector3.UP*2.46,Vector3(.41,.64,.41),"ffbf57","roof"))
		arrows[-1].rotation.x=PI
	for i in 4:
		var yaw=i*PI/2
		var point=Vector3(0,0,-8)+Vector3(0,0,-11.54-.35).rotated(Vector3.UP,yaw)
		preload("res://scripts/districts53.gd").new(w,point,yaw).gallery(11.54,5.65,i)
	preload("res://scripts/rooms64.gd").crest(w,["Valve","Masque","Rosette","Spool"][emblem-38],6.12,-19.44,6.1,"ec8657")
	w.bake()
	ai=preload("res://scripts/apparition.gd").new()
	shade=ai.build(w,1,5)
	shade.position=enemy
	shade.visible=not online
	if not online:
		nav.region=Rect2i(-10,-18,21,21)
		nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		nav.update()
		for x in range(-10,11):
			for z in range(-18,3):
				if not free_at(Vector3(x,0,z)): nav.set_point_solid(Vector2i(x,z))

func sync(room):
	if not online or room.blackout.is_empty(): return
	var b=room.blackout
	phase=int(b[0])
	round_id=int(b[1])
	hunter=int(b[2])
	step=int(b[3])
	caught=b[4]
	seconds=int(b[5])
	winner=int(b[6])
	players=b[7]
	grace=int(b[8])
	charge=int(b[9])
	pursuit=hunter==room.guest
	frozen=caught.has(float(room.guest))
	shade.hide()
	for row in room.team:
		if int(row[1])!=38: continue
		var p:Vector3=Vector3(row[2][0],0,row[2][2])
		if int(row[0])==room.guest:
			if frozen or p.distance_to(pos)>1.4: pos=p
		elif int(row[0])==hunter and phase==2:
			enemy=p
			shade.show()

func turn(rig,cam,angle:float):
	if frozen: return
	var before:Vector3=cam.global_position
	rig.rotate_y(angle)
	var p:Vector3=pos+before-cam.global_position
	p.y=0.
	if free_at(p) and pos.distance_to(p)<.33: pos=p
	else: rig.rotate_y(-angle)
	palms=[null,null]

func solo(dt:float):
	elapsed+=dt
	seconds=maxi(0,ceili(90.-elapsed))
	grace=maxi(0,ceili(5.-elapsed))
	if phase==3:
		retry+=dt
		if retry>=5.:
			step=0
			winner=0
			phase=2
			if keeper: pursuit=not pursuit
			pos=Vector3(-3,0,-17) if pursuit else Vector3.ZERO
			enemy=Vector3.ZERO if pursuit else Vector3(-3,0,-17)
			route.clear()
			elapsed=0.
			retry=0.
			progress=0.
			charge=0
			plan_at=0.
			round_id+=1
		return
	if elapsed>=plan_at:
		plan_at=elapsed+.27
		var start:=Vector2i(clampi(roundi(enemy.x),-10,10),clampi(roundi(enemy.z),-18,2))
		var target:Vector3=PADS[step] if pursuit else pos
		var goal:=Vector2i(clampi(roundi(target.x),-10,10),clampi(roundi(target.z),-18,2))
		route=nav.get_point_path(start,goal)
		if route.size()>1: route.remove_at(0)
	if grace<=0 and route.size():
		var point:=Vector3(route[0].x,0,route[0].y)
		var advance:=enemy.move_toward(point,dt*(1.46+.19*step))
		if free_at(advance): enemy=advance
		if enemy.distance_to(point)<.05: route.remove_at(0)
	if not seconds or (grace==0 and enemy.distance_to(pos)<1.02):
		phase=3
		winner=1
		return
	progress=progress+dt if (enemy if pursuit else pos).distance_to(PADS[step])<1.23 else 0.
	charge=int(progress/.65*100)
	if progress>=.65:
		step+=1
		progress=0.
		charge=0
		if step==3:
			winner=2
			phase=3

func tick(app,dt:float,axis:Vector2,hands:Array,grips:Array,valid:Array):
	var previous:=step
	sync(app.room)
	var move:=Vector3(axis.x,0,-axis.y).limit_length()*clampf(dt,0.,.08)*3.
	if not frozen and phase!=3 and (not online or not app.room.blackout.is_empty()):
		move=app.rig.basis*move.limit_length(dt*(3.52 if pursuit else 3.))
		for v in [Vector3.RIGHT,Vector3.BACK]:
			if free_at(pos+move*v): pos+=move*v
	if not online: solo(dt)
	if previous<step: app.sound.ring(step+1,pos)
	if phase==3 and reported!=round_id:
		reported=round_id
		if (not online or players.has(float(app.room.guest))) and ((winner==1)==pursuit):
			app.journal.mark(("keeper22" if keeper else "blackout")+("hunter" if pursuit else ("crew" if online else "solo")))
	app.rig.position=pos+Vector3.UP*app.offset
	if shade.visible:
		if phase==2 and not grace and not app.setting("quiet_effects") and app.stamp>=cue_at:
			var distance:=enemy.distance_to(pos)
			if distance<11.:
				app.sound.fx(7,enemy+Vector3.UP*.23)
				cue_at=app.stamp+clampf(distance*.12,.34,1.1)
		shade.position=enemy
		shade.rotation.y=atan2(pos.x-enemy.x,pos.z-enemy.z)
		ai.animate(app.stamp,grace==0,app.setting("quiet_effects"))
	if ticking<=app.stamp:
		ticking=app.stamp+.09
		for i in 3:
			pads[i].material_override=app.island.paint("37eed1" if i<step else ("ffbf57" if i==step else "182537"))
			arrows[i].visible=i==step and phase!=3
		for id in app.crew.actors:
			var a=app.crew.actors[id]
			a.root.visible=(id!=hunter or not shade.visible) and (phase!=2 or players.has(float(id)))
			a.tag.modulate=Color("72bdff") if caught.has(float(id)) else (Color("37eed1") if a.get("talking",false) else Color.WHITE)
