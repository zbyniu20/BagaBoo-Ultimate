extends SceneTree
const Lang=preload("res://scripts/locale_book.gd")
var passed:=0
var failed:=0
var app
func _initialize(): call_deferred("run")
func check(result,label):
	if result: passed+=1
	else:
		failed+=1
		if failed<8: printerr("FAIL ",label)
func visit(page:String):
	app.go(page)
	for i in app.menu_list().size():
		app.cursor=i
		app.redraw()
		for label in app.hud.labels:
			for row in label.text.split("\n"):
				check(app.hud.measure(row,label.font_size)*label.pixel_size<=2.171,"overflow "+page+" "+row)
func run():
	var fn:="user://lang-test-"+str(OS.get_process_id())
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	check(app.english and Lang.index==0 and app.hint.text=="Touch the left pad","English at boot")
	app.enter(-1)
	var titles:=["Expeditions","Wyprawy","Expeditionen","Expediciones","Expéditions","Expedities","Spedizioni","Expedições"]
	for idx in 8:
		app.go("top",5)
		app.select()
		app.cursor=2
		app.select()
		check(app.panel=="languages" and app.menu_list().size()==8,"language picker")
		app.cursor=idx
		app.select()
		check(app.menu_list()[0]==titles[idx],"translated menu "+str(idx))
		var saved=preload("res://scripts/journal.gd").new(fn)
		check(saved.data.language==Lang.CODES[idx],"preference persisted")
		if idx>=2:
			check(Lang.words.size()>=614,"offline catalog")
			for key in Lang.words:
				check(not Lang.word(key).is_empty(),"empty label")
		for page in ["motion","gloves","top","guide","stats","comfort","caps","log","finale","languages","network","break","post","edit","kit","world","rumors","tapes","arcade","home"]:
			visit(page)
		for w in 6:
			app.group=w
			visit("section")
			app.next_door=w
			visit("level")
		for i in 7:
			app.puzzle.setup(i,537,{})
			app.puzzle.misses=2
			visit("key")
		var args:=OS.get_cmdline_user_args()
		if args:
			app.go("guide",1)
			await process_frame
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png(args[0]+Lang.CODES[idx]+".png")==OK,"screenshot")
		app.journal.mark("lock6")
		app.enter(36)
		for page in ["garage","tune","mission","contract","break","cases33"]: visit(page)
		app.enter(-1)
		check(Lang.missing.is_empty(),"missing "+str(Lang.missing))
		print(Lang.CODES[idx]," missing ",Lang.missing.keys())
		await process_frame
	app.switch_language()
	check(Lang.index==0,"cycle")
	Lang.select("xx")
	check(Lang.index==0,"unknown code")
	app.queue_free()
	await create_timer(.5).timeout
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Languages ",passed,"/",passed+failed)
	quit(int(failed>0))
