extends "views33.gd"
# Screenshots use the live station with a disposable local save and a fixed camera.
func scene(label:String,at:Vector3,aim:Vector3):
	app.city.pos=at
	app.city_tick(.04,Vector2.ZERO,false)
	app.hud.hide()
	app.cam.global_position=at+Vector3.UP*1.56
	app.cam.look_at(aim)
	await shot("BagaBoo34-"+label)

func run():
	if OS.get_cmdline_user_args().is_empty():
		quit(2)
		return
	var fn="user://capture34-"+str(OS.get_process_id())+"-"+str(randi())
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	app.journal.data.language="pl"
	root.add_child(app)
	app.set_physics_process(false)
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var life=app.street.life
	var b=life.blocks
	var e=life.event
	var bay=b.bays[6]
	c.coins=2500
	c.pos=bay
	c.vehicle=9
	b.district=6
	b.service(app,5)
	app.go("")
	c.yaw=-.73
	c.action("park",-1)
	await scene("Warsztat",bay+Vector3(2.24,0,9.52),bay+Vector3.UP*2.52)
	c.pos=b.door(6)
	b.manage(app,0)
	b.manage(app,0)
	app.go("")
	for k in 3: life.progress(app,6)
	b.refresh(app)
	await scene("Dom",b.door(6)+Vector3(-1.6,0,2.4),b.homes[6]+Vector3.UP*1.76)
	for id in [e.MEDIC,e.POWER,e.ECHO,e.STASH]:
		c.pos=Vector3(240,0,-348)
		e.next_kind=id
		e.accept(app)
		await scene(["Awaria","Pomoc","Bramki","Ladunek","Echo"][id],e.target+Vector3(1.34,0,3.8),e.target+Vector3.UP*1.45)
		e.reset(c)
	c.pos=Vector3(-240,0,-12)
	life.law.report(app,3)
	for i in 26: life.tick(app,.03)
	await scene("Patrol",c.pos+Vector3(0,0,2.69),life.law.cars[0].body.position+Vector3.UP*1.54)
	app.free()
	await create_timer(.4).timeout
	quit()
