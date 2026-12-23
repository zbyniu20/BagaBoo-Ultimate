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
	base = "user://social-qa-%d"%OS.get_process_id()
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
	if Time.get_ticks_msec()-initial>52000:
		print("timeout ",room.status," step ",stage," ",app.panel," ",room.arena)
		quit(2)
		return false
	if stage==1 and room.count==expected:
		app.parent_menu()
		choose(28)
		stage=2
	elif stage==2 and room.stream_ready and app.hunt.ready and app.crew.actors.size()==expected-1:
		if room.guest==1: app.hunt.action(app)
		stage=3
	elif stage==3 and app.hunt.tiles.size()==1:
		var file=FileAccess.open(args[2]+"/tile"+str(room.guest),FileAccess.WRITE)
		file.close()
		stage=4
	elif stage==4:
		for i in range(1,expected+1):
			if not FileAccess.file_exists(args[2]+"/tile"+str(i)): return false
		app.enter(40)
		stage=5
	elif stage==5 and app.hunt.phase==2 and app.hunt.teams.size()==expected and room.compressed>0:
		print("synced social ",room.guest," team ",app.hunt.team," compressed ",room.compressed)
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
