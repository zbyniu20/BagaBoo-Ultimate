extends SceneTree
# Fixed camera fixture for relative comparisons only. No XR frame timing.
var app
func _initialize(): call_deferred("run")
func sample(tag:String,load_us:int):
	await RenderingServer.frame_post_draw
	var ms=(Time.get_ticks_usec()-load_us)/1000.
	for i in 6: await RenderingServer.frame_post_draw
	var times=[]
	var prev=Time.get_ticks_usec()
	for i in 30:
		await RenderingServer.frame_post_draw
		var now=Time.get_ticks_usec()
		times.append((now-prev)/1000.)
		prev=now
	times.sort()
	var image=root.get_texture().get_image()
	var dark=0
	var colors={}
	for x in 40:
		for y in 24:
			var c=image.get_pixel(image.get_width()*x/40,image.get_height()*y/24)
			dark+=int(c.get_luminance()<.015)
			colors[c.to_html()]=true
	print("BENCH101 ",[tag,ms,times[15],times[28],RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),OS.get_static_memory_usage(),dark,colors.size()])
	if image.save_png(OS.get_environment("BBU_SHOTS")+"/"+tag+".png")!=OK or colors.size()<20 or dark>935:
		printerr("FAIL output ",tag)
		quit(1)
func run():
	seed(101)
	var start=Time.get_ticks_usec()
	app=preload("res://scenes/station.tscn").instantiate()
	var path="user://bench-"+str(OS.get_process_id())
	app.journal=preload("res://scripts/journal.gd").new(path)
	app.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(app)
	app.set_process(false)
	app.set_physics_process(false)
	app.enter(-1)
	app.cam.fov=65
	await sample("Station",start)
	app.journal.mark("lock6")
	start=Time.get_ticks_usec()
	app.enter(36)
	app.city.foot=true
	app.city.pos=Vector3(24,0,-12)
	for t in 8: app._physics_process(.02)
	app.hud.hide()
	app.dash.hide()
	app.cam.global_position=Vector3(23,1.66,-13)
	app.cam.look_at(Vector3(14,3,-23))
	await sample("Street",start)
	start=Time.get_ticks_usec()
	app.cam.global_position=Vector3(18,19,-9)
	app.cam.look_at(Vector3(0,0,-24))
	await sample("Skyline",start)
	for player in app.find_children("*","",true,false):
		if player is AudioStreamPlayer or player is AudioStreamPlayer3D:
			player.stop()
			player.stream=null
	await create_timer(.35).timeout
	app.queue_free()
	await process_frame
	await process_frame
	quit()
