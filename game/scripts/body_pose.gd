extends RefCounted

# Cosmetic only. Never feed an inferred joint into camera motion, game input,
# collision, scoring or the network. All joints use calibrated avatar space.
const JOINTS:=[XRBodyTracker.JOINT_CHEST,XRBodyTracker.JOINT_HIPS,XRBodyTracker.JOINT_LEFT_UPPER_ARM,XRBodyTracker.JOINT_RIGHT_UPPER_ARM,
	XRBodyTracker.JOINT_LEFT_LOWER_ARM,XRBodyTracker.JOINT_RIGHT_LOWER_ARM,XRBodyTracker.JOINT_LEFT_LOWER_LEG,XRBodyTracker.JOINT_RIGHT_LOWER_LEG,
	XRBodyTracker.JOINT_LEFT_FOOT,XRBodyTracker.JOINT_RIGHT_FOOT]
var source:XRBodyTracker
var refresh:=0.
var joints:={}
var arm:=[.476,.476]
var recovery:=[1.,1.]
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
	observed.fill(false)
	recovery.fill(1.)
	phase=0.
	speed=Vector3.ZERO
	joints.clear()
	source=null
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
	if not tracker or not tracker.has_tracking_data: return
	var required:=XRBodyTracker.JOINT_FLAG_POSITION_VALID | XRBodyTracker.JOINT_FLAG_POSITION_TRACKED
	if (tracker.get_joint_flags(XRBodyTracker.JOINT_HEAD)&required)!=required: return
	var base:=tracker.get_joint_transform(XRBodyTracker.JOINT_HEAD).origin
	if not base.is_finite(): return
	for j in JOINTS:
		if (tracker.get_joint_flags(j)&required)!=required: continue
		var point:=tracker.get_joint_transform(j).origin-base
		if point.is_finite() and point.length()>.075 and point.length()<2.45: joints[j]=head+point

func hint(id:int,fallback:Vector3,limit:float)->Vector3:
	if not joints.has(id): return fallback
	return fallback+(joints[id]-fallback).limit_length(limit)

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
	var rotation:=forward*Basis.from_euler(Vector3(tilt,0,roll))
	var torso:=head+rotation*Vector3(0,-.496,.07)
	torso.y=maxf(.39,torso.y)
	chest=Transform3D(rotation,hint(XRBodyTracker.JOINT_CHEST,torso,.16))
	var pelvis:=chest.origin+rotation*Vector3(0,-.29,.045)
	pelvis.y=clampf(pelvis.y,.28,.92)
	if seated: pelvis.y=.52
	hips=Transform3D(forward,hint(XRBodyTracker.JOINT_HIPS,pelvis,.16))
	var stride:=0. if seated or air else minf(1.,speed.length()*.58)
	phase=fmod(phase+stride*dt*10.,TAU)
	for i in 2:
		var s:=2.*i-1.
		var default_shoulder:=chest*Vector3(.303*s,.179,.005)
		var shoulder:=hint(JOINTS[2+i],default_shoulder,.12)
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
		elbows[i]=elbows[i].lerp(hint(JOINTS[4+i],elbow,.21),recovery[i])
		var hip:=hips*Vector3(.123*s,0,0)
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
