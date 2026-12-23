extends "ultimate.gd"
func run():
	var fn:="user://quay-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	for i in 3:
		app.enter(-1)
		choose(40+i)
		check(app.zone==54+i,"section")
		var q=app.hunt
		app.hud.hide()
		app.cam.global_position=Vector3(0,1.62,1.54)
		app.cam.look_at(Vector3(0,1.25,-6),Vector3.UP)
		await shoot("pier"+str(i))
		for j in 8:
			if i==1: q.aim=q.marker.position.x
			if i==2: q.aim=1.71*sin((q.clock+.72)*1.36)
			q.tick(app,.01,Vector2.ZERO,[],OPEN,[false,false])
			q.action(app)
			q.action(app)
			check(q.shots==j+1,"one shot")
			for n in 360:
				q.tick(app,1./[30,72,90,120][j%4],Vector2.ZERO,[],OPEN,[false,false])
				if not q.flight: break
			q.update_scene(.01)
			check(not q.flight and q.ball.position.is_finite(),"settled")
		print("Pier score ",i," ",q.score)
		check(q.best>=q.LIMITS[i] and app.journal.has(q.key),"medal")
		q.action(app)
		check(q.shots==0 and q.score==0,"restart")
		q.aim=0.
		var hands=[q.spawn(),q.spawn()]
		q.tick(app,.01,Vector2.ZERO,hands,OPEN,OK_HANDS)
		q.tick(app,.01,Vector2.ZERO,hands,[.8,0.],OK_HANDS)
		check(q.holder==0,"grip")
		q.tick(app,.01,Vector2.ZERO,hands,OPEN,[false,false])
		check(q.shots==0 and q.holder<0,"cancel")
		q.tick(app,.01,Vector2.ZERO,hands,OPEN,OK_HANDS)
		q.tick(app,.01,Vector2.ZERO,hands,[0.,.86],OK_HANDS)
		hands[1].z-=.12
		q.tick(app,.02,Vector2.ZERO,hands,OPEN,OK_HANDS)
		check(q.flight and q.velocity.z<0,"hand velocity")
	app.queue_free()
	await create_timer(.55).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Pier ",passed,"/",passed+failed)
	quit(int(failed>0))
