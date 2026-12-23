extends SceneTree
var room=preload("res://scripts/room.gd").new()
var args:=OS.get_cmdline_user_args()
var began:=Time.get_ticks_msec()
var first:=0
var retries:=0
var phase:=0
var n:=0
var sent:=false
var heard:=false
func _initialize():
	var anchor:=X509Certificate.new()
	if anchor.load(args[1])!=OK:
		quit(3)
		return
	room.trust=anchor
	room.identity_path=args[2]
	room.event.connect(event)
	room.voice.connect(audio)
	room.access=preload("lab_access.gd").new()
	room.join_room(args[0],"672658")

func audio(_id,wave):
	heard=wave.size()==480

func event(p):
	if p[0]=="welcome":
		if first==0: first=room.profile
		if room.profile!=first or not room.saved:
			quit(4)
			return
		room.send(["listen",true])
		room.send(["look",88])
		n+=1
	elif p[0]=="offline":
		printerr("offline ",p[1])
		quit(6)

func _process(dt):
	if Time.get_ticks_msec()-began>26000:
		print("timeout ",room.status," step ",phase," ",n," ",heard)
		quit(2)
		return false
	room.poll()
	room.pose(dt,2,Vector3.ZERO,Vector3.UP*1.6,Vector3.LEFT,Vector3.RIGHT)
	if phase==0 and room.team.size()==2:
		if int(room.team[0][11])==88 and int(room.team[1][11])==88:
			room.send(["sound"])
			room.wire.send(PackedByteArray(Array(range(240))+Array(range(240))))
			if heard and room.hunts.has("2"):
				phase=1
				began=Time.get_ticks_msec()
	if phase==1:
		room.wire.send(PackedByteArray(Array(range(240))+Array(range(240))))
		if Time.get_ticks_msec()-began>1200:
			phase=2
			room.leave()
			began=Time.get_ticks_msec()
	elif phase==2 and Time.get_ticks_msec()-began>600:
		room.reconnect()
		phase=3
	elif phase==3 and n==2 and room.team.size()==2:
		phase=4
		print("WSS sync and resume OK")
		await create_timer(.8).timeout
		room.leave()
		quit()
	OS.delay_msec(15)
	return false
