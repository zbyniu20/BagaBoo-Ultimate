extends "ultimate.gd"
func run():
	var fn:="user://whisper-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	app.room.access=preload("lab_access.gd").new()
	root.add_child(app)
	app.set_physics_process(false)
	var loud:=PackedByteArray()
	loud.resize(480)
	loud.fill(182)
	app.voice.measure(loud)
	check(not app.voice.loud(),"mic off")
	for id in range(1,36):
		if id>=30: app.journal.mark("lock"+str(id-30))
		app.enter(id)
		var walk=app.walk
		var p=walk.passage
		check(is_instance_valid(p.gate),"branch "+str(id))
		if not p.gate: continue
		var dest:Vector3=p.origin+p.side*4.
		check(not walk.allowed(dest),"closed")
		walk.pos=p.origin+p.side*.8
		for i in 51: p.tick(app,.01,[p.sign_pos-walk.pos,null])
		check(p.opened and walk.allowed(dest),"open")
		walk.pos=dest
		p.tick(app,.01,[null,Vector3.UP*1.18])
		check(walk.shield>=5. and app.journal.has("whisper"+str(id)),"rescue")
		walk.pos=Vector3.ZERO
		walk.hunter.total=1
		p.tick(app,.01,[null,null])
		check(p.echo.root.visible,"mimic")
		app.journal.data.quiet_effects=true
		p.tick(app,.01,[null,null])
		check(not p.echo.root.visible,"calm")
		app.journal.data.quiet_effects=false
		await process_frame
	app.queue_free()
	await create_timer(.2).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Whisper ",passed,"/",passed+failed)
	quit(int(failed>0))
