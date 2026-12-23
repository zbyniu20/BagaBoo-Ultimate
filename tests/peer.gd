extends SceneTree
var room := preload("res://scripts/room.gd").new()
var puzzle := preload("res://scripts/locks.gd").new()
var start := Time.get_ticks_msec()
var solved := false
var joined := false
var heard := false
var last_frame := 0
const Voice = preload("res://scripts/voice.gd")

func receive(id: int, pcm: PackedByteArray):
	if id!=1 or pcm.size()!=480: return
	var wave := Voice.decode(pcm)
	heard = wave[0].x == 0 and wave[3].x > .35 and wave[9].y<-.35

var finished:=0
var sent := -1
var target := 0
var rejected := false

func _initialize():
	var args := OS.get_cmdline_user_args()
	target = int(args[0])
	room.event.connect(message)
	room.voice.connect(receive)
	room.access=preload("lab_access.gd").new()
	room.join_room("ws://127.0.0.1:"+args[1],args[2])

func message(p):
	match p[0]:
		"welcome":
			room.send(["listen",true])
			room.send(["ask",6])
		"puzzle":
			puzzle.setup(6,room.guest,{},p[2])
			room.send(["digit",6,0,int(puzzle.answer[0])])
		"step":
			var progress := int(p[2])
			if progress==6:
				solved = true
				room.send(["giant"])
			else:
				room.send(["digit",6,progress,int(puzzle.answer[progress])])
		"denied": rejected = true
		"offline":
			print("offline ",p[1])
			quit(0 if target==0 and int(p[1])==4002 else 1)

func _process(dt):
	room.poll()
	room.pose(dt,-1,Vector3.ZERO,Vector3.UP*1.6,Vector3.LEFT,Vector3.RIGHT)
	if room.count==target and room.team.size()==target and solved and rejected and not joined:
		joined = true
		print("ready")
	if room.guest==1 and Time.get_ticks_msec()-last_frame > 50:
		var frames := PackedVector2Array()
		for i in 480: frames.append(Vector2.ONE*.45*sin(i*TAU/12.))
		room.wire.send(Voice.encode(frames))
		last_frame = Time.get_ticks_msec()
	if joined and room.won==0 and sent!=room.notes and room.guest==1+(room.notes%target):
		room.send(["note",room.cycle,int(room.score[room.notes])])
		sent = room.notes
	if room.won==1 and joined and not room.admin and (room.guest==1 or heard):
		if not finished: finished=Time.get_ticks_msec()
		if Time.get_ticks_msec()-finished<1600: return false
		print("concert ",room.won)
		quit(0)
	if Time.get_ticks_msec()-start>45000:
		print("timeout ",room.status," ",room.count," ",room.notes," ",room.won)
		quit(2)
	OS.delay_msec(10)
	return false
