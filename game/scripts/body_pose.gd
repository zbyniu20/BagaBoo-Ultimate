extends RefCounted

# Cosmetic only. Never feed an inferred joint into camera motion, game input,
# collision, scoring or the network. All joints use calibrated avatar space.
const JOINTS:=[XRBodyTracker.JOINT_CHEST,XRBodyTracker.JOINT_HIPS,XRBodyTracker.JOINT_LEFT_UPPER_ARM,XRBodyTracker.JOINT_RIGHT_UPPER_ARM,
	XRBodyTracker.JOINT_LEFT_LOWER_ARM,XRBodyTracker.JOINT_RIGHT_LOWER_ARM,XRBodyTracker.JOINT_LEFT_LOWER_LEG,XRBodyTracker.JOINT_RIGHT_LOWER_LEG,
	XRBodyTracker.JOINT_LEFT_FOOT,XRBodyTracker.JOINT_RIGHT_FOOT,
	XRBodyTracker.JOINT_LEFT_UPPER_LEG,XRBodyTracker.JOINT_RIGHT_UPPER_LEG,
	XRBodyTracker.JOINT_LEFT_TOES,XRBodyTracker.JOINT_RIGHT_TOES,
	XRBodyTracker.JOINT_LEFT_HEEL,XRBodyTracker.JOINT_RIGHT_HEEL,
	XRBodyTracker.JOINT_SPINE,XRBodyTracker.JOINT_UPPER_CHEST,XRBodyTracker.JOINT_NECK,
	XRBodyTracker.JOINT_LEFT_SHOULDER,XRBodyTracker.JOINT_RIGHT_SHOULDER,
	XRBodyTracker.JOINT_LEFT_SCAPULA,XRBodyTracker.JOINT_RIGHT_SCAPULA,
	XRBodyTracker.JOINT_LOWER_CHEST,XRBodyTracker.JOINT_LEFT_MIDDLE_FOOT,XRBodyTracker.JOINT_RIGHT_MIDDLE_FOOT]
var quality:="IK"
var inferred:={}
var balance:=Vector3.ZERO
var roll_support:=0.
var legs_seen:=false
var full_weight:=0.
var source:XRBodyTracker
var refresh:=0.
var joints:={}
var arm:=[.476,.476]
var recovery:=[1.,1.]
var recovering136=[false,false]
var observed:=[false,false]
var facing:=0.
var last:=Vector3.ZERO
var speed:=Vector3.ZERO
var phase:=0.
var fresh:=true
var chest:=Transform3D.IDENTITY
var hips:=Transform3D.IDENTITY
var shoulders:=[Vector3.ZERO,Vector3.ZERO]
var elbows:=[Vector3.ZERO,Vector3.ZERO]
var thighs:=[Vector3.ZERO,Vector3.ZERO]
var knees:=[Vector3.ZERO,Vector3.ZERO]
var feet:=[Vector3.ZERO,Vector3.ZERO]

func reset():
	fresh=true
	balance=Vector3.ZERO
	roll_support=0.
	full_weight=0.
	clear_source()
	observed.fill(false)
	recovery.fill(1.)
	phase=0.
	speed=Vector3.ZERO
	joints.clear()
	source=null
	refresh=0.

func clear_source():
	source=null
	joints.clear()
	inferred.clear()
	quality="IK"
	legs_seen=false
	refresh=0.

func read_source(dt:float,head:Vector3):
	refresh-=dt
	if refresh<=0.:
		refresh=1.
		source=null
		for candidate in XRServer.get_trackers(XRServer.TRACKER_BODY).values():
			if candidate is XRBodyTracker and candidate.has_tracking_data:
				source=candidate
				break
	read_joints(source,head)

func read_joints(tracker:XRBodyTracker,head:Vector3):
	joints.clear()
	inferred.clear()
	quality="IK"
	legs_seen=false
	if not tracker or not tracker.has_tracking_data: return
	var required:=XRBodyTracker.JOINT_FLAG_POSITION_VALID | XRBodyTracker.JOINT_FLAG_POSITION_TRACKED
	if not tracker.get_joint_flags(XRBodyTracker.JOINT_HEAD)&XRBodyTracker.JOINT_FLAG_POSITION_VALID: return
	var base:=tracker.get_joint_transform(XRBodyTracker.JOINT_HEAD).origin
	if not base.is_finite(): return
	var ref:=XRServer.get_reference_frame().basis
	for j in JOINTS:
		var flags:=tracker.get_joint_flags(j)
		if (flags&XRBodyTracker.JOINT_FLAG_POSITION_VALID)==0: continue
		var point:=ref*(tracker.get_joint_transform(j).origin-base)*XRServer.world_scale
		if not point.is_finite() or point.length_squared()<.005625 or point.length_squared()>6.: continue
		joints[j]=head+point
		if (flags&required)!=required: inferred[j]=true
	legs_seen=joints.has(JOINTS[6]) and joints.has(JOINTS[7]) and joints.has(JOINTS[8]) and joints.has(JOINTS[9])
	if not joints.is_empty(): quality=("XR FULL" if legs_seen else "XR UPPER")+"   %d/%d  ~%d"%[joints.size(),JOINTS.size(),inferred.size()]

func hint(id:int,fallback:Vector3,limit:float)->Vector3:
	if not joints.has(id): return fallback
	return fallback+(joints[id]-fallback).limit_length(limit)*(.65 if inferred.has(id) else 1.)

# A bend plane with a stable alternate axis for straight or folded limbs.
static func joint(a:Vector3,b:Vector3,pole:Vector3,length:float)->Vector3:
	var d:=b-a
	var axis:=d.normalized() if d.length_squared()>.000001 else Vector3.DOWN
	var side:=pole.slide(axis)
	if side.length_squared()<.003:
		side=Vector3.FORWARD.slide(axis) if absf(axis.z)<.92 else Vector3.RIGHT.slide(axis)
	var offset:=sqrt(maxf(.0009,length*length-d.length_squared()*.25))
	return (a+b)*.5+side.normalized()*minf(length*.86,offset)

func update(head:Vector3,yaw:float,palms:Array,valid:Array,root:Vector3,dt:float,seated:=false,air:=false):
	if not head.is_finite() or not is_finite(yaw) or not is_finite(dt) or dt<=0.: return
	dt=minf(dt,.1)
	var step:=root+head-last
	last=root+head
	step.y=0.
	if fresh or step.length()>.62:
		speed=Vector3.ZERO
		facing=yaw
	else: speed=speed.lerp((step/dt).limit_length(4.),1.-exp(-10.*dt))
	var target:=yaw
	if valid[0] and valid[1]:
		var across:Vector3=palms[1]-palms[0]
		across.y=0.
		var turn:=angle_difference(yaw,atan2(-across.z,across.x))
		if across.length()>.28 and absf(turn)<1.32: target+=turn*.53
	if joints.has(XRBodyTracker.JOINT_LEFT_UPPER_ARM) and joints.has(XRBodyTracker.JOINT_RIGHT_UPPER_ARM):
		var span:Vector3=joints[XRBodyTracker.JOINT_RIGHT_UPPER_ARM]-joints[XRBodyTracker.JOINT_LEFT_UPPER_ARM]
		if span.length()>.16: target=atan2(-span.z,span.x)
	var initial:=fresh
	var weight:=1. if fresh else 1.-exp(-8.*dt)
	facing=lerp_angle(facing,target,weight)
	fresh=false
	var forward:=Basis(Vector3.UP,facing)
	var crouch:=clampf(1.58-head.y,0.,.78)
	var local:=forward.inverse()*speed
	var tilt:=clampf(local.z*.065-crouch*.48,-.58,.22)
	var roll:=clampf(-local.x*.06,-.22,.22)
	# Feet are support points only. Never drive the camera, play space,
	# collision, speed or score from an inferred lower-body estimate.
	var support:=Vector3.ZERO
	var lean:=0.
	var on_floor:=legs_seen and not air and not seated
	full_weight=lerpf(full_weight,float(on_floor),1.-exp(-dt*12.))
	if on_floor:
		var pelvis:Vector3=joints.get(JOINTS[1],head-Vector3.UP*.78)
		var total:=0.
		for i in 2:
			var contact:Vector3=joints[JOINTS[8+i]]
			var heel:Vector3=joints.get(JOINTS[14+i],contact)
			var toe:Vector3=joints.get(JOINTS[12+i],contact)
			var sole:Vector3=joints.get(JOINTS[24+i],contact)
			var knee:Vector3=joints[JOINTS[6+i]]
			var thigh:Vector3=joints.get(JOINTS[10+i],pelvis)
			var pressure:=clampf(1.-(minf(heel.y,toe.y)-.08)*4.,.04,1.)
			var base:Vector3=(contact+heel+toe+sole)*.25
			support+=((base-pelvis)*.69+(knee-thigh)*.31)*pressure
			total+=pressure
		support.y=0.
		support=(support/total).limit_length(.31)
		lean=clampf((forward.inverse()*support).x*.41,-.112,.112)
	balance=balance.lerp(support,1.-exp(-dt*10.))
	roll_support=lerpf(roll_support,lean,1.-exp(-dt*10.))
	if joints.has(JOINTS[1]):
		var spine:Vector3=joints.get(JOINTS[16],joints[JOINTS[1]])
		var upper:Vector3=joints.get(JOINTS[17],joints.get(JOINTS[0],head-Vector3.UP*.3))
		var low:Vector3=joints.get(JOINTS[23],spine)
		var neck:Vector3=joints.get(JOINTS[18],upper)
		var rise:Vector3=forward.inverse()*((upper+neck)*.5-(joints[JOINTS[1]]+spine+low)/3.)
		if rise.y>.09:
			tilt=lerpf(tilt,clampf(atan2(rise.z,rise.y),-.64,.42),.72)
			roll=lerpf(roll,clampf(-atan2(rise.x,rise.y),-.48,.48),.72)
	var rotation:=forward*Basis.from_euler(Vector3(tilt,0,roll+roll_support*full_weight))
	var torso:=head+rotation*Vector3(0,-.496,.07)
	torso.y=maxf(.39,torso.y)
	var corrected:=hint(XRBodyTracker.JOINT_CHEST,torso,.16)-balance*full_weight*.13
	if not initial and not joints.is_empty() and chest.origin.distance_to(corrected)<.28:
		var smooth:=1.-exp(-dt*27.)
		corrected=chest.origin.lerp(corrected,smooth)
		rotation=chest.basis.slerp(rotation,smooth)
	chest=Transform3D(rotation,corrected)
	var pelvis:=chest.origin+rotation*Vector3(0,-.29,.045)
	pelvis.y=clampf(pelvis.y,.28,.92)
	if seated: pelvis.y=.52
	hips=Transform3D(forward,hint(XRBodyTracker.JOINT_HIPS,pelvis,.16))
	var stride:=0. if seated or air else minf(1.,speed.length()*.58)
	phase=fmod(phase+stride*dt*10.,TAU)
	for i in 2:
		var s:=2.*i-1.
		var default_shoulder:=chest*Vector3(.303*s,.179,.005)
		var joint_base:=hint(JOINTS[21+i],default_shoulder,.046)
		joint_base=hint(JOINTS[19+i],joint_base,.068)
		var shoulder:=hint(JOINTS[2+i],joint_base,.12)
		var live:bool=valid[i] and palms[i] is Vector3 and palms[i].is_finite()
		if live:
			var extension:Vector3=palms[i]-shoulder
			shoulder+=extension.limit_length(.18)*smoothstep(.48,.98,extension.length())*.36
			# Estimate each arm only during extended, plausible reaches.
			var span:=extension.length()
			if span>.62 and span<1.12 and absf(extension.y)<.43:
				arm[i]=lerpf(arm[i],clampf(span*.55,.39,.55),1.-exp(-dt*1.7))
		if live!=observed[i] and not initial: recovery[i]=0.
		observed[i]=live
		recovery[i]=minf(1.,recovery[i]+dt*8.)
		shoulders[i]=shoulder
		var palm:Vector3=palms[i] if live else shoulder+forward*Vector3(.12*s,-.69,.13)
		var elbow:=joint(shoulder,palm,rotation*Vector3(.82*s,-1.,.61),arm[i])
		var desired:Vector3=elbows[i].lerp(hint(JOINTS[4+i],elbow,.21),recovery[i])
		# Only limit the inferred elbow on tracking loss/reacquisition.
		# Never lag an observed joint, a hand, or a full rig relocation.
		if not initial and step.length()<.62 and not joints.has(JOINTS[4+i]) and (recovery[i]<1. or recovering136[i]):
			elbows[i]=elbows[i].move_toward(desired,dt*2.35)
			recovering136[i]=elbows[i].distance_to(desired)>.0001
		else:
			elbows[i]=desired
			recovering136[i]=false
		var hip:=hint(JOINTS[10+i],hips*Vector3(.123*s,0,0),.09)
		thighs[i]=hip
		var foot:=hips.origin+forward*Vector3(.18*s,0,-.09-crouch*.45)
		foot.y=.074
		if seated: foot+=forward*Vector3(0,.05,-.36)
		elif air: foot+=forward*Vector3(0,.16,.18)
		else:
			foot+=speed.normalized()*(.246*s*cos(phase)*stride)
			foot.y+=.13*maxf(0.,sin(phase)*s)*stride
		var target_foot:=hint(JOINTS[8+i],foot,.35)
		if not initial and not air and not seated and target_foot.distance_to(feet[i])<.28:
			target_foot=feet[i].lerp(target_foot,1.-exp(-26.*dt))
		feet[i]=target_foot
		feet[i].y=maxf(.045,feet[i].y)
		knees[i]=hint(JOINTS[6+i],joint(hip,feet[i],forward*Vector3(.18*s,0,-1),.385),.17)
