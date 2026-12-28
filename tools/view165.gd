extends "view145.gd"
func pictures():
	app.waves.mount(app)
	for i in [1,5,10,15,20,25]:
		app.enter(i)
		app.trail_tick(.016,Vector2.ZERO,[Vector3.UP,Vector3.UP],[0.,0.],[true,true])
		app.cam.global_position=Vector3(0,1.58,.96)
		app.cam.look_at(Vector3(0,2.1,-6))
		await pic("world165-%02d"%i)
	app.enter(-1)
	var actor=app.crew.model(5,false)
	app.crew.dress(actor,0)
	actor.root.position=Vector3(0,0,-1.8)
	actor.root.rotation.y=PI+.28
	actor.head.rotation.y=-.19
	actor.tag.hide()
	for i in 2:
		actor.palms[i].position=Vector3((i*2-1)*.52,.79 if i==0 else .93,-.42)
		actor.palms[i].rotation.x=-.39
		app.crew.solve_arm(actor,i)
	app.cam.global_position=Vector3(.15,1.47,.07)
	app.cam.look_at(Vector3(0,1.29,-1.8))
	app.cam.fov=43.
	app.hud.hide()
	await pic("model165")
	actor.root.free()
	for lang in 8:
		app.apply_language(lang)
		app.waves.open(app)
		var ui=app.waves.ui
		for i in 4: await RenderingServer.frame_post_draw
		assert(ui.view.get_texture().get_image().save_png(OS.get_environment("BBU_SHOTS")+"/wire165-%d.png"%lang)==OK)
		app.waves.close(app)
