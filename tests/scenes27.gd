extends "ultimate.gd"
# Stage close-ups are scene fixtures. Journey covers uninterrupted traversal.
const Driver=preload("crossing_driver.gd")
const Words=preload("res://scripts/crossing_words.gd")
func run():
	var fn:="user://scenes27-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.journal.mark("level0")
	for i in 7: app.journal.mark("lock"+str(i))
	app.apply_language(1)
	for id in range(1,36):
		app.enter(id)
		var w=app.walk
		w.goal=4
		w.count=3
		w.scene_lock.done=true
		w.link_trial()
		var c=w.trial
		var forward:Vector3=w.points[3].direction_to(w.points[4])
		w.pos=w.target()-forward*1.1
		app.rig.rotation.y=atan2(-forward.x,-forward.z)
		app.rig.position=w.pos
		app.cam.rotation.x=-.23
		check(c and c.root.is_inside_tree() and w.allowed(w.pos),"scene "+str(id))
		for i in 2:
			check(c.pad(i).distance_to(c.plates[i].global_position)<.01,"touch volume")
			check(w.allowed(c.origin+c.right*.35*(2*i-1)),"walkable lane")
		for i in 15: c.update(.04,w.pos,[Vector3.UP*1.35,Vector3.UP*1.35])
		check(not c.solved and c.active,"no skipped trial")
		app.world.token.hide()
		app.flash_time=0.
		app.redraw()
		await shoot("level%02d"%id)
		app.halt_motion()
		w.fail()
		check(w.trial==null and not is_instance_valid(c.root),"retry releases scene")
		app.enter(-1)
		app.enter(id)
		check(app.walk.goal==1 and not app.walk.completed,"reentry")
		if id%4==0: await process_frame
	for i in 10:
		app.enter(-1)
		choose(43)
		choose(i)
		var d=app.hunt
		check(d and d.site==i,"dive entry")
		d.stage=2
		d.pos=d.center(d.order[2])+Vector3.BACK*1.1
		d.tick(app,.03,Vector2.ZERO,[],OPEN,[false,false])
		d.action(app)
		check(d.trial27.root.visible and not d.lock.opened,"third dial blocked")
		await shoot("dive%02d"%i)
	for k in range(25,28):
		app.enter(-1)
		choose(k)
		var h=app.hunt
		check(h.mode==k+14 and h.shade.visible and not h.online,"offline bot")
		for frame in 1300:
			var dest:Vector3=h.enemy if k==26 else h.PADS[h.step%3] if k==27 else Vector3(10,0,2)
			var path=h.nav.get_point_path(Vector2i(roundi(h.pos.x),roundi(h.pos.z)),Vector2i(roundi(dest.x),roundi(dest.z)))
			var aim:Vector3=dest if path.size()<2 else Vector3(path[1].x,0,path[1].y)
			var delta:Vector3=aim-h.pos
			h.tick(app,.06,Vector2(delta.x,-delta.z).normalized(),[],OPEN,[false,false])
			if h.phase==3: break
		check(h.phase==3 and h.winner==h.team and app.journal.has("practice27_"+str(k+14)),["solo outcome",k,h.winner,h.step,h.points,h.pos])
		for frame in 72:
			if app.hunt!=h: break
			h.tick(app,.06,Vector2.ZERO,[],OPEN,[false,false])
		check(app.hunt!=h and app.hunt.phase==2,"rematch")
	for idx in 8:
		app.apply_language(idx)
		for i in range(1,Words.ROWS.size()):
			app.hud.show_text(["",Words.t(i),"","",""],false)
			var label=app.hud.labels[1]
			check(label.text!="" and app.hud.measure(label.text,label.font_size)*label.pixel_size<2.1,"fit %d/%d"%[idx,i])
	app.queue_free()
	await create_timer(.35).timeout
	for ext in ["",".cfg",".bak",".new",".reserve"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Scenes27 ",passed,"/",passed+failed)
	quit(int(failed>0))
