extends "recheck115.gd"
# Warm static camera capture. Keep scene setup identical on 115 and the candidate.
func scene(label):
	await probe(label)
	var draw=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var tris=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	print("VIS140 ",[label,draw,tris,OS.get_static_memory_usage(),get_node_count()])
	if OS.get_environment("BBU_STILLS")=="1":
		var path=OS.get_environment("BBU_SHOTS")+"/bench"+label+".png"
		if root.get_texture().get_image().save_png(path)!=OK: quit(1)
func run():
	seed(114)
	var t=Time.get_ticks_usec()
	app=preload("res://scenes/station.tscn").instantiate()
	var path="user://perf140-"+str(OS.get_process_id())+"-"+str(t)
	app.journal=preload("res://scripts/journal.gd").new(path)
	app.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(app)
	app.set_process(false)
	app.set_physics_process(false)
	app.enter(-1)
	app.cam.fov=65
	await RenderingServer.frame_post_draw
	var ms=(Time.get_ticks_usec()-t)/1000.
	var ev=InputEventKey.new()
	ev.keycode=KEY_V
	ev.pressed=true
	app._unhandled_key_input(ev)
	print("START140 ",[ms,(Time.get_ticks_usec()-t)/1000.,app.waves.page])
	if app.waves.page!="": app.waves.close(app)
	await scene("Station")
	app.enter(1)
	await scene("Early")
	app.enter(-1)
	app.waves.mount(app)
	app.waves.v.start(app,10,2)
	await scene("Platform")
	app.waves.v.leave(app)
	app.journal.mark("lock6")
	app.enter(36)
	await scene("Vehicle")
	app.city.foot=true
	app.city.pos=Vector3(24,0,-12)
	await scene("Street")
	for n in app.find_children("*","",true,false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream=null
	await create_timer(.4).timeout
	app.free()
	await process_frame
	quit()
