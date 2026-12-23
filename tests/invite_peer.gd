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

const TITLES:=["Glasshouse","Szklarnia po zmroku","Gewächshaus","Invernadero","Serre","Kas","Serra","Estufa"]
const ACTIONS:=["J join","J dołącz","J beitreten","J unirse","J rejoindre","J meedoen","J entra","J entrar"]
var witnessed:=false
var stage:=0
var began:=0
func _process(_dt):
	if not ready or exited: return false
	var room=app.room
	if room.guest and room.roster.size()==2:
		if room.guest==1:
			if stage==0:
				app.enter(8)
				app.go("network",7)
				app.select()
				stage=1
			elif stage==1:
				for row in room.team:
					if row[0]==1 and row[1]==8:
						app.select()
						began=Time.get_ticks_msec()
						stage=2
			elif stage in [2,3] and room.outcome and room.outcome[1]==("declined" if stage==2 else "timeout"):
				if stage==3 and Time.get_ticks_msec()-began<9900:
					quit(3)
					return true
				app.select()
				began=Time.get_ticks_msec()
				stage+=1
			elif stage==4 and room.outcome and room.outcome[1]=="accepted":
				app.go("")
				stage=5
		elif room.can_answer():
			var n:=int(room.offer[4])
			if n==1 or n==3:
				# Changing a recipient's language must preserve this offer,
				# and the English sender must stay on the original level.
				for lang in [0,1,3,4,5,6,7,2]:
					app.apply_language(lang)
					app.redraw()
					if not app.hud.labels[0].text.contains(TITLES[lang]) or not app.hud.labels[4].text.begins_with(ACTIONS[lang]):
						printerr("ERROR invitation language ",lang)
						quit(4)
						return true
				app.invite_keys(true,false,false)
				app.invite_keys(true,n==3,n==1)
				app.invite_keys(false,false,false)
		if app.zone==8 and app.panel=="" and app.crew.actors.size()==1:
			witnessed=true
	# Both processes observed the other avatar. Never require that avatar to
	# remain in the room once its peer has written the acknowledgement.
	if witnessed and together("joined") and together("acknowledged"):
		if app.Lang.index!=(0 if room.guest==1 else 2):
			quit(5)
			return true
		exited=true
		print("synced multilingual level 8 with decline, real 10 s expiry and accept on third try ",room.guest)
		call_deferred("finish")
	if Time.get_ticks_msec()-initial>24000:
		print("timeout ",room.status," ",app.panel," ",room.roster," ",stage," ",room.outcome," ",room.offer," ",app.zone)
		quit(2)
	return false

func finish():
	var room=app.room
	await create_timer(.35).timeout
	room.leave()
	app.queue_free()
	await create_timer(.6).timeout
	print("cleanup complete")
	quit()
