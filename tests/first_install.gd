extends "headset.gd"
# Exercise the real input path with tracked poses out of range of the physical pads.
# Only the stick and grips can complete the tutorial in this scenario.
var rate:=90
func frames(n:int):
	for i in n: app._physics_process(1./rate)

func capture(name:String):
	if OS.get_cmdline_user_args().is_empty(): return
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]+name+".png")==OK,name)

func boot5(fn:String):
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)

func run():
	for hz in [72,90,120]:
		rate=hz
		await trial()
	print("First install ",passed,"/",passed+failed)
	quit(int(failed>0))

func trial():
	var fn:="user://first-%d-%d-%d"%[OS.get_process_id(),rate,randi()]
	boot5(fn)
	check(app.zone==0 and app.guided_pad and not app.voice.live and not app.room.guest,"fresh")
	var y:=1.19 if rate==72 else (1.87 if rate==90 else .04)
	app.cam.position=Vector3(3.35,y,.21)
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
		t.set_pose(&"grip",Transform3D(Basis.IDENTITY,app.cam.position+Vector3(.2*(2*i-1),-.23,-.24)),Vector3.ZERO,Vector3.ZERO,XRPose.XR_TRACKING_CONFIDENCE_HIGH)
	app.xr=true
	app.sim=false
	await process_frame
	var left=trackers[0]
	var right=trackers[1]
	left.set_input("primary",Vector2(.16,0))
	frames(rate)
	check(app.checkin.left and app.checkin.right and not app.checkin.neutral,"off-centre and drift")
	left.set_input("primary",Vector2.ZERO)
	left.set_input("ax_button",true)
	frames(2)
	left.set_input("ax_button",false)
	frames(rate)
	check(app.checkin.neutral and not app.english,"ready in Polish")
	check(not app.hint.visible and not app.status.visible,"no captions behind the gate")
	check(not app.hud.gauge[0].visible or app.hud.measure(app.hud.labels[0].text,44)*app.hud.labels[0].pixel_size<1.38,"controller status clear")
	if rate==90: await capture("welcome")
	right.set_input("ax_button",true)
	frames(2)
	right.set_input("ax_button",false)
	check(not app.checkin.locked and absf(app.offset+y-1.58)<.01,"eye height")
	app.cam.position.x=0.
	app.cam.position.z=0.
	for i in 2:
		trackers[i].set_pose(&"grip",Transform3D(Basis.IDENTITY,app.cam.position+Vector3(.2*(2*i-1),-.23,-.24)),Vector3.ZERO,Vector3.ZERO,XRPose.XR_TRACKING_CONFIDENCE_HIGH)
	await process_frame
	frames(3)
	app.parent_menu()
	select(4)
	check(not app.guided_pad,"opt out")
	select(4)
	select(0)
	frames(4)
	left.set_input("primary",Vector2.UP*-1)
	frames(rate*2)
	check(absf(app.game.z-.98)<.01 and app.game.phase==0,"left stop")
	check(not app.hint.visible and app.hud.labels[1].text==app.hint.text,"one readable prompt")
	if rate==90: await capture("assist")
	left.set_input("grip",.8)
	frames(2)
	check(app.game.phase==1,"first note")
	left.set_input("grip",0.)
	frames(rate*2)
	check(absf(app.game.z+1.12)<.01,"right stop")
	app.xr_suspend()
	var elapsed:float=app.game.elapsed
	frames(rate)
	check(app.game.elapsed==elapsed and not app.voice.live,"suspended")
	left.set_input("primary",Vector2.ZERO)
	right.set_input("grip",.85)
	app.xr_resume()
	frames(rate)
	check(app.checkin.locked and not app.checkin.neutral,"no held grip")
	right.set_input("grip",0.)
	frames(rate)
	right.set_input("ax_button",true)
	frames(1)
	right.set_input("ax_button",false)
	frames(int(rate*.97))
	check(app.game.in_sync(),"cue")
	right.set_input("grip",.8)
	frames(2)
	check(app.game.phase==2,"duet")
	right.set_input("grip",0.)
	left.set_input("primary",Vector2.UP*-1)
	frames(rate*5)
	check(app.zone==-1 and app.journal.has("level0") and not app.voice.live,"station")
	check(app.panel=="practice" and app.coach.lesson==0,"held travel cannot skip training")
	for i in 2:
		trackers[i].set_pose(&"grip",Transform3D(Basis.IDENTITY,Vector3(.23*(2*i-1),.93-app.offset,-.28)),Vector3.ZERO,Vector3.ZERO,XRPose.XR_TRACKING_CONFIDENCE_HIGH)
	await process_frame
	for i in 7:
		left.set_input("primary",Vector2.ZERO)
		right.set_input("primary",Vector2.ZERO)
		left.set_input("grip",0.)
		right.set_input("trigger",0.)
		frames(3)
		match i:
			0: left.set_input("primary",Vector2(0,1))
			1: right.set_input("primary",Vector2.RIGHT)
			2: left.set_input("grip",.82)
			3: right.set_input("trigger",.82)
			4,5:
				trackers[i-4].set_pose(&"grip",Transform3D(Basis.IDENTITY,Vector3(.23*(2*(i-4)-1),1.42-app.offset,-.28)),Vector3.ZERO,Vector3.ZERO,XRPose.XR_TRACKING_CONFIDENCE_HIGH)
				await process_frame
			6: right.set_input("ax_button",true)
		frames(ceili(rate*.25))
		check(app.coach.lesson==i+1,"XR exercise %d at %d Hz"%[i,rate])
	right.set_input("ax_button",false)
	frames(3)
	right.set_input("ax_button",true)
	frames(1)
	check(app.panel=="top" and app.coach.progress(app)==7,"training saved")
	app.queue_free()
	await process_frame
	for t in trackers: XRServer.remove_tracker(t)
	trackers.clear()
	await create_timer(.15).timeout
	boot5(fn)
	check(app.zone==-1 and app.panel=="top" and app.coach.progress(app)==7 and not app.english and not app.voice.live,"second launch")
	if DisplayServer.get_name()!="headless":
		await process_frame
		await RenderingServer.frame_post_draw
	app.queue_free()
	await create_timer(.15).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
