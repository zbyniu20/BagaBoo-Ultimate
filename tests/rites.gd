extends "ultimate.gd"
func run():
	var fn:="user://quay-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	var codes:={}
	var actions:={}
	for id in range(1,36):
		if id>=30: app.journal.mark("lock"+str(id-30))
		app.enter(id)
		var w=app.walk
		var r=app.ritual
		if id==1:
			check(not r.enabled,"opt-in")
			app.go("break",4)
			app.select()
		if id in [6,14,24]:
			app.hud.hide()
			app.cam.global_position=Vector3(.1,1.67,.04)
			app.cam.look_at(Vector3(0,1.55,-4),Vector3.UP)
			await shoot("rite"+str(id))
		check(r.enabled and r.code.length()==3,"score")
		codes[r.code]=true
		for i in 3:
			var verb=r.code[i]
			actions[verb]=true
			check(w.allowed(r.origin),"reachable")
			w.pos=r.origin+Vector3.RIGHT*4
			check(not r.perform(.05,w,[null,null],0.,1.),"reject outside")
			for n in 95:
				r.animate(app,.0)
				w.pos=r.aim
				var low=Vector3.UP*1.1
				var high=Vector3.UP*1.76
				var hands:=[high,high]
				match verb:
					"L": hands[0]=low
					"R": hands[1]=low
					"A": hands[n%2]=low
					"D","B","C": hands=[low,low]
					"E": w.decoy=2.
					"X":
						if n>0: w.pos+=Vector3.BACK*1.07
				app.cam.global_position=r.eye.position+Vector3.BACK*2
				app.cam.rotation.y=PI if verb=="H" else 0.
				r.tick(app,.05,hands,0.)
				if r.step>i: break
			check(r.step==i+1,"verb "+verb)
			w.decoy=0
		check(r.done and app.journal.has("rite"+str(id)) and w.shield>=5,"reward")
	check(codes.size()==35 and actions.size()==15,"coverage")
	app.enter(1)
	check(app.ritual.done and not app.ritual.enabled,"no duplicate")
	app.enter(1,"NNENN")
	check(not app.ritual,"custom route unchanged")
	app.queue_free()
	await create_timer(.55).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Rites ",passed,"/",passed+failed)
	quit(int(failed>0))
