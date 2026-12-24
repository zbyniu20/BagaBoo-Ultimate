extends SceneTree
var app
var passed := 0
var failed := 0
var prefix := ""
var path := "user://qa-session-%d"%OS.get_process_id()

func _initialize():
	call_deferred("run")

func check(ok,label):
	if not ok:
		failed += 1
		printerr("FAIL "+label)
	else: passed += 1

func snap(label: String):
	await process_frame
	await process_frame
	if prefix!="":
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		check(shot.save_png(prefix+label+".png")==OK,"capture")

func choose(n: int):
	app.cursor = n
	preload("station_nav.gd").choose(app)
	app.redraw()

func run():
	if OS.get_cmdline_user_args(): prefix=OS.get_cmdline_user_args()[0]
	app = load("res://scenes/station.tscn").instantiate()
	app.journal = preload("res://scripts/journal.gd").new(path)
	app.medal = preload("res://scripts/medal.gd").new(path+".cfg")
	app.room.access=preload("lab_access.gd").new()
	root.add_child(app)
	app.set_physics_process(false)
	check(app.zone==0,"fresh launch")
	await snap("bell")
	app.parent_menu()
	choose(3)
	check(app.zone==-1 and app.panel=="top","visit station")
	await snap("hub")
	choose(8)
	app._physics_process(.02)
	await snap("hall")
	for i in 7:
		app.world.station.pos=app.world.station.points[i]*.78
		app._physics_process(.02)
		app.visit()
		check(app.panel==app.world.station.STOPS[i][2],"booth %d"%i)
		app.go("")
	app.world.station.pos=Vector3.ZERO
	app.go("top")
	choose(4)
	choose(1)
	choose(2)
	check(app.journal.has("bike") and app.world.has_node("Zbyniu"),"shelter")
	app.parent_menu()
	choose(3)
	for i in [0,2,4,1,5,3]: choose(i)
	check(app.journal.has("solo_concert"),"concert")
	app.parent_menu()
	for i in 7:
		choose(1)
		choose(i)
		check(app.panel=="key","lock %d"%i)
		var sequence: String = app.puzzle.answer
		choose(int(sequence[0])%8)
		check(app.puzzle.step==0,"wrong key")
		if i==6: await snap("lock")
		for c in sequence: choose(int(c)-1)
		check(app.zone==i+30 and app.journal.has("lock"+str(i)),"personal entry")
		app._physics_process(.016)
		if i==6: await snap("city")
		app.parent_menu()
		choose(3)
	for id in range(1,30):
		choose(0)
		choose(id/5)
		choose(id%5)
		app._physics_process(.01)
		check(app.zone==id and app.world.token!=null,"scene %d"%id)
		if id in [1,6,11,16,21,26]:
			await snap("trail"+str(id))
			if id==1:
				app.walk.pos=app.walk.points[2]
				var d=app.walk.points[3]-app.walk.pos
				app.rig.rotation.y=atan2(-d.x,-d.z)
				app.walk.goal=3
				app._physics_process(.14)
				app.redraw()
				await snap("transmission")
				app.walk.pos=Vector3(0,0,3.8)
				app.rig.rotation.y=PI
				app._physics_process(.14)
				app.redraw()
				await snap("vault")
		app.parent_menu()
		choose(3)
	choose(10)
	for id in range(1,10):
		app.cursor=id
		app.redraw()
		check(app.preview.get_child_count()>0,"wrist "+str(id))
		if id==1:
			choose(1)
			check(app.cuff.get_child_count()>0,"wear first bell")
	app.parent_menu()
	choose(9)
	for id in 16:
		choose(id)
		app._physics_process(.05)
		check(app.panel=="round" and app.circles.size()==2,"arcade "+str(id))
		app.parent_menu()
	app.parent_menu()
	check(not app.voice.live and not app.voice.hear,"silent by default")
	app.room.guest=1
	for id in range(2,31):
		app.room.team.append([id,-1,[(id%6-3)*1.25,0,-1-id/6],[0,1.6,0,-.45,1.1,-.4,.45,1.1,-.4,PI],id==2,id==2,0,0,[],0,0])
	app.go("")
	app._physics_process(.016)
	check(app.crew.actors.size()==29,"29 remote avatars")
	await snap("team")
	app.voice.listen(true)
	app.crew.receive(2, PackedByteArray(Array(range(240))+Array(range(240))))
	check(app.voice.voices.size()==1,"spatial voice")
	app.voice.mute(2)
	check(app.voice.voices.is_empty(),"silence")
	app.enter(36)
	app.room.team=[[2,36,[0,0,0],[0,1.6,0,-.45,1.1,-.4,.45,1.1,-.4,0],false,false,0,0,[],0,1]]
	app._physics_process(.3)
	check(app.crew.actors[2].coop and app.crew.actors[2].root.position.z>2,"garage sight line")
	app.room.team[0][10]=2
	app._physics_process(.02)
	check(not app.crew.actors[2].coop,"car livery follows mode")
	app.room.leave()
	app._physics_process(.016)
	check(app.crew.actors.is_empty(),"avatars removed")
	app.go("break")
	choose(app.menu_list().size()-1)
	check(app.panel=="comfort" and app.menu_list().size()==11 and app.setting("wrist_map"),"comfort in city")
	for i in 4: choose(i)
	check(is_equal_approx(app.snap_angle(),PI/4) and not app.world.lantern.shadow_enabled,"angle and shadows")
	var other=preload("res://scripts/journal.gd").new(path)
	check(other.data.get("gentle_drive")==true and other.data.get("quiet_effects")==true,"saved comfort")
	choose(app.menu_list().size()-1)
	check(app.panel=="break","back to pause")
	app.city.speed=9.
	app.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(app.blocked and app.city.speed==0 and not app.voice.live,"focus brake")
	app.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(not app.blocked,"resume")
	app.enter(-1)
	choose(16)
	check(app.panel=="comfort" and not app.world.lantern.shadow_enabled,"hub comfort")
	app.stamp=15.
	app._physics_process(.01)
	check(not app.world.shadow.visible,"gentle effects")
	app.queue_free()
	await create_timer(.2).timeout
	await process_frame
	for ext in ["",".bak",".cfg"]:
		if FileAccess.file_exists(path+ext): DirAccess.remove_absolute(path+ext)
	print("Session ",passed,"/",passed+failed)
	quit(1 if failed else 0)
