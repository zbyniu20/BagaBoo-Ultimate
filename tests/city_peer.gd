extends SceneTree
var app
var base := ""
var args := OS.get_cmdline_user_args()
var stage := 0
var initial := Time.get_ticks_msec()
var switched := false
var exiting := false
var hold := 0
func _initialize():
	call_deferred("start")

func start():
	base = "user://port-qa-%d"%OS.get_process_id()
	app = preload("res://scenes/station.tscn").instantiate()
	app.journal = preload("res://scripts/journal.gd").new(base)
	app.medal = preload("res://scripts/medal.gd").new(base+".cfg")
	root.add_child(app)
	app.parent_menu()
	choose(3)
	choose(2)
	choose(0)
	app.input="127.0.0.1"
	app.submit_text()
	app.input=args[1]
	app.submit_text()
	stage=1

func choose(i):
	app.cursor = i
	app.select()

func _process(_dt):
	OS.delay_msec(8)
	if not app or exiting: return false
	var room=app.room
	if Time.get_ticks_msec()-initial>33000:
		print("timeout ",room.status," stage ",stage," ",app.panel," ",room.count)
		quit(2)
		return false
	match stage:
		1:
			if room.count==2:
				app.parent_menu()
				choose(1)
				choose(6)
				stage=2
		2:
			if app.panel=="key" and not app.puzzle.waiting:
				choose(int(app.puzzle.answer[app.puzzle.step])-1)
			elif app.panel=="contract":
				choose(0 if room.guest==1 else 1)
				stage=3
		3:
			if app.panel=="" and app.city.mode==room.guest and app.crew.actors.size()==1:
				if room.guest==1:
					app.parent_menu()
					choose(4)
					choose(0)
					stage=4
				elif room.invites.has(1):
					app.parent_menu()
					choose(4)
					choose(0)
					stage=4
		4:
			for row in room.team:
				if int(row[0])==2 and int(row[6])==1:
					app.go("")
					hold=Time.get_ticks_msec()
					stage=5
		5:
			if Time.get_ticks_msec()-hold>400:
				if room.guest==1:
					app.parent_menu()
					choose(5)
				stage=6
		6:
			if room.seat==0 and Time.get_ticks_msec()-hold>1000:
				if not switched:
					if app.panel=="": app.parent_menu()
					choose(6)
					switched=true
					hold=Time.get_ticks_msec()
				else:
					if app.panel!="contract": quit(4)
					choose(1 if room.guest==1 else 0)
					stage=7
		7:
			if app.panel=="" and app.city.mode==3-room.guest:
				print("synced port ",room.guest)
				exiting=true
				await create_timer(.5).timeout
				DirAccess.remove_absolute(room.account_path())
				room.leave()
				app.queue_free()
				await create_timer(.25).timeout
				for ext in ["",".bak",".cfg"]:
					if FileAccess.file_exists(base+ext): DirAccess.remove_absolute(base+ext)
				quit()
	return false
