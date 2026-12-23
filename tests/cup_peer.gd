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
	base = "user://cup-qa-%d"%OS.get_process_id()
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
	if Time.get_ticks_msec()-initial>24000:
		print("timeout ",room.status," step ",stage," ",app.panel," ",room.cup)
		quit(2)
		return false
	match stage:
		1:
			if room.count==2:
				app.parent_menu()
				choose(14)
				if app.panel!="cup": quit(4)
				choose(7)
				stage=2
		2:
			if app.panel=="round": stage=3
		3:
			if app.panel=="standings": stage=4
			elif Time.get_ticks_msec()-hold>240:
				app.strike(app.mini.hits%2)
				hold=Time.get_ticks_msec()
		4:
			if room.cup and room.cup[5].size()==2:
				for row in room.cup[5]:
					if int(row[1])!=1 or int(row[2])!=12:
						quit(3)
						return false
				print("synced cup ",room.guest)
				exiting=true
				call_deferred("finish")
	return false

func finish():
	var room=app.room
	await create_timer(.8).timeout
	room.leave()
	app.queue_free()
	await create_timer(.4).timeout
	print("cleanup complete")
	quit()
