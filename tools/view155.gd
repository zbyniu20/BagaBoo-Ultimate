extends "view145.gd"
func pictures():
	app.waves.mount(app)
	for i in 6:
		app.enter(-1)
		app.start_signal(i*5+1)
		var r=app.instrument
		r.hunter.sense(Vector3.LEFT*.25,1,1,"",true)
		for j in 17: r.play(app,.05,Vector2.ZERO,[],[],[true,true],false)
		# Inspect the actual animated actor in the level, beyond the tool grips.
		app.cam.global_position=r.guard.global_position+Vector3(.24,1.42,2.38)
		app.cam.look_at(r.guard.global_position+Vector3.UP*1.54)
		await pic("visitor155-"+str(i))
