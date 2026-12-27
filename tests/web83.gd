extends SceneTree
# One actual game instance per process. Coordinator file is local test data only.
var game
var host=false
var count=0
var length=0
var code_file=""
var started=0
var joined=0
var voted=false
var missing=0
var ticks=0
var max_gap=0
var last=0
var warm=0
var first_bytes=0
var high_bytes=0
var voice_test=false
var virtual_mic=false
var due=0
var checkpoint=0
var last_audio=0
var silent_windows=0
var samples=PackedVector2Array()
func _initialize(): call_deferred("run")
func run():
	var args=OS.get_cmdline_user_args()
	host=args[0]=="0"
	count=int(args[1])
	length=int(args[2])
	code_file=args[3]
	voice_test=args.size()>4
	virtual_mic=voice_test and args[4]=="virtual" and OS.get_environment("PULSE_SOURCE")=="mock83.monitor" and AudioServer.get_driver_name()=="PulseAudio"
	print("driver ",AudioServer.get_driver_name()," mix ",AudioServer.get_mix_rate())
	game=preload("res://scenes/station.tscn").instantiate()
	root.add_child(game)
	game.journal.mark("lock6")
	game.enter(-1)
	game.admitted82=true
	game.go("network")
	var d=game.direct
	if not d.launch(host,true,"" if host else FileAccess.get_file_as_string(code_file)):
		printerr("cannot start ",d.status)
		quit(1)
		return
	if voice_test:
		for j in 960: samples.append(Vector2.ONE*.28*sin(TAU*j/48.))
	started=Time.get_ticks_msec()
	last=started
	while true:
		await process_frame
		var t=Time.get_ticks_msec()
		if not d.open or (not joined and t-started>33000):
			printerr("join/transport failure ",d.status," roster ",d.members.size()," actors ",game.people.actors.size())
			await finish(false)
			return
		if host and d.rtc.ready and not FileAccess.file_exists(code_file):
			var f=FileAccess.open(code_file,FileAccess.WRITE)
			f.store_string(d.code)
			f.close()
		if not joined and game.people.actors.size()==count-1 and d.members.size()==count:
			joined=t
			if voice_test: game.speech.listen(true)
			if virtual_mic:
				print("TEST microphone capture • synthetic monitor")
				game.speech.start()
			print("joined ms ",t-started)
		if not joined: continue
		var elapsed=t-joined
		if voice_test and not virtual_mic and t>=due:
			due=maxi(t-15,due+20)
			game.speech.inject(samples,48000,t)
		if elapsed>1300 and not voted:
			voted=true
			d.vote()
		if game.city:
			game.city.pos.x=sin(t*.001)*3.
		if not warm and elapsed>45000: warm=OS.get_static_memory_usage()
		if elapsed>4000:
			if not first_bytes: first_bytes=OS.get_static_memory_usage()
			high_bytes=maxi(high_bytes,OS.get_static_memory_usage())
			ticks+=1
			if game.people.actors.size()!=count-1: missing+=1
			max_gap=maxi(t-last,max_gap)
		last=t
		if voice_test and elapsed>=checkpoint+10000:
			if game.speech.played-last_audio<(count-1)*420: silent_windows+=1
			last_audio=game.speech.played
			checkpoint=elapsed
			print("checkpoint ",elapsed," frames ",last_audio," missing ",missing," bytes ",OS.get_static_memory_usage())
		if elapsed>=length*1000:
			var ok=game.zone==36 and game.street.shared.live and (game.street.shared.seq if host else game.street.shared.received)>10 and missing<ticks*.05
			if voice_test:
				print("speech ",game.speech.metrics())
				ok=ok and game.speech.played>length*42*(count-1) and not silent_windows and game.speech.peak<=8
			print("RTC83 ",host," sec ",length," missing ",missing,"/",ticks," gap_ms ",max_gap," memory_delta ",OS.get_static_memory_usage()-first_bytes," peak_delta ",high_bytes-first_bytes," zone ",game.zone)
			if warm: print("post_warmup_delta ",OS.get_static_memory_usage()-warm)
			var flag=FileAccess.open(code_file+"."+args[0],FileAccess.WRITE)
			flag.close()
			var until=Time.get_ticks_msec()+4000
			for i in count:
				while not FileAccess.file_exists(code_file+"."+str(i)) and Time.get_ticks_msec()<until: await process_frame
			if host: await create_timer(.6).timeout
			await finish(ok)
			return
func finish(ok):
	game.leave82()
	for n in game.find_children("*","",true,false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream=null
	game.queue_free()
	await create_timer(.4).timeout
	quit(0 if ok else 1)
