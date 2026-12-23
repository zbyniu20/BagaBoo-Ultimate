extends SceneTree
# Only run in an imported working copy with an isolated XDG_DATA_HOME.
# No user save or network access. Requires an actual rendering driver.
class Preview:
	func private_session(_t): return true
	func command(_t,_op,_id,_body): return true
	func stop_session(): pass
var app
var directory:=""
var failures:=0
func _initialize():
	if OS.get_cmdline_user_args().size()!=1 or DisplayServer.get_name()=="headless":
		printerr("Pass an empty output directory and use a graphics driver.")
		quit(1)
		return
	directory=OS.get_cmdline_user_args()[0]
	if not directory.is_absolute_path() or not DirAccess.dir_exists_absolute(directory) or not DirAccess.get_files_at(directory).is_empty():
		quit(1)
		return
	call_deferred("run")

func shot(label:String):
	app.redraw()
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	print("FRAME ",label," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	var pic=root.get_texture().get_image()
	if pic==null or pic.save_jpg(directory.path_join(label+".jpg"),.90)!=OK: failures+=1

func run():
	var fn:="user://frame23-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	app.bridge_ab=Preview.new()
	app.room.quiet=false
	app.go("network")
	await shot("account")
	app.ticket_ab=1
	var s=app.link_ab.session
	var k=s.start(0,true,true)
	for item in ["entitlement","proof","login"]: s.result(k,item,true,1)
	await shot("create")
	app.event_ab("roster:1:123:6:1:2:3:4:5:6",100)
	for id in range(2,7):
		var b=app.link_ab.Packet.encode(s.generation,1,100,-1,[Vector3.ZERO,Vector3.UP*1.6,Vector3(-.44,1.+.15*id,0),Vector3(.44,1.3,0)],[Basis.IDENTITY,Basis.IDENTITY,Basis.IDENTITY],-1)
		app.link_ab.poses.receive(s,id,b,100)
	app.party_ab.guest=1
	app.party_ab.team=app.link_ab.poses.station_rows(s,100)
	for row in app.party_ab.team:
		row[2][0]+=(row[0]-4)*1.12
		row[2][2]-=.8
	app.party_ab.remote_speakers={3:true}
	app.actors_ab.update(app.party_ab,-1,app.rig.position,.1)
	app.station_tags23()
	app.go("network",1)
	await shot("ready")
	app.party23.marks=63
	app.party23.start(Time.get_ticks_msec())
	app.party23.seed_value=453
	app.party23.beat=7
	app.party23.marks=14
	app.go("network",3)
	await shot("radio")
	for job in range(1,5):
		app.party23.job=job
		app.party23.seed_value=456
		app.party23.marks=6
		var now=Time.get_ticks_msec()
		for id in app.party23.last_seen: app.party23.last_seen[id]=now
		app.party23.until=now+30000
		app.party23.scanned=3 if job==3 else 0
		app.group_tick23(now)
		app.go("network",2)
		await shot("mission"+str(job))
	app.apply_language(1)
	app.go("network",7)
	await shot("mute")
	app.stop_ab()
	app.queue_free()
	await create_timer(.35).timeout
	quit(int(failures>0))
