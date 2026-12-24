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
	var fn="user://capture32-"+str(OS.get_process_id())+"-"+str(randi())
	seed(31031)
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	app.journal.data.language="pl"
	root.add_child(app)
	app.set_physics_process(false)
	for i in 7: app.journal.mark("lock"+str(i))
	app.enter(-1)
	app.go("")
	for id in range(1,36):
		app.enter(id)
		app.trail_tick(.02,Vector2.ZERO,[Vector3.UP,Vector3.UP],[0.,0.],[true,true])
		await shot("Trail-"+str(id))
		if id in [7,22,28]:
			var w=app.walk
			w.count=w.basin.first
			w.goal=w.count+1
			var g=w.basin.gallery
			w.pos=g.foot(-1.7,0)
			w.shield=10.
			w.scene_lock.done=true
			w.trials_done=3
			app.trail_tick(.02,Vector2.ZERO,[Vector3.UP,Vector3.UP],[0.,0.],[true,true])
			app.rig.rotation.y=-PI*.5*g.side
			await shot("Gallery-"+str(id))
			w.pos=g.foot(g.run+1.,g.gap)
			app.rig.rotation.y=PI*.5*g.side
			app.trail_tick(.02,Vector2.ZERO,[Vector3.UP,Vector3.UP],[0.,0.],[true,true])
			await shot("Roof-"+str(id))
			# Look at the actual hunter from a controlled spectator position.
			var enemy=app.world.monster
			app.rig.position=enemy.position+enemy.basis.z*3.25
			app.rig.rotation.y=enemy.rotation.y
			await shot("Hunter-"+str(id))
	app.enter(36)
	app.city_tick(.03,Vector2.ZERO,true,[Vector3.ZERO,Vector3.ZERO],[true,true])
	await shot("Dead-Tide")
	app.go("phone",4)
	await shot("Nightwire")
	app.select()
	app.go("handset",2)
	await shot("GPS")
	app.go("phone",19)
	app.select()
	await shot("Quick")
	app.enter(-1)
	app.go("shop")
	app.cam.fov=42
	await shot("Model-C")
	app.free()
	# Let the audio mixer release the last active sample before exit.
	await create_timer(.15).timeout
	for ext in ["",".cfg",".bak",".new",".reserve",".timeline"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	quit()
