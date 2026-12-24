extends "continuity.gd"

func run():
	boot()
	app.journal.mark("level0")
	for i in 7: app.journal.mark("lock"+str(i))
	var empty:=[null,null]
	for id in range(1,36):
		app.enter(id)
		var w=app.walk
		w.shield=50.
		var end:int=w.points.size()-1
		check(not w.can_step(w.points[2]) and not w.turn_allowed(w.points[2]),"future span")
		w.pos=w.target()
		w.move(.05,Vector3.ZERO,[Vector3.UP*1.1,Vector3.UP*1.1])
		check(w.count==0 and not w.completed,"no teleport to first goal")
		w.pos=w.points[-1]
		for i in 4: w.move(.04,Vector3.ZERO,[Vector3.UP*1.1,Vector3.UP*1.1])
		check(not w.completed and not app.journal.has("level"+str(id)),"direct finish")
		w.pos=Vector3.ZERO
		for i in 14: w.move(.02,Vector3.FORWARD*5.,empty,1.,true)
		check(w.count==0 and w.pos.z>=-5.23,"blink through gate")
		w.fail()
		touch()
		touch()
		var old=app.journal.data.checkpoint.duplicate()
		check(Book.valid(old,id),"save")
		old.count=4
		check(not Book.valid(old,id),"reject unearned trial")
		old.v=1
		old.erase("gates")
		check(Book.restore(old,w,app.world.compass) and w.count==3 and w.goal==4,"v1 before first trial")
		w.link_trial()
		w.pos=w.target()
		for i in 10: w.move(.04,Vector3.ZERO,[Vector3.UP*1.1,Vector3.UP*1.1])
		check(w.trial and not w.trial.solved and not w.completed and w.count==3,"central tap fails")
		app.halt_motion()
		w.fail()
		check(w.trial==null and not w.crossed and not w.trials_done,"pause and retry")
		old.bridge=true
		old.taken=true
		check(Book.restore(old,w,app.world.compass) and w.goal==2,"legacy echo cannot skip")
		w.goal=end
		w.count=end-1
		w.crossed=true
		check(not w.ordered(),"incomplete trial set")
		if w.mode==1:
			w.goal=0
			w.returning=true
			w.count=end
			check(not w.ordered(),"missing return path")
		if id%4==0: await process_frame
	app.enter(-1)
	for id in 10:
		choose(43)
		choose(id)
		var d=app.hunt
		d.pos=d.center(d.order[3])
		for i in 6: d.action(app)
		check(d.stage==0 and not app.journal.has("dive"+str(id)),"no early exit")
		app.enter(-1)
	app.queue_free()
	await create_timer(.2).timeout
	for ext in ["",".cfg",".bak",".new",".reserve"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Order27 ",passed,"/",passed+failed)
	quit(int(failed>0))
