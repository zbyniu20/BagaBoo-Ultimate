extends "journey.gd"
# Original stalled route, only simulated controller strokes outside the basin.
func run():
	for rate in [72,90]:
		var fn="user://edge64-%s-%s"%[OS.get_process_id(),rate]
		app=preload("res://scenes/station.tscn").instantiate()
		app.journal=preload("res://scripts/journal.gd").new(fn)
		app.journal.data.seed=2090345905
		app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
		root.add_child(app)
		app.set_physics_process(false)
		app.enter(21)
		play_route(21,rate,1./rate,[true,true])
		app.queue_free()
		await create_timer(.25).timeout
	print("Edge64 ",passed,"/",passed+faults)
	quit(int(faults>0))
