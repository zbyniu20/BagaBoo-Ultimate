extends "harbor_xr.gd"
func run():
	var filename:="user://city34-%d-%d"%[OS.get_process_id(),randi()]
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
	app.cursor=15
	click("ax_button")
	check(app.panel=="life34","city menu via Touch")
	var c=app.city
	var life=app.street.life
	var event=life.event
	var b=life.blocks
	c.coins=1200
	app.cursor=2
	click("ax_button")
	check(app.panel=="" and life.route==1,"service GPS")
	c.pos=b.bays[7]
	pulse(5)
	check(app.panel=="bay34","automatic bay menu")
	app.cursor=1
	click("ax_button",14)
	check(c.setup34==1 and c.coins==1065,"one payment per press")
	app.cursor=5
	click("ax_button",14)
	check(c.paint34==1 and c.coins==1040,"paint once")
	click("by_button")
	check(app.panel=="life34","back")
	event.next_kind=event.STASH
	app.cursor=0
	click("ax_button")
	check(event.active and event.kind==event.STASH,"accept")
	c.pos=event.target
	click("by_button")
	app.cursor=7
	click("ax_button")
	check(c.foot,"get out")
	pulse(3)
	click("ax_button",6)
	check(app.panel=="choice34" and event.active,"cargo prompt")
	app.cursor=0
	click("ax_button",6)
	check(app.panel=="" and not event.active and c.coins==1095,"return crate")
	check(life.law.level==0,"lawful option")
	click("by_button")
	app.cursor=15
	click("ax_button")
	app.cursor=4
	click("ax_button")
	check(app.panel=="atlas34","district atlas")
	app.cursor=7
	click("ax_button")
	c.pos=b.door(7)
	pulse(4)
	check(app.panel=="house34","property opened")
	app.cursor=0
	click("ax_button",14)
	check(b.tier(app.journal,7)==1,"one house, no unintended renovation")
	app.queue_free()
	await process_frame
	for t in trackers: XRServer.remove_tracker(t)
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(filename+ext): DirAccess.remove_absolute(filename+ext)
	print("City life XR ",passed,"/",passed+failed)
	quit(int(failed>0))
