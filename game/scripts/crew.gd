extends Node3D
const COATS:=["a265bd","cc343e","46a18a","578bd3","b55b79","a34a2b"]
const COPPER:=5
const Gorilla=preload("res://assets/gorilla.glb")
const Distant=preload("res://assets/operator_lite.glb")
const Silhouette=preload("res://assets/operator_far.glb")
var silhouettes:={}
var distant_parts:={}
var close_parts:={}
const Atelier=preload("res://scripts/atelier.gd")
var local_style:=0
const Fur=preload("res://scripts/coat.gdshader")
var actors := {}
var ink
var voice
var last_frame := -1
var deferred_dt := 0.0
var coats:={}

func material(color:String,trim:=0,custom:=false)->ShaderMaterial:
	var key:=color+str(trim)+str(custom)
	if not coats.has(key):
		var mat:=ShaderMaterial.new()
		mat.shader=Fur
		mat.set_shader_parameter("fibres",preload("res://assets/fibres64.png"))
		var ratio:=Color(color)/Color(COATS[COPPER])
		mat.set_shader_parameter("dye",Vector3(ratio.r,ratio.g,ratio.b))
		mat.set_shader_parameter("tint",Vector3(Color(color).r,Color(color).g,Color(color).b))
		mat.set_shader_parameter("custom_fur",custom)
		mat.set_shader_parameter("kit",trim)
		if coats.size()>=160: coats.clear()
		coats[key]=mat
	return coats[key]

func dress(a:Dictionary,code:int):
	if code<0 or code>=Atelier.LIMIT: code=0
	if a.get("look",-1)==code: return
	var parts=Atelier.unpack(code)
	var previous=Atelier.unpack(a.get("look",0))
	a.look=code
	if not a.has("extras"): a.extras={}
	var copper:String=Atelier.COLORS[parts[1]] if parts[1] else tone(a.id,a.boss)
	var trim:int=parts[7]
	# A watch replaces the original cuff. The radio headset yields to headphones.
	if parts[3]: trim+=8
	if parts[0] in range(21,41): trim+=16
	var skin=material(copper,trim,parts[1]>1)
	for part in a.parts: part.material_override=skin
	face_voice(a)
	if parts[6]:
		var color:String=preload("res://scripts/gallery.gd").DYES[parts[6]]
		for hand in a.palms: hand.material_override=ink.paint(color)
	for slot in [0,2,3,4,5]:
		if parts[slot]==previous[slot]: continue
		if a.extras.has(slot):
			a.extras[slot].free()
			a.extras.erase(slot)
		if parts[slot]==0: continue
		if slot==0:
			var hat=Atelier.Hats.make(ink,a.head,parts[0])
			ink.combine(hat,"hat"+str(parts[0]))
			hat.get_child(0).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			a.extras[0]=hat
		else:
			a.extras[slot]=Atelier.mount(ink,a,slot,parts[slot])
			a.extras[slot].visible=not a.get("far",false)


func tone(id:int,boss:bool)->String:
	return "ffb844" if boss else COATS[id%6 if id>0 else COPPER]

# Share existing meshes. Never instance a second visible avatar per player.
func set_distance(a:Dictionary,squared:float):
	var old:int=a.get("detail",0)
	var level:=old
	if squared>=225.: level=2
	elif squared<=25.: level=0
	elif (old==2 and squared<=144.) or (old==0 and squared>=49.): level=1
	if level==old: return
	var parts:Dictionary=[close_parts,distant_parts,silhouettes][level]
	if parts.is_empty():
		var proxy:Node=(Silhouette if level==2 else Distant).instantiate()
		for item in proxy.get_children():
			if item is MeshInstance3D: parts[item.name]=item.mesh
		proxy.free()
	for part in a.parts: part.mesh=parts[part.name]
	a.detail=level
	a.far=level!=0
	for slot in a.get("extras",{}):
		if slot!=0: a.extras[slot].visible=level==0
	face_voice(a)

func face_voice(a:Dictionary):
	# A speaking material is shared per outfit. No recording or extra packets.
	var plain:ShaderMaterial=a.chest.material_override
	if a.get("talking",false) and not a.get("far",false):
		if not plain.has_meta("speaking"):
			var live=plain.duplicate()
			live.set_shader_parameter("speaking",true)
			plain.set_meta("speaking",live)
		a.head.material_override=plain.get_meta("speaking")
	else: a.head.material_override=plain

func model(id:int,boss:bool)->Dictionary:
	var body:=Gorilla.instantiate()
	add_child(body)
	var skin:=material(tone(id,boss))
	var parts:=[]
	for part in body.get_children():
		if part is MeshInstance3D:
			parts.append(part)
			close_parts[part.name]=part.mesh
			part.material_override=skin
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var head:MeshInstance3D=body.get_node("Head")
	var chest:MeshInstance3D=body.get_node("Chest")
	if boss:
		var crown:=Node3D.new()
		head.add_child(crown)
		for j in 7:
			var a:=j*TAU/7.
			ink.shape(crown,Vector3(.158*sin(a),.265,.158*cos(a)),Vector3(.107,.217,.11),"ffbf57","roof")
			ink.shape(crown,Vector3(.158*sin(a),.37,.158*cos(a)),Vector3.ONE*.038,"37eed1","gem")
		ink.combine(crown,"gorilla-crown")
	var tag:=Label3D.new()
	tag.name="Nameplate"
	head.add_child(tag)
	tag.text="★ BoyIsGamer" if boss else "#%d"%id
	tag.pixel_size=.0019
	tag.position.y=.48 if boss else .36
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	return {"id":id,"parts":parts,"root":body,"tag":tag,"chest":chest,"head":head,
		"palms":[body.get_node("HandLeft"),body.get_node("HandRight")],
		"arms":[body.get_node("UpperLeft"),body.get_node("UpperRight")],
		"elbows":[body.get_node("ForearmLeft"),body.get_node("ForearmRight")],
		"boss":boss,"new":true}

# Two links per arm. Keep the actual tracked hand at its target, including
# seated poses and hands above the headset. Bend down, outward and back.
func solve_arm(a:Dictionary,i:int,mirror:=false):
	var palm:Node3D=a.palms[i]
	var side:=float(2*i-1)*(-1. if mirror else 1.)
	var basis:Basis=a.chest.basis
	var shoulder:Vector3=a.chest.position+basis*Vector3(.303*side,.179,.005)
	var span:Vector3=palm.position-shoulder
	var length:=span.length()
	var axis:=span/length if length>.0001 else Vector3.FORWARD
	var pole:=basis*Vector3(.74*side,-1.,.55)
	var bend:=pole-axis*pole.dot(axis)
	if bend.length_squared()<.004: bend=basis.z.cross(axis)*side
	var depth:=clampf(sqrt(maxf(0.,.476*.476-.25*length*length)),.035,.345)
	var elbow:=shoulder+span*.5+bend.normalized()*depth
	link(a.arms[i],shoulder,elbow)
	link(a.elbows[i],elbow,palm.position)
	palm.rotation=Vector3(-clampf(-span.y*.91,0.,1.02),a.chest.rotation.y,0.)

func link(node:Node3D,start:Vector3,end:Vector3):
	var delta:=end-start
	var length:=delta.length()
	node.position=(start+end)*.5
	if length<.0001: return
	var y:=delta/length
	var x:=y.cross(Vector3.BACK if absf(y.z)<.96 else Vector3.RIGHT).normalized()
	node.basis=Basis(x,delta,x.cross(y))

const BodyPose=preload("res://scripts/body_pose.gd")
const MIRROR:=Basis(Vector3.RIGHT,Vector3.UP,Vector3.FORWARD)

func outfit(a:Dictionary):
	if not a.has("pose_solver"): a.pose_solver=BodyPose.new()

# The tracking source may supply full body data, but the operator ends at the waist.
func apply_pose(a:Dictionary,pose,valid:Array,mirror:=false):
	var ref:=MIRROR if mirror else Basis.IDENTITY
	a.chest.transform=Transform3D(ref*pose.chest.basis*ref,ref*pose.chest.origin)
	for i in 2:
		a.arms[i].visible=valid[i]
		a.elbows[i].visible=valid[i]
		if valid[i]:
			link(a.arms[i],ref*pose.shoulders[i],ref*pose.elbows[i])
			link(a.elbows[i],ref*pose.elbows[i],a.palms[i].position)

var local_body:Dictionary={}
func hide_body():
	if not local_body.is_empty():
		local_body.root.hide()
		local_body.pose_solver.reset()

func local_pose(rig,cam,hands:Array,valid:Array,offset:float,dt:float,seated:bool,air:bool,body_enabled:=true,tracking=null):
	if local_body.is_empty():
		local_body=model(0,false)
		outfit(local_body)
		local_body.root.reparent(rig,false)
		local_body.head.hide()
		for hand in local_body.palms: hand.hide()
	var a:=local_body
	dress(a,local_style)
	a.root.show()
	a.root.position=Vector3.DOWN*offset
	var pose=a.pose_solver
	var head:Vector3=cam.position+Vector3.UP*offset
	var tips:=[]
	for i in 2:
		a.palms[i].position=hands[i].position+Vector3.UP*offset
		tips.append(a.palms[i].position)
	if body_enabled: pose.read_source(dt,head)
	elif pose.source: pose.clear_source()
	# Root travel is in world space, limbs are in the player's yaw frame.
	var base:Vector3=rig.global_position
	if a.has("prev_base") and not pose.fresh:
		pose.last+=base-a.prev_base-rig.global_basis.inverse()*(base-a.prev_base)
	a.prev_base=base
	pose.update(head,cam.rotation.y,tips,valid,base,dt,seated,air)
	apply_pose(a,pose,valid)
	a.chest.visible=not seated and cam.position.y+offset>.77
	for i in 2:
		if head.distance_to(pose.shoulders[i])<.255: a.arms[i].hide()
		if valid[i] and tracking and (tracking.ports[i].control or hands[i].has_meta("contact136")):
			# Terminate the forearm at the bracelet instead of burying the
			# tracked palm inside the broad stylised sleeve.
			var wrist:Vector3=tips[i]+hands[i].basis.z*.073
			var to_elbow:Vector3=pose.elbows[i]-wrist
			if to_elbow.length()<.05:
				a.elbows[i].hide()
			else:
				link(a.elbows[i],pose.elbows[i],wrist+to_elbow.normalized()*.018)
				a.elbows[i].basis=a.elbows[i].basis.scaled_local(Vector3(.61,1.,.61))

func vehicle(parent: Node3D, team: bool, model_id:=0,custom:="") -> Node3D:
	if model_id>=12 and model_id<30:
		return preload("res://scripts/fleet81.gd").build(parent,ink,model_id,custom)
	var car := Node3D.new()
	parent.add_child(car)
	var paint: String = "11687c" if team else "9e343e"
	if model_id==8: paint="407ebb"
	if model_id==9: paint="d08444"
	if custom!="": paint=custom
	if model_id==10:
		if custom=="": paint="d95736"
		ink.shape(car,Vector3(0,.63,0),Vector3(.58,.42,1.62),"1c273f")
		ink.shape(car,Vector3(0,.82,-.26),Vector3(.66,.62,.94),paint,"gem")
		ink.shape(car,Vector3(0,.96,.46),Vector3(.5,.14,.81),"302039")
		ink.shape(car,Vector3(0,1.15,-.72),Vector3(.6,.52,.14),"47809b").rotation.x=.39
		ink.shape(car,Vector3(0,.85,-.91),Vector3(.41,.14,.14),"fff6ac")
		ink.shape(car,Vector3(0,1.17,-.53),Vector3(.94,.07,.07),"818996")
		for s in [-1,1]:
			var axle:=Vector3(0,.36,s*.92)
			for r in 3:
				ink.shape(car,axle,Vector3.ONE*([.72,.5,.18][r])+Vector3.UP*[-.46,-.22,.13][r],["151829","606579",paint][r],"pole").rotation.z=PI/2
			ink.shape(car,Vector3(.19*s,.64,-.79),Vector3(.069,.8,.069),"edab56").rotation.x=.34
			ink.shape(car,Vector3(.33*s,.42,.55),Vector3(.12,.12,.98),"777489").rotation.x=-.24
		ink.combine(car,"lynx35"+paint)
		return car
	if model_id==11:
		if custom=="": paint="2bc8b1"
		ink.shape(car,Vector3(0,.38,.28),Vector3(1.71,.56,2.1),paint)
		ink.shape(car,Vector3(0,.46,-.73),Vector3(1.75,.59,1.94),paint,"gem")
		ink.shape(car,Vector3(0,.67,.42),Vector3(1.41,.2,1.39),"203251")
		ink.shape(car,Vector3(0,1.,-.37),Vector3(1.46,.54,.11),"6394aa").rotation.x=.32
		for s in [-1,1]:
			ink.shape(car,Vector3(.43*s,.86,.61),Vector3(.48,.52,.43),"fff0bc")
			ink.shape(car,Vector3(.42*s,.49,1.47),Vector3(.42,.91,.32),"242c45")
			ink.shape(car,Vector3(.83*s,.66,.29),Vector3(.12,.14,2.22),"ffbf57")
			ink.shape(car,Vector3(.45*s,.68,-.96),Vector3(.11,.12,1.42),"ffbf57").rotation.y=.57*s
		ink.combine(car,"manta35"+paint)
		return car
	if model_id in [6,7]:
		var bike:=model_id==6
		ink.shape(car,Vector3(0,.52,0),Vector3(.49 if bike else 1.65,.32,1.68 if bike else 2.64),paint)
		ink.shape(car,Vector3(0,.78,.26),Vector3(.4 if bike else 1.21,.19,1.1),"191729")
		for side in [-1,1]:
			if bike:
				ink.shape(car,Vector3(0,.34,side*.84),Vector3(.65,.2,.65),"181421","pole").rotation.z=PI/2
				ink.shape(car,Vector3(0,.34,side*.84),Vector3(.38,.23,.38),"ffbf57","pole").rotation.z=PI/2
				ink.shape(car,Vector3(.18*side,.7,-.73),Vector3(.055,.81,.062),"a4e7e0").rotation.x=.29
			else:
				ink.shape(car,Vector3(side*.82,.29,0),Vector3(.33,.44,2.79),"37eed1")
				ink.shape(car,Vector3(side*.43,1.0,1.06),Vector3(.08,1.12,.11),"ffbf57")
		if not bike:
			for n in 12:
				var a:=TAU*n/12
				ink.shape(car,Vector3(.47*sin(a),1.21+.47*cos(a),1.11),Vector3(.26,.061,.07),"c57947").rotation.z=-a
			ink.shape(car,Vector3(0,1.21,1.11),Vector3(.79,.13,.06),"a4e7e0").rotation.z=.73
		ink.shape(car,Vector3(0,1.06,-.66),Vector3(.83,.065,.09),"31394c")
		ink.shape(car,Vector3(0,.81,-.96),Vector3(.25,.22,.21),"fff6ac","gem")
		ink.combine(car,"skiff"+paint+str(model_id))
		return car
	preload("res://scripts/fleet65.gd").mount(car,model_id if model_id in [0,1,2,3,4,5,8,9] else 0,paint)
	return car

func gesture(a:Dictionary,q:Array):
	# Derive gestures from replicated hands. No biometric payload or chat text.
	var left:bool=q[4]>q[1]+.06
	var right:bool=q[7]>q[1]+.06
	var close:bool=absf(q[3]-q[6])<.17 and absf(q[4]-q[7])<.17 and absf(q[5]-q[8])<.18 and q[4]>q[1]-.43
	var sign:="★" if left and right else ("♥" if close else ("↗" if right else ("↖" if left else "")))
	var talking:bool=a.get("talking",false)
	var label:String=("◖  " if talking else "")+("★ BoyIsGamer" if a.boss else "#%d"%int(a.id))+("  ◗" if talking else "")
	a.tag.text=sign+"  "+label if sign!="" else label
	if a.get("sign",-1) in range(10): a.tag.text+="  "+preload("res://scripts/phrases.gd").t(a.sign)
	if left or right:
		var hand:Node3D=a.palms[1 if right else 0]
		hand.rotation.x=1.2
		hand.rotation.z=clampf(float(q[6] if right else q[3]),-.92,.92)
	if close: a.head.rotation.z=.11

func drop(id: int):
	voice.drop(id)
	actors[id].root.queue_free()
	actors.erase(id)

func update(room, zone: int, local: Vector3, dt: float, spatial:=false):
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
		if room.hidden.has(id): continue
		var q = row[3]
		seen[id] = true
		if actors.has(id) and actors[id].boss!=row[4]: drop(id)
		if not actors.has(id): actors[id] = model(id,row[4])
		var a = actors[id]
		var code:=int(row[17]) if row.size()>17 and not room.quiet and not voice.muted.get(id,false) else -1
		if code!=a.get("sign",-1):
			a.sign=code
			a.settle=0.
		var in_bubble:bool=room.personal and Vector3(p[0],p[1],p[2]).distance_squared_to(local)<.65
		if in_bubble: a.root.hide()
		elif a.get("in_bubble",false): a.root.show()
		a.in_bubble=in_bubble
		var talking:bool=not in_bubble and not room.quiet and not voice.muted.get(id,false) and (voice.voices.has(id) or room.remote_speakers.has(id))
		if a.get("talking",false)!=talking:
			a.talking=talking
			face_voice(a)
			a.tag.modulate=Color("37eed1") if talking else Color.WHITE
			a.settle=0.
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
		dress(a,int(row[11]) if row.size()>11 else 0)
		var driving: bool = zone==36 and int(row[6])==0 and room.seat!=id and (row.size()<14 or not row[13])
		var coop := int(row[10])==1
		var spec:=int(row[12]) if row.size()>=13 else 0
		var paint81:=clampi(row[18],0,4) if row.size()==19 and row[18] is int else 0
		if driving and (not a.has("car") or a.coop!=coop or a.spec!=spec or a.get("paint81",0)!=paint81):
			if a.has("car"): a.car.free()
			a.paint81=paint81
			a.car = vehicle(a.root,coop,spec,preload("res://scripts/blocks34.gd").PAINT[paint81])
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
		elif not spatial and near.length()<.86:
			var angle := TAU*(id%30)/30
			at = local+Vector3(sin(angle),0,-cos(angle))*(1.3+.38*(id%3))
		if not a.root.position.is_equal_approx(at):
			a.root.position = a.root.position.lerp(at,f)
		# Check distance even when the sender is stationary and the viewer moves.
		set_distance(a,near.length_squared()/(2.89 if row[5] else 1.))
		# A stationary pose stays attached to its moving root without re-solving both arms.
		if a.has("pose") and a.pose==q and a.giant==row[5] and a.get("stationary_at",Vector3.INF).distance_to(at)<.015 and a.get("sat",false)==driving:
			a.settle+=dt
			if a.settle>.5: continue
		else:
			a.pose=q
			a.stationary_at=at
			a.sat=driving
			a.settle=0.0
			a.giant=row[5]
		a.head.position = a.head.position.lerp(Vector3(q[0],q[1],q[2]),f)
		a.head.rotation.y = lerp_angle(a.head.rotation.y,q[9],f)
		a.chest.rotation.y = a.head.rotation.y
		var lift_diff:=clampf(float(q[4])-float(q[7]),-.9,.9)
		a.chest.rotation.z=lerpf(a.chest.rotation.z,-.12*lift_diff,f)
		a.head.rotation.z=lerpf(a.head.rotation.z,-.045*lift_diff,f)
		a.chest.position = a.head.position+a.chest.basis*Vector3(0,-.516,.02)
		a.root.scale = Vector3.ONE*(1.7 if row[5] else 1.0)
		for hand in 2:
			var k := 3+hand*3
			var palm = a.palms[hand]
			palm.position = palm.position.lerp(Vector3(q[k],q[k+1],q[k+2]),f)
			if near.length_squared()>144.: solve_arm(a,hand)
		if near.length_squared()<=144.:
			# Keep the tracked palms and head at display rate. Stagger costly
			# seated torso updates only in a crowded convoy.
			if driving and room.team.size()>12 and a.has("pose_solver") and (frame+id)%2:
				a.debt89=a.get("debt89",0.)+dt
				continue
			var torso_dt=dt+a.get("debt89",0.)
			a.debt89=0.
			outfit(a)
			var pose=a.pose_solver
			pose.update(a.head.position,a.head.rotation.y,[a.palms[0].position,a.palms[1].position],[true,true],a.root.position,torso_dt,driving,zone!=36 and at.y>.25)
			apply_pose(a,pose,[true,true])
		elif a.has("pose_solver"):
			a.pose_solver.reset()
		gesture(a,q)
	for id in actors.keys():
		if not seen.has(id): drop(id)

func receive(id: int, pcm: PackedByteArray):
	if actors.has(id): voice.receive(id,pcm,actors[id].head)

# Two 5-finger instance batches per nearby avatar. No individual joint positions leave the headset.
func flex80(actor,curls,distance):
	var previous=actor.get("flex89",-2)
	var state=-1 if distance>16 else curls
	if previous==state: return
	actor.flex89=state
	if distance>16:
		if actor.has("fingers80"):
			for node in actor.fingers80: node.hide()
		return
	if not actor.has("fingers80"):
		actor.fingers80=[]
		for palm in actor.palms:
			var node=MultiMeshInstance3D.new()
			palm.add_child(node)
			var m=MultiMesh.new()
			m.transform_format=MultiMesh.TRANSFORM_3D
			m.mesh=BoxMesh.new()
			m.instance_count=5
			node.multimesh=m
			node.cast_shadow=0
			node.material_override=ink.paint("edb486")
			actor.fingers80.append(node)
	for hand in 2:
		var node=actor.fingers80[hand]
		node.show()
		for i in 5:
			var f=(curls>>(hand*10+2*i))&3
			var b=Basis(Vector3.RIGHT,-.49*f)
			var p=Vector3((i-2)*.034,0,-.076)+b*Vector3(0,0,-.044)
			node.multimesh.set_instance_transform(i,Transform3D(b*Basis.from_scale(Vector3(.028,.032,.091)),p))
