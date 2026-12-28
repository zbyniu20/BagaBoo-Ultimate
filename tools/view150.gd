extends "view145.gd"
func pictures():
	app.waves.mount(app)
	for i in [1,2,5,15,17,26]:
		app.enter(-1)
		app.start_signal(i)
		var r=app.instrument
		for p in [0,1,0]:
			r.simulate(.05,p)
		r.show(app)
		await pic("tools150-"+str(i))
