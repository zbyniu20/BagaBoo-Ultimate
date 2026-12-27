extends "res://scripts/blackout.gd"
# Shared social games. Online worlds accept edits and results only from the room.
var course=preload("res://scripts/course.gd").new()
var mode:=39
var team:=-1
var points:=[0.,0.]
var orb:Node3D
var cursor:Node3D
var focus:=-1
var tiles:={}
var meshes:={}
var revision:=-1
var velocity:=Vector3.ZERO
var teams:={}
var last_hit:=0.
var previous_hand
var ready:=false
var swing:=0.
var history:=[]
var saved_round:=-1

func setup(w,id:int,net:bool,journal):
	mode=id
	online=net
	phase=0 if online else 2
	grace=0
	if id<42:
		build(w,net,id)
		if not net:
			team=1 if mode==39 else 0
			grace=6 if mode==39 else 0
			enemy=PADS[0]
			shade.position=enemy
		for i in 3:
			pads[i].hide()
			arrows[i].hide()
		return
	w.light("9bcce4")
	var n:=10 if id==42 else 11
	w.block(Vector3(0,-.17,-8),Vector3(n*2,.32,n*2),"202f45")
	for i in range(-n,n+1):
		w.block(Vector3(i,0,-8),Vector3(.017,.02,2*n),"547088")
		w.block(Vector3(0,0,i-8),Vector3(2*n,.02,.017),"547088")
	for s in [-1,1]:
		var color:="ffbf57" if s<0 else "37eed1"
		w.block(Vector3(n*s,1.3,-8),Vector3(.09,2.6,n*2),"293849")
		for x in [-1,1]:
			w.block(Vector3((n+2)*.5*x,1.3,-8+n*s),Vector3(n-2,2.6,.1),"293849")
			w.block(Vector3(2*x,1.3,-8+n*s),Vector3(.12,2.6,.18),color)
		w.block(Vector3(0,2.6,-8+n*s),Vector3(4.2,.12,.17),color)
		for j in 17:
			w.block(Vector3((j-8)*.25,1.3,-8+n*s),Vector3(.022,2.58,.04),color)
		w.block(Vector3(0,2.94,-8+n*s),Vector3(n*2,.05,.1),color)
	# Court inlays share opaque batches. Leave all four goal mouths clear.
	for j in 48:
		var angle=TAU*j/48.
		var at=Vector3(sin(angle)*2.5,.018,-8+cos(angle)*2.5)
		w.block(at,Vector3(.325,.009,.083),"ffe1ae","box",Vector3(0,angle,0))
	for s in [-1,1]:
		var hue="ffbf57" if s<0 else "37eed1"
		for j in range(-4,5):
			var p=Vector3((n-.082)*s,1.31,-8+j*2.)
			w.block(p,Vector3(.08,2.52,1.83),"243549")
			for k in 3:
				w.block(p+Vector3(-s*.053,.49*k-.56,0),Vector3(.063,.126,1.42),hue if (j+k)%3==0 else "436480","box",Vector3(s*.23,0,0))
		for t in [-1,1]:
			w.block(Vector3(t*3.,.018,-8+s*(n-1.6)),Vector3(.085,.01,3.18),hue)
			w.block(Vector3(t*6.,1.4,-8+s*(n-.089)),Vector3(6.,.09,.075),hue)
		w.block(Vector3(0,.018,-8+s*(n-3.2)),Vector3(6.,.01,.085),hue)
	preload("res://scripts/atelier52.gd").dial(w,Vector3(0,4.2,-17),1.6,id*.4)
	for i in 4:
		var yaw=i*PI/2
		var point=Vector3(0,0,-8)+Vector3(0,0,-n-.35).rotated(Vector3.UP,yaw)
		preload("res://scripts/districts53.gd").new(w,point,yaw).gallery(n,3.05,mode)
	preload("res://scripts/rooms64.gd").crest(w,["Coil","Sand","Compass","Lantern"][id-42],5.49,-8.-n,4.42,"71d7f0")
	w.bake()
	if id in [44,45]:
		var radius:=1.6 if id==44 else 1.15
		orb=w.ink.shape(w,Vector3(0,.035,-8),Vector3(radius*2,.05,radius*2),"ffbf57","pole")
		w.ink.shape(orb,Vector3(0,23,0),Vector3(.16,12,.16),"37eed1","gem")
	elif id==43:
		orb=w.ink.shape(w,Vector3(0,.39,-8),Vector3.ONE*.76,"ffe1ae","gem")
	else:
		cursor=w.ink.shape(w,Vector3.ZERO,Vector3(.91,.033,.91),"37eed1")
		if not online:
			var saved=journal.data.get("blocks",{})
			if saved is Dictionary: apply_blocks(w,saved,0)
			course.setup(w,journal)

static func cell(n:int)->Vector3:
	return Vector3(n%20-9.5,0,n/20-17.5)

func apply_blocks(w,data:Dictionary,rev:int):
	if revision==rev: return
	revision=rev
	var next:={}
	for raw in data:
		if not str(raw).is_valid_int() or typeof(data[raw]) not in [TYPE_INT,TYPE_FLOAT]: continue
		var idx:=int(raw)
		var level:=int(data[raw])
		if idx<0 or idx>=400 or level<1 or level>3 or cell(idx).length()<1.6 or next.size()>=80: continue
		next[idx]=level
	for idx in tiles:
		if next.get(idx,0)!=tiles[idx]:
			meshes[idx].free()
			meshes.erase(idx)
	for idx in next:
		if meshes.has(idx): continue
		var h:=float(next[idx])*.76
		meshes[idx]=w.ink.shape(w,cell(idx)+Vector3.UP*h*.5,Vector3(.96,h,.96),["20747b","c57947","9b62cc"][next[idx]-1])
	tiles=next
	if not clear(pos): pos=Vector3.ZERO

func clear(p:Vector3)->bool:
	if mode<42: return free_at(p)
	if mode>=43: return absf(p.x)<10.97 and absf(p.z+8.)<10.97
	if absf(p.x)>=9.95 or absf(p.z+8.)>=9.95: return false
	for i in tiles:
		# 0.96 m square and a 24 cm player radius, with rounded corners.
		var gap:Vector3=(cell(i)-p).abs()-Vector3(.48,0,.48)
		if Vector2(maxf(0.,gap.x),maxf(0.,gap.z)).length_squared()<.0576: return false
	return true

func turn(rig,cam,angle:float):
	if frozen: return
	var old:Vector3=cam.global_position
	rig.rotate_y(angle)
	var p:Vector3=pos+old-cam.global_position
	p.y=0.
	if clear(p) and pos.distance_to(p)<.33: pos=p
	else: rig.rotate_y(-angle)
	palms=[null,null]

func action(app):
	if not ready or frozen or trial: return
	if mode==42 and focus>=0:
		if cell(focus).distance_to(pos)>2.65: return
		if online:
			app.room.send(["arena",focus,revision])
			return
		var data=course.stamp(self)
		if data.is_empty(): return
		var value:int=tiles.get(focus,0)
		var before=app.journal.snapshot()
		app.journal.data.blocks=data.tiles.duplicate()
		if not app.journal.commit(before):
			app.notice(course.t(14),course.t(14))
			return
		remember_board()
		apply_blocks(app.world,data.tiles,revision+1)
		lap=0.
		app.sound.ring(value+1,pos)
	elif mode==43 and phase==2 and app.stamp>=last_hit and pos.distance_to(orb.position)<2.:
		last_hit=app.stamp+.3
		if online: app.room.send(["arena"])
		else: velocity=Vector3.FORWARD.rotated(Vector3.UP,app.cam.global_rotation.y)*10.
		app.sound.ring(4,pos)
		swing=.24

func practice(dt:float):
	var p:=orb.position+velocity*dt
	velocity=velocity.move_toward(Vector3.ZERO,dt*1.6)
	if absf(p.x)>10.65:
		velocity.x=-velocity.x
		p.x=clampf(p.x,-10.65,10.65)
	if absf(p.z+8.)>10.65:
		if absf(p.x)<2.:
			points[int(p.z>0)]+=1
			p=Vector3(0,.39,-8)
			velocity=Vector3.ZERO
		else:
			velocity.z=-velocity.z
			p.z=clampf(p.z,-18.65,2.65)
	orb.position=p

func receive(app,dt:float):
	var room=app.room
	var b=room.arena
	if b.is_empty() or int(b[0])!=mode:
		ready=false
		return
	ready=true
	phase=int(b[1])
	round_id=int(b[2])
	seconds=int(b[3])
	grace=int(b[4])
	teams=b[5]
	team=int(teams.get(str(room.guest),-1))
	caught=b[6]
	points=b[7]
	winner=int(b[8])
	step=int(b[9])
	frozen=mode!=42 and (phase==3 or (phase==2 and (team<0 or caught.has(float(room.guest)) or (mode==39 and team==0 and grace>0))))
	if mode==42: apply_blocks(app.world,b[12],int(b[11]))
	if mode>=43:
		var target:=Vector3(b[10][0],.39 if mode==43 else .035,b[10][1])
		orb.position=target if orb.position.distance_to(target)>3. else orb.position.lerp(target,1.-exp(-22.*dt))
	for row in room.team:
		if int(row[0])!=room.guest or int(row[1])!=mode: continue
		var fixed:=Vector3(row[2][0],0,row[2][2])
		if (frozen or pos.distance_to(fixed)>1.35) and clear(fixed): pos=fixed
	if phase==3 and saved_round!=round_id:
		saved_round=round_id
		if team>=0 and winner==team: app.journal.mark("arena"+str(mode))
	if app.stamp<ticking: return
	ticking=app.stamp+.08
	if mode==41:
		for i in 3:
			pads[i].visible=i==step and phase==2
			arrows[i].visible=pads[i].visible
	for id in app.crew.actors:
		var a=app.crew.actors[id]
		var side:=int(teams.get(str(id),-1))
		var seeker:=side==0 and mode in [39,40]
		a.root.visible=not a.get("in_bubble",false) and (mode==42 or phase!=2 or (side>=0 and not (mode==39 and team==0 and grace>0)))
		a.tag.visible=mode!=39 or phase!=2 or seeker or caught.has(float(id))
		a.tag.modulate=Color("72bdff" if caught.has(float(id)) else ("ffbf57" if side==0 else "37eed1"))
		if seeker and phase==2 and not a.has("mask"):
			var mask:=Node3D.new()
			a.head.add_child(mask)
			for s in [-1,1]:
				app.island.shape(mask,Vector3(.135*s,.28,0),Vector3(.11,.29,.12),"ffbf57","roof").rotation.z=-s*.35
				app.island.shape(mask,Vector3(.09*s,.024,-.272),Vector3(.09,.046,.023),"ff6162","gem")
			a.mask=mask
		if a.has("mask"): a.mask.visible=seeker and phase==2

func tick(app,dt:float,axis:Vector2,hands:Array,grips:Array,valid:Array):
	if online: receive(app,dt)
	else: ready=true
	if not ready: return
	if not online and mode<42 and phase==3:
		practice_bot(app,dt)
		return
	if not online and mode<42:
		practice_bot(app,minf(dt,.08))
	swing=maxf(0.,swing-dt)
	var move:=Vector3(axis.x,0,-axis.y).limit_length()*clampf(dt,0.,.08)*3.
	if not frozen:
		move=app.rig.basis*move.limit_length(dt*(3.46 if mode==40 and team==0 else 3.))
		for v in [Vector3.RIGHT,Vector3.BACK]:
			if clear(pos+move*v): pos+=move*v
	app.rig.position=pos+Vector3.UP*app.offset
	if mode==42:
		if trial:
			test_tick(dt)
			return
		var p:=pos+Vector3.FORWARD.rotated(Vector3.UP,app.cam.global_rotation.y)*2.10
		focus=floori(p.x+10)+floori(p.z+18)*20 if absf(p.x)<10 and absf(p.z+8)<10 else -1
		cursor.visible=focus>=0
		if cursor.visible:
			cursor.position=cell(focus)+Vector3.UP*(.04+float(tiles.get(focus,0))*.76)
			var ok:bool=(online or not focus in course.marks) and cell(focus).distance_to(pos)<=2.65 and cell(focus).length()>=1.6 and (tiles.size()<80 or tiles.has(focus))
			cursor.material_override=app.island.paint("37eed1" if ok else "ff6162")
	if mode==44 and not online:
		elapsed+=dt
		orb.position=Vector3(6*sin(elapsed*.34),.035,-8+6*cos(elapsed*.34))
		if pos.distance_to(orb.position)<1.6: points[0]+=dt
	if mode==45 and not online and pos.distance_to(orb.position)<1.15:
		points[0]+=1
		orb.position=[Vector3(6,.035,-14),Vector3(-6,.035,-14),Vector3(-6,.035,-2),Vector3(6,.035,-2)][step%4]
		step+=1
	if mode==43:
		if not online: practice(dt)
		if valid[1] and previous_hand!=null and hands[1].distance_to(previous_hand)<.28:
			var speed:float=(previous_hand.z-hands[1].z)/maxf(dt,.001)
			if speed>1.3 and grips[1]<.3: action(app)
		previous_hand=hands[1] if valid[1] else null

func remember_board():
	history.append(tiles.duplicate())
	if history.size()>24: history.pop_front()

func transform_board(app,kind:int)->bool:
	if mode!=42 or online or trial or kind not in [0,1,2]: return false
	var next:={}
	if kind==0:
		if history.is_empty(): return false
		next=history.back()
	else:
		for i in tiles:
			var idx:int=(19-i/20)+(i%20)*20 if kind==1 else 19-i%20+(i/20)*20
			next[idx]=tiles[i]
	for idx in next:
		if cell(idx).distance_to(pos)<.86 or cell(idx).length()<1.6 or idx in course.marks: return false
	var old=app.journal.snapshot()
	app.journal.data.blocks=next.duplicate()
	if not app.journal.commit(old): return false
	if kind==0: history.pop_back()
	else: remember_board()
	apply_blocks(app.world,next,revision+1)
	lap=0.
	return true

# Only the local workshop can start a time trial. Server edits never move
# the finish of a running test.
var trial:=false
var lap:=0.
var split:=false
var finish22:=Vector3.ZERO
func test_track()->bool:
	if online or mode!=42: return false
	course.racing=false
	if trial:
		trial=false
		return true
	var path:=AStarGrid2D.new()
	path.region=Rect2i(0,0,20,20)
	path.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	path.update()
	for id in tiles: path.set_point_solid(Vector2i(id%20,id/20))
	var start:=Vector2i(clampi(floori(pos.x+10),0,19),clampi(floori(pos.z+18),0,19))
	var goal:=Vector2i(10,0)
	if path.is_point_solid(start) or path.is_point_solid(goal): return false
	if path.get_id_path(start,goal).is_empty() or path.get_id_path(goal,Vector2i(10,17)).is_empty(): return false
	finish22=cell(10)
	trial=true
	split=false
	lap=0.
	return true

func test_tick(dt:float):
	lap+=dt
	cursor.show()
	cursor.position=finish22+Vector3.UP*.17
	if pos.distance_to(finish22)>.72: return
	if split:
		trial=false
		return
	split=true
	finish22=cell(course.marks[2] if course.racing else 350)

# Offline counterparts of the room games. Never issue team rewards for practice.
func practice_bot(app,dt:float):
	if phase==3:
		retry+=dt
		if retry>=4.:
			app.enter(mode)
		return
	elapsed+=dt
	seconds=maxi(0,ceili(60.-elapsed))
	grace=maxi(0,ceili(6.-elapsed)) if mode==39 else 0
	var goal:Vector3=PADS[step%3]
	if mode==39:
		var sight:=pos.distance_to(enemy)<7.
		for q in BOXES:
			if AABB(q-Vector3(1.3,1.,1.3),Vector3(2.6,3.,2.6)).intersects_segment(pos,enemy)!=null: sight=false
		goal=pos if sight else PADS[int(elapsed/10.)%3]
	if mode==40:
		goal=PADS[(step+int(elapsed/5.))%3]
		if goal.distance_to(pos)<4.: goal=PADS[(step+1+int(elapsed/5.))%3]
	if mode==41:
		step=int(elapsed/8.)%3
		goal=PADS[step]
		for i in 3:
			pads[i].visible=i==step
			arrows[i].visible=i==step
		var player:=pos.distance_to(goal)<1.23
		var rival:=enemy.distance_to(goal)<1.23
		if player!=rival: points[int(rival)]+=dt
	if elapsed>=plan_at:
		plan_at=elapsed+.32
		var start:=Vector2i(roundi(enemy.x),roundi(enemy.z))
		var end:=Vector2i(clampi(roundi(goal.x),-10,10),clampi(roundi(goal.z),-18,2))
		route=nav.get_point_path(start,end)
		if route.size()>1: route.remove_at(0)
	if grace<=0 and route.size():
		var v:=Vector3(route[0].x,0,route[0].y)
		var proposed:=enemy.move_toward(v,dt*(1.9 if mode==40 else 2.25))
		if free_at(proposed): enemy=proposed
		if enemy.distance_to(v)<.05: route.remove_at(0)
	var contact:=not grace and enemy.distance_to(pos)<1.05
	if mode==40 and contact:
		step+=1
		enemy=PADS[(step+1)%3]
		route.clear()
		plan_at=0.
		app.sound.ring(step,pos)
	shade.position=enemy
	ai.animate(elapsed,not grace,app.setting("quiet_effects"))
	if mode==39 and contact: winner=0
	elif mode==40 and step==3: winner=0
	elif mode==41 and points.max()>=12.: winner=int(points[1]>points[0])
	elif seconds==0: winner=1 if mode!=41 else int(points[1]>=points[0])
	else: return
	phase=3
	frozen=true
	if winner==team: app.journal.mark("practice27_"+str(mode))
