extends "nightfall31.gd"

func run():
	boot()
	for i in 7: app.journal.mark("lock"+str(i))
	var acts:={}
	var locks:={}
	var decks:={}
	var layouts:={}
	var climbs:=0
	var open:=[Vector3.UP*1.1,Vector3.UP*1.1]
	for id in range(1,36):
		app.enter(id)
		var w=app.walk
		var b=w.basin
		var g=b.gallery
		var key:String=b.act.title[2] if b.act else str(b.kind)
		acts[key]=id
		locks[str(w.scene_lock.pattern)]=id
		decks[str([g.run,g.rise])]=id
		layouts[w.layout.left(6)]=id
		var old:=Atlas.campaign31(id)
		check(old.length()==w.layout.length(),"checkpoint spans")
		w.count=2
		w.goal=3
		w.checkpoint=[3,false,2]
		var legacy=Book.snapshot(w,0)
		legacy.path=old
		check(Book.restore(legacy,w,app.world.compass) and w.pos==w.points[2] and w.goal==3,"stage 31 resume")
		legacy.path=old+"E"
		check(not Book.valid(legacy,id),"reject invented path")
		check(w.can_step(w.gear.ROPE) and w.can_step(w.gear.SOCKET*Vector3(1,0,1)),"equipment on landing")
		check(w.gear.LENS.distance_to(w.gear.ROPE)>2.5,"climb")
		check(not w.can_step(g.foot(g.run+1.,0.)),"gallery locked before trials")
		w.goal=b.first+1
		w.count=b.first
		w.scene_lock.done=true
		w.trials_done=3
		w.cargo_hand=0
		w.shield=40.
		check(not w.can_step(g.foot(g.run*.5,0.)),"open gap")
		w.pos=g.foot(-.45,-g.gap)
		for s in [-1,1]:
			var height:=0. if s<0 else float(g.rise)
			for k in 81:
				var ratio:float=k/80. if s<0 else 1.-k/80.
				var at:Vector3=g.foot(g.run*ratio,g.gap*s)
				check(w.can_step(at),"solid ramp")
				w.pos=at
				check(absf(w.ground_height()-height)<.05,"continuous rise")
				height=w.ground_height()
			check(is_equal_approx(height,float(g.rise) if s<0 else 0.),"correct endpoint")
		w.pos=g.foot(g.run+g.depth*.5,0)
		w.shield=0.
		g.collect(w)
		check(w.shield==12. and not g.prize.visible and g.taken,"shield")
		w.shield=3.
		g.collect(w)
		check(w.shield==3. and not b.done,"no farming or skip")
		w.pos=b.finish
		w.move(.01,Vector3.ZERO,open)
		check(w.exploring() and not w.completed,"exit locked")
		b.reset()
		check(g.prize.visible and not g.taken,"reset gallery")
		if b.act:
			if b.act.top: climbs+=1
			for i in b.act.score.size():
				b.act.index=i
				var target:Vector3=w.target()
				check(w.can_step(target) and b.hint(true)!="" and b.hint(false)!="","reachable and guided")
				w.pos=target
				b.act.hold=0.
				if b.act.cue() in ["L","R","B","D"]:
					check(not b.act.advance(b,w,.7,[null,null],0.),"lost tracking")
					var mismatch:=[Vector3.UP*1.6,Vector3.UP*1.6] if b.act.cue()!="B" else open
					check(not b.act.advance(b,w,.7,mismatch,0.),"wrong gesture")
			b.reset()
			check(b.act.index==0 and b.step==0,"reset score")
		if id%3==0: await process_frame
	check(acts.size()==35 and locks.size()==35,"distinct tasks and radio patterns")
	check(decks.size()==35 and layouts.size()==35,"different ramp dimensions and paths")
	check(climbs>0 and climbs<28,"required and optional climbs")
	app.enter(36)
	app.toggle_handset()
	var ui=app.street.night.screen
	check(ui.launcher.visible and not ui.bezel.visible,"launcher")
	check(ui.launcher.mesh.size.y>ui.launcher.mesh.size.x*2.,"portrait handset")
	for i in 20:
		app.go("phone",i)
		var p:Vector3=ui.selection[0].position
		check(absf(p.x)<.38 and p.y>=-.33 and p.y<.55,"cursor in bounds")
		press(KEY_DOWN)
		check(app.cursor==(i+4)%20,"four columns")
	app.go("phone",4)
	app.select()
	check(ui.bezel.visible and not ui.launcher.visible and ui.map[0].visible,"night map")
	app.free()
	await create_timer(.3).timeout
	for ext in ["",".cfg",".bak",".new",".reserve",".timeline"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Skyline32 ",passed,"/",passed+failed," • 35 stages, ",climbs," required climbs")
	quit(int(failed>0))
