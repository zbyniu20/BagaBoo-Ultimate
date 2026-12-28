extends "ultimate.gd"
class Adapter:
	var request:=-1
	func request_age(serial): request=serial

func run():
	var fn:="user://safe-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	var a=app.room.access
	check(not a.social() and not a.audio() and a.gentle(),"fail closed")
	var fake=Adapter.new()
	a.bridge=fake
	for pair in [["CH","CHILD"],["TN","TEEN"],["AD","ADULT"],[null,"UNKNOWN"],["X","UNKNOWN"],["UNKNOWN","UNKNOWN"],["EARLY_TEEN","EARLY_TEEN"],["LATE_TEEN","LATE_TEEN"],["ADULT","ADULT"],["CHILD","CHILD"]]:
		a.reset()
		a.tick(.1)
		a.resolve(fake.request,pair[0])
		check(a.category==pair[1] and not a.social() and not a.audio(),"age")
		app.room.join_room("ws://127.0.0.1:18559","000000")
		app.room.reconnect()
		check(not app.room.active and not app.room.can_answer(),"offline")
		app.room.guest=1
		app.voice.listen(true)
		app.voice.toggle_mic()
		app.voice.start()
		check(not app.voice.live and not app.voice.hear and not app.voice.pending,"no mic")
		app.room.leave()
	a.reset()
	a.tick(.1)
	var old=fake.request
	a.tick(6.2)
	a.tick(5.1)
	a.resolve(old,"AD")
	check(a.pending and a.category=="UNKNOWN" and fake.request!=old,"late")
	a.resolve(fake.request,"TN","EARLY_TEEN")
	check(a.category=="EARLY_TEEN","retry")
	a.reset()
	a.tick(.1)
	a.resolve(fake.request,"AD","CHILD")
	check(a.category=="UNKNOWN","inconsistent")
	app.enter(-1)
	app.journal.data.quiet_effects=false
	check(app.setting("quiet_effects"),"cap")
	for i in 7:
		app.enter(30+i)
		check(app.zone==-1,"locked")
		app.journal.mark("lock"+str(i))
		app.enter(30+i)
		check(app.zone==30+i and a.gentle() and not a.social(),"secret")
		app.enter(-1)
	app.room.access=preload("lab_access.gd").new()
	app.room.guest=1
	app.room.admin=true
	app.voice.listen(true)
	app.voice.pending=true
	app.voice.receive(2,PackedByteArray(Array(range(240))+Array(range(240))),app.rig)
	check(app.voice.voices.size()==1,"synthetic playback")
	app.end_session()
	check(app.voice.voices.is_empty() and not app.voice.pending and not app.voice.hear and not app.room.admin and not app.room.guest,"revoked")
	app.room.access=a
	a.category="CHILD"
	app.enter(36)
	check(app.zone==-1,"under 13")
	a.reset()
	app.go("network")
	if app.has_method("direct_menu82"):
		var items=app.menu_list()
		check(items.size()==app.menu82.size() and app.menu82[-1]=="back" and not app.speech.live and not app.direct.open,"itch offline alternative")
	else: check(app.menu_list().size()==1,"alternative")
	for item in app.Txt.TEXT:
		check(item.split("|").size()==8 and not item.split("|").has(""),"locale")
	app.queue_free()
	await create_timer(.55).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Safety ",passed,"/",passed+failed)
	quit(int(failed>0))
