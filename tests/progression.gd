extends SceneTree
var failures:=0
func check(ok,label):
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func _initialize():
	call_deferred("run")
func run():
	var filename:="user://progress-qa-%d"%OS.get_process_id()
	var journal=preload("res://scripts/journal.gd").new(filename)
	journal.rotate(4)
	for i in 7: journal.award(journal.daily(),"quest"+str(i),4)
	check(journal.data.badges==4,"daily and weekly once")
	journal.award(journal.daily(),"quest6",4)
	check(journal.data.badges==4 and journal.data.cycles.played.size()==7,"duplicate")
	journal.rotate(5)
	check(journal.data.cycles.daily==0 and journal.data.cycles.played.size()==7,"new day")
	journal.rotate(11)
	check(journal.data.cycles.played.is_empty(),"Monday")
	journal.mark("level29")
	check(journal.ending()==1,"ending 1")
	for i in 3: journal.mark("lens"+str(i))
	check(journal.ending()==2,"ending 2")
	for i in 6: journal.mark("vault"+str(i))
	for i in 36: journal.mark("level"+str(i))
	journal.mark("heist")
	check(journal.ending()==3,"ending 3")
	var app=preload("res://scenes/station.tscn").instantiate()
	app.journal=journal
	app.medal=preload("res://scripts/medal.gd").new(filename+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.go("caps",10)
	app.select()
	app.cursor=19
	app.select()
	check(app.worn==0,"locked crown")
	journal.data.xp=25000
	for id in range(1,201):
		app.cap_type=(id-1)/20
		app.cursor=(id-1)%20
		app.redraw()
		check(app.preview.get_child_count()>=2,"3D cosmetic "+str(id))
	app.select()
	check(app.worn==200,"equip")
	for i in 5:
		app.go("home",3)
		app.select()
	check(journal.data.shelter==5,"shelter")
	app.go("finale",2)
	app.select()
	check(app.panel=="broadcast","play ending")
	var next=preload("res://scripts/journal.gd").new(filename)
	check(next.ending()==3 and next.data.hat==200 and next.data.shelter==5 and next.data.badges==4,"persistence")
	app.queue_free()
	await process_frame
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(filename+ext): DirAccess.remove_absolute(filename+ext)
	print("200 wearable variants, cycles, milestones, shelter and endings • failures ",failures)
	quit(int(failures>0))
