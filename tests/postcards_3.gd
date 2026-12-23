extends "ultimate.gd"
# Optional gallery, not a performance benchmark. Use a fresh profile and
# override the camera to show the structures beyond the driver's seat.
func frame(name:String,at:Vector3,target:Vector3):
	app.cam.global_position=at
	app.cam.look_at(target,Vector3.UP)
	await shoot(name)

func run():
	if OS.get_cmdline_user_args().is_empty():
		quit(2)
		return
	var fn:="user://gallery-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.hud.hide()
	app.journal.mark("lock6")
	app.enter(36)
	for i in [2,3,7,8]:
		var at:Vector3=app.world.coast.SPOTS[i]
		app.city.pos=at+Vector3.BACK*6
		app.city_tick(.01,Vector2.ZERO,true)
		app.world.animate(2.,at)
		app.world.horizon.tick(5.*i,at,app.env,false,false)
		app.dash.hide()
		await frame("quarter"+str(i),at+Vector3(6,5,7),at+Vector3(0,3,-4))
		await frame("skyline"+str(i),at+Vector3(6,15,12),at+Vector3(-10,6,-6))
		if i==7: await frame("relay",at+Vector3(0,1.66,1.71),at+Vector3(0,1.53,-2))
	app.enter(38)
	app.hunt.enemy=Vector3(-1,0,-2.5)
	app._physics_process(.02)
	await frame("pursuit",Vector3(.34,1.52,.25),Vector3(-1,1.1,-2.5))
	await frame("grid",Vector3(10,4,1),Vector3(-2,1,-7))
	app.queue_free()
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Gallery ",passed,"/",passed+failed)
	quit(int(failed>0))
