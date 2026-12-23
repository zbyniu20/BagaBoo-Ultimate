extends Node
# 40 ms, 12 kHz mono. Capture bus never routes the microphone to the speakers.
const RATE := 12000
const N := 480
var room
var hear := false
var live := false
var muted := {}
var microphone: AudioStreamPlayer
var tap: AudioEffectCapture
var bus := -1
var voices := {}
var last := {}
var pending := false
var loud_until:=-1
func loud()->bool:
	return live and loud_until>Time.get_ticks_msec()

func measure(data:PackedByteArray):
	var energy:=0
	for sample in data:
		var amp:=sample-128
		energy+=amp*amp
	if energy>N*14*14: loud_until=Time.get_ticks_msec()+360

func _ready():
	if OS.has_feature("android"):
		get_tree().on_request_permissions_result.connect(permission)

func permission(name: String, allowed: bool):
	if pending and name.ends_with("RECORD_AUDIO"):
		pending = false
		if allowed and room.guest and hear and not room.quiet: start()

func listen(value: bool):
	hear = value and room.access.audio() and not room.quiet
	if not hear: stop()
	room.send(["listen",hear])
	if not hear:
		for id in voices.keys(): drop(id)

func toggle_mic():
	if live or pending:
		stop()
		return
	if not room.access.audio() or room.guest == 0 or room.quiet: return
	listen(true)
	if OS.has_feature("android") and not "android.permission.RECORD_AUDIO" in OS.get_granted_permissions():
		pending = true
		if not OS.request_permission("RECORD_AUDIO"): return
		pending = false
	start()

func start():
	if not room.access.audio() or live or not room.guest or room.quiet: return
	AudioServer.add_bus()
	bus = AudioServer.bus_count-1
	AudioServer.set_bus_name(bus,"Station59Mic")
	AudioServer.set_bus_mute(bus,true)
	tap = AudioEffectCapture.new()
	tap.buffer_length = .24
	AudioServer.add_bus_effect(bus,tap)
	microphone = AudioStreamPlayer.new()
	microphone.bus = "Station59Mic"
	microphone.stream = AudioStreamMicrophone.new()
	add_child(microphone)
	microphone.play()
	live = true

func stop():
	loud_until=-1
	pending = false
	if not live: return
	live = false
	microphone.stop()
	microphone.queue_free()
	tap.clear_buffer()
	tap = null
	AudioServer.remove_bus(bus)
	bus = -1

func sync_mutes(ids:Array):
	var next:={}
	for raw in ids:
		var id:=int(raw)
		next[id]=true
		if voices.has(id): drop(id)
	muted=next

func mute(id: int):
	muted[id] = not muted.get(id,false)
	room.send(["mute",id,muted[id]])
	if muted[id]: drop(id)

func drop(id: int):
	if voices.has(id):
		if is_instance_valid(voices[id]):
			voices[id].stop()
			voices[id].queue_free()
		voices.erase(id)
		last.erase(id)

static func encode(frames: PackedVector2Array) -> PackedByteArray:
	var result := PackedByteArray()
	result.resize(N)
	for i in N:
		var lo := i*frames.size()/N
		var hi := (i+1)*frames.size()/N
		var v := 0.0
		for j in range(lo,hi): v += frames[j].x+frames[j].y
		result[i] = clampi(roundi(128.0+63.5*v/maxi(1,hi-lo)),1,255)
	return result

static func decode(data: PackedByteArray) -> PackedVector2Array:
	var samples := PackedVector2Array()
	for x in data: samples.append(Vector2.ONE*((x-128)/128.0))
	return samples

func receive(id: int, data: PackedByteArray, target: Node3D):
	if not room.access.audio() or not hear or room.quiet or muted.get(id,false) or data.size()!=N or not is_instance_valid(target): return
	if voices.has(id) and (not is_instance_valid(voices[id]) or voices[id].get_parent()!=target): drop(id)
	if not voices.has(id):
		if voices.size()>=4: return
		var a := AudioStreamPlayer3D.new()
		var stream := AudioStreamGenerator.new()
		stream.mix_rate = RATE
		stream.buffer_length = .24
		a.stream = stream
		a.unit_size = 3
		a.max_distance = 14
		a.volume_db = -5
		target.add_child(a)
		a.play()
		voices[id] = a
	var playback = voices[id].get_stream_playback()
	if playback and playback.can_push_buffer(N): playback.push_buffer(decode(data))
	last[id] = Time.get_ticks_msec()

func _process(_dt):
	if not room: return
	if (hear or pending or live or not voices.is_empty()) and not room.access.audio():
		listen(false)
		return
	if live and OS.has_feature("android") and not "android.permission.RECORD_AUDIO" in OS.get_granted_permissions(): stop()
	for id in last.keys():
		if Time.get_ticks_msec()-last[id]>350: drop(id)
	if not live: return
	if not room.guest or room.quiet:
		stop()
		return
	var count := roundi(AudioServer.get_mix_rate()*.04)
	if tap.get_frames_available() >= count*3:
		tap.clear_buffer()
	elif tap.can_get_buffer(count):
		var data := encode(tap.get_buffer(count))
		measure(data)
		for x in data:
			if absi(x-128)>2:
				if room.wire.get_ready_state()==WebSocketPeer.STATE_OPEN and room.wire.get_current_outbound_buffered_amount()<8192:
					room.wire.send(data)
				break

func _exit_tree():
	stop()
