extends SceneTree
# Render the same synthetic stations on either branch. No network, sound or headset.
func _initialize(): call_deferred("run")

func run():
	var crew=preload("res://scripts/crew.gd").new()
	crew.ink=preload("res://scripts/archipelago.gd").new()
	crew.voice=preload("res://scripts/voice.gd").new()
	root.add_child(crew)
	var cam=Camera3D.new()
	root.add_child(cam)
	cam.fov=65.
	cam.position=Vector3(0,1.15,0)
	var key=DirectionalLight3D.new()
	root.add_child(key)
	key.rotation_degrees=Vector3(-36,-31,0)
	var room=preload("res://scripts/room.gd").new()
	room.guest=30
	var outfits:="outfits" in OS.get_cmdline_user_args()
	for count in [1,5,29]:
		room.team.clear()
		for i in count:
			var tier=0 if count<6 else int(i/6)
			var dist=2.7 if count==1 else 4.7+tier*2.35
			var x=0. if count==1 else (i%6-2.5)*dist*.318
			var y=0. if count<6 else (tier-2)*.185*dist
			room.team.append([i+1,-1,[x,y,-dist],[0,1.58,0,-.55,.59,-.13,.53,.74,-.32,PI],false,false,0,0,[],0,0,0,0])
			if outfits:
				room.team.back()[11]=preload("res://scripts/atelier.gd").pack([1+i%20,1+i%16,1+i%5,1+i%5,1+i%5,1+i%5,1+i%7,5+i%3])
		var samples:=[]
		var prev=0
		for j in 86:
			for i in count:
				room.team[i][3][4]=.64+.21*sin(j*.1+float(i))
			crew.update(room,-1,Vector3.ZERO,1./72.)
			await process_frame
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			if j>=22: samples.append(now-prev)
			prev=now
		samples.sort()
		print("actors=",count," draw=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			" primitives=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			" frame_ms median=",samples[32]*.001," p95=",samples[60]*.001)
	crew.voice.free()
	crew.ink.free()
	crew.queue_free()
	cam.queue_free()
	key.queue_free()
	await process_frame
	quit()
