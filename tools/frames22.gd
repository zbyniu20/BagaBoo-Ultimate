extends SceneTree
# Only run in an imported working copy with an isolated XDG_DATA_HOME.
# No user save or network access. Requires an actual rendering driver.
var app
var directory:=""
var failures:=0
func _initialize():
	if OS.get_cmdline_user_args().size()!=1 or DisplayServer.get_name()=="headless":
		printerr("Pass an empty output directory and use a graphics driver.")
		quit(1)
		return
	directory=OS.get_cmdline_user_args()[0]
	if not directory.is_absolute_path() or not DirAccess.dir_exists_absolute(directory) or not DirAccess.get_files_at(directory).is_empty():
		quit(1)
		return
	call_deferred("run")

func shot(label:String):
	app.redraw()
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	if pic==null or pic.save_jpg(directory.path_join(label+".jpg"),.90)!=OK: failures+=1

func run():
	var fn:="user://frame22-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	app.go("section",10)
	await shot("station")
	app.go("creature",3)
	await shot("lab")
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var n=app.street.night
	c.foot=true
	c.pos=Vector3(0,0,-6)
	app.city_tick(.05,Vector2.ZERO,true)
	app.go("phone",14)
	await shot("phone")
	app.select()
	app.go("handset",2)
	await shot("inbox")
	n.page=3
	app.go("handset",2)
	await shot("map")
	app.go("")
	n.pin(11)
	c.pos=n.gate(2)+Vector3.BACK*8
	app.city_tick(.1,Vector2.ZERO,true)
	await shot("street")
	c.pos=n.gate(2)
	app.street.use(app)
	if app.hunt:
		app.hunt.shell.animate(.1,app.rig.position,true)
		await shot("hospital")
		var d=app.hunt
		d.pos=d.center(d.order[0])+Vector3.BACK*1.41
		d.tick(app,.03,Vector2.ZERO,[],[0.,0.],[false,false])
		d.action(app)
		d.shell.animate(.1,app.rig.position,true)
		await shot("pulse")
		d.leave(app)
	else: failures+=1
	c.pos=n.Route.MARKET
	app.street.use(app)
	if app.hunt:
		app.hunt.pos=Vector3(0,0,4.7)
		app.hunt.tick(app,.05,Vector2.ZERO,[],[0.,0.],[false,false])
		app.hunt.shell.animate(.1,app.rig.position,true)
		await shot("market")
		app.hunt.leave(app)
	else: failures+=1
	app.enter(-1)
	app.queue_free()
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	quit(int(failures!=0))
