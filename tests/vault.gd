extends "ultimate.gd"
func run():
	var fn:="user://vault-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	app.go("mission",7)
	app.select()
	check(c.job==7,"mission menu")
	app.hud.hide()
	c.pos=c.SITES[7][2]
	for i in 30: app.city_tick(.1,Vector2.ZERO,true)
	check(not c.seals and c.hold==0.,"order")
	var view=app.world.port_view
	for i in 3:
		var site:Vector3=c.SITES[7][i]
		check(c.target()==site and c.active_site(i),"active site")
		c.pos=site+Vector3.BACK*5.
		app.stamp+=.1
		app.city_tick(.02,Vector2.ZERO,true)
		check(view.stations[i].visible and view.dots[i].visible,"visible")
		app.dash.hide()
		app.cam.global_position=c.pos+Vector3.UP*1.55
		app.cam.look_at(site+Vector3.UP*1.98,Vector3.UP)
		await shoot(["key","vault","alarm"][i])
		c.pos=site
		for k in 5: app.city_tick(.1,Vector2.ZERO,true)
		check(c.hold>.4 and c.vault_step()==i,"hold")
		c.pos=site+Vector3.RIGHT*2.7
		app.city_tick(.1,Vector2.ZERO,true)
		check(c.hold==0.,"lost hold")
		c.pos=site
		for k in roundi(10*c.HOLD[i]): app.city_tick(.1,Vector2.ZERO,true)
		check(c.vault_step()==i+1 and c.chasing==(i==1),"alarm")
	c.pos=Vector3.ZERO
	for i in 6: app.city_tick(.1,Vector2.ZERO,true)
	check(c.coins==1800 and c.wins==1 and c.missions==64 and app.journal.has("fog_vault"),"single reward")
	app.enter(36)
	c=app.city
	check(c.coins==1800 and c.missions==64,"persist")
	c.action("mission",2)
	c.pos=c.SITES[2][0]
	c.tick(.01,0,0,false)
	c.pos=Vector3(120,0,0)
	for i in 42: c.tick(.1,0,0,false)
	check(not c.chasing and c.job==2,"escape")
	c.home()
	c.vehicle=7
	c.time=70.
	c.pos=Vector3(0,0,-33)
	app.stamp+=.5
	app.city_tick(.03,Vector2.ZERO,true)
	check(app.world.port_view.dots[2].visible and c.target()==c.CARGO[2],"airboat")
	app.room.guest=1
	app.room.quiet=true
	app.voice.toggle_mic()
	check(not app.voice.live and not app.voice.pending,"quiet")
	app.room.leave()
	app.queue_free()
	await create_timer(.55).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Vault ",passed,"/",passed+failed)
	quit(int(failed>0))
