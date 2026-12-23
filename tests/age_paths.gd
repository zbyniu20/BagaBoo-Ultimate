extends "ultimate.gd"

func run():
	var fn:="user://path-test-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	var a=app.room.access
	app.journal.data.seed=1001
	var other=preload("res://scripts/locks.gd").new()
	app.enter(-1)
	for i in 7:
		app.begin_gate(i)
		other.setup(i,2002)
		for digit in other.answer:
			app.cursor=int(digit)-1
			app.select()
		check(app.panel=="key" and not app.journal.has("lock"+str(i)),"foreign key")
		app.begin_gate(i)
		for digit in app.puzzle.answer:
			app.cursor=int(digit)-1
			app.select()
		check(app.zone==30+i,"own key")
		app.enter(-1)
	app.journal.data["admin"]=true
	app.journal.data["category"]="ADULT"
	app.journal.data["voice"]=true
	app.journal.save()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	check(not app.room.admin and a.category=="UNKNOWN" and not app.voice.hear,"save cannot grant rights")
	for code in ["CH","TN","EARLY_TEEN","LATE_TEEN","AD","UNKNOWN"]:
		a.category=a.normalize(code)
		for zone in [30,31,32,33,34,35,36,49,50,51,52]:
			app.enter(zone)
			check(app.zone==(-1 if code=="CH" else zone) and not a.social() and not a.audio(),"non-escalation")
			if code!="CH": app.enter(-1)
		app.room.offer=[1,2,36,10000,1]
		app.room.endpoint_ms=Time.get_ticks_msec()+10000
		app.room.guest=2
		check(not app.room.can_answer(),"reject injected invitation")
		app.room.revoke()
	for lang in 8:
		app.apply_language(lang)
		for i in app.Txt.TEXT.size():
			var value:String=app.Txt.t(i)
			check(not value.is_empty(),"signal label")
			app.hud.show_text(["",value,"",value,""],true)
			for label in [app.hud.labels[1],app.hud.labels[3]]:
				for line in label.text.split("\n"):
					check(app.hud.measure(line,label.font_size)*label.pixel_size<=2.171,"fit")
	app.queue_free()
	await create_timer(.55).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Age paths ",passed,"/",passed+failed)
	quit(int(failed>0))
