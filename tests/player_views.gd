extends SceneTree
# Static review of a regular player, from the multiplayer renderer in the package.
# Synthetic tracking pose. Only the nameplate is hidden for the sheet.
func _initialize(): call_deferred("run")

func run():
	var folder=OS.get_cmdline_user_args()[0]
	var world:=Node3D.new()
	root.add_child(world)
	var eye:=Camera3D.new()
	world.add_child(eye)
	eye.projection=Camera3D.PROJECTION_ORTHOGONAL
	eye.size=2.24
	eye.position=Vector3(0,0,4)
	eye.environment=Environment.new()
	var env=eye.environment
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("657683")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("eff6ff")
	env.ambient_light_energy=.75
	for i in 2:
		var lamp:=DirectionalLight3D.new()
		world.add_child(lamp)
		lamp.rotation_degrees=Vector3(-32 if not i else -18,-38 if not i else 147,0)
		lamp.light_color=Color("ffeadd" if not i else "a4e7ff")
		lamp.light_energy=.94 if not i else 1.48
	var ink=preload("res://scripts/archipelago.gd").new()
	var voice=preload("res://scripts/voice.gd").new()
	var crew=preload("res://scripts/crew.gd").new()
	var room=preload("res://scripts/room.gd").new()
	crew.ink=ink
	crew.voice=voice
	world.add_child(crew)
	room.guest=2
	var pose:=[0,1.58,0,-.415,1.12,-.46,.415,1.12,-.46,0.]
	for variant in ["rest5","player5","rest1","rest6"]:
		var id:=int(variant.right(1))
		var rest:bool=variant.begins_with("rest")
		if rest: pose=[0,1.58,0,-.565,.32,-.075,.565,.32,-.075,0.]
		else: pose=[0,1.58,0,-.415,1.12,-.46,.415,1.12,-.46,0.]
		eye.size=3.98 if rest else 2.78
		room.team=[[id,-1,[0,0,0],pose,false,false,0,0,[],0,0,0,0]]
		crew.update(room,-1,Vector3(0,0,4),.02)
		var a=crew.actors[id]
		a.tag.hide()
		for i in 4:
			var view:=Node3D.new()
			world.add_child(view)
			var model=a.root.duplicate(0) if i else a.root
			if i: view.add_child(model)
			else: model.reparent(view,false)
			model.position=Vector3(0,-1.018 if rest else -1.365,0)
			view.position=Vector3((i%2-.5)*eye.size*(.48 if rest else .65),(.5-i/2)*eye.size*.5,0)
			view.rotation.y=[PI,PI-.72,PI*.5,0.][i]
		root.msaa_3d=Viewport.MSAA_4X
		await process_frame
		await RenderingServer.frame_post_draw
		if root.get_texture().get_image().save_png(folder+variant+".png")!=OK: quit(1)
		crew.actors.clear()
		for c in world.get_children():
			if c!=eye and c!=crew and not c is DirectionalLight3D: c.queue_free()
		await process_frame
	ink.free()
	voice.free()
	world.queue_free()
	await process_frame
	quit()
