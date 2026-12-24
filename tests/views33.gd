extends SceneTree
# Controlled local test scenes. Enter through the normal station scene with a throwaway save.
var app
func _initialize(): call_deferred("run")
func shot(label):
	app.flash_time=0.
	app.redraw()
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	var v=root
	var target=OS.get_cmdline_user_args()[0]+"/"+label+".png"
	var im=v.get_texture().get_image()
	if im.save_png(target)!=OK: quit(1)
	print("VIEW ",label," ",v.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)," ",v.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME))

func run():
	if OS.get_cmdline_user_args().is_empty():
		printerr("Pass an existing output directory after --")
		quit(2)
		return
	var fn="user://capture33-"+str(OS.get_process_id())+"-"+str(randi())
	seed(31031)
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	app.journal.data.language="pl"
	root.add_child(app)
	app.set_physics_process(false)
	for i in 7: app.journal.mark("lock"+str(i))
	app.enter(36)
	app.city.foot=true
	app.hud.hide()
	for id in [7,6,2,1,4,0,8,5,3]:
		var place:Vector3=app.street.night.hub(id)
		var pin=app.world.coast.crowns[id].position
		if id==2: place.z+=6.
		if id==7: place.z-=8.
		app.city.pos=place
		app.city_tick(.03,Vector2.ZERO,true,[Vector3.ZERO,Vector3.ZERO],[true,true])
		app.world.coast.update(place)
		app.cam.global_position=place+Vector3.UP*1.65
		app.cam.look_at(pin+Vector3.UP*(13. if id==4 else 6.))
		await shot("City-"+str(id))
	app.city.pos=Vector3(6,0,-2.65)
	app.street.use(app)
	if app.hunt:
		app.hud.hide()
		app.cam.global_position=Vector3(-5.4,1.55,0)
		app.cam.look_at(Vector3(-10,1.3,0))
		await shot("Wing")
		app.cam.global_position=Vector3(-6,1.55,2.7)
		app.cam.look_at(Vector3(-7,1.3,-4.3))
		await shot("Room")
		app.hunt.leave(app)
	app.cam.position=Vector3(0,1.58,0)
	app.cam.rotation=Vector3.ZERO
	app.city.pos=Vector3(-240,0,-12)
	app.city.yaw=0.
	app.street.board.choose(app,3)
	app.city.pos=app.street.board.target
	app.city_tick(.03,Vector2.ZERO,false,[Vector3.ZERO,Vector3.ZERO],[true,true])
	app.hud.hide()
	await shot("Hunt")
	app.free()
	await create_timer(.4).timeout
	quit()
