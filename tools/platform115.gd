extends SceneTree
# Identical spatial fixtures. Never used to complete either mission.
const VIEWS=[
	[Vector3(0,0,12),Vector3(0,1.24,9)],
	[Vector3(-2,0,7),Vector3(-3,1,5)],
	[Vector3(2,0,7),Vector3(3,1.26,5)],
	[Vector3(0,0,2),Vector3(0,1,-6)],
	[Vector3(-3,0,-3),Vector3(-4,1,-6)],
	[Vector3(2.4,0,-9),Vector3(0,1,-15)]]
func _initialize(): call_deferred("run")
func run():
	var old="reference" in OS.get_cmdline_user_args()
	var app=preload("res://scenes/station.tscn").instantiate()
	var path="user://compare-"+str(OS.get_process_id())
	app.journal=preload("res://scripts/journal.gd").new(path)
	app.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(app)
	app.set_process(false)
	app.set_physics_process(false)
	app.enter(-1)
	app.waves.mount(app)
	var v=app.waves.v
	if not v.start(app,10 if old else 11,2 if old else 0):
		quit(1)
		return
	app.cam.fov=65.
	app.hud.hide()
	app.waves.hud.hide()
	var index=0
	for h in [1.12,1.65]:
		for view in VIEWS:
			app.cam.global_position=view[0]+Vector3.UP*h
			app.cam.look_at(view[1])
			for i in 5: await RenderingServer.frame_post_draw
			var frame=root.get_texture().get_image()
			var colors={}
			var edges=0
			for i in 40:
				for j in 24:
					var x=i*16
					var y=j*15
					var c=frame.get_pixel(x,y)
					colors[c.to_html()]=true
					if absf(c.get_luminance()-frame.get_pixel(x+8,y).get_luminance())>.08: edges+=1
			var draws=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			print("VIEW115 ",[index,h,draws,colors.size(),edges,OS.get_static_memory_usage()])
			if frame.save_png(OS.get_environment("BBU_SHOTS")+"/pair%d.png"%index)!=OK or colors.size()<12:
				quit(1)
				return
			index+=1
	for n in app.find_children("*","",true,false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream=null
	await create_timer(.3).timeout
	app.free()
	await process_frame
	quit()
