extends SceneTree
# Decide exclusively from visible HUD labels. The desktop camera and simulated
# Touch trackers are the fixtures. All gameplay goes through the real XR input.
var app
var trackers:=[]
var passed:=0
var failed:=0
var hz:=72
func _initialize(): call_deferred("run")
func check(ok,label):
	if ok: passed+=1
	else:
		failed+=1
		printerr("FAIL ",label)
func read_row(i:int)->String:
	var label=app.hud.labels[i]
	return label.text.strip_edges() if label.is_visible_in_tree() and label.modulate.a>.1 else ""

func set_hands(left_y:float,right_y:float):
	for i in 2:
		var hand:=Vector3(.24*(2*i-1),left_y if i==0 else right_y,-.27)
		trackers[i].set_pose(&"grip",Transform3D(Basis.IDENTITY,hand),Vector3.ZERO,Vector3.ZERO,XRPose.XR_TRACKING_CONFIDENCE_HIGH)

func step(duration:float):
	for j in maxi(1,roundi(duration*hz)): app._physics_process(1./hz)
func neutral():
	for controller in trackers:
		for key in ["ax_button","by_button","primary_click"]: controller.set_input(key,false)
		controller.set_input("primary",Vector2.ZERO)
		controller.set_input("grip",0.)
		controller.set_input("trigger",0.)
func capture(name):
	if OS.get_cmdline_user_args().is_empty() or hz!=72: return
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]+name+".png")==OK,"capture "+name)

func trial():
	var fn="user://arrival101-%d-%d-%d"%[OS.get_process_id(),hz,randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.set_process(false)
	app.cam.position=Vector3(0,1.58,0)
	app.cam.rotation=Vector3.ZERO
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
	app.xr=true
	app.sim=false
	neutral()
	set_hands(1.,1.)
	await process_frame
	step(.6)
	if hz==90:
		trackers[0].set_input("ax_button",true)
		step(.08)
		neutral()
		step(.5)
	var gate=read_row(2)
	check(gate.contains("Begin" if hz==72 else "Rozpocznij"),"gate "+gate)
	if gate.begins_with("A"):
		trackers[1].set_input("ax_button",true)
		step(.07)
		neutral()
		step(.2)
	check(not read_row(0).contains("◇"),"no immediate hint")
	step(8.7)
	check(read_row(0).contains("◇") and read_row(2).begins_with("L ↑"),"specific help after idle")
	await capture("arrival")
	var premature:=false
	var released:=false
	var finished:=false
	var pressed:=false
	var lost_prompt:=false
	var tutorial:=false
	var blocked_lesson:=false
	var last:=""
	for cycle in 300:
		var cue=read_row(2)
		if cue!=last:
			if not cue.is_empty() and not cue.contains("m"): print("HUD ",hz," ",cue)
			last=cue
		neutral()
		if read_row(4).contains("ENTER"):
			finished=true
			break
		if read_row(4).contains("Skip") or read_row(4).contains("Pomiń"):
			tutorial=true
			if not blocked_lesson and cue.ends_with("↑"):
				step(5.5)
				check(read_row(3).contains("0.2 s"),"practice duration hint")
				await capture("training")
				blocked_lesson=true
			if cue=="L ↑    R ↓": set_hands(1.48,.91)
			elif cue=="L ↑    R ↑": set_hands(1.48,1.48)
			elif cue.ends_with("↑"): trackers[0].set_input("primary",Vector2(0,1))
			elif cue.ends_with("→"): trackers[1].set_input("primary",Vector2.RIGHT)
			elif cue.contains("GRIP"): trackers[0].set_input("grip",.9)
			elif cue.contains("TRIGGER"): trackers[1].set_input("trigger",.9)
			elif cue=="A": trackers[1].set_input("ax_button",true)
			await process_frame
			step(.24)
			continue
		if cue.begins_with("L ↑") or cue.begins_with("L ↓"):
			trackers[0].set_input("primary",Vector2(0,1 if cue.contains("↑") else -1))
		elif cue.begins_with("L GRIP"):
			lost_prompt=not read_row(0).contains("◇")
			trackers[0].set_input("grip",.9)
		elif cue.contains("◷") and not premature:
			premature=true
			trackers[1].set_input("grip",.9)
			step(.25)
			released=read_row(2).contains("R GRIP") and not read_row(2).contains("×")
		elif cue.begins_with("R GRIP") and cue.contains("×"):
			await capture("cue")
			pressed=true
			trackers[1].set_input("grip",.9)
		step(.1)
	check(lost_prompt,"idle hint clears on progress")
	check(premature and released,"early press produces release instruction")
	check(pressed and tutorial,"timed tap then bridge")
	check(finished and blocked_lesson,"complete all seven lessons from visible controls")
	check(app.journal.has("level0") and app.journal.data.get("training28")==7,"saved completion")
	for t in trackers: XRServer.remove_tracker(t)
	trackers.clear()
	app.xr=false
	app.queue_free()
	await create_timer(.24).timeout

func run():
	for rate in [72,90]:
		hz=rate
		await trial()
	print("Arrival101 ",passed,"/",passed+failed)
	quit(int(failed>0))
