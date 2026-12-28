extends "render101.gd"
# Time input + logic + rendering in the same frame, with identical positions.
func measure(label):
	var times=[]
	var physics=[]
	var last=Time.get_ticks_usec()
	for i in 180:
		var start=Time.get_ticks_usec()
		app._physics_process(1./72.)
		var step=Time.get_ticks_usec()-start
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		if i>=30:
			times.append((now-last)*.001)
			physics.append(step)
		last=now
	times.sort()
	physics.sort()
	print("LIVE145 ",[label,times[74],times[142],physics[74],physics[142],RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),OS.get_static_memory_usage()])
func run():
	seed(114)
	var t=Time.get_ticks_usec()
	app=preload("res://scenes/station.tscn").instantiate()
	var path="user://profile145-"+str(t)
	app.journal=preload("res://scripts/journal.gd").new(path)
	app.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(app)
	app.set_process(false)
	app.set_physics_process(false)
	app.enter(-1)
	app.cam.fov=65
	await RenderingServer.frame_post_draw
	print("START145 ",(Time.get_ticks_usec()-t)*.001)
	app.waves.mount(app)
	app.waves.v.start(app,10,2)
	await measure("Platform")
	app.waves.v.leave(app)
	app.journal.mark("lock6")
	app.enter(36)
	await measure("Vehicle")
	app.city.foot=true
	app.city.pos=Vector3(24,0,-12)
	await measure("Street")
	app.enter(1)
	await measure("Trail")
	for n in app.find_children("*","",true,false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream=null
	await create_timer(.4).timeout
	app.free()
	await process_frame
	quit()
