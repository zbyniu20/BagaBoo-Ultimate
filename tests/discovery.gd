extends SceneTree
var app
var passed:=0
var failed:=0
var dest:=""
const Reels=preload("res://scripts/reels.gd")
func _initialize(): call_deferred("run")
func check(v,label):
	if v: passed+=1
	else:
		printerr("FAIL "+label)
		failed+=1
func choice(i):
	app.cursor=i
	preload("station_nav.gd").choose(app)
	app.redraw()
func shot(key):
	if dest.is_empty(): return
	app.redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dest+key+".png")==OK,"image")

func run():
	if OS.get_cmdline_user_args(): dest=OS.get_cmdline_user_args()[0]
	var filename="user://reels-qa-"+str(OS.get_process_id())
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(filename)
	app.medal=preload("res://scripts/medal.gd").new(filename+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.game.phase=app.Rules.Phase.WON
	app._physics_process(.02)
	check(app.journal.has(Reels.key(0)),"first bell")
	# The first win now opens the optional practice panel.
	if app.panel=="practice": app.go("top")
	choice(19)
	check(app.panel=="tapes" and app.menu_list().size()==40,"catalogue")
	for i in 40:
		check(Reels.LINES[i].size()==2 and Reels.title(i,1)!="" and Reels.clue(i,0)!="","translations")
	for i in 7: app.journal.mark("lock"+str(i))
	for id in range(1,36):
		app.enter(id)
		var walk=app.walk
		check(walk.allowed(walk.extra_artifact()),"accessible "+str(id))
		check(walk.extra_artifact().distance_to(walk.points[-1])>1.3,"before exit")
		walk.pos=walk.extra_artifact()
		walk.shield=3.
		app._physics_process(.016)
		check(app.journal.has(Reels.key(id)) and not app.world.egg.visible,"reel "+str(id))
		check(app.world.apparition.kind==walk.hunter.kind and app.world.apparition.hands.size()==2,"actor")
		if id in [1,6,11,16,21,26]:
			app.flash_time=0
			app.world.monster.position=walk.pos+Vector3.FORWARD*3.2
			app.world.monster.rotation.y=0
			app.world.monster.visible=true
			app.world.apparition.animate(10.,true,false)
			app.rig.rotation.y=0
			app.world.token.hide()
			app.hud.hide()
			await shot("hunter"+str(id))
			app.hud.show()
	app.enter(-1)
	app.go("")
	app.stamp=15.
	app.rig.rotation.y=-.64
	app._physics_process(.02)
	check(not app.world.shadow.visible and app.world.quiet_clue.visible and app.journal.has(Reels.key(36)),"quiet watcher equivalent")
	app.go("home")
	for i in 3: choice(1)
	app.go("music")
	for i in [3,5,1,4,2,0]: choice(i)
	check(app.journal.has(Reels.key(38)),"reversal")
	app.enter(36)
	app.city.pos=Vector3(0,0,-59.)
	for i in 122: app._physics_process(1./60)
	check(app.journal.has(Reels.key(39)),"cinema")
	app.city.home()
	app.go("mission")
	choice(5)
	for i in 130: app._physics_process(1./60)
	app.flash_time=0
	check(app.city.deciphered and app.world.port_view.mirror.visible,"seat reveal")
	await shot("phantom")
	app.go("mission")
	choice(6)
	app._physics_process(.04)
	check(app.city.job==6 and app.city.racing,"convoy")
	await shot("convoy")
	app.enter(-1)
	choice(19)
	choice(17)
	await shot("library")
	var backup=preload("res://scripts/journal.gd").new(filename)
	check(Reels.count(backup)==40,"40 persisted")
	app.queue_free()
	await create_timer(.8).timeout
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(filename+ext): DirAccess.remove_absolute(filename+ext)
	print("Discoveries ",passed,"/",passed+failed)
	quit(int(failed>0))
