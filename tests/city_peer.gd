extends SceneTree
var app
var base := ""
var args := OS.get_cmdline_user_args()
var stage := 0
var initial := Time.get_ticks_msec()
var switched := false
var rival:=false
var pumped:=false
var exiting := false
var hold := 0
func _initialize():
	call_deferred("start")

func start():
	base = "user://port-qa-%d"%OS.get_process_id()
	app = preload("res://scenes/station.tscn").instantiate()
	app.journal = preload("res://scripts/journal.gd").new(base)
	app.medal = preload("res://scripts/medal.gd").new(base+".cfg")
	app.room.access=preload("lab_access.gd").new()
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
	preload("station_nav.gd").choose(app)

func _process(_dt):
	OS.delay_msec(8)
	if not app or exiting: return false
	var room=app.room
	if Time.get_ticks_msec()-initial>57000:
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
				app.parent_menu()
				choose(9)
				choose(5)
				stage=8
		8:
			if app.city.job==5 and app.city.deciphered and app.crew.actors.size()==1:
				if app.crew.actors.values()[0].get("phantom",-1)>=0:
					hold=Time.get_ticks_msec()
					stage=9
		9:
			if Time.get_ticks_msec()-hold>1400:
				app.parent_menu()
				choose(9)
				choose(6)
				stage=10
		10:
			if app.city.job==6 and app.city.racing:
				rival=app.crew.actors.values()[0].get("team",-1)==1-app.city.team
				if rival:
					stage=11
					if room.guest==1: key(KEY_W,true)
		11:
			if room.guest==1:
				if not pumped and app.city.pos.z< -10.25:
					key(KEY_W,false)
					key(KEY_SPACE,true)
					pumped=true
				if pumped and app.city.seals and is_zero_approx(app.city.speed):
					key(KEY_SPACE,false)
					key(KEY_S,true)
					stage=12
			elif int(app.city.scores[1-app.city.team])==1:
				stage=13
		12:
			if app.city.pos.z> -1.5:
				key(KEY_S,false)
				key(KEY_SPACE,true)
			if int(app.city.scores[app.city.team])==1: stage=13
		13:
				print("synced port, ride, modes, spectral passenger, 1:0 convoy ",room.guest)
				exiting=true
				call_deferred("finish")
	return false


func key(code:Key,pressed:bool):
	var event:=InputEventKey.new()
	event.keycode=code
	event.pressed=pressed
	Input.parse_input_event(event)

func finish():
	var room=app.room
	await create_timer(.5).timeout
	DirAccess.remove_absolute(room.account_path())
	room.leave()
	app.queue_free()
	await create_timer(.25).timeout
	for ext in ["",".bak",".cfg"]:
		if FileAccess.file_exists(base+ext): DirAccess.remove_absolute(base+ext)
	print("cleanup complete")
	quit()
