extends SceneTree
# Feed the shipping input branch XR controller data, with a desktop camera.
var app
var trackers:=[]
var passed:=0
var failed:=0
func _initialize(): call_deferred("run")
func check(ok,label):
	if not ok:
		failed+=1
		printerr("FAIL "+label)
	else: passed+=1

func pulse(frames:=1):
	for i in frames: app._physics_process(1./90.)
	app.redraw()

func select(i):
	app.cursor=i
	preload("station_nav.gd").choose(app)
	app.redraw()

func run():
	var filename:="user://headset-test-"+str(OS.get_process_id())
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(filename)
	app.medal=preload("res://scripts/medal.gd").new(filename+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	attach_trackers()
	pulse(50)
	check(app.checkin.locked and not app.checkin.neutral,"missing controllers")
	for i in 2:
		trackers[i].set_pose(&"grip",Transform3D(Basis.IDENTITY,Vector3(.32*(i*2-1),1.1,-.38)),Vector3.ZERO,Vector3.ZERO,XRPose.XR_TRACKING_CONFIDENCE_HIGH)
	await process_frame
	for language in ["pl","de"]:
		trackers[0].set_input("ax_button",true)
		pulse(2)
		trackers[0].set_input("ax_button",false)
		pulse()
		check(app.journal.data.get("language","")==language and app.checkin.locked,"X selects "+language)
	trackers[1].set_input("ax_button",true)
	pulse(40)
	check(app.checkin.locked and app.checkin.right and app.checkin.left,"held button rejected")
	trackers[1].set_input("ax_button",false)
	pulse(36)
	trackers[1].set_input("ax_button",true)
	pulse()
	check(app.calibrated and not app.checkin.locked and is_equal_approx(app.offset,-.04),"start and height")
	trackers[1].set_input("ax_button",false)
	trackers[0].set_input("primary",Vector2.UP*-1)
	pulse(30)
	check(app.game.z<2,"stick in prologue")
	trackers[0].set_input("primary",Vector2.ZERO)
	trackers[0].set_input("by_button",true)
	pulse()
	check(app.panel=="break","Y pause")
	trackers[0].set_input("by_button",false)
	pulse()
	select(app.menu_list().size()-2)
	check(app.panel=="guide","pause help")
	for i in 10: select(i)
	check(app.panel=="break","help back")
	select(3)
	check(app.zone==-1,"lobby")
	app.cam.position.x=.33
	var origin:Vector3=app.cam.global_position
	app.turn_station(-1)
	check(origin.distance_to(app.cam.global_position)<.001,"hub snap about head")
	app.turn_station(1)
	app.cam.position.x=0.
	select(18)
	check(app.panel=="stats","counters")
	app.checkin.sample(.045)
	check(app.checkin.peak>=.045 and app.checkin.slow>0,"frame metrics")
	select(3)
	check(app.checkin.frames==0,"reset stats")
	select(4)
	select(2)
	if app.has_method("direct_menu82"):
		var rows=app.menu_list()
		check(app.panel=="network" and "back" in app.menu82 and "lan" in app.menu82 and not app.direct.open,"itch room choices")
		select(rows.size()-1)
		check(app.panel!="network" and not app.direct.open and not app.speech.live,"itch back without starting room")
	else:
		check(app.panel=="network" and app.menu_list().size()==1 and not app.room.active,"solo alternative without USB")
		var closed=app.room.access
		app.room.access=preload("lab_access.gd").new()
		select(app.menu_list().size()-1)
		check(app.host=="127.0.0.1" and app.prompt=="room","USB shortcut")
		app.room.access=closed
	app.enter(1)
	# A brief single-hand dropout must not turn a held button into a new press.
	trackers[1].invalidate_pose(&"grip")
	await process_frame
	pulse(3)
	trackers[1].set_input("ax_button",true)
	trackers[1].set_pose(&"grip",Transform3D(Basis.IDENTITY,Vector3(.32,1.1,-.38)),Vector3.ZERO,Vector3.ZERO,XRPose.XR_TRACKING_CONFIDENCE_HIGH)
	await process_frame
	pulse(4)
	check(not app.right_safe and app.walk.decoy<=0,"held A after right dropout")
	trackers[1].set_input("ax_button",false)
	pulse(2)
	check(app.right_safe,"released A re-arms right hand")
	trackers[1].set_input("ax_button",true)
	pulse()
	check(app.walk.decoy>0,"new A press works")
	trackers[1].set_input("ax_button",false)
	pulse()
	app.journal.data.wide_turn=true
	app.cam.position.z=2.8
	var yaw:float=app.rig.rotation.y
	app.turn(-1)
	check(is_equal_approx(app.rig.rotation.y,yaw),"rejected 45 degree turn")
	app.cam.position.z=0.
	app.turn(1)
	check(is_equal_approx(app.rig.rotation.y,PI/4),"45 degree turn")
	app.journal.mark("lock6")
	app.enter(36)
	trackers[0].set_input("primary",Vector2(0,1))
	pulse(20)
	check(app.city.speed>0,"gas")
	app.go("break")
	check(app.city.speed==0,"menu stops the car")
	app.go("")
	pulse(20)
	app.xr_suspend()
	pulse(3)
	check(app.city.speed==0 and app.checkin.locked,"overlay brake")
	app.xr_resume()
	pulse(60)
	check(app.city.speed==0 and not app.checkin.neutral,"no automatic gas")
	trackers[0].set_input("primary",Vector2.ZERO)
	pulse(38)
	trackers[1].set_input("ax_button",true)
	pulse()
	check(not app.checkin.locked,"resume")
	for t in trackers: t.invalidate_pose(&"grip")
	await process_frame
	pulse(55)
	check(app.checkin.locked and app.checkin.losses==2,"tracking loss")
	app.queue_free()
	await process_frame
	for t in trackers: XRServer.remove_tracker(t)
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(filename+ext): DirAccess.remove_absolute(filename+ext)
	print("Headset input ",passed,"/",passed+failed)
	quit(int(failed>0))

func attach_trackers():
	for i in 2:
		var t:=XRControllerTracker.new()
		t.name=&"left_hand" if i==0 else &"right_hand"
		t.hand=XRPositionalTracker.TRACKER_HAND_LEFT if i==0 else XRPositionalTracker.TRACKER_HAND_RIGHT
		XRServer.add_tracker(t)
		trackers.append(t)
		var c:=XRController3D.new()
		c.tracker=t.name
		c.pose=&"grip"
		app.rig.add_child(c)
		app.controllers.append(c)
		t.set_input("primary",Vector2.ZERO)
		t.set_input("ax_button",false)
		t.set_input("by_button",false)
		t.set_input("grip",0.)
	app.xr=true
	app.sim=false
