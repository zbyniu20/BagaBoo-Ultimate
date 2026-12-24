extends "views33.gd"
# Screenshots use the live station with a disposable local save and a fixed camera.
func run():
	if OS.get_cmdline_user_args().is_empty():
		quit(2)
		return
	var fn="user://capture35-"+str(OS.get_process_id())+"-"+str(randi())
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	app.journal.data.language="pl"
	root.add_child(app)
	app.set_physics_process(false)
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var d=app.street.drive
	for id in [4,1,3,2,5,8,6,0,7]:
		c.home()
		c.pos=d.Road.center(id,0.)*Vector3(1,0,1)
		d.choose(app,id+1)
		app.city_tick(.03,Vector2.ZERO,false)
		d.along=29. if id in [4,1,3,5,6,7] else 7.
		d.locate(c,0.)
		app.city_tick(.03,Vector2.ZERO,false)
		app.cam.position=Vector3(0,1.53,0)
		app.cam.rotation=Vector3(-.12,0,0)
		app.hud.hide()
		await shot("Route"+str(id))
		if id in [4,6,1]:
			app.cam.global_position=d.point(d.along)+Vector3(-11,7,-6)
			app.cam.look_at(d.point(d.along+15.))
			await shot("Span"+str(id))
		d.end(app,false)
	c.foot=true
	for i in [0,4,8]:
		c.pos=app.street.life.blocks.door(i)
		app.street.use(app)
		var room=app.hunt
		room.pos=room.cellar.LIFT
		room.action(app)
		app.hud.hide()
		app.cam.global_position=Vector3(-1,-10.4,4.8)
		app.cam.look_at(Vector3(0,-10.3,0))
		await shot("Cellar"+str(i))
		room.leave(app)
	app.free()
	await create_timer(.4).timeout
	quit()
