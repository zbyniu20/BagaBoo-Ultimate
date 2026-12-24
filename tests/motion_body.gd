extends SceneTree
const Motion=preload("res://scripts/palm_motion.gd")
const Pose=preload("res://scripts/body_pose.gd")
const Walk=preload("res://scripts/walk.gd")
const HEAD:=Vector3(0,1.58,0)
const OK:=[true,true]
const OPEN:=[0.,0.]
var checks:=0
var failures:=0
func check(ok:bool,msg:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",msg)

func stride(hz:int,y:float,grip:float,pair:bool)->float:
	var w=Walk.new("NN",0,1)
	var dt:=1./hz
	for j in range(hz/5+1):
		var z:float=-.42+1.5*dt*j
		var palms:=[Vector3(-.2,y,z),Vector3(.2,y,z) if pair else Vector3(.2,1.1,0)]
		var d=w.pull(palms,[grip,grip],OK,dt)
		w.move(dt,d,palms)
	var first:float=-w.pos.z
	var up:=[Vector3(-.2,y+.08,-.12),Vector3(.2,y+.08,-.12)]
	var after=w.pull(up,OPEN,OK,dt)
	if y<.6: check(after.z<0,"inertia on release")
	w.release()
	check(w.motion.drift==Vector3.ZERO and not w.motion.pushing,"pause")
	return first

func physics(hz:int):
	var dt:=1./hz
	check(stride(hz,1.2,1.,false)==0.,"no grip propulsion in air")
	var dist:=stride(hz,.55,0.,false)
	check(absf(dist-.46)<.038,"open-palm stroke "+str(dist))
	check(absf(stride(hz,.55,1.,true)-dist)<.001,"two hands do not double speed")
	var m=Motion.new()
	m.add_box(Vector3(.5,1.2,0),Vector3(.08,1.45,3.))
	var pair:=[Vector3(.36,1.24,0),Vector3.LEFT]
	m.sample(pair,OK,dt,HEAD,Basis.IDENTITY,Vector3.ZERO,0.)
	pair[0].x=.409
	var d=m.sample(pair,OK,dt,HEAD,Basis.IDENTITY,Vector3.ZERO,0.)
	check(d.x<0 and m.wall_push and m.impact[0]>0.,"push off wall")
	for j in 3:
		pair[0].y-=dt*2.7
		m.sample(pair,OK,dt,HEAD,Basis.IDENTITY,Vector3.ZERO,0.)
	check(m.launch>0.,"vertical wall stroke")
	pair[0]=Vector3(NAN,0,0)
	check(m.sample(pair,OK,dt,HEAD,Basis.IDENTITY,Vector3.ZERO,0.)==Vector3.ZERO and m.launch==0.,"lost pose")
	pair[0]=Vector3(-.4,.51,-.28)
	check(m.sample(pair,OK,dt,HEAD,Basis.IDENTITY,Vector3.ZERO,0.)==Vector3.ZERO,"reacquire")
	pair[0].x=.6
	check(m.sample(pair,OK,dt,HEAD,Basis.IDENTITY,Vector3.ZERO,0.)==Vector3.ZERO,"discontinuity")
	var w=Walk.new("NN",0,1)
	var peak:=0.
	for j in 2*hz:
		var palms:=[Vector3(-.24,.63-minf(.14,j*dt*2.6),-.2),Vector3(.28,1.1,-.18)]
		var change=w.pull(palms,OPEN,OK,dt)
		w.move(dt,change,palms)
		peak=maxf(peak,w.lift)
	check(peak>.3 and peak<1.4 and w.lift==0.,"jump and land "+str(peak))
	var origin:=Vector3(0,0,-2)
	var tips:=[Vector3(-.2,.54,-.22),Vector3.UP]
	m.reset()
	m.sample(tips,OK,dt,HEAD,Basis(Vector3.UP,PI/2),origin,0.)
	tips[0].z+=dt
	var side=m.sample(tips,OK,dt,HEAD,Basis(Vector3.UP,PI/2),origin,0.)
	check(side.x<0 and absf(side.z)<.00001,"world basis")
	m.reset()
	m.sample(tips,OK,dt,HEAD,Basis.IDENTITY,origin,.8)
	tips[0].z+=dt
	check(m.sample(tips,OK,dt,HEAD,Basis.IDENTITY,origin,.8)==Vector3.ZERO,"no air paddling")

func _initialize(): call_deferred("run")
func run():
	for hz in [45,72,90,120]: physics(hz)
	var solver=Pose.new()
	var tips:=[Vector3(-.4,.88,-.43),Vector3(.43,1.1,-.32)]
	solver.update(HEAD,0.,tips,OK,Vector3.ZERO,.01)
	var standing:float=solver.hips.origin.y
	solver.update(HEAD-Vector3.UP*.43,1.,tips,OK,Vector3.ZERO,.01)
	check(solver.hips.origin.y<standing-.22 and absf(solver.facing)<.5,"crouch and independent head")
	for i in 2: check(solver.feet[i].y>=0 and solver.knees[i].is_finite(),"floor contacts")
	var tracker:=XRBodyTracker.new()
	for id in Pose.JOINTS: tracker.set_joint_flags(id,0)
	tracker.has_tracking_data=true
	var flags:=XRBodyTracker.JOINT_FLAG_POSITION_VALID|XRBodyTracker.JOINT_FLAG_POSITION_TRACKED
	for j in [XRBodyTracker.JOINT_HEAD,XRBodyTracker.JOINT_LEFT_LOWER_ARM]:
		tracker.set_joint_flags(j,flags)
		tracker.set_joint_transform(j,Transform3D(Basis.IDENTITY,HEAD if j==XRBodyTracker.JOINT_HEAD else Vector3(-.5,1.,.1)))
	solver.read_joints(tracker,HEAD)
	check(solver.joints.size()==1,"partial native joints")
	solver.update(HEAD,0.,tips,OK,Vector3.ZERO,.01)
	var estimated:Vector3=solver.elbows[0]
	tracker.has_tracking_data=false
	solver.read_joints(tracker,HEAD)
	solver.update(HEAD,0.,tips,OK,Vector3.ZERO,.01)
	check(solver.joints.is_empty() and solver.elbows[0].distance_to(estimated)>.01,"joint fallback")
	var rig:=Node3D.new()
	root.add_child(rig)
	var crew=preload("res://scripts/crew.gd").new()
	root.add_child(crew)
	crew.ink=preload("res://scripts/archipelago.gd").new()
	var cam:=Camera3D.new()
	rig.add_child(cam)
	cam.position=HEAD
	var hands:=[Node3D.new(),Node3D.new()]
	for i in 2:
		rig.add_child(hands[i])
		hands[i].position=tips[i]
	for j in 75:
		rig.position.z-=.015
		crew.local_pose(rig,cam,hands,OK,0.,.011,false,false)
	var a=crew.local_body
	check(not a.head.visible and a.chest.visible and not a.has("hips") and not a.has("legs") and a.root.get_child_count()==8,"first person body")
	check(a.pose_solver.feet[0].distance_to(a.pose_solver.feet[1])>.36,"opposite footfalls remain internal to pose estimation")
	crew.local_pose(rig,cam,hands,[false,true],0.,.011,false,false)
	check(not a.arms[0].visible and a.elbows[1].visible and cam.position==HEAD,"tracking loss leaves camera intact")
	crew.local_pose(rig,cam,hands,OK,0.,.011,true,false)
	check(not a.has("hips") and not a.chest.visible and a.arms[0].visible,"driving clearance")
	crew.hide_body()
	check(not a.root.visible and a.pose_solver.fresh,"suspend")
	crew.ink.free()
	crew.queue_free()
	rig.queue_free()
	await process_frame
	print("Motion and body ",checks-failures,"/",checks)
	quit(int(failures!=0))
