extends SceneTree
var app
var passed:=0
var failed:=0
func _initialize(): call_deferred("run")
func check(ok,label):
	if ok: passed+=1
	else:
		failed+=1
		if failed<15: printerr("FAIL ",label)
func choose(i):
	app.cursor=i
	app.select()
	app.redraw()
func snap(name:String):
	if not OS.get_cmdline_user_args(): return
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]+name+".png")==OK,name)
func run():
	var fn:="user://school-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	app.journal.data.language="pl"
	root.add_child(app)
	app.set_physics_process(false)
	var c=app.coach
	app.game.phase=app.Rules.Phase.WON
	app._physics_process(.02)
	check(app.zone==-1 and app.panel=="practice","autostart")
	var ok:=[true,true]
	app.xr=true
	for i in 7:
		var low=Vector3.UP*.85
		var high=Vector3.UP*1.4
		c.practice(app,.24,Vector2(0,1),Vector2.RIGHT,[1.,1.],ok,[high,high],true,1.)
		check(c.lesson==i,"neutral gate")
		c.practice(app,.22,Vector2.ZERO,Vector2.ZERO,[0.,0.],ok,[low,low],false,0.)
		app.redraw()
		if i==4: await snap("practice")
		c.practice(app,.22,Vector2(0,1) if i==0 else Vector2.ZERO,Vector2.RIGHT if i==1 else Vector2.ZERO,[1. if i==2 else 0.,0.],ok,[high,high if i==5 else low],i==6,1. if i==3 else 0.)
		check(c.lesson==i+1 and c.progress(app)==i+1,"step "+str(i))
		if i==2:
			app.parent_menu()
			check(app.panel=="top" and not app.journal.data.course_active28,"skip")
			choose(5)
			choose(app.GROUPS[5].find(48))
			choose(0)
			check(c.lesson==3 and app.panel=="practice","resume")
	app.xr=false
	choose(0)
	check(app.panel=="academy","done")
	choose(1)
	check(app.journal.data.no_tips28,"toggle")
	choose(1)
	for lang in 8:
		app.apply_language(lang)
		for chapter in range(2,12):
			app.go("academy",chapter)
			choose(chapter)
			check(app.panel=="manual" and app.lessons.size()>0,"manual")
			for entry in app.lessons:
				check(entry[0]!="" and entry[1]!="","nonempty")
			if lang==1 and chapter==4:
				app.cursor=7
				app.redraw()
				await snap("guide")
		if lang>1: check(app.Lang.missing.is_empty(),"locale "+str(lang)+" "+str(app.Lang.missing.keys().slice(0,10)))
	app.apply_language(1)
	app.enter(1)
	app.flash_time=0.
	c.tick(app,.25)
	c.tick(app,17.)
	check(c.message=="","no early hints")
	app.go("break")
	c.tick(app,100.)
	check(c.message=="","pause")
	app.go("")
	c.tick(app,1.1)
	app.redraw()
	check(c.message!="" and app.hud.labels[0].text.contains("◇"),"hint after 18 s")
	await snap("hint")
	app.walk.pos=app.walk.pos.move_toward(app.walk.target(),1.)
	c.tick(app,.3)
	check(c.message=="","progress")
	var t=preload("res://scripts/crossing.gd").new(1,0,1,Vector3.ZERO,Vector3.FORWARD)
	c.trial(.2,t,[1])
	t.errors=2
	c.trial(.2,t,[1])
	check(c.message!="","early after errors")
	c.trial(6.5,t,[1])
	check(c.message=="","fade")
	for id in range(1,46): check(c.detail(id)!="","trial "+str(id))
	app.go("academy",4)
	var before=app.journal.data.duplicate(true)
	var driver=preload("crossing_driver.gd")
	for id in range(1,46):
		app.go("academy",4 if id<=35 else 5)
		choose(app.cursor)
		choose(id-1 if id<=35 else id-36)
		for leg in 3:
			var q=c.exercise
			check(q.id==id and q.leg==leg,"drill id")
			c.sample_drill(.03,Vector2.ZERO,-1,true)
			for step in 480:
				var pos=driver.position(q)
				c.sample_drill(.04,Vector2(signf(pos.x),-pos.z),driver.key(q),true)
				if q.solved: break
			check(q.solved,"solve %d/%d"%[id,leg])
			if not q.solved: break
			choose(0)
		check(app.panel=="manual","return to manual")
	check(app.journal.data==before,"practice does not unlock content")
	if OS.get_cmdline_user_args().is_empty():
		for i in 7: app.journal.data.marks["lock"+str(i)]=true
		for id in [0,-1,1,2,3,4,5,6,7,30,35,36,38,39,40,41,42,43,44,45,49,50,51,52,53,54,55,56]:
			app.enter(id)
			app.go("")
			check(app.zone==id,"enter "+str(id))
			c.tick(app,.21)
			c.tick(app,19.)
			app.redraw()
			await process_frame
	app.queue_free()
	await process_frame
	print("Academy28 ",passed,"/",passed+failed)
	quit(int(failed>0))
