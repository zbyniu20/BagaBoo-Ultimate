extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var base := "user://repeat-%d"%OS.get_process_id()
	var app = preload("res://scenes/station.tscn").instantiate()
	app.journal = preload("res://scripts/journal.gd").new(base)
	app.medal = preload("res://scripts/medal.gd").new(base+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	var baseline := 0
	var total := 0
	var duration := 60.0 if OS.get_cmdline_user_args().is_empty() else float(OS.get_cmdline_user_args()[0])
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec()-start < 1000*duration or total<30:
		app.enter(1+total%29)
		for frame in 36: app._physics_process(1./90)
		app.enter(-1)
		app.arcade(total%16)
		for frame in 9: app._physics_process(1./90)
		app.go("top")
		await process_frame
		await process_frame
		total+=1
		var usage := OS.get_static_memory_usage()
		if total==25: baseline = usage
		if total%300==0: print("lap ",total,"  bytes ",usage)
		if baseline and usage-baseline>32*1024*1024:
			printerr("growth >32 MiB")
			quit(1)
			return
		OS.delay_msec(40)
	print("endurance ",total," loops / ",(Time.get_ticks_msec()-start)/1000.," s / growth bytes ",OS.get_static_memory_usage()-baseline)
	app.queue_free()
	await create_timer(.3).timeout
	if FileAccess.file_exists(base): DirAccess.remove_absolute(base)
	quit()
