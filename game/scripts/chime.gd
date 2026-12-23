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
	for source in voices:
		source.stop()
		source.stream = null
	clips.clear()
