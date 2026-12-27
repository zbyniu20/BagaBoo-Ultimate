extends "res://scripts/quay.gd"
# Short-range physical throws with the same solver for hands and one-button play.
const R:=.159
const G:=9.81
const LIMITS:=[10,4,6]
var kind:=0
var ball:MeshInstance3D
var velocity:=Vector3.ZERO
var last_hand:=Vector3.ZERO
var holder:=-1
var flight:=false
var elapsed:=0.
var shots:=0
var score:=0
var best:=0
var marker:Node3D
var aim:=0.
var pins:=[]
var struck:=[]
var topple:=[]
var dots:=[]
var key:=""
var hits:=0
var ready:=false
var spin:=Vector3.ZERO
var running:=false

func setup(w,app):
	kind=app.zone-54
	journal=app.journal
	key="pier"+str(kind)
	var value=journal.data.get(key,0)
	if typeof(value) in [TYPE_INT,TYPE_FLOAT]: best=clampi(int(value),0,99)
	var tint:String=["8c484b","30597d","674a85"][kind]
	w.light("ffdaac")
	w.block(Vector3(0,-.17,-3),Vector3(10,.33,15),"905038")
	w.block(Vector3(0,.01,-3.6),Vector3(6,.02,10),tint)
	for i in 12:
		w.block(Vector3((i-5.5)*.49,.025,-3.6),Vector3(.017,.01,9.95),"ffbd7e")
	for s in [-1,1]:
		w.block(Vector3(s*3,.27,-3.6),Vector3(.15,.55,10),DARK)
		w.block(Vector3(s*3,.57,-3.6),Vector3(.18,.06,10),BLUE)
		for j in 6:
			var p:=Vector3(s*3.55,0,1.3-j*2.35)
			w.block(p+Vector3.UP*2.23,Vector3(.24,4.46,.24),DARK)
			w.block(p+Vector3.UP*3.58,Vector3(.47,.67,.47),GOLD,"gem")
			w.block(p+Vector3.UP*4.55,Vector3(1,.38,1),tint,"roof")
			w.block(p+Vector3(s*3,1,-1),Vector3(3,2+j%3,1.8),DARK)
	for i in 19:
		w.block(Vector3(.5*(i-9),4.56+.51*cos(i*.7),-9),Vector3(.28,.64,.27),BLUE if i%2 else GOLD,"gem")
	w.block(Vector3(0,.95,-8.7),Vector3(9,1.9,.26),DARK)
	preload("res://scripts/skyline.gd").night(w,tint,0.)
	preload("res://scripts/districts53.gd").new(w).pier(kind)
	preload("res://scripts/rooms64.gd").crest(w,["Horn","Bell","Chronos"][kind],2.96,-8.56,3.11,tint)
	w.bake()
	ball=MeshInstance3D.new()
	var mesh:=SphereMesh.new()
	mesh.radius=R
	mesh.height=2*R
	mesh.radial_segments=18
	mesh.rings=9
	ball.mesh=mesh
	ball.material_override=w.ink.paint(GOLD)
	w.add_child(ball)
	w.ink.shape(ball,Vector3.ZERO,Vector3(.326,.047,.326),DARK,"pole")
	for i in 10: dots.append(w.ink.shape(w,Vector3.ZERO,Vector3.ONE*.064,BLUE,"gem"))
	if kind==0:
		for row in 4:
			for i in row+1:
				var p:=Vector3((i-row*.5)*.62,0,-5.7-row*.59)
				var pin:=Node3D.new()
				w.add_child(pin)
				pin.position=p
				w.ink.shape(pin,Vector3.UP*.31,Vector3(.34,.62,.34),"fff0cc","pole")
				w.ink.shape(pin,Vector3.UP*.65,Vector3(.27,.16,.27),RED,"pole")
				w.ink.shape(pin,Vector3.UP*.81,Vector3(.32,.33,.32),"fff0cc","gem")
				w.ink.combine(pin,"bowling_pin")
				pins.append(pin)
				struck.append(false)
				topple.append(Vector3.ZERO)
	else:
		marker=Node3D.new()
		w.add_child(marker)
		for i in 24:
			var a:=TAU*i/24
			var p:=Vector3(sin(a),0,cos(a))*.72 if kind==1 else Vector3(sin(a),cos(a),0)*.72
			var bar=w.ink.shape(marker,p,Vector3(.21,.084,.085),GOLD if i%2 else BLUE)
			if kind==1:
				bar.rotation.y=a
				if i%2==0: w.ink.shape(marker,p+Vector3.DOWN*.22,Vector3(.03,.44,.03),"ffe1ae")
			else: bar.rotation.z=-a
		if kind==2:
			w.ink.shape(marker,Vector3.ZERO,Vector3(1.38,.13,1.38),RED,"pole").rotation.x=PI/2
			w.ink.shape(marker,Vector3(0,0,.09),Vector3(.58,.12,.58),"ffe1ae","pole").rotation.x=PI/2
		w.ink.combine(marker,"pier_target"+str(kind))
	reset_ball()
	update_scene(0.)

func spawn()->Vector3:
	return Vector3(aim,1.13,-.54)

func assist()->Vector3:
	match kind:
		0: return Vector3(0,-1.,-7.5)
		1: return Vector3(0,5.75,-6.)
	return Vector3(0,4.37,-8.)

func reset_ball():
	holder=-1
	flight=false
	elapsed=0.
	velocity=Vector3.ZERO
	spin=Vector3.ZERO
	ball.position=spawn()
	ready=false
	running=false
	ball.visible=shots<8

func start_throw(v:Vector3):
	shots+=1
	flight=true
	elapsed=0.
	holder=-1
	velocity=v.limit_length(13.)
	spin=Vector3(velocity.z,0,-velocity.x)/R
	for dot in dots: dot.hide()

func rack():
	for i in pins.size():
		pins[i].rotation=Vector3.ZERO
		struck[i]=false

func action(_app):
	if flight or holder>=0: return
	if shots==8:
		shots=0
		score=0
		hits=0
		rack()
		reset_ball()
		return
	start_throw(assist())

func drop_pin(i:int,normal:Vector3):
	if struck[i]: return
	struck[i]=true
	score+=1
	topple[i]=Vector3(normal.z,0,-normal.x).normalized()

func roll(dt:float):
	for i in pins.size():
		var pin=pins[i]
		if not struck[i]:
			var d:Vector3=(pin.position-ball.position)*Vector3(1,0,1)
			if ball.position.y<1.04 and d.length()<R+.18:
				drop_pin(i,(d.normalized()+velocity.normalized()).normalized())
				velocity-=d.normalized()*1.08
				velocity*=.89
		else:
			var old:float=pin.rotation.length()
			pin.rotation=topple[i]*minf(1.48,old+dt*6.6)
			if old>.36 and old<1.37:
				var head:Vector3=pin.position+pin.basis.y*.79
				for j in pins.size():
					if not struck[j] and (head-pins[j].position).length()<.51:
						drop_pin(j,pins[j].position-pin.position)

func integrate(dt:float)->bool:
	var p:=ball.position
	velocity.y-=G*dt
	ball.position+=velocity*dt
	ball.rotation+=spin*dt
	if ball.position.y<R+.03:
		ball.position.y=R+.03
		velocity.y=absf(velocity.y)*(.18 if kind==0 else .44)
		velocity.z=move_toward(velocity.z,0,dt*1.1)
		velocity.x=move_toward(velocity.x,0,dt*1.1)
	if absf(ball.position.x)>2.91-R and ball.position.y<.56:
		ball.position.x=signf(ball.position.x)*(2.91-R)
		velocity.x*=-.75
	if kind==0:
		roll(dt)
	elif kind==1:
		var d:=ball.position-marker.position
		var radius:=Vector2(d.x,d.z).length()
		if p.y>=marker.position.y and d.y<0 and radius<.72-R:
			score+=2
			return true
		if absf(radius-.72)<R and absf(d.y)<R:
			var normal:=(d-Vector3(d.x,0,d.z).normalized()*.72).normalized()
			if velocity.dot(normal)<0.: velocity=velocity.bounce(normal)*.61
	else:
		if p.z>=marker.position.z and ball.position.z<marker.position.z:
			var radius:=marker.position.distance_to(ball.position)
			if radius<.82:
				score+=2 if radius<.32 else 1
				return true
	return false

func settle(app):
	if score>best:
		best=score
		journal.data[key]=best
		if best>=LIMITS[kind]: journal.data.marks[key]=true
		journal.save()
	if shots%2==0 or (kind==0 and false not in struck): rack()
	reset_ball()
	app.sound.ring(3 if score>hits else 0,pos)
	hits=score

func update_scene(dt:float):
	clock+=dt
	if kind==1: marker.position=Vector3([0.,-1.,1.,-.6,.6][(shots-int(flight))%5],2.08,-6.44)
	if kind==2: marker.position=Vector3(1.71*sin(clock*1.36),1.69+.38*cos(clock*2.1),-6.28)
	for i in dots.size():
		dots[i].visible=shots<8 and holder<0 and not flight
		if dots[i].visible:
			var t:float=.073*(i+1)
			var p:=spawn()+assist()*t-Vector3.UP*G*t*t*.5
			p.y=maxf(.19,p.y)
			dots[i].position=p

func tick(app,dt,axis,hands,grips,valid):
	dt=minf(dt,.08)
	update_scene(dt)
	if flight:
		# Bound travel per substep even after a slow frame.
		var slices:=maxi(1,ceili(dt*180.))
		for k in slices:
			elapsed+=dt/slices
			if integrate(dt/slices) or elapsed>2.65 or ball.position.z< -9.1 or absf(ball.position.x)>4.4:
				settle(app)
				break
		return
	if shots>=8: return
	if holder>=0:
		if not valid[holder] or not running:
			reset_ball()
			return
		var target:Vector3=app.rig.basis*hands[holder]
		if target.distance_to(last_hand)>.35:
			reset_ball()
			return
		velocity=velocity.lerp((target-last_hand)/maxf(dt,.001),1.-exp(-22*dt))
		last_hand=target
		ball.position=target
		if grips[holder]<.32:
			if velocity.z<-.4:
				var launch:=velocity*1.55
				launch.z=minf(-3.2,launch.z)
				start_throw(launch)
			else: reset_ball()
	else:
		aim=clampf(aim+axis.x*dt*2.,-2.37,2.37)
		ball.position=spawn()
		if grips[0]<.3 and grips[1]<.3: ready=true
		for i in 2:
			if valid[i] and ready and grips[i]>.57 and (app.rig.basis*hands[i]).distance_to(ball.position)<(.71 if app.setting("short_reach") else .39):
				holder=i
				last_hand=app.rig.basis*hands[i]
				ready=false
				running=true
				break

func turn(_rig,_cam,_angle):
	pass

func info(app)->Array:
	var label:=Txt.t(112)
	if shots>=8 and not flight: label="A • "+Txt.t(113)
	return [Txt.t(109+kind),"%d / %d"%[score,LIMITS[kind]],"%d / 8     ★ %d"%[shots,best],label,"A / SPACE    •    B / ESC"]
