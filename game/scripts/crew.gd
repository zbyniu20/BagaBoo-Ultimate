extends Node3D
const COATS := ["422558","a53141","207e68","42508e","553545","171630"]
var actors := {}
var ink
var voice
var last_frame := -1
var deferred_dt := 0.0

func model(id: int, boss: bool) -> Dictionary:
	var body := Node3D.new()
	add_child(body)
	var color: String = "ffb844" if boss else COATS[id%6]
	var chest:=Node3D.new()
	body.add_child(chest)
	chest.scale=Vector3(.65,.62,.48)
	# Shoulder cape, collar and hand-stitched expedition harness.
	for s in [-1,1]:
		ink.shape(chest,Vector3(s*.36,.16,-.21),Vector3(.34,.52,.57),color,"gem").rotation.z=-s*.32
		ink.shape(chest,Vector3(s*.25,.015,-.406),Vector3(.076,.65,.091),"201d35").rotation.z=-s*.26
		ink.shape(chest,Vector3(s*.24,.06,-.47),Vector3(.104,.09,.04),"ffbf57")
	ink.shape(chest,Vector3.ZERO,Vector3(.97,.95,.92),color,"gem")
	for s in [-1,1]:
		for i in 4:
			ink.shape(chest,Vector3(s*(.19+.023*i),.14-i*.089,-.516),Vector3(.044,.014,.032),"ffe1ae").rotation.z=s*.21
		ink.shape(chest,Vector3(s*.36,-.22,-.28),Vector3(.19,.22,.21),"704048")
		ink.shape(chest,Vector3(s*.36,-.17,-.399),Vector3(.21,.084,.055),"d59647")
	ink.shape(chest,Vector3(0,.026,-.538),Vector3(.238,.25,.064),"201d35","gem")
	for tick in 8:
		var theta:=tick*TAU/8.
		ink.shape(chest,Vector3(.114*sin(theta),.026+.114*cos(theta),-.565),Vector3(.067,.029,.03),"ffbf57").rotation.z=-theta
	ink.shape(chest,Vector3(0,.026,-.592),Vector3(.041,.177,.023),"37eed1","roof").rotation.z=-.49
	ink.shape(chest,Vector3(0,-.29,-.39),Vector3(.44,.19,.15),"201d35")
	ink.shape(chest,Vector3(0,-.28,-.48),Vector3(.12,.12,.038),"ffbf57","gem")
	ink.shape(chest,Vector3(0,0,-.4),Vector3(.67,.75,.22),"968384","gem")
	var head := Node3D.new()
	body.add_child(head)
	ink.shape(head,Vector3.ZERO,Vector3(.46,.51,.44),color,"gem")
	ink.shape(head,Vector3(0,-.035,-.173),Vector3(.382,.233,.196),"b3a5a1","gem")
	ink.shape(head,Vector3(0,-.114,-.244),Vector3(.274,.166,.14),"796876","gem")
	ink.shape(head,Vector3(0,-.157,-.298),Vector3(.118,.014,.014),"28182e","gem")
	ink.shape(head,Vector3(0,.166,-.226),Vector3(.172,.159,.08),"c57947","pole").rotation.x=PI/2
	var palms := []
	var arms := []
	var elbows := []
	ink.shape(chest,Vector3(0,.29,-.45),Vector3(.58,.13,.24),"ffbf57")
	ink.shape(head,Vector3(0,.17,-.018),Vector3(.49,.117,.46),"18213c","gem")
	ink.shape(head,Vector3(0,.162,-.247),Vector3(.13,.11,.08),"37eed1","gem")
	for side in [-1,1]:
		ink.shape(head,Vector3(side*.226,-.012,-.066),Vector3(.081,.109,.047),"72424e","gem")
		ink.shape(head,Vector3(side*.083,.066,-.226),Vector3(.141,.056,.075),color,"gem").rotation.z=side*.19
		ink.shape(head,Vector3(side*.079,.008,-.227),Vector3(.117,.12,.065),"f5d399","gem")
		ink.shape(head,Vector3(side*.15,-.095,-.17),Vector3(.105,.149,.112),color,"roof").rotation.z=side*2.7
		ink.shape(head,Vector3(side*.081,0,-.258),Vector3(.075,.079,.047),"130f23","gem")
		ink.shape(head,Vector3(side*.077,.017,-.281),Vector3.ONE*.015,"fff6ac","gem")
		ink.shape(head,Vector3(side*.035,-.09,-.309),Vector3(.029,.019,.016),"160e18","gem")
		ink.shape(head,Vector3(side*.22,0,-.018),Vector3(.13,.18,.12),color,"gem")
		ink.shape(head,Vector3(side*.238,0,-.075),Vector3(.063,.094,.023),"d59647","gem")
		for i in 3:
			ink.shape(head,Vector3(side*(.15+.02*i),-.125+.056*i,-.118),Vector3(.075,.139,.108),color,"roof").rotation.z=side*2.7
		ink.shape(head,Vector3(side*.058,-.12,-.304),Vector3(.021,.034,.016),"ffe1ae","roof").rotation.x=PI
		elbows.append(ink.shape(body,Vector3.ZERO,Vector3.ONE*.15,color,"gem"))
		var glove:=Node3D.new()
		body.add_child(glove)
		ink.shape(glove,Vector3.ZERO,Vector3(.188,.128,.186),color,"gem")
		ink.shape(glove,Vector3(0,0,.05),Vector3(.17,.14,.045),"d59647","gem")
		ink.shape(glove,Vector3(-.085*side,-.014,-.044),Vector3(.067,.066,.117),color,"gem").rotation.y=.43*side
		for digit in 4:
			var dx:float=(digit-1.5)*.043
			var reach:float=.105-.009*absf(digit-1.)
			ink.shape(glove,Vector3(dx,-.006,-.086),Vector3(.052,.073,reach),color,"gem")
			ink.shape(glove,Vector3(dx,-.038,-.121),Vector3(.047,.06,.053),"44334d","gem")
		ink.combine(glove,"glove"+color+str(side))
		palms.append(glove)
		arms.append(ink.shape(body,Vector3.ZERO,Vector3.ONE*.19,color,"gem"))
	if boss:
		for i in 7:
			var a:=i*TAU/7.
			ink.shape(head,Vector3(.175*sin(a),.265,.167*cos(a)),Vector3(.107,.217,.11),"ffbf57","roof")
			ink.shape(head,Vector3(.175*sin(a),.37,.167*cos(a)),Vector3.ONE*.038,"37eed1","gem")
	ink.combine(head,"face"+color)
	ink.combine(chest,"chest"+color)
	var tag := Label3D.new()
	head.add_child(tag)
	tag.text = "★ BoyIsGamer" if boss else "#%d"%id
	tag.pixel_size = .0019
	tag.position.y = .46 if boss else .34
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	return {"root":body,"tag":tag,"chest":chest,"head":head,"palms":palms,"arms":arms,"elbows":elbows,"boss":boss,"new":true}

func vehicle(parent: Node3D, team: bool, model_id:=0) -> Node3D:
	var car := Node3D.new()
	parent.add_child(car)
	var paint: String = "11687c" if team else "9e343e"
	ink.shape(car, Vector3(0,.52,0),Vector3(1.7,.63,2.95),paint)
	ink.shape(car, Vector3(0,.86,0),Vector3(1.63,.18,2.87),"262034")
	for side in [-1,1]:
		ink.shape(car,Vector3(side*.6,.68,-1.49),Vector3(.34,.19,.09),"fff6ac")
		ink.shape(car,Vector3(side*.6,.68,1.49),Vector3(.32,.14,.08),"ff6162")
		for end in [-1,1]:
			ink.shape(car,Vector3(side*.83,.32,end*.98),Vector3(.62,.19,.62),"0e0b15","pole").rotation.z=PI/2
	# Recessed grille, wheel hubs, mirrors and bumpers are baked into the car.
	for k in range(-3,4):
		ink.shape(car,Vector3(.09*k,.57,-1.49),Vector3(.057,.2,.08),"151929")
	for side in [-1,1]:
		ink.shape(car,Vector3(side*.94,.98,-.49),Vector3(.21,.124,.19),paint,"gem")
		ink.shape(car,Vector3(0,.348,side*1.48),Vector3(1.71,.12,.135),"455270")
		ink.shape(car,Vector3(side*.86,.55,0),Vector3(.04,.087,1.26),"ffbf57")
		for end in [-1,1]:
			ink.shape(car,Vector3(side*.935,.32,end*.98),Vector3(.35,.035,.35),"545a71","pole").rotation.z=PI/2
			ink.shape(car,Vector3(side*.957,.32,end*.98),Vector3(.18,.033,.18),paint,"pole").rotation.z=PI/2
	match model_id:
		1:
			ink.shape(car,Vector3(0,1.08,1.29),Vector3(1.95,.11,.44),paint)
			car.scale=Vector3(1.05,.82,1.15)
		2:
			ink.shape(car,Vector3(0,1.06,1.54),Vector3(.66,.65,.25),"172232","gem")
			car.scale.y=1.16
		3:
			ink.shape(car,Vector3(0,1.39,.73),Vector3(1.68,1.21,1.6),paint)
		4:
			ink.shape(car,Vector3(0,1.41,.7),Vector3(.17,1.8,.17),"ffbf57").rotation.x=.74
		5:
			for s in [-1,1]: ink.shape(car,Vector3(s*.97,.44,0),Vector3(.48,.52,3.55),"ffbf57","gem")
	ink.combine(car,"car"+paint+str(model_id))
	return car

func drop(id: int):
	voice.drop(id)
	actors[id].root.queue_free()
	actors.erase(id)

func update(room, zone: int, local: Vector3, dt: float):
	if not room.guest and actors.is_empty(): return
	# During physics catch-up interpolate visible avatars only once per rendered frame.
	var frame := Engine.get_process_frames()
	if room.guest and frame==last_frame and Engine.is_in_physics_frame():
		deferred_dt += dt
		return
	last_frame = frame
	dt += deferred_dt
	deferred_dt = 0.0
	var seen := {}
	for row in room.team:
		var id := int(row[0])
		if id == room.guest or int(row[1])!=zone or row[3].size()!=10: continue
		var p = row[2]
		var q = row[3]
		seen[id] = true
		if actors.has(id) and actors[id].boss!=row[4]: drop(id)
		if not actors.has(id): actors[id] = model(id,row[4])
		var a = actors[id]
		var talking:bool=voice.voices.has(id)
		if a.get("talking",false)!=talking:
			a.talking=talking
			a.tag.modulate=Color("37eed1") if talking else Color.WHITE
			a.tag.text=("◖  " if talking else "")+("★ BoyIsGamer" if a.boss else "#%d"%id)+("  ◗" if talking else "")
		var phantom:=int(row[15]) if row.size()>15 else -1
		var convoy:=int(row[16]) if row.size()>16 else -1
		if phantom!=a.get("phantom",-1) or convoy!=a.get("team",-1):
			if a.has("passenger"):
				a.passenger.free()
				a.erase("passenger")
			if phantom>=0 or convoy>=0:
				var beacon:=Node3D.new()
				a.root.add_child(beacon)
				a.passenger=beacon
				var tint:=("ffbf57" if convoy==0 else "37eed1") if convoy>=0 else "ff6162"
				if phantom>=0:
					ink.shape(beacon,Vector3(.63,1.31,0),Vector3(.46,.93,.43),"2d2347","roof")
					ink.shape(beacon,Vector3(.63,1.75,0),Vector3(.37,.41,.38),"ccc1da","gem")
					for s in [-1,1]: ink.shape(beacon,Vector3(.63+s*.07,1.76,-.17),Vector3(.052,.031,.034),tint)
				for i in range(phantom+1 if phantom>=0 else 1):
					ink.shape(beacon,Vector3((i-phantom*.5)*.3,2.55,0),Vector3(.14,.28,.14),tint)
			a.phantom=phantom
			a.team=convoy
		if a.has("passenger"): a.passenger.rotation.y=row[9]
		var cap:=int(row[11]) if row.size()>11 else 0
		if cap!=a.get("hat_id",0):
			if a.has("hat"): a.hat.free()
			a.hat=preload("res://scripts/wardrobe.gd").make(ink,a.head,cap)
			if cap: ink.combine(a.hat,"hat"+str(cap))
			a.hat_id=cap
		var driving: bool = zone==36 and int(row[6])==0 and room.seat!=id and (row.size()<14 or not row[13])
		var coop := int(row[10])==1
		var spec:=int(row[12]) if row.size()>=13 else 0
		if driving and (not a.has("car") or a.coop!=coop or a.spec!=spec):
			if a.has("car"): a.car.free()
			a.car = vehicle(a.root,coop,spec)
			a.spec=spec
			a.coop = coop
		if a.has("car"):
			a.car.visible = driving
			if driving: a.car.rotation.y=lerp_angle(a.car.rotation.y,row[9],1-exp(-14*dt))
		var f := 1.0 if a.new else 1.0-exp(-16*dt)
		a.new = false
		var at := Vector3(p[0],p[1],p[2])
		var near := at-local
		if zone==36 and int(row[6])>0:
			at+=Vector3.RIGHT.rotated(Vector3.UP,row[9])*.82
		elif driving and near.length()<1.85:
			# Keep the driver's view forward clear when everyone spawns in the garage.
			var slot := (id-1)%30
			at = local+Vector3((slot%10-4.5)*2.1,0,3.8+floori(slot/10.0)*3.3).rotated(Vector3.UP,row[9])
		elif near.length()<.86:
			var angle := TAU*(id%30)/30
			at = local+Vector3(sin(angle),0,-cos(angle))*(1.3+.38*(id%3))
		if not a.root.position.is_equal_approx(at):
			a.root.position = a.root.position.lerp(at,f)
		# A stationary pose stays attached to its moving root without re-solving both arms.
		if a.has("pose") and a.pose==q and a.giant==row[5]:
			a.settle+=dt
			if a.settle>.5: continue
		else:
			a.pose=q
			a.settle=0.0
			a.giant=row[5]
		a.head.position = a.head.position.lerp(Vector3(q[0],q[1],q[2]),f)
		a.head.rotation.y = lerp_angle(a.head.rotation.y,q[9],f)
		a.chest.rotation.y = a.head.rotation.y
		var lift_diff:=clampf(float(q[4])-float(q[7]),-.9,.9)
		a.chest.rotation.z=lerpf(a.chest.rotation.z,-.12*lift_diff,f)
		a.head.rotation.z=lerpf(a.head.rotation.z,-.045*lift_diff,f)
		a.chest.position = a.head.position-Vector3.UP*.38
		a.root.scale = Vector3.ONE*(1.7 if row[5] else 1.0)
		for hand in 2:
			var k := 3+hand*3
			var palm = a.palms[hand]
			palm.position = palm.position.lerp(Vector3(q[k],q[k+1],q[k+2]),f)
			palm.rotation.y=a.head.rotation.y
			var shoulder: Vector3 = a.chest.position+Vector3(.27*(hand*2-1),.1,0).rotated(Vector3.UP,a.head.rotation.y)
			var arm = a.arms[hand]
			var bend:=maxf(0,.28-.22*palm.position.distance_to(shoulder))
			var elbow: Vector3=(palm.position+shoulder)*.5+Vector3(.4*(hand*2-1),-1,.35).rotated(Vector3.UP,a.head.rotation.y)*bend
			segment(arm,shoulder,elbow,.178)
			segment(a.elbows[hand],elbow,palm.position,.15)
	for id in actors.keys():
		if not seen.has(id): drop(id)

func receive(id: int, pcm: PackedByteArray):
	if actors.has(id): voice.receive(id,pcm,actors[id].head)

func segment(node: Node3D,x: Vector3,y: Vector3,r: float):
	var v:=y-x
	node.position=(x+y)*.5
	if v.length()>.004:
		node.basis=Basis(Quaternion(Vector3.UP,v.normalized())).scaled_local(Vector3(r,v.length()+.085,r))
