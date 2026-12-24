extends "harbor_xr.gd"

func stick_move(direction):
	trackers[1].set_input("primary",direction)
	pulse()
	trackers[1].set_input("primary",Vector2.ZERO)
	pulse()

func tap_key(i):
	for k in app.menu_list().size():
		if app.cursor==i: break
		stick_move(Vector2.RIGHT)
	check(app.cursor==i,"navigation %s"%i)
	click("ax_button")

func shortcut():
	trackers[0].set_input("ax_button",true)
	pulse(6)
	trackers[0].set_input("ax_button",false)
	pulse(2)

func key_distance(label):
	var p=app.cam.to_local(label.global_position)
	check(is_equal_approx(p.z,-1.79),"depth "+str(p))

func run():
	var filename:="user://harbor-%d-%d"%[OS.get_process_id(),randi()]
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
	app.enter(-1)
	for kind in ["host","room","pair","card"]:
		app.typing(kind)
		var columns=8 if kind=="host" else 4
		for label in app.hud.labels: key_distance(label)
		check(app.hud.grid.visible,"keyboard visible")
		var count=0
		for key in app.hud.keys:
			if not key.visible: continue
			count+=1
			key_distance(key)
			check(absf(key.position.x)<1.02 and absf(key.position.y)<.46,"key bounds")
		check(count==app.menu_list().size(),"every key shown")
		stick_move(Vector2(0,-1))
		check(app.cursor==columns,"vertical keys "+kind)
		stick_move(Vector2(0,1))
		check(app.cursor==0,"up "+kind)
		click("ax_button",22)
		check(app.input.length()==1,"held A typed once")
		if kind=="pair":
			check("●" in app.hud.labels[3].text,"private digits")
		tap_key(app.menu_list().size()-2)
		check(app.input.is_empty(),"erase "+kind)
		click("by_button")
		check(app.panel!="type" and app.input.is_empty(),"cancel "+kind)
	app.typing("card")
	tap_key(11)
	check(app.panel=="type" and app.flash_time>0,"invalid card")
	var card=preload("res://scripts/atlas.gd").postcard(1234)
	for d in card: tap_key(int(d))
	tap_key(11)
	check(not app.hud.grid.visible,"no keyboard overlay after loading")
	check(app.zone==1 and app.post==card and app.panel=="","play card")
	app.journal.mark("lock6")
	app.enter(36)
	pulse(4)
	shortcut()
	var os=app.street.night
	var screen=os.screen
	check(app.panel=="phone" and screen.visible and not app.hud.visible,"X opens once")
	for i in 20:
		check(app.cursor==i and screen.selection[0].visible,"tile %d"%i)
		if i>=4:
			click("ax_button")
			check(app.panel=="handset" and os.page==i-4,"launch %d"%i)
			var rows=app.menu_list()
			for j in rows.size():
				check(app.cursor==j and screen.lines[3].text==rows[j],"option %d / %d"%[i,j])
				stick_move(Vector2.RIGHT)
			click("by_button")
			check(app.panel=="phone" and app.cursor==i,"back to tile %d"%i)
		stick_move(Vector2.RIGHT)
	for label in screen.lines: key_distance(label)
	stick_move(Vector2(0,-1))
	check(app.cursor==4,"launcher row")
	click("ax_button")
	check(screen.here.visible and screen.pin.visible and screen.last_route_m>=0,"route")
	click("by_button")
	tap_key(13)
	check(screen.grid.visible and screen.keys.size()==12,"phone keypad")
	for key in screen.keys:
		key_distance(key)
		check(absf(key.position.x)<.31 and absf(key.position.y)<.42,"telephone bounds")
	stick_move(Vector2(0,-1))
	check(app.cursor==3,"dial row")
	tap_key(1)
	tap_key(2)
	check(os.digits=="23","dial")
	tap_key(11)
	check(os.digits=="2","erase dial")
	tap_key(10)
	check(os.digits=="" and not os.secret_call,"local call")
	shortcut()
	check(app.panel=="" and not screen.visible and app.hud.visible,"X closes")
	click("primary_click")
	check(app.panel=="phone","secondary shortcut")
	var start=app.city.pos
	trackers[0].set_input("primary",Vector2.UP)
	pulse(18)
	check(app.city.pos==start,"motion paused while reading")
	shortcut()
	pulse(24)
	check(app.city.pos==start,"no drift until stick released")
	trackers[0].set_input("primary",Vector2.ZERO)
	pulse(4)
	trackers[0].set_input("primary",Vector2.UP)
	pulse(24)
	check(app.city.pos!=start,"drive after recenter")
	trackers[0].set_input("primary",Vector2.ZERO)
	pulse()
	shortcut()
	for t in trackers: t.invalidate_pose(&"grip")
	for k in 130: app._physics_process(1./90.)
	check(app.checkin.locked and not screen.visible and app.hud.visible,"tracking interrupts phone")
	app.queue_free()
	await process_frame
	for t in trackers: XRServer.remove_tracker(t)
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(filename+ext): DirAccess.remove_absolute(filename+ext)
	print("Controls QA ",passed,"/",passed+failed)
	quit(int(failed>0))
