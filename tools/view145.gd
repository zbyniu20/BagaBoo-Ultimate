extends "render101.gd"
func run():
	seed(114)
	app=preload("res://scenes/station.tscn").instantiate()
	var path="user://views-"+str(Time.get_ticks_usec())
	app.journal=preload("res://scripts/journal.gd").new(path)
	app.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(app)
	app.set_process(false)
	app.set_physics_process(false)
	app.enter(-1)
	app.cam.fov=65
	await pictures()
	for n in app.find_children("*","",true,false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream=null
	await create_timer(.4).timeout
	app.free()
	await process_frame
	quit()
func pic(label):
	app.redraw()
	for i in 4: await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	assert(im.save_png(OS.get_environment("BBU_SHOTS")+"/"+label+".png")==OK)
	print("SHOT ",label)
func pictures():
	app.waves.mount(app)
	app.waves.v.start(app,10,2)
	await pic("platform145")
	app.waves.v.leave(app)
	app.journal.mark("lock6")
	app.enter(36)
	for i in 60: app._physics_process(.016)
	await pic("vehicle145")
