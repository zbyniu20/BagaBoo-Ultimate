extends RefCounted

var wire := WebSocketPeer.new()
var guest := 0
var count := 0
var cycle := 0
var score := []
var notes := 0
var won := 0
var team := []
var admin := false
var powers := [false,false,false]
var status := ""
var active := false
var code := ""
var requested := false
var push := 0.0
var last_actor := 0
var tide := -1.0
var ticket := {}
var seat := 0
var invites := []
signal event(packet: Array)
signal voice(id: int, pcm: PackedByteArray)

func join_room(url: String, pin: String) -> void:
	leave()
	if not url.begins_with("wss://") and not url.begins_with("ws://127.0.0.1:"):
		status = "TLS"
		return
	wire = WebSocketPeer.new()
	code = pin
	requested = false
	active = wire.connect_to_url(url) == OK
	status = "..." if active else "OFFLINE"

func send(data: Array) -> void:
	if active and wire.get_ready_state()==WebSocketPeer.STATE_OPEN:
		wire.send_text(JSON.stringify(data))

func leave() -> void:
	if active: wire.close()
	active = false
	guest = 0
	tide = -1
	seat = 0
	ticket.clear()
	invites.clear()
	count = 0
	team = []
	admin = false
	powers = [false,false,false]
	status = ""
	code = ""
	score = []
	notes = 0
	cycle = 0
	won = 0

func poll() -> void:
	if not active: return
	wire.poll()
	if wire.get_ready_state() == WebSocketPeer.STATE_OPEN and not requested:
		send(["hello",3,code])
		requested = true
		code = ""
	if wire.get_ready_state() == WebSocketPeer.STATE_CLOSED:
		var close := wire.get_close_code()
		leave()
		status = str(close)
		event.emit(["offline",close])
		return
	for i in mini(32,wire.get_available_packet_count()):
		var raw := wire.get_packet()
		if not wire.was_string_packet():
			if raw.size()==484: voice.emit(raw.decode_u32(0),raw.slice(4))
			continue
		var p = JSON.parse_string(raw.get_string_from_utf8())
		if not p is Array or p.is_empty(): continue
		match p[0]:
			"welcome":
				guest = int(p[1])
				won = int(p[2])
				status = "OK"
			"role": admin = p[1] == "BoyIsGamer"
			"powers": powers = p.slice(1)
			"room":
				cycle = int(p[1])
				score = p[2]
				notes = int(p[3])
				last_actor = int(p[4])
				count = int(p[6])
				team = p[7]
				tide = float(p[8])
				seat = 0
				invites.clear()
				for row in team:
					if int(row[0])==guest: seat = int(row[6])
					if int(row[7])==guest: invites.append(int(row[0]))
				if int(p[5])>won:
					won = int(p[5])
					event.emit(["concert",won])
				continue
		event.emit(p)

func pose(dt: float, zone: int, from: Vector3, head: Vector3, left: Vector3, right: Vector3, yaw := 0.0, wheel := 0.0) -> void:
	push -= dt
	if guest==0 or push > 0: return
	push = .1
	var msg := ["pose",zone]
	for v: Vector3 in [from, head, left, right]:
		for i in 3: msg.append(snappedf(v[i],.01))
	msg.append(snappedf(wrapf(yaw,-PI,PI),.01))
	msg.append(snappedf(wrapf(wheel,-PI,PI),.01))
	send(msg)
