extends SceneTree
var app
var base := ""
var args := OS.get_cmdline_user_args()
var stage := 0
var initial := Time.get_ticks_msec()
var mixed := false
var driving_since:=0
var exiting := false
var expected := int(args[0])
func _initialize():
	call_deferred("start")

func start():
	base = "user://traffic-qa-%d"%OS.get_process_id()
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

func key(code: Key, pressed: bool):
	var action := InputEventKey.new()
	action.keycode=code
	action.pressed=pressed
	Input.parse_input_event(action)

func _process(_dt):
	OS.delay_msec(8)
	if not app or exiting: return false
	var room=app.room
	if Time.get_ticks_msec()-initial>49000:
		print("timeout ",room.status," stage ",stage," ",app.panel," ",room.count," ", app.city.pos if app.city else null)
		quit(2)
		return false
	match stage:
		1:
			if room.count==expected:
				app.parent_menu()
				choose(1)
				choose(6)
				stage=2
		2:
			if app.panel=="key" and not app.puzzle.waiting:
				choose(int(app.puzzle.answer[app.puzzle.step])-1)
			elif app.panel=="contract":
				choose((room.guest-1)%2)
				stage=3
		3:
			if app.panel=="" and app.crew.actors.size()==expected-1 and room.team.size()==expected:
				mixed=true
				for p in room.team:
					if int(p[1])!=36 or int(p[10])!=1+(int(p[0])-1)%2: mixed=false
					if int(p[0])!=room.guest:
						var remote=app.crew.actors.get(int(p[0]),{})
						if not remote.has("car") or remote.coop!=(int(p[10])==1): mixed=false
				if mixed:
					key(KEY_W,true)
					driving_since=Time.get_ticks_msec()
					stage=4
		4:
			if app.city.pos.z < -33.2:
				key(KEY_W,false)
				key(KEY_SPACE,true)
				stage=5
		5:
			if is_zero_approx(app.city.speed) and app.city.unavailable==4:
				key(KEY_SPACE,false)
				key(KEY_S,true)
				stage=6
		6:
			if app.city.pos.z > -1.6:
				key(KEY_S,false)
				key(KEY_SPACE,true)
				stage=7
		7:
			if app.city.load_mask==0 and ((app.city.mode==1 and app.city.banked==4 and app.city.coins==0) or (app.city.mode==2 and app.city.coins==240)):
				print("synced mixed traffic ",room.guest," ",app.city.coins," setup_ms ",driving_since-initial," drive_ms ",Time.get_ticks_msec()-driving_since)
				exiting=true
				await create_timer(2).timeout
				DirAccess.remove_absolute(room.account_path())
				room.leave()
				app.queue_free()
				await create_timer(.3).timeout
				for ext in ["",".bak",".cfg"]:
					if FileAccess.file_exists(base+ext): DirAccess.remove_absolute(base+ext)
				quit()
	return false
