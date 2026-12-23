extends SceneTree
var app
var base := ""
var args := OS.get_cmdline_user_args()
var expected:=int(args[0])
var stage := 0
var initial := Time.get_ticks_msec()
var exiting := false
func _initialize():
	call_deferred("start")

func start():
	base = "user://blackout-qa-%d"%OS.get_process_id()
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
	OS.delay_msec(10)
	if not app or exiting: return false
	var room=app.room
	if Time.get_ticks_msec()-initial>55000:
		print("timeout ",room.status," step ",stage," ",app.panel," ",room.blackout)
		quit(2)
		return false
	if stage==1 and room.count==expected:
		app.parent_menu()
		choose(24)
		stage=2
	elif stage==2 and app.hunt and app.hunt.phase==2 and app.crew.actors.size()==expected-1:
		var h=app.hunt
		if h.players.size()==expected and float(h.hunter) in h.players and h.shade.visible!=h.pursuit:
			print("synced blackout ",room.guest," hunter ",h.hunter," role ",h.pursuit)
			exiting=true
			call_deferred("finish")
	return false
func finish():
	var room=app.room
	await create_timer(3. if expected>2 else .8).timeout
	room.leave()
	app.queue_free()
	await create_timer(.4).timeout
	print("cleanup complete")
	quit()
