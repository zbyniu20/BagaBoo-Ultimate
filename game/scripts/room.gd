extends RefCounted

var access=preload("res://scripts/access.gd").new()
var hidden:={}
var personal:=true
var remote_speakers:={}

func revoke():
	access.reset()
	leave()
	hidden.clear()
	endpoint=""
	retry_code=""
	trust=null

var wire := WebSocketPeer.new()
var trust: X509Certificate
var guest := 0
var identity_path := ""
var profile := 0
var hunts := {}
var relays := []
var arena:=[]
var blackout:=[]
var cup:=[]
var endpoint := ""
var retry_code := ""
var last_seen := 0
var enabled := false
var credential := ""
var last_alert := -1.
var saved := true
var stream_ready:=false
var sequence:=-1
var skipped:=0
var compressed:=0

func binary(raw:PackedByteArray)->PackedByteArray:
	var empty:=PackedByteArray()
	if raw.size()<4: return empty
	if raw.size()==484 and raw[2]==0 and raw[3]==0:
		if not quiet and access.audio(): voice.emit(raw.decode_u32(0),raw.slice(4))
		return empty
	if not stream_ready: return empty
	if raw[0]==90 and raw[1]==52 and raw.size()>6 and raw.size()<=65535:
		var size:=raw.decode_u32(2)
		if size<256 or size>65535: return empty
		var unpacked:=raw.slice(6).decompress(size,FileAccess.COMPRESSION_DEFLATE)
		if unpacked.size()==size:
			compressed+=1
			return unpacked
	if raw[0]==86 and raw[1]==52 and (raw.size()-4)%484==0 and raw.size()>=488 and raw.size()<=1940:
		var seq:=raw.decode_u16(2)
		if sequence>=0:
			var delta:=(seq-sequence)&65535
			if delta==0 or delta>32767: return empty
			skipped+=delta-1
		sequence=seq
		if not quiet and access.audio():
			for i in range(4,raw.size(),484): voice.emit(raw.decode_u32(i),raw.slice(i+4,i+484))
	return empty

func reconnect():
	if access.social() and endpoint!="" and retry_code!="": join_room(endpoint,retry_code)

func account_path() -> String:
	return identity_path+"."+endpoint.sha256_text().left(24)+".pass"

func forget():
	if active or identity_path.is_empty(): return
	if FileAccess.file_exists(account_path()): DirAccess.remove_absolute(account_path())

func remember(token: String):
	var f=FileAccess.open(account_path(),FileAccess.WRITE)
	saved=f!=null
	if saved:
		f.store_string(token)
		f.flush()
		f.close()
		saved=FileAccess.get_file_as_string(account_path())==token
	if OS.get_name()=="Linux" and saved: FileAccess.set_unix_permissions(account_path(),384)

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
var quiet:=false
var invites := []
var roster:=[]
var offer:=[]
var endpoint_ms:=0
var answered:=0
var outcome:=[]
var awaiting:=0

func seconds_left()->int:
	return ceili(maxi(0,endpoint_ms-Time.get_ticks_msec())/1000.)

func can_answer()->bool:
	return access.social() and guest!=0 and offer.size()==5 and int(offer[0])!=answered and seconds_left()>0

func answer_level(value:bool):
	if not can_answer(): return
	answered=int(offer[0])
	awaiting=answered if value else 0
	send(["answer_level",answered,value])

func receive_offers(data:Array):
	var latest:Array=data[0]
	if not latest.is_empty():
		var until:=Time.get_ticks_msec()+int(latest[3])
		if offer.is_empty() or offer[0]!=latest[0]:
			endpoint_ms=until
			event.emit(["ring_level"])
		else: endpoint_ms=mini(until,endpoint_ms)
	offer=latest
	if outcome!=data[1]:
		outcome=data[1]
		if not outcome.is_empty() and outcome[1]!="pending": event.emit(["offer_result"]+outcome)

signal event(packet: Array)
signal mutes(ids:Array)
signal voice(id: int, pcm: PackedByteArray)

func join_room(url: String, pin: String) -> void:
	leave()
	if not access.social(): return
	if not url.begins_with("wss://") and not url.begins_with("ws://127.0.0.1:"):
		status = "TLS"
		return
	endpoint=url
	retry_code=pin
	enabled=not identity_path.is_empty()
	credential=""
	last_seen=Time.get_ticks_msec()
	if enabled and FileAccess.file_exists(account_path()): credential=FileAccess.get_file_as_string(account_path())
	wire = WebSocketPeer.new()
	code = pin
	requested = false
	active = wire.connect_to_url(url,TLSOptions.client(trust) if trust else null) == OK
	status = "..." if active else "OFFLINE"

func send(data: Array) -> void:
	if access.social() and active and wire.get_ready_state()==WebSocketPeer.STATE_OPEN:
		wire.send_text(JSON.stringify(data))

func leave() -> void:
	if active: wire.close()
	active = false
	hidden.clear()
	stream_ready=false
	sequence=-1
	skipped=0
	compressed=0
	guest = 0
	blackout=[]
	arena=[]
	offer=[]
	outcome=[]
	roster=[]
	answered=0
	awaiting=0
	endpoint_ms=0
	profile=0
	hunts.clear()
	relays.clear()
	cup.clear()
	credential=""
	last_alert=-1.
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
	if not access.social():
		revoke()
		return
	wire.poll()
	if wire.get_ready_state() == WebSocketPeer.STATE_OPEN and not requested:
		send(["hello",3,code,credential] if enabled else ["hello",3,code])
		credential=""
		requested = true
		code = ""
	if Time.get_ticks_msec()-last_seen>12000:
		leave()
		status="TIMEOUT"
		event.emit(["offline",4008])
		return
	if wire.get_ready_state() == WebSocketPeer.STATE_CLOSED:
		var close := wire.get_close_code()
		leave()
		status = str(close)
		event.emit(["offline",close])
		return
	for i in mini(32,wire.get_available_packet_count()):
		var raw := wire.get_packet()
		last_seen=Time.get_ticks_msec()
		if not wire.was_string_packet():
			raw=binary(raw)
			if raw.is_empty(): continue
		var p = JSON.parse_string(raw.get_string_from_utf8())
		if not p is Array or p.is_empty(): continue
		match p[0]:
			"stream":
				stream_ready=p.size()==2 and p[1]==1
				continue
			"welcome":
				send(["stream",1])
				guest = int(p[1])
				won = int(p[2])
				status = "OK"
				if p.size()>=7 and enabled:
					if p[3] is String and p[3].length()==64: remember(p[3])
					p[3]=""
					profile=int(p[4])
					for door in p[5]: ticket[int(door)]=true
					admin=p[6]==true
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
				arena=p[15] if p.size()>=16 and p[15] is Array and p[15].size()==13 else []
				blackout=p[15] if p.size()>=16 and p[15] is Array and p[15].size()==10 else []
				if p.size()>=12: cup=p[11]
				if p.size()>=13: mutes.emit(p[12])
				if p.size()>=15:
					roster=p[14]
					if not quiet: receive_offers(p[13])
				if p.size()>=11:
					hunts=p[9]
					relays=p[10]
				seat = 0
				invites.clear()
				for row in team:
					if int(row[0])==guest: seat = int(row[6])
					if not quiet and int(row[7])==guest: invites.append(int(row[0]))
				if int(p[5])>won:
					won = int(p[5])
					event.emit(["concert",won])
				continue
		event.emit(p)

func pose(dt: float, zone: int, from: Vector3, head: Vector3, left: Vector3, right: Vector3, yaw := 0.0, wheel := 0.0, route := "") -> void:
	push -= dt
	if guest==0 or push > 0: return
	push = maxf(0.,push+.1)
	var msg := ["pose",zone]
	for v: Vector3 in [from, head, left, right]:
		for i in 3: msg.append(snappedf(v[i],.01))
	msg.append(snappedf(wrapf(yaw,-PI,PI),.01))
	msg.append(snappedf(wrapf(wheel,-PI,PI),.01))
	if zone==37: msg.append(route)
	send(msg)
