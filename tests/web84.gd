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
var due=0
var checkpoint=0
var last_audio=0
var silent_windows=0
var samples=PackedVector2Array()
var slot=0
var leader=0
var after=0
var heard_after=0
var before_audio=0
var expected=0
var original=0
var gap=0
var expected_voice=0
var since=0
func clock84(): return int(Time.get_unix_time_from_system()*1000.)
func summary(d):
	print("STATS84 slot=",slot," server=",d.server," members=",d.members.size()," zone=",game.zone," frames=",ticks," missing=",missing," ms=",after," heard=",heard_after," gap=",max_gap," audio_gap=",gap," silent=",silent_windows," expected=",expected_voice," delta=",OS.get_static_memory_usage()-warm," skipped=",d.skipped84," ",game.speech.metrics())
func _initialize(): call_deferred("run")
func run():
	Engine.physics_ticks_per_second=30
	var args=OS.get_cmdline_user_args()
	if args.size()<4 or OS.get_environment("BB84_TEST_RUN")!="local":
		quit(2)
		return
	host=args[0]=="0"
	var mic_mode=args.size()>4 and args[4]=="migration-mic"
	if mic_mode and (OS.get_environment("PULSE_SOURCE")!="mock83.monitor" or AudioServer.get_driver_name()!="PulseAudio"):
		quit(2)
		return
	count=int(args[1])
	length=int(args[2])
	code_file=args[3]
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
	for j in 960: samples.append(Vector2.ONE*.28*sin(TAU*j/48.))
	started=Time.get_ticks_msec()
	last=started
	while true:
		await process_frame
		var t=Time.get_ticks_msec()
		if not d.open or (not joined and t-started>60000):
			printerr("join/transport failure ",d.status," roster ",d.members.size()," actors ",game.people.actors.size())
			await finish(false)
			return
		if host and d.rtc.ready and not FileAccess.file_exists(code_file):
			var f=FileAccess.open(code_file,FileAccess.WRITE)
			f.store_string(d.code)
			f.close()
		if not joined and game.people.actors.size()==count-1 and d.members.size()==count:
			joined=t
			slot=d.self_id
			leader=d.successor
			original=d.generation
			game.speech.listen(true)
			if mic_mode:
				print("TEST microphone capture • synthetic monitor")
				game.speech.start()
			print("joined ms ",t-started," seat ",slot," leader ",leader)
			if host:
				var f=FileAccess.open(code_file+".writing",FileAccess.WRITE)
				f.store_string(str(clock84()+3000))
				f.close()
				DirAccess.rename_absolute(code_file+".writing",code_file+".time")
		if not joined: continue
		if not expected:
			if not FileAccess.file_exists(code_file+".time"): continue
			expected=int(FileAccess.get_file_as_string(code_file+".time"))
			if expected<=0: continue
		var elapsed=clock84()-expected
		if elapsed<0: continue
		var death=int(length*600)
		var stage=elapsed-death
		if host and stage>=0:
			summary(d)
			print("CRASH84")
			OS.kill(OS.get_process_id())
			return
		if not voted:
			voted=true
			d.vote()
		if game.city: game.city.pos.x=sin(t*.001+slot)*3.
		if stage>=0 and not after and d.ready and d.migrations==1 and d.members.size()==count-1 and game.people.actors.size()==count-2 and game.street.shared.gen==d.generation and (d.server or game.street.shared.received>0):
			after=stage
			before_audio=game.speech.played
			print("recovered ",after," slot ",slot," coordinator ",d.coordinator)
		if after and not heard_after and game.speech.played>before_audio: heard_after=stage
		# Three simultaneous sources rotate over the whole roster, without using a real mic.
		var size84=count-1 if stage>=0 else count
		var start=2 if stage>=0 else 1
		var speaking=posmod(slot-start-int(elapsed/4000)*3,size84)<3
		if not mic_mode and d.ready and speaking:
			if not due: due=t
			for j in 4:
				if due>t: break
				game.speech.inject(samples,48000,t)
				due+=20
			due=maxi(t-40,due)
		else: due=0
		if not warm and elapsed>minf(30000.,death/2.): warm=OS.get_static_memory_usage()
		if elapsed>5500 and (stage<0 or (after and stage>after+1000)):
			ticks+=1
			if game.people.actors.size()!=size84-1: missing+=1
			max_gap=maxi(t-last,max_gap)
			expected_voice+=(size84-1 if mic_mode else 3-int(speaking))*(t-last)
			if game.speech.played>last_audio: since=t
			if since: gap=maxi(gap,t-since)
			if elapsed>=checkpoint+10000:
				if since and t-since>1000: silent_windows+=1
				checkpoint=elapsed
				print("window ",elapsed," voice ",game.speech.played," actors ",game.people.actors.size()," city ",game.street.shared.received," missing ",missing," bytes ",OS.get_static_memory_usage())
		else: since=t
		last=t
		last_audio=game.speech.played
		if elapsed>=length*1000:
			summary(d)
			var ok=game.zone==36 and game.street.shared.live and (game.street.shared.seq if d.server else game.street.shared.received)>10 and missing<ticks*.01
			ok=ok and d.ready and d.coordinator==leader and d.self_id==slot and d.generation==original+2 and after and heard_after and not silent_windows and game.speech.peak<=8 and game.speech.played*20>expected_voice*.9 and gap<1500
			if mic_mode: ok=ok and game.speech.live and game.speech.sent>length*30
			print("RESULT84 ",ok)
			var flag=FileAccess.open(code_file+"."+args[0],FileAccess.WRITE)
			flag.close()
			var until=Time.get_ticks_msec()+4000
			for i in range(1,count):
				while not FileAccess.file_exists(code_file+"."+str(i)) and Time.get_ticks_msec()<until: await process_frame
			if not d.server: await create_timer(.8).timeout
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
