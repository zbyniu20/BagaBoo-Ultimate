extends RefCounted

# A stationary practice court in rig space. Neither head movement nor any step
# in the room is required. Targets use calibrated hand coordinates.
const NAMES:=[
	["Rzut do bramy","Gate toss"],["Łapacz","Catcher"],["Unik","Dodge"],
	["Wspinaczka","Climb"],["Dwie dłonie","Two hands"]]
const RULES:=[
	["Chwyć kulę. Rzuć przez obręcz.","Grip the ball. Throw through the ring."],
	["Złap nadlatującą kulę chwytem.","Squeeze to catch the ball."],
	["Obie dłonie na zielonej stronie.","Keep both hands on the green side."],
	["Chwytaj wyżej i ciągnij w dół na zmianę.","Grip high and pull down. Alternate hands."],
	["Chwyć oba końce. Przesuń do obręczy.","Grip both ends. Move them to the rings."]]
var id:int
var age:=0.
var age_round:=0.
var hits:=0
var misses:=0
var held:=-1
var velocity:=Vector3.ZERO
var last:=Vector3.ZERO
var anchor:=0.
var flying:=false
var paired:=false
var side:=1.
var root:Node3D
var hazard:StandardMaterial3D
var ball:Node3D
var bars:=[]
var rings:=[]
var settled:=0.
var finished:=false
var ready:=false

func build(rig,ink,mode:int,offset:float):
	id=mode
	hazard=ink.paint("ff6162")
	root=Node3D.new()
	rig.add_child(root)
	root.position.y=-offset
	ball=ink.shape(root,Vector3.ZERO,Vector3.ONE*.15,"ffbf57","gem")
	for i in 2:
		var frame:=Node3D.new()
		root.add_child(frame)
		for j in 16:
			var a:=TAU*j/16
			ink.shape(frame,Vector3(sin(a),cos(a),0)*.20,Vector3(.084,.026,.032),"37eed1").rotation.z=-a
		ink.combine(frame,"arena-ring")
		rings.append(frame)
		bars.append(ink.shape(root,Vector3.ZERO,Vector3(.16,.095,.095),"ffbf57","pole"))
	reset()

func reset():
	age_round=0.
	held=-1
	velocity=Vector3.ZERO
	flying=false
	paired=false
	ready=false
	settled=0.
	side=-1. if hits%2==0 else 1.
	ball.visible=id<2
	ball.position=Vector3(side*.22,1.08,-.32 if id==0 else -2.)
	for i in 2:
		var s:float=i*2-1
		var goal:Node3D=rings[i]
		var grip:Node3D=bars[i]
		goal.visible=(i==0 and id in [0,2]) or id==4
		grip.visible=id==4 or id==3 and i==hits%2 or id==2 and i==0
		goal.position=Vector3(side*.22,1.04,-1.45)
		if id==2:
			goal.position=Vector3(side*.28,1.28,-.63)
			goal.scale=Vector3.ONE*.76
			grip.position=Vector3(-side*.28,1.16,-2.0)
			grip.scale=Vector3(.38,.62,.08)
			grip.material_override=hazard
		elif id==3:
			grip.position=Vector3(s*.23,1.31,-.34)
		elif id==4:
			grip.position=Vector3(s*.23,1.05,-.36)
			goal.position=Vector3(s*.23+side*.12,1.34,-.36)
			goal.scale=Vector3.ONE*.61

func result(ok:bool)->int:
	if ok: hits+=1
	else: misses+=1
	finished=hits>=5 or misses>=3 or age>=60.
	if not finished: reset()
	return 1 if ok else -1

func interrupt():
	reset()

func step(dt:float,p:Array,grips:Array,valid:Array)->int:
	if finished: return 0
	if not valid[0] or not valid[1] or not p[0].is_finite() or not p[1].is_finite():
		if ready: interrupt()
		return 0
	if not ready:
		ready=grips[0]<.35 and grips[1]<.35
		return 0
	age+=dt
	age_round+=dt
	if age>=60.: return result(false)
	match id:
		0:
			if flying:
				var previous:=ball.position
				velocity.y-=dt*5.
				ball.position+=velocity*dt
				if ball.position.z<=rings[0].position.z:
					var f:=inverse_lerp(previous.z,ball.position.z,rings[0].position.z)
					return result(previous.lerp(ball.position,f).distance_to(rings[0].position)<.26)
				if ball.position.y<.3: return result(false)
			elif held>=0:
				if grips[held]<.34:
					flying=true
					velocity.z=minf(-2.85,velocity.z)
					velocity.y=clampf(velocity.y+.96,-1.5,3.8)
				else:
					velocity=velocity.lerp(((p[held]-last)/maxf(dt,.001)).limit_length(5.),1.-exp(-dt*20.))
					last=p[held]
					ball.position=last
					ball.position.z=maxf(-1.0,ball.position.z)
			else:
				for i in 2:
					if grips[i]>.48 and p[i].distance_to(ball.position)<.18:
						held=i
						last=p[i]
						break
		1:
			ball.position.z+=dt*(.68+hits*.07)
			ball.position.y=1.08+.21*sin(clampf((ball.position.z+2.)/1.76,0.,1.)*PI)
			for i in 2:
				if grips[i]>.48 and p[i].distance_to(ball.position)<.205: return result(true)
			if ball.position.z>-.10: return result(false)
		2:
			bars[0].position.z+=dt*(.86+.04*hits)
			if bars[0].position.z>-.46:
				return result(p[0].distance_to(rings[0].position)<.34 and p[1].distance_to(rings[0].position)<.34 and p[0].x*side>0 and p[1].x*side>0)
		3:
			var i:=hits%2
			if held<0 and grips[i]>.48 and p[i].distance_to(bars[i].position)<.16:
				held=i
				anchor=p[i].y
			if held>=0:
				if grips[i]<.34: reset()
				else:
					bars[i].position.y=p[i].y
					if anchor-p[i].y>.24: return result(true)
		4:
			if not paired:
				paired=grips[0]>.48 and grips[1]>.48 and p[0].distance_to(bars[0].position)<.17 and p[1].distance_to(bars[1].position)<.17
			elif minf(grips[0],grips[1])<.34: reset()
			else:
				for i in 2: bars[i].position=p[i]
				if p[0].distance_to(rings[0].position)<.14 and p[1].distance_to(rings[1].position)<.14: settled+=dt
				else: settled=0.
				if settled>=.28: return result(true)
	return 0
