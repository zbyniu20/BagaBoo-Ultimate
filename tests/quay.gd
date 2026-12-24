extends "ultimate.gd"
func run():
	var fn:="user://quay-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(49)
	check(app.zone!=49,"locked")
	app.journal.mark("lock6")
	app.enter(36)
	app.go("break",12)
	app.select()
	check(app.zone==49,"city link")
	var q=app.hunt
	app.hud.hide()
	q.tick(app,.03,Vector2.ZERO,[],[0,0],[false,false])
	app.cam.global_position=Vector3(1,1.67,4)
	app.cam.look_at(Vector3(-3,1.8,-7),Vector3.UP)
	await shoot("quay")
	for i in 6:
		for j in 81: check(q.can(q.targets[i]*Vector3(j/80.,1,1)),"walk in")
		q.pos=q.ladder[i]
		check(q.can(q.pos),"approach ladder")
		q.action(app)
		check(q.pos.y>3 and q.can(q.pos),"roof")
		q.action(app)
		check(q.pos.y==0 and q.can(q.pos),"street")
	for i in 4:
		q.pos=q.targets[i]
		q.action(app)
		check(q.task==i,"job")
		for j in 3:
			q.pos=q.destination()
			check(q.can(q.pos),"drop")
			q.update_scene(.1)
			if i==1:
				q.action(app)
				check(q.stage==j,"no instant aid")
				for k in 15: q.update_scene(.1)
			if i==2 and j==1:
				for k in 60:
					if sin(q.clock*1.6)>.2: break
					q.update_scene(.1)
			q.action(app)
		check(q.task<0 and app.journal.has("quay"+str(i)),"paid")
	q.pos=q.targets[4]
	q.action(app)
	q.pos=q.targets[5]
	q.action(app)
	check(app.journal.has("boots") and app.journal.has("flat") and q.balance()==26,"shops")
	q.pos=q.targets[3]
	q.action(app)
	q.pos=Vector3.ZERO
	q.heat=1.
	q.update_scene(0.)
	check(q.task<0 and q.balance()==26,"catch")
	for i in 900: q.update_scene(.05)
	check(q.day>=2,"weather cycle")
	app.enter(49)
	check(app.hunt.pos==app.hunt.targets[5],"home")
	app.queue_free()
	await create_timer(.55).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Quay ",passed,"/",passed+failed)
	quit(int(failed>0))
