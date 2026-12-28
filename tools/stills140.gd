extends "render101.gd"
# Identical level IDs and camera calibration, before the first movement.
# A period of free exploration in 115 is compared with optional Signal in 140.
func run():
	var folder=OS.get_environment("BBU_SHOTS")
	if folder.is_empty(): quit(2);return
	seed(114)
	app=preload("res://scenes/station.tscn").instantiate()
	var path="user://views140-"+str(Time.get_ticks_usec())
	app.journal=preload("res://scripts/journal.gd").new(path)
	app.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(app)
	app.set_process(false)
	app.set_physics_process(false)
	app.cam.fov=65
	app.waves.mount(app)
	var index=0
	for k in [1,5,10,15,20,25,3,7,13,16,23,26]:
		app.enter(-1)
		var pulse=null
		if app.has_method("start_signal"):
			app.call("start_signal",k)
			pulse=app.get("instrument")
			if not pulse: quit(3);return
			pulse.simulate(.02,0)
			pulse.simulate(.02,1)
			pulse.simulate(.02,0)
		else: app.enter(k)
		for f in (24 if index<6 else 1):
			for i in 4:
				if pulse:
					var action=preload("../tests/driver125.gd").command(pulse)
					pulse.simulate(1./48.,action)
					if not pulse.solved: pulse.show(app)
				else: app._physics_process(1./48.)
			app.redraw()
			await RenderingServer.frame_post_draw
			var target=folder+"/view%02d_%02d.png"%[index,f]
			if root.get_texture().get_image().save_png(target)!=OK: quit(4);return
		print("VIEW140 ",index," ",k)
		index+=1
	for n in app.find_children("*","",true,false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream=null
	await create_timer(.4).timeout
	app.free()
	await process_frame
	quit()
