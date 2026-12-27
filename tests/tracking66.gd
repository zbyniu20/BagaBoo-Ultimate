extends SceneTree
const Optical=preload("res://scripts/optical66.gd")
const Pose=preload("res://scripts/body_pose.gd")
const H=Vector3(0,1.58,0)
const EYE=Transform3D(Basis.IDENTITY,H)
const OPEN=XRHandTracker.HAND_JOINT_FLAG_POSITION_VALID|XRHandTracker.HAND_JOINT_FLAG_POSITION_TRACKED
const BODY=XRBodyTracker.JOINT_FLAG_POSITION_VALID|XRBodyTracker.JOINT_FLAG_POSITION_TRACKED
var passed:=0
var failed:=0
func check(ok:bool,what:String):
	if ok: passed+=1
	else:
		failed+=1
		printerr("FAIL "+what)

func palm(t:XRHandTracker,side:int,button:=0,move:=Vector3.ZERO,fist:=false,angle:=0.):
	var s=2.*side-1.
	t.hand=XRPositionalTracker.TRACKER_HAND_LEFT if side==0 else XRPositionalTracker.TRACKER_HAND_RIGHT
	t.has_tracking_data=true
	t.hand_tracking_source=XRHandTracker.HAND_TRACKING_SOURCE_UNOBSTRUCTED
	var root=H+Vector3(s*.163,-.18,-.34)+move
	var pts=[Vector3.ZERO,Vector3(0,0,.052),Vector3(-.028*s,.002,.023),Vector3(-.047*s,.003,.001),Vector3(-.06*s,.001,-.017),Vector3(-.076*s,0,-.041)]
	for i in 4:
		var x=(i-1.5)*.021*s
		var m=[1.,1.09,.98,.79][i]
		pts.append(Vector3(x*.63,0,.027))
		pts.append(Vector3(x,0,-.025))
		pts.append(Vector3(x,-.036,-.035) if fist else Vector3(x*1.07,0,-.025-.036*m))
		pts.append(Vector3(x,-.045,-.012) if fist else Vector3(x*1.16,0,-.025-.063*m))
		pts.append(Vector3(x,-.035,.012) if fist else Vector3(x*1.22,0,-.025-.086*m))
	if button:
		var target=Optical.TIPS[button]
		pts[target]=Vector3(-.018*s,-.042,-.056)
		pts[5]=pts[target]+Vector3(0,.01,0)
		pts[target-1]=pts[target].lerp(pts[target-2],.54)
		pts[4]=pts[5].lerp(pts[3],.48)
	for i in 26:
		t.set_hand_joint_flags(i,OPEN)
		t.set_hand_joint_transform(i,Transform3D(Basis.IDENTITY,root+Basis(Vector3.RIGHT,angle)*pts[i]))

func exercise(hz:int,side:int):
	var port=Optical.new(side)
	var t:=XRHandTracker.new()
	var dt=1./hz
	palm(t,side,1)
	for i in hz/3: port.read(t,EYE,Transform3D.IDENTITY,dt,false)
	check(not port.ready and not port.button,"held during acquisition")
	palm(t,side)
	for i in hz/4: port.read(t,EYE,Transform3D.IDENTITY,dt,false)
	check(port.count==26 and port.ready and port.basis.determinant()>.99 and port.grip<.1,"open")
	for b in range(1,5):
		palm(t,side,b)
		for i in hz/8: port.read(t,EYE,Transform3D.IDENTITY,dt,false)
		check(port.button==b,"pinch "+str(b))
		if b==3:
			palm(t,side,b,Vector3(.113,0,0))
			for i in hz/6: port.read(t,EYE,Transform3D.IDENTITY,dt,false)
			check(port.axis.x>.93,"virtual stick")
		t.set_hand_joint_flags(Optical.TIPS[b],0)
		port.read(t,EYE,Transform3D.IDENTITY,dt,false)
		check(port.button==0 and port.axis==Vector2.ZERO and port.trigger==0.,"lost tip")
		palm(t,side)
		port.read(t,EYE,Transform3D.IDENTITY,dt,false)
	palm(t,side,0,Vector3.ZERO,true)
	for i in hz/5: port.read(t,EYE,Transform3D.IDENTITY,dt,false)
	check(port.grip>.92 and not port.button,"fist doesn't click")
	t.set_hand_joint_transform(0,Transform3D(Basis.IDENTITY,Vector3(NAN,0,0)))
	check(not port.read(t,EYE,Transform3D.IDENTITY,dt,false) and port.grip==0.,"reject invalid")
	palm(t,side)
	t.hand_tracking_source=XRHandTracker.HAND_TRACKING_SOURCE_CONTROLLER
	check(not port.read(t,EYE,Transform3D.IDENTITY,dt,true),"controller not optical")
	t.has_tracking_data=false
	check(not port.read(t,EYE,Transform3D.IDENTITY,dt,false),"lost hand")

func body():
	var t:=XRBodyTracker.new()
	t.has_tracking_data=true
	var solver=Pose.new()
	for i in Pose.JOINTS: t.set_joint_flags(i,0)
	for j in [XRBodyTracker.JOINT_HEAD,XRBodyTracker.JOINT_HIPS,XRBodyTracker.JOINT_CHEST]:
		t.set_joint_flags(j,BODY)
		t.set_joint_transform(j,Transform3D(Basis.IDENTITY,H if j==6 else Vector3(0,.86 if j==1 else 1.14,0)))
	var tips=[H+Vector3(-.25,-.53,-.42),H+Vector3(.25,-.53,-.42)]
	solver.read_joints(t,H)
	solver.update(H,0.,tips,[true,true],Vector3.ZERO,.014)
	var initial:Transform3D=solver.chest
	check(solver.quality.begins_with("XR UPPER"),"upper")
	for i in 2:
		var s=2.*i-1.
		for k in [6,8,10,12,14,24]:
			var id=Pose.JOINTS[k+i]
			var p=Vector3(.14*s+.18,.45 if k==6 else .76 if k==10 else .05,-.13 if k==12 else 0.)
			t.set_joint_flags(id,XRBodyTracker.JOINT_FLAG_POSITION_VALID)
			t.set_joint_transform(id,Transform3D(Basis.IDENTITY,p))
	solver.read_joints(t,H)
	for i in 95: solver.update(H,0.,tips,[true,true],Vector3.ZERO,.014)
	check(solver.legs_seen and solver.inferred.size()==12 and solver.quality.begins_with("XR FULL"),"leg estimates labeled")
	check(solver.chest.origin.distance_to(initial.origin)>.006 and absf(solver.roll_support)>.014,"feet influence torso")
	for i in 95: solver.update(H,0.,tips,[true,true],Vector3.ZERO,.014,true)
	check(solver.full_weight<.001,"no weight shift in vehicle")
	t.has_tracking_data=false
	solver.read_joints(t,H)
	check(solver.quality=="IK" and not solver.legs_seen and solver.joints.is_empty(),"body dropout")
	solver.reset()
	check(solver.balance==Vector3.ZERO,"recenter")

func _initialize(): call_deferred("run")
func run():
	for hz in [72,90,120]:
		for i in 2: exercise(hz,i)
	body()
	var a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://tracking66-"+str(Time.get_unix_time_from_system())
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.cam.position=H
	a.cam.rotation=Vector3.ZERO
	var right=XRControllerTracker.new()
	right.name=&"right_hand"
	right.hand=XRPositionalTracker.TRACKER_HAND_RIGHT
	XRServer.add_tracker(right)
	right.set_input("primary",Vector2.ZERO)
	right.set_input("grip",0.)
	right.set_input("ax_button",false)
	right.set_input("by_button",false)
	var hands:=[]
	for i in 2:
		var controller:=XRController3D.new()
		controller.tracker=&"left_hand" if i==0 else &"right_hand"
		controller.pose=&"grip"
		a.rig.add_child(controller)
		a.controllers.append(controller)
		var t:=XRHandTracker.new()
		t.name="/user/hand_tracker/"+("left" if i==0 else "right")
		palm(t,i)
		XRServer.add_tracker(t)
		hands.append(t)
	a.xr=true
	a.sim=false
	await process_frame
	for i in 70: a._physics_process(.01389)
	check(a.checkin.neutral and a.tracking66.ports[0].ready,"optical ready")
	palm(hands[1],1,1)
	for i in 7: a._physics_process(.01389)
	check(not a.checkin.locked,"pinch through real entry gate")
	for i in 2: palm(hands[i],i)
	a.enter(-1)
	a.go("")
	for i in 32: a._physics_process(.01389)
	for i in 2:
		var h=a.tracking66.ports[i]
		check(h.ready and h.optical and is_instance_valid(h.bones) and h.bones.multimesh.visible_instance_count==24,"articulated hand")
	check(not a.crew.local_body.has("legs"),"model C torso")
	if not OS.get_cmdline_user_args().is_empty():
		a.hud.hide()
		a.cam.rotation.x=-.42
		a.cam.fov=65.
		for i in 2: palm(hands[i],i,1 if i else 0,Vector3((2*i-1)*-.049,-.087,-.058),false,.72)
		for i in 6: a._physics_process(.01389)
		await process_frame
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])==OK,"capture")
	var mirror=preload("res://scripts/gallery.gd").new()
	mirror.ink=a.island
	mirror.open(a.world,a.crew,a.rig)
	var saved_mesh=mirror.avatar.palms[1].mesh
	var tips=[a.hands[0].position,a.hands[1].position]
	mirror.reflect(a.crew,a.cam,tips,[true,true],0,0.,.014,a.tracking66)
	check(mirror.avatar.palms[1].mesh!=saved_mesh and mirror.avatar.palms[1].get_node("FingerJoints66").visible,"reflected fingers")
	right.set_pose(&"grip",Transform3D(Basis.IDENTITY,H+Vector3(.28,-.35,-.32)),Vector3.ZERO,Vector3.ZERO,XRPose.XR_TRACKING_CONFIDENCE_HIGH)
	await process_frame
	for i in 12: a._physics_process(.01389)
	check(a.input_hand(1)==a.controllers[1] and a.tracking66.ports[0].control and not a.tracking66.ports[1].bones.visible,"hybrid inputs")
	mirror.reflect(a.crew,a.cam,tips,[true,true],0,0.,.014,a.tracking66)
	check(mirror.avatar.palms[1].mesh==saved_mesh and not mirror.avatar.palms[1].get_node("FingerJoints66").visible,"restore mitt")
	mirror.close()
	right.invalidate_pose(&"grip")
	XRServer.remove_tracker(right)
	await process_frame
	palm(hands[1],1)
	for i in 20: a._physics_process(.01389)
	check(a.tracking66.ports[1].ready and a.tracking66.ports[1].bones.visible,"resume optical")
	a.tracking66.toggle(a,false)
	check(a.tracking66.hands_enabled,"do not remove only input")
	a.tracking66.toggle(a,true)
	check(a.tracking66.body_enabled and a.tracking66.allowed,"enable body")
	a.tracking66.toggle(a,true)
	check(not a.tracking66.body_enabled,"disable body")
	a.journal.mark("lock6")
	a.enter(36)
	a.go("")
	for i in 2: palm(hands[i],i)
	for i in 24: a._physics_process(.01389)
	a.city.speed=8.
	hands[0].has_tracking_data=false
	a._physics_process(.01389)
	check(a.city.speed==0. and not a.hands[0].visible,"brake on left loss")
	hands[1].has_tracking_data=false
	for i in 44: a._physics_process(.01389)
	check(a.checkin.locked and not a.hands[1].visible,"tracking interlock")
	for t in hands: XRServer.remove_tracker(t)
	a.xr=false
	a.enter(-1)
	a.sound.ambience(-1)
	await process_frame
	a.queue_free()
	await create_timer(.4).timeout
	print("Tracking66 ",passed,"/",passed+failed)
	quit(int(failed>0))
