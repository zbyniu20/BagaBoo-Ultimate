extends "render101.gd"
# More samples for the noisy tails of the platform and vehicle distributions.
func probe(tag):
	for i in 45: await RenderingServer.frame_post_draw
	var ms=[]
	var calls=[]
	var last=Time.get_ticks_usec()
	for i in 150:
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		ms.append((now-last)*.001)
		last=now
	for i in 1200:
		var t=Time.get_ticks_usec()
		app._physics_process(1./72.)
		if i>=200: calls.append(Time.get_ticks_usec()-t)
	calls.sort()
	ms.sort()
	print("RECHECK ",[tag,ms[74],ms[142],calls[499],calls[949]])
func run():
	seed(114)
	app=preload("res://scenes/station.tscn").instantiate()
	var path="user://recheck-"+str(OS.get_process_id())
	app.journal=preload("res://scripts/journal.gd").new(path)
	app.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(app)
	app.set_process(false)
	app.set_physics_process(false)
	app.enter(-1)
	app.cam.fov=65
	app.waves.mount(app)
	app.waves.v.start(app,10,2)
	await probe("Platform")
	app.waves.v.leave(app)
	app.journal.mark("lock6")
	app.enter(36)
	await probe("Vehicle")
	for n in app.find_children("*","",true,false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream=null
	await create_timer(.4).timeout
	app.free()
	await process_frame
	quit()
