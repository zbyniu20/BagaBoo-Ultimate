extends SceneTree
var app
var initial := Time.get_ticks_msec()
var args := OS.get_cmdline_user_args()
var zone_size := 0
var heard := false
var sent := -1
var next_frame := 0
var token := ""
var expected := 0
var ready := false
var exited := false

# Global test barrier. A slow observer must see every avatar and receive the
# synthetic audio before the first note. Let all observers see the win before exit.
var signalled:={}
func together(phase:String)->bool:
	if args.size()<3: return true
	if not signalled.has(phase):
		var signal_file=FileAccess.open(args[2]+"/"+phase+str(app.room.guest),FileAccess.WRITE)
		if not signal_file: return false
		signal_file.close()
		signalled[phase]=true
	for i in range(1,expected+1):
		if not FileAccess.file_exists(args[2]+"/"+phase+str(i)): return false
	return true

func _initialize():
	call_deferred("start")

func start():
	token = "user://network-qa-%d"%OS.get_process_id()
	app = preload("res://scenes/station.tscn").instantiate()
	app.journal = preload("res://scripts/journal.gd").new(token)
	app.medal = preload("res://scripts/medal.gd").new(token+".cfg")
	app.room.access=preload("lab_access.gd").new()
	root.add_child(app)
	app.parent_menu()
	app.cursor = 3
	app.select()
	app.cursor = 2
	app.select()
	app.cursor = 0
	app.select()
	app.input = "127.0.0.1"
	app.submit_text()
	app.input = args[1]
	app.submit_text()
	expected = int(args[0])
	ready = true

func _process(_dt):
	if not ready or exited:
		OS.delay_msec(8)
		return false
	var room = app.room
	if room.guest and not app.voice.hear:
		app.cursor = 0
		app.select()
		app.parent_menu()
		app.cursor = 3
		preload("station_nav.gd").choose(app)
	if room.guest==1 and Time.get_ticks_msec()>next_frame:
		var frames := PackedVector2Array()
		for i in 480: frames.append(Vector2.ONE*.35*sin(TAU*i/20.))
		room.wire.send(app.voice.encode(frames))
		next_frame = Time.get_ticks_msec()+85
	if app.voice.voices.has(1): heard=true
	if room.count==expected and app.crew.actors.size()==expected-1 and (room.guest==1 or heard):
		zone_size = expected
		if room.won==0 and together("ready") and sent!=room.notes and room.guest==1+room.notes%expected:
			app.cursor = int(room.score[room.notes])
			app.select()
			sent=room.notes
	if room.won==1 and zone_size==expected and app.journal.has("choir") and together("won"):
		exited = true
		print("synced ",expected," ",room.guest)
		call_deferred("finish")
	elif Time.get_ticks_msec()-initial>48000:
		print("timeout ",room.status," ",room.count," ",zone_size," ",room.notes," ",room.won, " ",app.panel," ",heard)
		quit(2)
	OS.delay_msec(8)
	return false

func finish():
	var room=app.room
	await create_timer(1.7).timeout
	app.voice.listen(false)
	DirAccess.remove_absolute(room.account_path())
	room.leave()
	await physics_frame
	await physics_frame
	if not app.crew.actors.is_empty() or not app.voice.voices.is_empty():
		printerr("ghosts")
		quit(3)
	else:
		app.queue_free()
		await create_timer(2.5).timeout
		for ext in ["",".bak"]:
			if FileAccess.file_exists(token+ext): DirAccess.remove_absolute(token+ext)
		print("cleanup complete")
		quit()
