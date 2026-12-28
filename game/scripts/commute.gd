extends RefCounted
# Small local simulation. Nodes are allocated once and assigned new routes off camera.
const Coast=preload("res://scripts/coast.gd")
const Txt=preload("res://scripts/phrases.gd")
var fleet:=[]
var crowd:=[]
var lamp:Node3D
var signpost:Node3D
var time:=0.
var accumulator:=0.
var steps:=0
var guest:=-1
var candidate:=-1
var visits:=0
var stops:=0
var corners:=0
var green:=true
var outage135=false
var crossing:=Vector3.ZERO
var rewards:=0

func build(w,app,street):
	for i in 8:
		var car=app.crew.vehicle(w,i%2==0,[1,2,6,8,3,4,9,0][i])
		fleet.append(actor(car,i))
		proxy145(w,fleet.back(),false)
	for i in 12:
		street.citizen(w,i,true)
		crowd.append(actor(street.people.back(),i))
		proxy145(w,crowd.back(),true)
	lamp=Node3D.new()
	w.add_child(lamp)
	w.ink.shape(lamp,Vector3.UP*1.35,Vector3(.1,2.7,.1),"23213d")
	w.ink.shape(lamp,Vector3.UP*2.7,Vector3(.42,.85,.42),"23213d")
	for i in 2: w.ink.shape(lamp,Vector3.UP*(2.5+.4*i),Vector3(.49,.29,.49),["37eed1","ff6162"][i],"pole")
	signpost=w.ink.shape(w,Vector3.ZERO,Vector3(.41,.69,.41),"ffbf57","gem")
	signpost.hide()

func actor(n:Node3D,i:int)->Dictionary:
	n.hide()
	return {"body":n,"i":i,"home":Vector3.ZERO,"step":0,"path":[],"wait":0.,"speed":0.,"mood":"walk","retry":0.}

func route(a,p:Vector3,walking:bool):
	# A long market hall can now close a leg. Shift the whole circuit instead
	# of letting its actors phase through the middle of a building.
	for offset in [0,1,-1,2,-2,3,-3,4,-4]:
		var path:=loop(a,p+Vector3.RIGHT*offset*12.,walking)
		if path.is_empty(): continue
		var ok:=true
		for i in path.size():
			var start:Vector3=path[i]
			var end:Vector3=path[(i+1)%path.size()]
			if is_equal_approx(start.z,end.z): continue
			for k in range(1,ceili(start.distance_to(end)),2):
				if not Coast.passage(start.move_toward(end,k),walking,false):
					ok=false
					break
			if not ok: break
		if not ok: continue
		a.body.position=path[0]
		a.home=p
		a.path=path
		a.step=1
		a.speed=0.
		a.wait=0.
		a.body.show()
		return
	a.body.hide()
	a.path=[]
	a.retry=.8

func loop(a,p:Vector3,walking:bool)->Array:
	var i:int=a.i
	var base:=p.snapped(Vector3(12,1,12))
	var radius:=(12 if i<4 else 24) if walking else (24 if i<4 else 36)
	var u:=Vector3.RIGHT.rotated(Vector3.UP,(i%4)*PI*.5).round()
	var v:=u.rotated(Vector3.UP,PI*.5).round()
	var first:=base+u*radius+v*((12 if i>=8 else 0) if walking else (12 if i<4 else 24))
	first.x=clampf(first.x,-348,348)
	first.z=clampf(first.z,-420,36)
	var path:=[]
	if walking:
		var corner:=first+(u+v)*3.04
		path=[corner,corner-u*6.08,corner-u*12,corner-u*12+v*5.92,corner-u*12,corner-u*6.08]
	else:
		var span:=12 if i<4 else 24
		# Translate the entire loop at the shore so all legs stay on the grid.
		var reach:Vector3=(u+v)*span
		first.x=clampf(first.x,-348+maxf(0,reach.x),348+minf(0,reach.x))
		first.z=clampf(first.z,-420+maxf(0,reach.z),36+minf(0,reach.z))
		var b:=first-(u+v)*1.25
		path=[b,b-u*span,b-(u+v)*span,b-v*span]
	for pt in path:
		if not Coast.passage(pt,walking,false): return []
	return path

func target(a)->Vector3:
	return a.path[a.step]

func advance(a,dt:float,desired:float,walk:bool):
	var n=a.body
	var d:Vector3=target(a)-n.position
	var yaw:=atan2(d.x,d.z)+(0. if walk else PI)
	n.rotation.y=lerp_angle(n.rotation.y,yaw,minf(1,dt*9))
	if a.wait>0:
		a.wait-=dt
		desired=0
	a.speed=move_toward(a.speed,desired,dt*(12 if desired==0 else 4))
	n.position=n.position.move_toward(target(a),a.speed*dt)
	if n.position.is_equal_approx(target(a)):
		if walk and a.step in [0,3]:
			visits+=1
			a.wait=1.5+fposmod(time*.07+a.i,4.)
		elif not walk: corners+=1
		a.step=(a.step+1)%a.path.size()
	if walk and n.visible and not a.get("far",false):
		for k in 4: n.get_child(k+1).rotation.x=.29*sin(time*6+a.i+PI*(k/2+k%2))*a.speed

func yield_at(a,p:Vector3,shared:=false)->bool:
	var n=a.body
	var d:Vector3=target(a)-n.position
	var forward:=d.normalized()
	var rel:Vector3=p-n.position
	if rel.dot(forward)>0 and rel.length()<4.25 and absf(rel.cross(forward).y)<1.9: return true
	# Stop before crossing on red, never freeze in the junction.
	var gap:float=absf(wrapf(n.position.x if absf(d.x)>absf(d.z) else n.position.z,-6.,6.))
	if gap>=2.6 and gap<4 and not outage135 and ((absf(d.z)>absf(d.x))!=green) and d.length()>2.5:
		var ahead:Vector3=n.position+forward
		if absf(wrapf(ahead.x if absf(d.x)>absf(d.z) else ahead.z,-6.,6.))<gap: return true
	for b in fleet:
		if b.i>=a.i or (b.path.is_empty() if shared else not b.body.visible): continue
		var other:Vector3=b.body.position-n.position
		if other.dot(forward)>0 and other.length()<3.35: return true
	for b in crowd:
		if (not b.path.is_empty() if shared else b.body.visible) and b.body.position.distance_squared_to(n.position+forward*2.)<2.8: return true
	return false

func simulate(app,dt:float,available:bool):
	# A maximum of two traffic updates after a hitch. Never slow player input.
	accumulator=minf(accumulator+dt,.06667)
	while accumulator>=1./30.:
		accumulator-=1./30.
		steps+=1
		tick(app,1./30.,available)

func tick(app,dt:float,available:bool):
	var c=app.city
	time+=dt
	green=fmod(time,9.)<4.5
	crossing=c.pos.snapped(Vector3(12,1,12))
	lamp.position=crossing+Vector3(3.43,0,3.43)
	var area=app.street.harbor.district(c.pos)
	outage135=area>=0 and app.street.harbor.modes[area] in [5,6]
	lamp.get_child(2).visible=green and not outage135
	lamp.get_child(3).visible=not green and not outage135
	var trust:int=app.street.watch.number(app,"duty")
	var risk:int=app.street.watch.number(app,"rep3")
	var cover:int=app.street.night.skin
	var wary:bool=risk>trust+1 and cover==0
	var life=app.street.life
	var familiar:bool=life.blocks.trust(app.journal,Coast.district(c.pos))>=2
	var closest:=1.52 if wary else (2.9 if trust>2 or cover==1 else 2.25)
	candidate=-1
	if guest>=0 and (not available or crowd[guest].body.position.distance_to(c.pos)>18): guest=-1
	for a in crowd:
		var n=a.body
		if a.path.is_empty() and a.retry>0.:
			a.retry-=dt
			continue
		if a.path.is_empty() or n.position.distance_squared_to(c.pos)>46*46: route(a,c.pos,true)
		if a.path.is_empty(): continue
		var dist:float=n.position.distance_to(c.pos)
		var escort:bool=guest==a.i
		n.visible=dist>1. and (not c.flooded or not Coast.basin(n.position))
		detail145(a,dist if not escort else 0.,16.)
		if available and dist<closest and n.visible:
			candidate=a.i
			closest=dist
		if escort:
			if dist>4.5: continue
			if n.position.distance_to(a.path[3])<.22:
				guest=-1
				var before=app.journal.snapshot(c)
				life.progress(app,Coast.district(c.pos))
				c.coins=mini(100000000,c.coins+25+mini(12,trust*2))
				if app.journal.commit(before,c):
					rewards+=1
					life.blocks.refresh(app)
					app.sound.ring(3,n.position)
		var speed:=1.82 if escort else 1.08+fposmod(time/70.+a.i*.11,.43)
		if wary and not escort and dist<5.: speed*=1.6
		var role:int=a.i%4
		a.mood="escort" if escort else "walk"
		if not escort and not life.paired:
			speed*=[1.26,.98,.85,.77][role]
			if life.shift==(role%3): speed*=1.24
			var crisis:bool=(life.law.level>0 or app.street.board.gear.active or (not c.foot and absf(c.speed)>7.))
			if life.law.witness==a.i and life.law.flash>0:
				a.mood="report"
				speed=0.
			elif crisis and dist<9.:
				# Retreat along the current legal pavement, not across the street.
				var toward:Vector3=target(a)-n.position
				if toward.dot(c.pos-n.position)>0.:
					a.step=[5,0,5,4,3,2][a.step]
				a.mood="flee"
				a.wait=0.
				speed=2.76
			elif life.event.kind==life.event.MEDIC and role==1 and n.position.distance_to(life.event.target)<7.:
				a.mood="assist"
				speed=0.
			elif familiar and dist<4. and c.foot:
				a.mood="wave"
				speed*=.43
			elif a.wait>0 and role==3: a.mood="photo"
		advance(a,dt,speed if dist>.91 else 0.,true)
		if a.mood in ["report","wave","assist","photo"]:
			var look:Vector3=life.event.target if a.mood=="assist" else c.pos
			n.rotation.y=atan2(look.x-n.position.x,look.z-n.position.z)
			n.get_child(2).rotation.x=-2.2+.4*sin(time*7.) if a.mood=="wave" else -1.57
			if a.mood in ["photo","assist"]: n.get_child(4).rotation.x=-1.52
	signpost.visible=guest>=0 or candidate>=0
	if guest>=0: signpost.position=crowd[guest].path[3]+Vector3.UP*1.65
	elif candidate>=0: signpost.position=crowd[candidate].body.position+Vector3.UP*2.24
	for a in fleet:
		var n=a.body
		if a.path.is_empty() and a.retry>0.:
			a.retry-=dt
			continue
		if a.path.is_empty() or n.position.distance_squared_to(c.pos)>58*58: route(a,c.pos,false)
		if a.path.is_empty(): continue
		n.visible=n.position.distance_to(c.pos)>2.35 and (not c.flooded or not Coast.basin(n.position))
		detail145(a,n.position.distance_to(c.pos),27.)
		var stopped:=yield_at(a,c.pos)
		if not stopped and life.law.level:
			for car in life.law.cars:
				if car.body.visible and car.body.position.distance_squared_to(n.position+n.position.direction_to(target(a))*3.)<10.:
					stopped=true
					break
		if outage135 and not stopped:
			for worker in app.street.harbor.group:
				if worker.visible and worker.position.distance_squared_to(n.position+n.position.direction_to(target(a))*2.)<3.:
					stopped=true
					break
		if not stopped and life.event.kind in [life.event.POWER,life.event.MEDIC,life.event.STASH]:
			var ahead:Vector3=n.position.direction_to(target(a))
			var diff:Vector3=life.event.target-n.position
			if diff.dot(ahead)>0. and diff.length_squared()<22. and absf(diff.cross(ahead).y)<2.2:
				stopped=true
		if stopped: stops+=1
		advance(a,dt,0. if stopped else (2.1 if outage135 else 3.65+a.i*.24),false)

func hire()->bool:
	if guest>=0 or candidate<0: return false
	guest=candidate
	var a=crowd[guest]
	a.wait=0.
	# Follow the pavement to the more distant endpoint.
	var forward:bool=a.body.position.distance_to(a.path[3])>a.body.position.distance_to(a.path[0])
	var segment:int=[1,1,2,3,3,2][a.step]
	if forward: a.step=segment
	else:
		a.path=[a.path[3],a.path[2],a.path[1],a.path[0],a.path[1],a.path[2]]
		a.step=4-segment
	return true

func hint(c)->String:
	if guest>=0:
		var a=crowd[guest]
		if a.body.position.distance_to(c.pos)>4.5: return Txt.t(80)
		return Txt.t(79)+"    ◆ %dm   +25"%ceili(c.pos.distance_to(a.path[3]))
	if candidate>=0: return "A • "+Txt.t(79)
	return ""

# One draw at range. Leave simulation, collision and proximity checks running.
func proxy145(w,a,walk):
	var n=Node3D.new()
	a.body.add_child(n)
	var color=["d99b58","497ea8","46aaab","ba586b"][a.i%4]
	if walk:
		w.ink.shape(n,Vector3.UP*.37,Vector3(.41,.74,.24),"272434")
		w.ink.shape(n,Vector3.UP*.95,Vector3(.58,.65,.38),color)
		w.ink.shape(n,Vector3.UP*1.45,Vector3(.46,.43,.42),"946978")
	else:
		w.ink.shape(n,Vector3.UP*.5,Vector3(1.76,.76,3.8),color)
		w.ink.shape(n,Vector3.UP*1.1,Vector3(1.54,.55,2.),"263553")
		for side in [-1,1]:
			w.ink.shape(n,Vector3(side*.58,.64,-1.92),Vector3(.41,.19,.05),"fff2ae")
			w.ink.shape(n,Vector3(side*.58,.64,1.92),Vector3(.41,.19,.05),"ff584b")
	w.ink.combine(n,"far145"+color+str(walk))
	n.get_child(0).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.hide()
	a.proxy=n
	a.far=false

func detail145(a,d,threshold):
	var far_away=d>threshold+(-2. if a.far else 2.)
	if far_away==a.far: return
	a.far=far_away
	for child in a.body.get_children():
		child.visible=(child==a.proxy)==far_away
