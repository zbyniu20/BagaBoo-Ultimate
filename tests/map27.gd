extends "ultimate.gd"
func run():
	var fn:="user://map27-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	app.journal.mark("level0")
	root.add_child(app)
	app.set_physics_process(false)
	var m=app.wrist
	m.sample(app,.25,true)
	check(not m.visible,"no map on station")
	app.enter(1)
	m.sample(app,.25,true)
	check(not m.visible,"no route spoiler")
	app.enter(-1)
	choose(43)
	choose(2)
	var d=app.hunt
	m.sample(app,.1,true)
	check(not m.visible and m.visited.size()==1,"debounce and fog")
	m.sample(app,.11,true)
	check(m.visible and not m.lines and not m.goal_visible,"no unexplored rooms")
	for i in 20:
		var delta:Vector3=d.center(d.graph[d.start_cell][0])-d.pos
		d.tick(app,.08,Vector2(delta.x,-delta.z).normalized(),[],OPEN,[false,false])
		m.sample(app,.08,false)
	m.sample(app,.25,true)
	check(m.lines==1 and m.visited.size()==2,"explored connection")
	m.sample(app,.03,false)
	check(not m.visible,"lower left hand")
	app.enter(-1)
	app.journal.mark("lock6")
	app.enter(36)
	m.sample(app,.21,true)
	check(m.visible and m.area=="port" and m.visited.is_empty() and m.goal_visible,"port")
	m.global_transform=Transform3D(app.cam.global_basis.scaled(Vector3.ONE*.15),app.cam.global_transform*Vector3(-.25,0,-.7))
	await shoot("portmap")
	app.go("comfort",9)
	app.select()
	m.sample(app,.25,true)
	check(not m.visible and not app.setting("wrist_map"),"opt out")
	var saved=preload("res://scripts/journal.gd").new(fn)
	check(saved.data.wrist_map==false,"persist")
	app.select()
	app.go("")
	m.sample(app,.25,true)
	check(m.visible,"restored")
	app.city.foot=true
	for site in 10:
		seed(27000+site)
		app.street.night.dive(app,site,false)
		d=app.hunt
		m.sample(app,.25,true)
		check(m.visible and m.area=="dive" and m.visited.size()==1 and not m.lines and not m.goal_visible,"fresh fog "+str(site))
		var room=d.start_cell
		var explored:={room:true}
		for step in d.graph.size():
			if room==d.order[0]: break
			room=d.step_to(room,d.order[0])
			# Feed room positions to the map only. Movement is tested in undertow22.
			d.pos=d.center(room)
			explored[room]=true
			m.sample(app,.15,true)
			var links:=0
			for a in explored:
				for b in d.graph[a]:
					if explored.has(b) and a<b: links+=1
			check(m.visited.size()==explored.size() and m.lines==links and m.goal_visible==(room==d.order[0]),"no unvisited hint "+str(site))
		check(m.goal_visible and not d.stage and not app.journal.has("undertow"+str(site)),"seeing the instrument never awards it")
		d.leave(app)
		m.sample(app,.25,true)
		check(m.area=="port" and m.visited.is_empty(),"clear explored rooms on return")
	app.halt_motion()
	check(not m.visible,"focus loss")
	check(m.pt(Vector3.FORWARD).y>0,"north")
	app.queue_free()
	# Let the last queued scene leave the tree before measuring cleanup time.
	await process_frame
	await create_timer(.35).timeout
	for ext in ["",".cfg",".bak",".new",".reserve"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Map27 ",passed,"/",passed+failed)
	quit(int(failed>0))
