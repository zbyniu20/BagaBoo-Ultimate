extends "journey.gd"

# Guard against the path through the receiver room sending players back to
# the radio after they solved the room and were caught on the next span.
func run():
	for hz in [72,90]:
		var path:="user://retry29-%d-%d"%[OS.get_process_id(),hz]
		app=preload("res://scenes/station.tscn").instantiate()
		app.journal=preload("res://scripts/journal.gd").new(path)
		app.medal=preload("res://scripts/medal.gd").new(path+".cfg")
		root.add_child(app)
		app.set_physics_process(false)
		app.enter(-1)
		for sample in 20:
			app.journal.data.seed=100+sample*317
			app.enter(3)
			play_route(3,hz,1./hz,[true,true])
			var w=app.walk
			check(w.checkpoint[2]>=w.basin.last,"basin exit protected")
			await process_frame
		app.sound.ambience(-1)
		await process_frame
		app.free()
		await create_timer(.3).timeout
		for ext in ["",".cfg",".bak",".new",".reserve"]:
			if FileAccess.file_exists(path+ext): DirAccess.remove_absolute(path+ext)
	print("Retry29 ",passed,"/",passed+faults)
	quit(int(faults>0))
