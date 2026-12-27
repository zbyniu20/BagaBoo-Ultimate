extends RefCounted
# Per-hand optical input adapter. The live joint buffer never enters the
# save file or the room protocol. Invalid tips cannot cause a press.
const VALID=XRHandTracker.HAND_JOINT_FLAG_POSITION_VALID
const TRACKED=XRHandTracker.HAND_JOINT_FLAG_POSITION_TRACKED
const TIPS=[5,10,15,20,25]
const PALM=XRHandTracker.HAND_JOINT_PALM
const WRIST=XRHandTracker.HAND_JOINT_WRIST
var side:int
var tracker:XRHandTracker
var refresh:=0.
var transform:=Transform3D.IDENTITY
var global_transform:=Transform3D.IDENTITY
var position:Vector3:
	get: return transform.origin
var basis:Basis:
	get: return transform.basis
var global_position:Vector3:
	get: return global_transform.origin
var points:=PackedVector3Array()
var flags:=PackedInt32Array()
var grip:=0.
var trigger:=0.
var button:=0
var candidate:=0
var stable:=0.
var ready:=false
var axis:=Vector2.ZERO
var origin:=Vector3.ZERO
var optical:=false
var control:=false
var bones:MultiMeshInstance3D
var display:Node3D
var fittings:Array[Transform3D]=[]
var scale:=1.
var count:=0
var grace:=0.
var last:=Vector3.ZERO
var axis_basis:=Basis.IDENTITY

func _init(which:int):
	side=which
	points.resize(26)
	flags.resize(26)

func get_is_active()->bool: return optical and ready
func get_has_tracking_data()->bool: return get_is_active()
func get_vector2(_key)->Vector2: return axis
func get_float(key)->float: return grip if key=="grip" else trigger
func is_button_pressed(key)->bool:
	return (key=="ax_button" and button==1) or (key=="by_button" and button==2) or (key=="primary_click" and button==4)
func trigger_haptic_pulse(_action,_frequency,_amplitude,_duration,_delay): pass

func cancel():
	ready=false
	grip=0.
	trigger=0.
	button=0
	candidate=0
	stable=0.
	axis=Vector2.ZERO
	grace=0.

func clear():
	cancel()
	optical=false
	control=false
	flags.fill(0)
	count=0
	if is_instance_valid(display): restore(display)

func refresh_source(dt:float):
	refresh-=dt
	if refresh>0.: return
	refresh=.5
	tracker=null
	var want:=XRPositionalTracker.TRACKER_HAND_LEFT if side==0 else XRPositionalTracker.TRACKER_HAND_RIGHT
	for t in XRServer.get_trackers(XRServer.TRACKER_HAND).values():
		if t is XRHandTracker and t.hand==want:
			tracker=t
			break

func read(t:XRHandTracker,head:Transform3D,space:Transform3D,dt:float,touch:bool)->bool:
	var previously:=optical
	optical=false
	count=0
	flags.fill(0)
	if not t or not t.has_tracking_data or not head.is_finite() or not space.is_finite() or dt<=0. or not is_finite(dt) or t.hand_tracking_source in [XRHandTracker.HAND_TRACKING_SOURCE_NOT_TRACKED,XRHandTracker.HAND_TRACKING_SOURCE_CONTROLLER]:
		cancel()
		return false
	# A physical Touch device wins over any controller-derived hand poses.
	if touch and t.hand_tracking_source!=XRHandTracker.HAND_TRACKING_SOURCE_UNOBSTRUCTED:
		cancel()
		return false
	var ref:=XRServer.get_reference_frame()
	for j in 26:
		var mask:=t.get_hand_joint_flags(j)
		if (mask&VALID)==0: continue
		var point:=ref*(t.get_hand_joint_transform(j).origin*XRServer.world_scale)
		if not point.is_finite() or point.distance_squared_to(head.origin)>5.5225: continue
		points[j]=point
		flags[j]=mask
		count+=1
	for j in [PALM,WRIST,7,12,22]:
		if not flags[j] or (j in [PALM,WRIST] and (flags[j]&TRACKED)==0):
			cancel()
			return false
	var forward:=points[12]-points[WRIST]
	var across:Vector3=(points[22]-points[7])*(1. if side else -1.)
	if forward.length()<.025 or forward.length()>.21 or across.length()<.021 or across.length()>.16 or points[0].distance_to(points[1])>.16:
		cancel()
		return false
	var z:Vector3=-forward.normalized()
	var y:=z.cross(across).normalized()
	if y.length_squared()<.9:
		cancel()
		return false
	var b:=Basis(y.cross(z),y,z)
	if not previously or dt>.18 or last.distance_to(points[0])>.27:
		cancel()
		transform=Transform3D(b,points[0])
	else:
		transform=transform.interpolate_with(Transform3D(b,points[0]),1.-exp(-dt*65.))
	last=points[0]
	global_transform=space*transform
	optical=true
	scale=clampf(across.length()/.058,.68,1.42)
	interpret(head,minf(dt,.05))
	return true

func tip(j:int)->bool:
	return (flags[j]&TRACKED)!=0 and points[j].distance_squared_to(points[0])<.055

func curl(i:int)->float:
	var j:int=TIPS[i]
	if not tip(j) or flags[j-3]==0: return 0.
	var span:float=points[j].distance_to(points[1])/scale
	return 1.-smoothstep(.068,.135,span)

func interpret(head:Transform3D,dt:float):
	var curled:float=(curl(2)+curl(3)+curl(4))/3.
	var nearest:=0
	var best:=.025*scale
	if tip(5) and curled<.72:
		if button and tip(TIPS[button]) and points[5].distance_to(points[TIPS[button]])<.037*scale:
			nearest=button
		else:
			for i in range(1,5):
				if not tip(TIPS[i]): continue
				var d:=points[5].distance_to(points[TIPS[i]])
				if d<best:
					best=d
					nearest=i
	if not ready:
		grace=grace+dt if nearest==0 and curled<.30 and tip(5) and tip(10) and tip(15) and tip(20) and tip(25) else 0.
		ready=grace>=.14
		return
	grip=smoothstep(.22,.82,curled) if nearest==0 and tip(15) and tip(20) and tip(25) else 0.
	if nearest!=candidate:
		candidate=nearest
		stable=0.
	stable+=dt
	if button and button!=nearest:
		button=0
		axis=Vector2.ZERO
	if candidate and not button and stable>=.055:
		button=candidate
		origin=position
		axis_basis=Basis(Vector3.UP,head.basis.get_euler().y)
	trigger=1. if button==1 else 0.
	if button==3:
		var delta:Vector3=axis_basis.inverse()*(position-origin)
		var vertical:float=-delta.z if side==0 else delta.y
		var raw:=Vector2(delta.x,vertical)
		axis=raw.normalized()*clampf((raw.length()-.018)/.084,0.,1.)
	else: axis=Vector2.ZERO

# Four thumb bones and five rays per finger, one instanced draw per hand.
# Include the wrist and knuckles even when a distal joint is lost.
static func mount(parent:Node3D)->MultiMeshInstance3D:
	var node:=MultiMeshInstance3D.new()
	node.name="FingerJoints66"
	var m:=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.use_colors=true
	var link:=SphereMesh.new()
	link.radial_segments=6
	link.rings=2
	m.mesh=link
	m.instance_count=24
	m.visible_instance_count=0
	m.custom_aabb=AABB(Vector3(-.32,-.32,-.32),Vector3.ONE*.64)
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.roughness=.85
	mat.emission_enabled=true
	mat.emission=Color("202644")
	node.multimesh=m
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node

func articulated(node:MultiMeshInstance3D):
	var mm:=node.multimesh
	var k:=0
	var inverse:=transform.affine_inverse()
	for digit in 5:
		var first:int=2 if digit==0 else 6+(digit-1)*5
		var start:=WRIST
		for j in range(first,TIPS[digit]+1):
			if not flags[start] or not flags[j]: break
			var a:Vector3=inverse*points[start]
			var b:Vector3=inverse*points[j]
			var length:=a.distance_to(b)
			if length<.001 or length>.116 or b.length()>.24: break
			var radius:float=(.023 if j==TIPS[digit] else .028 if digit!=0 else .031)*scale
			var rot:=Basis(Quaternion(Vector3.UP,(b-a).normalized()))
			mm.set_instance_transform(k,Transform3D(rot.scaled_local(Vector3(radius,length+.012*scale,radius)),(a+b)*.5))
			mm.set_instance_color(k,Color("53dad3") if j==TIPS[digit] and button and digit in [0,button] else Color("f6bb85") if j==TIPS[digit] else Color("736a97"))
			start=j
			k+=1
	mm.visible_instance_count=k

func restore(palm:Node3D):
	if not is_instance_valid(bones) or not bones.visible: return
	bones.hide()
	for i in range(1,5): palm.get_child(i).show()
	for i in range(5,fittings.size()): palm.get_child(i).transform=fittings[i]
	palm.get_child(0).scale=Vector3(.144,.099,.156)

func draw(palm:Node3D,valid:bool):
	if not valid or not optical:
		restore(palm)
		return
	if not is_instance_valid(bones):
		display=palm
		for child in palm.get_children(): fittings.append(child.transform)
		bones=mount(palm)
		for i in range(1,5): palm.get_child(i).hide()
	if not bones.visible:
		for i in range(1,5): palm.get_child(i).hide()
		bones.show()
	palm.get_child(0).scale=Vector3(.096,.048,.087)*scale
	var trim:=clampf(scale,.82,1.18)*.65
	for i in range(5,fittings.size()):
		var fit:=fittings[i]
		fit.origin=fit.origin*trim+Vector3.BACK*.02
		fit.basis=fit.basis.scaled(Vector3.ONE*trim)
		palm.get_child(i).transform=fit
	articulated(bones)
