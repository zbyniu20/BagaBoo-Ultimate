extends Node
# Party audio. Unreliable 20 ms frames, mono 16 kHz, companded in a lookup table.
const RATE=16000
const N=320
const MAX_TALK=6
const AUDIO=21
const LISTEN=22
const HEADER=10
const HOLD=260
var spatial=true
var sources={}
var direct
var hear=false
var live=false
var pending=false
var muted={}
var voices={}
var listeners={}
var active={}
var last={}
var serial=0
var generation=0
var prompted=false
var tap:AudioEffectCapture
var mic:AudioStreamPlayer
var bus=-1
var lut=PackedByteArray()
var expand=PackedVector2Array()
var sent=0
var played=0
var lost=0
var dropped=0
var tightened84=0
var saved_samples84=0
var peak=0
var rate_window={}
var level_until=0
var ready_at=0
var capture_rate=0
var status=""
var check_at=0
func _ready():
	if OS.has_feature("android"): get_tree().on_request_permissions_result.connect(permission)
	for j in 4097:
		var s=(j-2048.)/2048.
		lut.append(128+roundi(signf(s)*127.*log(1.+255.*absf(s))/log(256.)))
	for j in 256:
		var s=clampf((j-128.)/127.,-1.,1.)
		expand.append(Vector2.ONE*signf(s)*(pow(256.,absf(s))-1.)/255.)
func permission(name,allowed):
	if not pending or not name.ends_with("RECORD_AUDIO"): return
	pending=false
	if allowed and hear and direct.ready: start()
	else: status="Mic off • check permission|Mikrofon wyłączony • sprawdź zgodę"
func permitted():
	return not OS.has_feature("android") or "android.permission.RECORD_AUDIO" in OS.get_granted_permissions()
func toggle():
	status=""
	if live or pending: stop(); return
	if not direct.ready: return
	if not hear: listen(true)
	if not permitted():
		pending=true
		if not OS.request_permission("RECORD_AUDIO"): return
		pending=false
	start()
func start():
	if not hear or not direct.ready or not permitted() or live: return
	AudioServer.add_bus()
	bus=AudioServer.bus_count-1
	AudioServer.set_bus_name(bus,"PrivateMic83")
	AudioServer.set_bus_mute(bus,true)
	tap=AudioEffectCapture.new()
	tap.buffer_length=.16
	AudioServer.add_bus_effect(bus,tap)
	mic=AudioStreamPlayer.new()
	mic.stream=AudioStreamMicrophone.new()
	mic.bus="PrivateMic83"
	add_child(mic)
	mic.play()
	live=true
	capture_rate=AudioServer.get_mix_rate()
	ready_at=Time.get_ticks_msec()+2000
func stop():
	pending=false
	live=false
	level_until=0
	if mic:
		mic.stop()
		mic.stream=null
		mic.queue_free()
		mic=null
	if tap: tap.clear_buffer(); tap=null
	if bus>=0 and bus<AudioServer.bus_count and AudioServer.get_bus_name(bus)=="PrivateMic83": AudioServer.remove_bus(bus)
	bus=-1
func listen(enable):
	status=""
	hear=enable and direct.ready
	if not hear:
		stop()
		for i in voices.keys(): drop(i)
	if direct.ready and not direct.server: direct.send_wire(1,PackedByteArray([LISTEN,int(hear)]))
func suspend84():
	sources.clear()
	prompted=true
	for i in voices.keys(): drop(i)
	for table in [listeners,active,last,rate_window]: table.clear()
	generation=0
	level_until=0
	if tap: tap.clear_buffer()
func reset():
	sources.clear()
	stop()
	hear=false
	for i in voices.keys(): drop(i)
	listeners.clear()
	active.clear()
	muted.clear()
	last.clear()
	rate_window.clear()
	generation=0
	prompted=false
	status=""
func departed(i):
	sources.erase(i)
	drop(i)
	for dict in [listeners,active,muted,last,rate_window]: dict.erase(i)
func mute(i):
	if muted.has(i): muted.erase(i)
	else:
		muted[i]=true
		drop(i)
func drop(i):
	sources.erase(i)
	if not voices.has(i): return
	var v=voices[i]
	v.queue.clear()
	v.player.stop()
	v.player.stream=null
	v.player.queue_free()
	voices.erase(i)
func new_voice(i,t,seq):
	var a=AudioStreamPlayer.new()
	var stream=AudioStreamGenerator.new()
	stream.mix_rate=RATE
	stream.buffer_length=.14
	a.stream=stream
	a.volume_db=-6
	add_child(a)
	a.play()
	var play=a.get_stream_playback()
	voices[i]={"player":a,"play":play,"cap":play.get_frames_available(),"queue":{},"next":seq,"start":t+40,"time":t,"prev":Vector2.ZERO}
func inject(frames,rate,t):
	if not hear or not direct.ready or frames.size()!=roundi(rate*.02): return
	var b=PackedByteArray()
	b.resize(N+HEADER)
	var energy=0.
	for i in N:
		var lo=i*frames.size()/N
		var hi=(i+1)*frames.size()/N
		var sum=0.
		for j in range(lo,hi): sum+=frames[j].x+frames[j].y
		var f=sum*.5/maxi(1,hi-lo)
		energy+=f*f
		b[i+HEADER]=lut[clampi(2048+roundi(f*2048.),0,4096)]
	if energy>.000025*N: level_until=t+240
	if t>=level_until: return
	serial=(serial+1)&0xffffffff
	b[0]=AUDIO
	b[1]=direct.self_id
	b.encode_u32(2,direct.generation)
	b.encode_u32(6,serial)
	if direct.server: relay(direct.self_id,b,t)
	else: direct.send_wire(1,b,false)
	sent+=1
func relay(i,b,t):
	if not active.has(i) and active.size()>=MAX_TALK: return
	active[i]=t
	for id in direct.seats:
		var target=direct.seats[id]
		if target!=i and target!=direct.self_id and listeners.has(target): direct.queue84(id,b)
func handle(sender,b,t):
	if b[0]==LISTEN:
		if direct.server and b.size()==2:
			if b[1]==1: listeners[sender]=true
			else: listeners.erase(sender)
		return
	if b.size()!=N+HEADER or b.decode_u32(2)!=direct.generation: return
	var i=b[1]
	if i==direct.self_id or not direct.members.has(i) or (direct.server and i!=sender): return
	var rate=rate_window.get(i)
	if not rate or t>=rate.end: rate={"end":t+1000,"n":0}; rate_window[i]=rate
	rate.n+=1
	if rate.n>65: return
	var seq=b.decode_u32(6)
	if direct.server:
		if seq<=last.get(i,-1): return
		last[i]=seq
		relay(i,b,t)
	if not hear or muted.has(i) or direct.hidden.has(i): return
	if not voices.has(i):
		if voices.size()>=MAX_TALK: return
		new_voice(i,t,seq)
	var v=voices[i]
	if seq<v.next or v.queue.has(seq): dropped+=1; return
	if seq-v.next>=8:
		# Discard the oldest late frames only. Never replay a growing backlog.
		v.next=seq if seq-v.next>=16 else seq-5
		for old in v.queue.keys():
			if old<v.next:
				v.queue.erase(old)
				dropped+=1
		v.start=t if v.queue else t+40
	v.queue[seq]=b
	v.time=t
	peak=maxi(peak,v.queue.size())
# Only shorten a frame if both the playback ring and the network jitter
# queue are backed up. Match two short windows, then overlap and crossfade.
# This leaves the stream rate, packet sequence and endpoints unchanged.
func catch_up84(frames):
	var best=INF
	var shift=64
	for offset in range(48,97):
		var error=0.
		for j in range(96,160,8):
			var diff=frames[j].x-frames[j+offset].x
			error+=diff*diff
			if error>=best: break
		if error<best:
			best=error
			shift=offset
			if best<.000001: break
	var result=frames.slice(0,160)
	for j in range(96,160):
		result[j]=frames[j].lerp(frames[j+shift],float(j-96)/63.)
	result.append_array(frames.slice(160+shift))
	tightened84+=1
	saved_samples84+=shift
	return result
func render(v,t):
	if t<v.start: return
	# Drain a short delivery burst into the existing ring before the next
	# physics tick. Keep the low latency target for ordinary arrivals.
	var limit=N*(5 if v.queue.size()>=4 else 3)
	for j in 5:
		var available=v.play.get_frames_available()
		if v.queue.is_empty() or available<N or v.cap-available>=limit: return
		var b=v.queue.get(v.next)
		if b==null and v.queue.size()<2 and t-v.time<24: return
		var frames=PackedVector2Array()
		frames.resize(N)
		if b==null:
			lost+=1
			for i in 48: frames[i]=v.prev*(1.-i/48.)
			v.prev=Vector2.ZERO
		else:
			var gain=v.get("gain",Vector2.ONE)
			for i in N: frames[i]=expand[b[i+HEADER]]*gain
			v.prev=frames[N-1]
			if v.queue.size()>=4 and v.cap-available>=N*2:
				frames=catch_up84(frames)
			v.queue.erase(v.next)
			played+=1
		v.play.push_buffer(frames)
		v.next+=1
func tick(t):
	if not direct.ready: return
	if not prompted:
		prompted=true
		# A new connection must never opt the listener in automatically.
		if not hear: listen(false)
	if generation!=direct.generation:
		if generation==0 and direct.migrations:
			listen(hear)
			ready_at=t+2000
		generation=direct.generation
		for i in voices.keys(): drop(i)
		active.clear()
		last.clear()
		if tap: tap.clear_buffer()
	for i in active.keys():
		if t-active[i]>HOLD or not direct.members.has(i): active.erase(i)
	for i in voices.keys():
		var v=voices[i]
		if not direct.members.has(i) or t-v.time>HOLD: drop(i)
		else:
			if spatial:
				var pos=sources.get(i,Vector3.ZERO)
				var pan=pos.x/maxf(1.,pos.length())
				var amp=clampf(4./maxf(4.,pos.length()),.16,1.)
				var gain=Vector2(sqrt(1.-.84*pan),sqrt(1.+.84*pan))*amp
				v.gain=v.get("gain",gain).lerp(gain,.36)
			else: v.gain=Vector2.ONE
			render(v,t)
	if not live: return
	if t>=check_at:
		check_at=t+400
		if not permitted(): stop(); return
	var n=roundi(capture_rate*.02)
	var available=tap.get_frames_available()
	if available>=n*5: tap.get_buffer(available-2*n)
	for j in 2:
		if not tap.can_get_buffer(n): break
		ready_at=t+2000
		inject(tap.get_buffer(n),capture_rate,t)
	if t>ready_at:
		stop()
		status="Microphone unavailable|Mikrofon niedostępny"
func metrics():
	return {"sent":sent,"played":played,"concealed":lost,"dropped":dropped,"peak":peak,"shortened":tightened84,"samples_removed":saved_samples84}
func _exit_tree(): reset()
