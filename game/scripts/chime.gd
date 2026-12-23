extends Node

# Precompute short, soft bell tones. No audio files or microphone required.
var clips: Array[AudioStreamWAV] = []
var voices: Array[AudioStreamPlayer3D] = []
var next := 0

func _ready() -> void:
	var cache:=load(BANK) if ResourceLoader.exists(BANK) else render_bank()
	clips.assign(cache.get_meta("notes"))
	effects.assign(cache.get_meta("effects"))
	wind=cache.get_meta("wind")
	prepare_motor()
	for i in 4:
		var voice := AudioStreamPlayer3D.new()
		voice.unit_size = 3.0
		add_child(voice)
		voices.append(voice)

func ring(index: int, point: Vector3) -> void:
	var voice := voices[next]
	next = (next + 1) % voices.size()
	voice.global_position = point
	voice.stream = clips[index]
	voice.play()

var player:AudioStreamPlayer3D
func melody(index:int,at:Vector3,quiet:bool):
	if not player:
		player=AudioStreamPlayer3D.new()
		player.max_distance=12.
		player.unit_size=3.
		add_child(player)
	player.stream=clips[index]
	player.global_position=at
	player.volume_db=-27. if quiet else -17.
	player.play()

func _exit_tree():
	if player:
		player.stop()
		player.stream=null
	if motor:
		motor.stop()
		motor.stream=null
	if drone:
		drone.stop()
		drone.stream=null
	for source in voices:
		source.stop()
		source.stream = null
	clips.clear()

# Generate one seamless wind loop. Retune it between worlds without file I/O.
var drone:AudioStreamPlayer
func ambience(sector:int):
	if player: player.stop()
	if motor: motor.stop()
	stride=0.
	breath_at=0.
	if sector<0:
		if drone: drone.stop()
		return
	if not drone:
		drone=AudioStreamPlayer.new()
		add_child(drone)
		drone.stream=wind
		drone.volume_db=-20
	drone.pitch_scale=[1.31,1.,1.62,1.08,1.19,.86,1.48][sector]
	if not drone.playing: drone.play()

# Spatial effects rendered once, with bounded gain and a short fade at both ends.
# 0-5 hunter voices. 6 and 7 are wood and metal floor contacts. 8 is the engine.
var effects:=[]
var motor:AudioStreamPlayer3D
var stride:=0.
var breath_at:=0.
func prepare_fx():
	var noise:=RandomNumberGenerator.new()
	noise.seed=8959
	for style in 9:
		var length:int=11025 if style==8 else (7276 if style<6 else 1544)
		var frames:=PackedByteArray()
		frames.resize(length*2)
		var filtered:=0.
		var phase:=0.
		for i in length:
			var u:=float(i)/length
			var t:=i/11025.
			filtered=filtered*.77+.23*noise.randf_range(-1.,1.)
			var wave:=0.
			var env:=minf(t*75.,1.)*minf(1.,(length-i)/480.)
			match style:
				0: wave=filtered*(.5+.45*sin(t*34.))+.16*sin(TAU*470.*t)
				1: wave=.34*sin(TAU*(215.*t-60.*t*t))+.23*filtered
				2: wave=.28*sin(TAU*(330.*t+sin(28.*t)*.22))+.16*sin(TAU*492.*t)
				3: wave=filtered*exp(-fmod(t,.16)*15.)+.27*sin(TAU*92.*t)
				4: wave=.28*sin(TAU*289.*t+sin(64.*t))+.22*sin(TAU*293.*t)
				5: wave=(.3*sin(TAU*740.*t)+filtered)*exp(-fmod(t,.22)*26.)
				6,7: wave=exp(-u*5.)*(filtered+.46*sin(TAU*t*(141. if style==6 else 358.)))
				8:
					env=1.
					phase=TAU*u
					wave=.39*sin(phase*72.)+.15*sin(phase*144.+sin(phase*12.))+.07*sin(phase*211.)
			frames.encode_s16(i*2,clampi(int(wave*env*13800.),-22000,22000))
		var sound:=AudioStreamWAV.new()
		sound.mix_rate=11025
		sound.format=AudioStreamWAV.FORMAT_16_BITS
		sound.data=frames
		if style==8:
			sound.loop_mode=AudioStreamWAV.LOOP_FORWARD
			sound.loop_end=length
		effects.append(sound)

func prepare_motor():
	motor=AudioStreamPlayer3D.new()
	add_child(motor)
	motor.stream=effects[8]
	motor.unit_size=2.
	motor.max_distance=9.
	motor.volume_db=-24.

func fx(index:int,point:Vector3):
	var source:=voices[next]
	next=(next+1)%voices.size()
	source.global_position=point
	source.stream=effects[index]
	source.play()

func footsteps(w,dist:float,calm:bool):
	if w.lift<.025 and dist<.23: stride+=dist
	if stride>.87:
		stride=0.
		fx(6 if w.sector in [1,2,4] else 7,w.pos)
	if not calm and w.time>breath_at and w.decoy<=0 and w.pos.distance_to(w.sentry())<4.2:
		fx(w.sector,w.sentry()+Vector3.UP*1.38)
		breath_at=w.time+4.4

func engine(at:Vector3,velocity:float):
	if not motor.playing: motor.play()
	motor.global_position=at+Vector3.UP*.43
	motor.pitch_scale=.74+minf(1.37,absf(velocity)*.12)
	motor.volume_db=-25.+minf(11.,absf(velocity)*1.25)

# Export builds pre-render the procedural samples once. The editor can still
# synthesize the exact same bank when opened from a fresh checkout.
const BANK:="res://assets/station_bank.res"
var wind:AudioStreamWAV
func render_bank()->Resource:
	prepare_fx()
	for frequency in [293.66, 369.99, 440.0, 587.33, 146.83, 659.25]:
		var data := PackedByteArray()
		data.resize(32000)
		for i in 16000:
			var t := i / 22050.0
			var a: float = t * TAU * frequency
			var env := minf(1.0, t * 90.0) * exp(-6 * t) * minf(1.0, (16000 - i) / 300.0)
			data.encode_s16(i * 2, int(11500 * env * (sin(a) + 0.25 * sin(2.01 * a) + 0.09 * sin(4.7 * a))))
		var clip := AudioStreamWAV.new()
		clip.format = AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate = 22050
		clip.data = data
		clips.append(clip)
	var cache:=Resource.new()
	cache.set_meta("notes",clips.duplicate())
	cache.set_meta("effects",effects.duplicate())
	cache.set_meta("wind",wind_clip())
	effects.clear()
	clips.clear()
	return cache

func wind_clip()->AudioStreamWAV:
	var clip:=AudioStreamWAV.new()
	var count:=33075
	var bytes:=PackedByteArray()
	bytes.resize(count*2)
	var rng:=RandomNumberGenerator.new()
	rng.seed=59
	var hiss:=0.
	for i in count:
		var phase:=TAU*i/count
		hiss=.91*hiss+.09*rng.randf_range(-1.,1.)
		var wave:=.25*sin(phase*165)+.13*sin(phase*166)+.09*sin(phase*246)
		bytes.encode_s16(2*i,int(18000*(wave+hiss*pow(sin(.5*phase),2))))
	clip.mix_rate=11025
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.data=bytes
	clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
	clip.loop_end=count
	return clip
