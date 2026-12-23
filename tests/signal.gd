extends "ultimate.gd"
func run():
	var fn:="user://echo-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	choose(39)
	app.select()
	check(app.journal.data.mask0==1,"design")
	app.hud.hide()
	app.journal.mark("roofnote")
	for i in 3:
		app.enter(-1)
		choose(36+i)
		check(app.zone==50+i,"chapter")
		var q=app.hunt
		q.tick(app,.03,Vector2.ZERO,[],[0,0],[false,false])
		app.cam.global_position=Vector3(0,1.67,0)
		app.cam.look_at(Vector3(0,2,-13),Vector3.UP)
		if i==2:
			app.cam.global_position=Vector3(6.6,1.65,-4.05)
			app.cam.look_at(Vector3(-2,1.9,-12),Vector3.UP)
		await shoot(["tower","tram","glass"][i])
		check(q.skin[0]==1,"horns")
		if i==0:
			q.clock=3.45
			for k in 12: q.tick(app,.05,Vector2.RIGHT,[],[0,0],[false,false])
			check(q.caught==1,"red light")
		if i==2:
			for k in 380: q.tick(app,.05,Vector2.ZERO,[],[0,0],[false,false])
			check(q.caught==1,"flood")
		for j in 3:
			if i==1:
				for k in 3:
					if q.track!=q.pattern[j]: q.action(app)
				q.arrival=.02
				q.tick(app,.03,Vector2.ZERO,[],[0,0],[false,false])
			else:
				check(q.can(q.anchors[j]),"bell")
				q.pos=q.anchors[j]
				q.action(app)
			check(q.stage==j+1,"step")
		check(q.finished,"finale")
		q.action(app)
		check(app.zone==-1,"return")
	check(app.journal.has("lostkeeper"),"secret ending")
	for i in [44,45]:
		app.enter(i)
		var h=app.hunt
		h.pos=Vector3(0,0,-2 if i==44 else -8)
		h.tick(app,.06,Vector2.ZERO,[],[0,0],[false,false])
		check(h.points[0]>0,"solo practice")
	app.enter(42)
	var board=app.hunt
	board.apply_blocks(app.world,{84:1,87:3},1)
	var original=board.tiles.duplicate()
	for k in 4: check(board.transform_board(app,1),"rotate")
	check(board.tiles==original,"full circle")
	check(board.transform_board(app,2) and board.transform_board(app,0) and board.tiles==original,"mirror undo")
	app.queue_free()
	await create_timer(.55).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Signals ",passed,"/",passed+failed)
	quit(int(failed>0))
