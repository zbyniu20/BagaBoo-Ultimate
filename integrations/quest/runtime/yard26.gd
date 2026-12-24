extends "res://scripts/works.gd"
# Shared metre coordinates. Keep collision and scene generation together.
const ACCENTS:=["37eed1","ffbf57","fb90c4"]
const WALLS:=["305764","7b4437","504976"]
const FLOORS:=["84532a","44546b","7abed3","236579"]
var walls:=[]
var ledges:=[]
var props:=[]
var enemies:=[]
var cars:={}
var field
var gate
var moving
var drop
var lava_plane
var detail
var tone26:String
var previous:=Vector3.ZERO
var foot:=Vector3.ZERO
var snapped:=false
var pressed:=true
var wheel:=false
var speed26:=0.
var button:=0.
var slow:=0.
var fast:=0.
var tier:=0
var steer:=0.
var hood:Node3D
var peak_tier:=0
var marker26
var open26:=false
var rider:=false

func wall(p:Vector3,d:Vector3,mat:int):
	walls.append(AABB(p-d*.5,d))
	motion.add_box(p,d,Vector3.ZERO,mat)
	block(p,d,WALLS[field.layout])
	block(p+Vector3.UP*(d.y*.5-.13),Vector3(d.x+.035,.08,d.z+.035),tone26)

func platform(p:Vector3,d:Vector3):
	ledges.append(AABB(p-d*.5,d))
	block(p,d,"31405a")
	block(p+Vector3.UP*(d.y*.5-.025),Vector3(d.x+.02,.05,d.z+.02),tone26)

func build26(artist,f,party,models,hidden:={}):
	ink=artist
	field=f
	tone26=ACCENTS[f.layout]
	cast_shadows=false
	if f.kind in [f.RACE,f.EXHIBIT]:
		hall29(f,party,hidden)
		return
	var rng:=RandomNumberGenerator.new()
	rng.seed=f.variant+f.layout*100000
	for x in 4:
		block(Vector3(x*8-12,-.14,0),Vector3(8,.28,32),FLOORS[(x+f.layout)%4])
		for j in 16: block(Vector3(x*8-12,.005,j*2-15),Vector3(7.98,.01,.025),"0b1020")
	for s in [-1,1]:
		wall(Vector3(16*s,2.7,0),Vector3(.32,5.4,32),1)
		wall(Vector3(0,2.7,16*s),Vector3(32,5.4,.32),1)
		for j in range(-14,15,4):
			block(Vector3(15.7*s,3.8,j),Vector3(.4,3.2,.36),"16233c")
			block(Vector3(15.4*s,4.7,j),Vector3(.23,.48,.48),tone26,"gem")
		# Two refuge ducts, reached from either end.
		wall(Vector3(12.6*s,1.34,0),Vector3(.34,2.68,6),3)
		block(Vector3(14.2*s,2.72,0),Vector3(3.2,.12,6),"16233c")
		for j in range(-2,3): block(Vector3(14.2*s,2.62,j),Vector3(3,.05,.09),tone26)
		if f.kind==f.PORT: continue
		platform(Vector3(10*s,2.29,-9),Vector3(5,.22,4))
		for j in 12:
			platform(Vector3(10*s,.2*j+.1,-.38-j*.575),Vector3(2,.2,.6))
		if f.layout==0:
			wall(Vector3(5*s,1.85,rng.randf_range(-2.,2.)),Vector3(.55,3.7,9),0)
		elif f.layout==1:
			for z in [-5,5]: wall(Vector3(5*s,1.56,z),Vector3(5,3.12,.52),1)
		else:
			for z in [-5,0,5]: wall(Vector3(rng.randi_range(4,6)*s,2.,z),Vector3(2,4,2),2)
		for j in 5: platform(Vector3((3+j*2.15)*s,.42+(j%2)*.12,8),Vector3(1.7,.22,1.7))
	platform(Vector3(0,.35,4),Vector3(4,.3,2))
	for s in [-1,1]: wall(Vector3(8.9*s,1.6,-12),Vector3(14.2,3.2,.29),1)
	gate=ink.shape(self,Vector3(0,1.6,-12),Vector3(3.6,3.2,.29),"902d47")
	walls.append(AABB(Vector3(-1.8,0,-12.15),Vector3(3.6,3.2,.30)))
	moving=ink.shape(self,Vector3.ZERO,Vector3(3,.22,2),tone26)
	drop=ink.shape(self,Vector3.ZERO,Vector3(2.4,.22,2.4),"ff6162")
	lava_plane=ink.shape(self,Vector3.DOWN,Vector3(32,.09,32),"ff6162")
	lava_plane.hide()
	for i in 4:
		var at:Vector3=f.spot(i)
		block(at+Vector3.UP*.43,Vector3(.75,.86,.61),"16233c")
		var pivot:=Node3D.new()
		add_child(pivot)
		pivot.position=at+Vector3.UP*.92
		props.append(pivot)
		if i<2:
			ink.shape(pivot,Vector3.UP*.27,Vector3(.09,.54,.09),GOLD)
			ink.shape(pivot,Vector3.UP*.55,Vector3(.24,.16,.17),RED)
		else: ink.shape(pivot,Vector3.ZERO,Vector3(.68,.24,.63),GOLD)
		var label:=Label3D.new()
		add_child(label)
		label.position=at+Vector3.UP*2.
		label.text=["I","II","III","×2"][i]
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size=112
		label.modulate=Color(GOLD)
	landmarks26()
	block(f.escape+Vector3.UP*.02,Vector3(3,.04,2),LIGHT)
	for i in f.threats():
		var model=Node3D.new()
		add_child(model)
		enemies.append(model)
		if f.kind==f.PORT:
			models.vehicle(model,true,1)
			ink.shape(model,Vector3.UP*1.6,Vector3(.78,.15,.23),RED)
		else:
			ink.shape(model,Vector3.UP*1.1,Vector3(.99,1.87,.76),"101227","roof")
			ink.shape(model,Vector3.UP*1.77,Vector3(.64,.66,.59),"e8d2ae","gem")
			for s in [-1,1]:
				ink.shape(model,Vector3(.12*s,1.77,-.245),Vector3(.12,.06,.11),RED)
				ink.shape(model,Vector3(.5*s,.89,-.2),Vector3(.11,1.15,.22),"101227")
	if f.kind==f.PORT:
		hood=Node3D.new()
		add_child(hood)
		hood.hide()
		ink.shape(hood,Vector3(0,.71,-1.),Vector3(1.48,.21,.9),"32557c")
		ink.shape(hood,Vector3(0,.85,-1.2),Vector3(.09,.08,.54),tone26)
		for id in range(1,party.count+1):
			cars[id]=models.vehicle(self,false,id%4)
			cars[id].hide()
	bake()
	detail=Node3D.new()
	add_child(detail)
	for j in 24:
		var q:=Vector3(rng.randf_range(-14,14),rng.randf_range(5.5,9.),rng.randf_range(-14.,14.))
		ink.shape(detail,q,Vector3(.17,.55,.17),tone26,"gem")
	marker26=ink.shape(self,Vector3.ZERO,Vector3(.2,.35,.2),GOLD,"gem")
	foot=Vector3((party.me-(party.count+1)*.5)*1.8,0,13)
	previous=foot
	sync26(.01,false)

func hidden_at(p:Vector3)->bool: return absf(p.x)>12.9 and absf(p.z)<3.
func clear(a:Vector3,b:Vector3)->bool:
	for w in walls:
		if w.intersects_segment(a+Vector3.UP,b+Vector3.UP)!=null: return false
	return true

func slide26(p:Vector3,d:Vector3,r:float)->Vector3:
	var at:=p
	for j in [0,2]:
		var q:=at
		q[j]+=d[j]
		for w in walls:
			if p.y>=w.end.y and field.kind!=field.RACE: continue
			var rect:=Rect2(w.position.x,w.position.z,w.size.x,w.size.z).grow(r)
			var axis:=0 if j==0 else 1
			var other:int=2-j
			if at[other]<rect.position[1-axis] or at[other]>rect.end[1-axis]: continue
			if at[j]<rect.position[axis] and q[j]>=rect.position[axis]:
				q[j]=rect.position[axis]-.001
				continue
			if at[j]>rect.end[axis] and q[j]<=rect.end[axis]:
				q[j]=rect.end[axis]+.001
				continue
			if not rect.has_point(Vector2(q.x,q.z)): continue
			q[j]=at[j]
			break
		at=q
	at.x=clampf(at.x,-15.8+r,15.8-r)
	at.z=clampf(at.z,-15.8+r,15.8-r)
	return at

func pursue(p:Vector3,target:Vector3,travel:float)->Vector3:
	var d:=(target-p).limit_length(travel)
	var q:=slide26(p,d,.28)
	if q.distance_to(p)<travel*.45:
		var tangent:=Vector3(-d.z,0,d.x)
		q=slide26(p,tangent,.28)
		if q.distance_to(p)<travel*.45: q=slide26(p,-tangent,.28)
	q.y=move_toward(p.y,clampf(target.y,0.,2.4),travel)
	return q

func floor26(p:Vector3)->float:
	var y:=0.
	for w in ledges:
		if w.end.y<=p.y+.235 and absf(p.x-w.get_center().x)<w.size.x*.5+.09 and absf(p.z-w.get_center().z)<w.size.z*.5+.09: y=maxf(y,w.end.y)
	for node in [moving,drop]:
		var top:float=node.position.y+.11
		if top<=p.y+.24 and absf(p.x-node.position.x)<node.scale.x*.5 and absf(p.z-node.position.z)<node.scale.z*.5: y=maxf(y,top)
	return y

func quality(dt:float,target:int):
	if dt>1.18/target:
		slow+=dt
		fast=0.
	elif dt<1.09/target:
		fast+=dt
		slow=maxf(0.,slow-dt)
	if slow>1.4:
		tier=mini(2,tier+1)
		slow=0.
	if fast>6.:
		tier=maxi(0,tier-1)
		fast=0.
	peak_tier=maxi(tier,peak_tier)
	detail.visible=tier==0
	for child in props: child.get_child(0).visibility_range_end=0. if tier==0 else 18. if tier==1 else 12.

func sync26(dt:float,gentle:bool,clock:=-1.):
	var f=field
	if f.kind in [f.RACE,f.EXHIBIT]: return
	var t:float=f.elapsed if clock<0. else clock
	if not open26 and (f.switches&8 or f.kind not in [f.RESCUE,f.ESCAPE]):
		open26=true
		walls.pop_back()
		gate.hide()
	for i in 4:
		if i<2: props[i].rotation.x=-1.24 if f.switches&(1<<i) else .34
		else: props[i].position.z=f.spot(i).z+(.55 if f.switches&(1<<i) else 0.)
	var old:Vector3=moving.position
	moving.position=Vector3(0,1.19+1.19*sin(t*.71),-8.8)
	if rider: foot.y+=moving.position.y-old.y
	drop.position=Vector3(0,.75-2.*smoothstep(4.,5.,fmod(t,7.)),0)
	lava_plane.visible=f.lava()
	lava_plane.position.y=.24
	for i in enemies.size():
		var node=enemies[i]
		var d:Vector3=f.hunters[i]-node.position
		if d.length()>.025: node.rotation.y=atan2(-d.x,-d.z)
		node.position=node.position.lerp(f.hunters[i],1.-exp(-12.*dt))
		node.scale.y=1. if gentle or not f.haunt or f.kind==f.PORT else 1.14
	var goal:int=f.task%2 if f.kind==f.PORT else 0 if not f.switches&1 else 1 if not f.switches&2 else 2 if f.kind==f.ESCAPE and not f.switches&4 else 3 if not f.switches&8 else 4
	marker26.visible=f.kind in [f.RESCUE,f.ESCAPE,f.HUNT,f.PORT] and not (f.kind==f.HUNT and goal>=2)
	if f.kind in [f.PORT,f.ROAM,f.HUNT,f.RESCUE] or (f.kind==f.ESCAPE and f.task<f.seats):
		goal=4 if f.kind==f.RESCUE and f.switches&8 else f.station()
		marker26.visible=not ((f.kind==f.ROAM and f.task>=3) or (f.kind==f.ESCAPE and not f.beacon))
	if f.needs_rescue() or f.result: marker26.hide()
	marker26.position=(f.spot(goal) if goal<4 else f.escape)+Vector3.UP*2.55
	if not gentle: marker26.rotation.y=t

func clip_hand(eye:Vector3,tip:Vector3)->Vector3:
	var end:=tip
	for w in walls:
		var hit=w.grow(.075).intersects_segment(eye,end)
		if hit!=null: end=hit
	return end

func move26(app,dt:float,palms,tracked,axis,turn,act:bool,back:bool):
	var f=field
	var id:int=app.party23.me
	var rig=app.rig
	dt=minf(dt,.05)
	if back and not pressed: f.inputs|=8
	var delivering:bool=wheel and (foot.distance_to(f.spot(f.station()))<2.2 or (f.layout==2 and foot.distance_to(f.spot(1))<2.2))
	if act and not pressed and f.kind==f.PORT and absf(speed26)<.4 and not delivering and not f.result and not app.shift24.weak:
		wheel=not wheel
		steer=app.cam.global_rotation.y
		motion.reset()
		motion.rise=0.
	pressed=act or back
	if absf(turn.x)<.3: snapped=false
	var head:Vector3=app.head_point()
	var before:Vector3=rig.basis*head
	if not snapped and absf(turn.x)>.72:
		rig.rotate_y(-signf(turn.x)*app.snap_angle())
		foot+=(before-rig.basis*head)*Vector3(1,0,1)
		snapped=true
		motion.reset()
	var view:=Basis(Vector3.UP,app.cam.global_rotation.y)
	var floor_y:=floor26(foot)
	var delta:=Vector3.ZERO
	var paused:bool=app.shift24.weak or f.frozen(id)
	if paused or wheel:
		motion.reset()
		if paused: button=0.
		speed26=move_toward(speed26,0. if paused else axis.y*6.,dt*6.)
		if not paused:
			steer-=axis.x*dt*1.65*clampf(absf(speed26),0.,1.)
			delta=Vector3.FORWARD.rotated(Vector3.UP,steer)*speed26*dt
	else:
		motion.height=maxf(0.,foot.y-floor_y)
		motion.floor_kind=(clampi(floori((foot.x+16.)/8.),0,3)+f.layout)%4
		delta=motion.sample(palms,tracked,dt,head,rig.basis,Vector3(foot.x,floor_y,foot.z),motion.height)
		if axis.length()>.2: delta=view*Vector3(axis.x,0,-axis.y)*dt*2.45
		motion.bounce(dt)
		foot.y=floor_y+motion.height
		app.show_contacts(motion,tracked)
	var eye:Vector3=rig.basis*head*Vector3(1,0,1)
	var desired:Vector3=foot+eye+delta
	# Keep physical movement on the play side of thin gates even after a snap.
	if not desired.is_finite(): return
	var safe:=slide26(previous,desired-previous,.58 if wheel else .205)
	foot.x=safe.x-eye.x
	foot.z=safe.z-eye.z
	previous=Vector3(safe.x,foot.y,safe.z)
	rider=f.kind not in [f.RACE,f.EXHIBIT] and absf(foot.y-moving.position.y-.11)<.03 and absf(foot.z+8.8)<1. and absf(foot.x)<1.5
	if wheel:
		foot.y=0.
		previous.y=0.
	rig.position=foot+Vector3.UP*app.offset
	if app.xr:
		for i in 2:
			if tracked[i]:
				var palm=app.hands[i]
				palm.global_position=clip_hand(app.cam.global_position,palm.global_position)
	if hood:
		hood.visible=wheel
		hood.position=foot
		hood.rotation.y=steer
	if act and (not paused or (f.kind==f.SEEK and id!=f.first)): button=.24
	else: button=maxf(0.,button-dt)
	var raised:=0
	for i in 2:
		if tracked[i] and palms[i].y>head.y+.04: raised|=1<<i
	var loud:bool=app.link_ab.session.transmitting or delta.length()>dt*2.2
	f.inputs=(f.inputs&8)|int(button>0.)|(int(loud)<<1)|(int(wheel)<<2)|(raised<<4)
	if id==1: f.input_for(id,f.inputs)

func landmarks26():
	var col:=tone26
	for s in [-1,1]:
		block(Vector3(s*1.76,1.95,-11.78),Vector3(.2,3.9,.26),"ffbf57")
		for i in 6:
			block(Vector3(s*1.76,.25+i*.62,-11.60),Vector3(.23,.18,.05),BLACK,"box",Vector3(0,0,.32*s))
		for z in [-11,11]:
			var base:=Vector3(13.9*s,0,z)
			match field.layout:
				0:
					block(base+Vector3.UP*5,Vector3(.27,10,.27),"16233c","pole")
					for j in 9:
						var a:=TAU*j/9.
						block(base+Vector3(1.76*cos(a),8.+1.76*sin(a),0),Vector3(1.21,.17,.18),col,"box",Vector3(0,0,a+PI*.5))
					block(base+Vector3.UP*8,Vector3(.71,.71,.71),GOLD,"gem")
				1:
					for j in 9: block(base+Vector3.UP*(.55+j*1.1),Vector3(1.65-j*.1,1.11,1.65-j*.1),RED if j%2 else "16233c","pole")
				2:
					for k in range(-2,3): block(base+Vector3(k*.44,6.,0),Vector3(.53,10.-abs(k)*2,.58),col if k%2 else "524696","gem",Vector3(0,0,-k*.17))
		for i in 9:
			block(Vector3(15.68*s,1.44,i*3.-12.),Vector3(.07,.08,2.4),col)
			block(Vector3(15.68*s,1.23,i*3.-12.),Vector3(.07,.055,2.4),GOLD)
		for x in [2.4,6.9]:
			for z in [-9.,-3.,3.,9.]:
				block(Vector3(s*x,.026,z),Vector3(.06,.018,1.15),GOLD)
		for i in 3:
			block(Vector3(.54*s,3.65+i*.42,-11.7),Vector3(1.24,.15,.25),LIGHT,"box",Vector3(0,0,.38*s))
	block(Vector3(0,3.25,-11.83),Vector3(3.75,.28,.36),BLACK)

func hall29(f,g,hidden:Dictionary):
	detail=Node3D.new()
	add_child(detail)
	# Out-of-play placeholders for shared floor and hand-motion queries.
	moving=Node3D.new()
	drop=Node3D.new()
	for n in [moving,drop]:
		add_child(n)
		n.position.y=-20.
	block(Vector3.DOWN*.16,Vector3(20,.32,20),"223451")
	for i in range(-10,11):
		block(Vector3(i,0,0),Vector3(.013,.012,20),"496681")
		block(Vector3(0,0,i),Vector3(20,.012,.013),"496681")
	for s in [-1,1]:
		wall(Vector3(s*10.15,1.3,0),Vector3(.3,2.6,20),0)
		wall(Vector3(0,1.3,s*10.15),Vector3(20,2.6,.3),0)
	if f.kind==f.RACE:
		foot=f.post(0)
		for index in f.plan.tiles:
			var height:float=f.plan.tiles[index]*.76
			var loc:Vector3=f.Course.cell(index)+Vector3.BACK*8.
			wall(loc+Vector3.UP*height*.5,Vector3(.96,height,.96),1)
			# Even the lowest block is a barrier in this race.
			walls[-1]=AABB(loc-Vector3(.48,0,.48),Vector3(.96,4.,.96))
		for k in 3:
			var p:Vector3=f.post(k)
			var colour:String=["37eed1","ffbf57","ed59c6"][k]
			block(p+Vector3.UP*.03,Vector3(.93,.05,.93),colour,"pole")
			sign29(p,["S","◆","F"][k],colour)
	else:
		foot=Vector3(g.me-(g.count+1)*.5,0,4)
		for id in range(1,g.count+1):
			if hidden.has(id): continue
			var p:Vector3=Vector3((id-(g.count+1)*.5)*2.8,0,-3.)
			block(p,Vector3(1.95,.32,1.95),"4c587e","pole")
			var model=f.Lab29.model(ink,self,f.models[id])
			model.position=p+Vector3.UP*.17
			sign29(p,"#%d"%id,f.Lab29.COLORS[f.models[id]/243])
	bake()
	previous=foot

func sign29(p:Vector3,txt:String,tint:String):
	var label:=Label3D.new()
	add_child(label)
	label.position=p+Vector3.UP*2.88
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.text=txt
	label.font_size=132
	label.modulate=Color(tint)
