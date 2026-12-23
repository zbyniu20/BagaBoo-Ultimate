extends Node3D
const COATS := ["422558","a53141","207e68","42508e","553545","171630"]
var actors := {}
var ink
var voice
var focus := -1

func model(id: int, boss: bool) -> Dictionary:
	var body := Node3D.new()
	add_child(body)
	var color: String = "ffb844" if boss else COATS[id%6]
	var chest = ink.shape(body,Vector3.ZERO,Vector3(.65,.62,.48),color,"gem")
	ink.shape(chest,Vector3(0,0,-.4),Vector3(.67,.75,.22),"968384","gem")
	var head := Node3D.new()
	body.add_child(head)
	ink.shape(head,Vector3.ZERO,Vector3(.46,.51,.44),color,"gem")
	ink.shape(head,Vector3(0,-.035,-.173),Vector3(.382,.233,.196),"b3a5a1","gem")
	ink.shape(head,Vector3(0,-.114,-.244),Vector3(.274,.166,.14),"796876","gem")
	var palms := []
	var arms := []
	for side in [-1,1]:
		ink.shape(head,Vector3(side*.081,0,-.258),Vector3(.075,.079,.047),"130f23","gem")
		ink.shape(head,Vector3(side*.077,.017,-.281),Vector3.ONE*.015,"fff6ac","gem")
		ink.shape(head,Vector3(side*.035,-.09,-.309),Vector3(.029,.019,.016),"160e18","gem")
		palms.append(ink.shape(body,Vector3.ZERO,Vector3(.18,.15,.19),color,"gem"))
		arms.append(ink.shape(body,Vector3.ZERO,Vector3.ONE*.19,color,"gem"))
	var tag := Label3D.new()
	head.add_child(tag)
	tag.text = "★ BoyIsGamer" if boss else "#%d"%id
	tag.pixel_size = .0019
	tag.position.y = .34
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	return {"root":body,"chest":chest,"head":head,"palms":palms,"arms":arms,"boss":boss,"new":true}

func drop(id: int):
	voice.drop(id)
	actors[id].root.queue_free()
	actors.erase(id)

func update(room, zone: int, local: Vector3, dt: float):
	if not room.guest and actors.is_empty(): return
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
		var f := 1.0 if a.new else 1.0-exp(-16*dt)
		a.new = false
		var at := Vector3(p[0],p[1],p[2])
		var near := at-local
		if near.length()<.86:
			var angle := TAU*(id%30)/30
			at = local+Vector3(sin(angle),0,-cos(angle))*(1.3+.38*(id%3))
		a.root.position = a.root.position.lerp(at,f)
		a.head.position = a.head.position.lerp(Vector3(q[0],q[1],q[2]),f)
		a.head.rotation.y = lerp_angle(a.head.rotation.y,q[9],f)
		a.chest.rotation.y = a.head.rotation.y
		a.chest.position = a.head.position-Vector3.UP*.38
		a.root.scale = Vector3.ONE*(1.7 if row[5] else 1.0)
		for hand in 2:
			var k := 3+hand*3
			var palm = a.palms[hand]
			palm.position = palm.position.lerp(Vector3(q[k],q[k+1],q[k+2]),f)
			var shoulder: Vector3 = a.chest.position+Vector3(.27*(hand*2-1),.1,0).rotated(Vector3.UP,a.head.rotation.y)
			var arm = a.arms[hand]
			arm.position = (palm.position+shoulder)*.5
			var diff: Vector3 = palm.position-shoulder
			if diff.length()>.005:
				arm.basis = Basis(Quaternion(Vector3.UP,diff.normalized())).scaled_local(Vector3(.19,diff.length()+.07,.19))
	for id in actors.keys():
		if not seen.has(id): drop(id)

func receive(id: int, pcm: PackedByteArray):
	if actors.has(id): voice.receive(id,pcm,actors[id].head)
