extends "harbor_xr.gd"
func run():
	var filename:="user://city33-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(filename)
	app.medal=preload("res://scripts/medal.gd").new(filename+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	attach_trackers()
	for i in 2:
		trackers[i].set_pose(&"grip",Transform3D(Basis.IDENTITY,Vector3(.32*(i*2-1),1.1,-.38)),Vector3.ZERO,Vector3.ZERO,XRPose.XR_TRACKING_CONFIDENCE_HIGH)
	await process_frame
	pulse(85)
	click("ax_button")
	check(not app.checkin.locked and not app.room.active,"solo check")
	app.journal.mark("lock6")
	app.enter(36)
	pulse(4)
	click("by_button")
	check(app.panel=="break","port pause")
	app.cursor=14
	click("ax_button")
	check(app.panel=="cases33","dispatch")
	app.cursor=3
	click("ax_button")
	var b=app.street.board
	check(b.step==b.HUNT,"hunt")
	app.city.pos=b.target
	app.city.action("park",0)
	app.city.yaw=0.
	var grip:=Transform3D(Basis.IDENTITY,Vector3(.05,1.4,-.36))
	trackers[1].set_pose(&"grip",grip,Vector3.ZERO,Vector3.ZERO,XRPose.XR_TRACKING_CONFIDENCE_HIGH)
	await process_frame
	pulse(5)
	var g=b.gear
	check(g.active and g.guns[0].visible,"hand")
	trackers[1].set_input("trigger",1.)
	pulse(50)
	check(g.shots==1 and g.last_hit and g.health[1]==2,"single precision hit")
	trackers[1].invalidate_pose(&"grip")
	await process_frame
	pulse(3)
	check(not g.guns[0].visible,"tracking loss")
	trackers[1].set_pose(&"grip",grip,Vector3.ZERO,Vector3.ZERO,XRPose.XR_TRACKING_CONFIDENCE_HIGH)
	await process_frame
	pulse(5)
	check(g.shots==1,"held trigger after recovery")
	trackers[1].set_input("trigger",0.)
	pulse(4)
	trackers[1].set_input("trigger",1.)
	pulse(5)
	check(g.shots==2,"second press")
	trackers[1].set_input("trigger",0.)
	click("by_button")
	check(app.panel=="break" and not g.guns[0].visible,"pause")
	app.cursor=14
	click("ax_button")
	app.cursor=0
	click("ax_button")
	check(app.panel=="" and b.job<0 and not g.active,"free roam")
	app.queue_free()
	await process_frame
	for t in trackers: XRServer.remove_tracker(t)
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(filename+ext): DirAccess.remove_absolute(filename+ext)
	print("Dispatch XR ",passed,"/",passed+failed)
	quit(int(failed>0))
