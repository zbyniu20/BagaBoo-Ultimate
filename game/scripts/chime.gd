extends Node

# Precompute short, soft bell tones. No audio files or microphone required.
var clips: Array[AudioStreamWAV] = []
var voices: Array[AudioStreamPlayer3D] = []
var next := 0

func _ready() -> void:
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

func _exit_tree():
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
	if sector<0:
		if drone: drone.stop()
		return
	if not drone:
		drone=AudioStreamPlayer.new()
		add_child(drone)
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
		drone.stream=clip
		drone.volume_db=-20
	drone.pitch_scale=[1.31,1.,1.62,1.08,1.19,.86,1.48][sector]
	if not drone.playing: drone.play()
