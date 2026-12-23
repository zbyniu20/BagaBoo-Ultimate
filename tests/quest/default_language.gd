extends SceneTree
# Launch with --language pl or de, independent of the host's default locale.
const Book=preload("res://scripts/locale_book.gd")
const Station=preload("res://scenes/station.tscn")
var failed:=0
var count:=0
func _initialize(): call_deferred("run")

func check(ok:bool,what:String):
	count+=1
	if not ok:
		failed+=1
		printerr("FAIL ",what)

func boot(path:String):
	var app=Station.instantiate()
	app.journal=preload("res://scripts/journal.gd").new(path)
	app.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	return app

func run():
	var locale:=TranslationServer.get_locale().get_slice("_",0)
	check(locale in ["pl","de"],"test with non-English locale")
	var fn:="user://default-language-%d-%d"%[OS.get_process_id(),randi()]
	Book.select("pt")
	var app=boot(fn)
	check(Book.index==0 and app.english and app.hint.text=="Touch the left pad","English tutorial")
	app.enter(-1)
	app.go("top")
	check(app.menu_list()[0]=="Expeditions","English station")
	var variant:="solo"
	if app.has_method("label_ab"):
		variant="online"
		check(app.label_ab(9)=="Voice chat" and app.label_ab(22)=="Voice unavailable","English RTC")
		check(app.label_ab(4)=="Invite" and app.label_ab(17)=="Microphone off","English lobby")
	elif app.has_method("clear_id"):
		variant="diagnostic"
		check(app.network_choices()[0].begins_with("Private test"),"English ID")
	var choice:=1 if locale=="de" else 2
	app.apply_language(choice)
	app.queue_free()
	await process_frame
	Book.select("en")
	app=boot(fn)
	check(Book.index==choice,"explicit selection survives restart")
	app.enter(-1)
	app.go("top")
	check(app.menu_list()[0]==("Wyprawy" if choice==1 else "Expeditionen"),"saved menu language")
	app.queue_free()
	await process_frame
	for bad in [null,"unknown",7]:
		Book.select(bad)
		check(Book.index==0,"invalid preference falls back to English")
	print("PASS English " if failed==0 else "FAIL English ",variant," ",locale," ",count-failed,"/",count)
	quit(int(failed>0))
