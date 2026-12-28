extends "ultimate.gd"
const Coast=preload("res://scripts/coast.gd")
func run():
	var fn:="user://pocket-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var phone=app.phone
	check(app.world.coast.houses.size()==18,"18 interiors")
	c.coins=2500
	for model in [6,7]:
		check(c.action("vehicle",model)=="ok" and c.vehicle==model,"purchase")
		c.restore(c.config())
		check(c.vehicle==model,"vehicle load")
		var car=app.crew.vehicle(app.world,false,model)
		check(car.get_child_count()>0,"vehicle mesh")
	c.pos=Vector3(0,0,-36)
	c.time=70.
	check(c.tick(.01,1.,0.,false)!="water","boat")
	c.home()
	c.time=0.
	for i in 9:
		app.go("break",11)
		app.select()
		check(app.panel=="phone","launch")
		app.select()
		check(phone.mode==0,"camera")
		c.pos=phone.target+Vector3.BACK*6
		c.yaw=0.
		check(c.action("park",-1)=="ok","park")
		c.drive_step(6.,0.)
		check(c.pos.distance_to(phone.target)<.1,"entered")
		app.city_tick(.01,Vector2.ZERO,true)
		app.cam.look_at(phone.subject.global_position,Vector3.UP)
		if i==0: await shoot("ghost")
		for n in 72: app.city_tick(.01,Vector2.ZERO,true)
		check(phone.album==i+1,"record")
		c.drive_step(-6.,0.)
		check(c.action("park",-1)=="ok","leave")
	c.home()
	check(phone.choose(1,c),"sos")
	phone.tick(app,.01)
	c.pos=phone.target
	for i in 102: phone.tick(app,.01)
	check(phone.clears==1,"sos complete")
	phone.clock=140.
	phone.tick(app,.1)
	check(phone.storm,"weather")
	app.enter(36)
	check(app.phone.album==9 and not app.phone.choose(0,app.city),"album restored")
	app.enter(-1)
	check(not app.phone,"clear")
	# Drain deferred audio from the final SOS and the newly opened station
	# while the players still belong to the scene and can release their streams.
	await physics_frame
	await process_frame
	for player in app.find_children("*","",true,false):
		if player is AudioStreamPlayer or player is AudioStreamPlayer3D:
			player.stop()
			player.stream=null
	await create_timer(.2).timeout
	app.queue_free()
	await create_timer(.2).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Pocket ",passed,"/",passed+failed)
	quit(int(failed>0))
