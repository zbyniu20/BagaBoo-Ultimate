extends SceneTree
class LocalRoom extends "res://itch/room.gd":
	var wire=[]
	func send_wire(id,bytes,reliable=true):
		wire.append([id,bytes,reliable])
		return true
var n=0
var bad=0
func check(ok):
	n+=1
	if not ok:
		bad+=1
		printerr("FAIL speech ",n)
func _initialize(): call_deferred("run")
func run():
	var h=LocalRoom.new()
	var a=preload("res://itch/speech83.gd").new()
	root.add_child(a)
	a.direct=h
	h.speech=a
	h.server=true
	h.open=true
	h.ready=true
	h.generation=101
	h.self_id=1
	h.members={1:true,2:true,3:true,4:true}
	h.seats={1:1,12:2,13:3,14:4}
	a.tick(99)
	check(not a.hear and not a.live and not a.pending and not a.voices)
	a.listen(true)
	a.tick(100)
	check(a.hear and not a.live)
	check(a.expand.size()==256 and a.expand[128]==Vector2.ZERO and a.expand[255].is_equal_approx(Vector2.ONE))
	var tone=PackedVector2Array()
	for i in 320: tone.append(Vector2.ONE*.2*sin(TAU*i/80.))
	var short=a.catch_up84(tone)
	check(short.size()==240 and short[0]==tone[0] and short[-1]==tone[-1])
	var continuous=true
	for i in short.size(): continuous=continuous and short[i].is_equal_approx(tone[i])
	check(continuous and a.saved_samples84==80)
	h.handle(12,PackedByteArray([22,1]),100)
	h.handle(13,PackedByteArray([22,1]),100)
	var silence=PackedVector2Array()
	silence.resize(960)
	a.inject(silence,48000,200)
	check(h.wire.is_empty())
	silence.fill(Vector2.ONE*.28)
	a.inject(silence,48000,220)
	check(h.wire.size()==2 and not h.wire[0][2])
	var pkt=h.wire[0][1].duplicate()
	check(pkt.size()==330)
	h.wire.clear()
	h.handle(12,pkt,225)
	check(a.voices.is_empty() and not h.wire)
	pkt[1]=2
	h.handle(12,pkt,235)
	check(h.wire.size()==1 and h.wire[0][0]==13 and a.voices.has(2))
	h.handle(12,pkt,236)
	check(h.wire.size()==1)
	a.mute(2)
	pkt.encode_u32(6,2)
	h.handle(12,pkt,240)
	check(not a.voices.has(2) and h.wire.size()==2)
	a.mute(2)
	pkt.encode_u32(6,3)
	pkt.encode_u32(2,100)
	h.handle(12,pkt,250)
	check(not a.voices.has(2))
	pkt.encode_u32(2,101)
	for j in 35:
		pkt.encode_u32(6,3+j)
		h.handle(12,pkt.duplicate(),260+j*20)
	check(a.peak<=8 and a.dropped>0 and a.voices[2].queue.size()<=8)
	a.tick(1300)
	check(a.voices.is_empty())
	a.listen(false)
	check(not a.live and not a.hear and not a.voices)
	h.departed(12)
	check(not a.listeners.has(2))
	h.close()
	check(not a.muted and not a.active and not a.listeners and not a.voices)
	a.queue_free()
	await create_timer(.2).timeout
	print("SPEECH83 ",n-bad,"/",n)
	quit(int(bad>0))
