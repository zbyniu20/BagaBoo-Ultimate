extends "render101.gd"
# Run identically against the 101 Solo and current Solo source copies.
func measure(label,started):
	var times=[]
	for i in 180:
		var t=Time.get_ticks_usec()
		app._physics_process(1./72.)
		if i>=30: times.append(Time.get_ticks_usec()-t)
	times.sort()
	print("CPU115 ",[label,times[75],times[142]])
	await sample(label,started)
func run():
	seed(114)
	var t=Time.get_ticks_usec()
	app=preload("res://scenes/station.tscn").instantiate()
	var path="user://perf-"+str(OS.get_process_id())
	app.journal=preload("res://scripts/journal.gd").new(path)
	app.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(app)
	app.set_process(false)
	app.set_physics_process(false)
	app.enter(-1)
	app.cam.fov=65
	await measure("Station",t)
	t=Time.get_ticks_usec()
	app.waves.mount(app)
	app.waves.v.start(app,10,2)
	await measure("Platform",t)
	app.waves.v.leave(app)
	app.journal.mark("lock6")
	t=Time.get_ticks_usec()
	app.enter(36)
	await measure("Vehicle",t)
	t=Time.get_ticks_usec()
	app.city.foot=true
	app.city.pos=Vector3(24,0,-12)
	await measure("Street",t)
	app.hud.hide()
	app.dash.hide()
	t=Time.get_ticks_usec()
	app.cam.global_position=Vector3(18,19,-9)
	app.cam.look_at(Vector3(0,0,-24))
	await sample("Skyline",t)
	if FileAccess.file_exists("res://scripts/last_train.gd"):
		app.enter(-1)
		app.cam.rotation=Vector3.ZERO
		app.cam.position=Vector3(0,1.58,0)
		t=Time.get_ticks_usec()
		app.waves.v.start(app,11,0)
		await measure("LastTrain",t)
	for n in app.find_children("*","",true,false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream=null
	await create_timer(.4).timeout
	app.free()
	await process_frame
	quit()
