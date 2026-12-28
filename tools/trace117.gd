extends "render101.gd"

# Compare injected HUD layout with the full mission and with isolated tick.
func run():
	seed(116)
	app=preload("res://scenes/station.tscn").instantiate()
	var path="user://trace-"+str(OS.get_process_id())
	app.journal=preload("res://scripts/journal.gd").new(path)
	app.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(app)
	app.set_process(false)
	app.set_physics_process(false)
	app.enter(-1)
	var w=app.waves
	w.mount(app)
	for mode in ["mission","without_caption","layout"]:
		w.v.start(app,10,2)
		var frames=[]
		var count=0
		for i in 1200:
			if mode=="without_caption": w.delay=1.
			var start=Time.get_ticks_usec()
			if mode=="layout": w.caption(app,"A ● %.1fs  %d/3\n◇ Crossing  %dm"%[i*.1,i%3,i%18])
			else: app._physics_process(1./72.)
			var dt=Time.get_ticks_usec()-start
			if i>=200:
				frames.append(dt)
				count+=int(dt>2000)
		frames.sort()
		print("TRACE117 ",mode," us ",[frames[499],frames[949],frames[989]]," steps>2ms ",count)
		w.v.leave(app)
	for n in app.find_children("*","",true,false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream=null
	await create_timer(.3).timeout
	app.free()
	await process_frame
	quit()
