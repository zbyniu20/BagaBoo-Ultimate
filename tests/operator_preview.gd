extends SceneTree
# Actual multiplayer meshes, material and IK, in a controlled turntable setup.
func _initialize(): call_deferred("run")

func run():
	var crew=preload("res://scripts/crew.gd").new()
	crew.ink=preload("res://scripts/archipelago.gd").new()
	crew.voice=preload("res://scripts/voice.gd").new()
	root.add_child(crew)
	var cam=Camera3D.new()
	root.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.position=Vector3(0,1.016,4)
	cam.size=2.14
	cam.environment=Environment.new()
	var env=cam.environment
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("2d4356")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("e2e8ff")
	env.ambient_light_energy=.61
	for params in [[-37,-36,"ffddbf",1.17],[-31,133,"ffd19b",2.05],[-8,-115,"8ccfff",1.28]]:
		var light=DirectionalLight3D.new()
		cam.add_child(light)
		light.rotation_degrees=Vector3(params[0],params[1],0)
		light.light_color=Color(params[2])
		light.light_energy=params[3]
	var bg=MeshInstance3D.new()
	bg.mesh=QuadMesh.new()
	bg.mesh.size=Vector2(3.21,2.14)
	cam.add_child(bg)
	bg.position.z=-6
	var gradient=ShaderMaterial.new()
	gradient.shader=Shader.new()
	gradient.shader.code="""
shader_type spatial;
render_mode unshaded;
void fragment() {
	vec2 p=UV-vec2(.48,.46);
	float falloff=exp(-dot(p,p)*5.);
	ALBEDO=mix(vec3(.045,.085,.14), vec3(.33,.46,.54),falloff);
}"""
	bg.material_override=gradient
	var room=preload("res://scripts/room.gd").new()
	room.guest=2
	var pose:=[0,1.58,0,-.565,.362,-.115,.565,.362,-.115,0.]
	room.team=[[5,-1,[0,0,0],pose,false,false,0,0,[],0,0,0,0]]
	crew.update(room,-1,cam.position,.02)
	var a=crew.actors[5]
	a.tag.hide()
	var b=a.root.duplicate(0)
	crew.add_child(b)
	a.root.rotation.y=PI+.41
	a.root.position.x=-.744
	b.rotation.y=-.46
	b.scale=Vector3.ONE*.806
	b.position=Vector3(.899,.194,0)
	root.msaa_3d=Viewport.MSAA_4X
	for f in 3:
		await process_frame
		await RenderingServer.frame_post_draw
	var dest=OS.get_cmdline_user_args()[0]
	var result=root.get_texture().get_image().save_png(dest)
	crew.voice.free()
	crew.ink.free()
	crew.queue_free()
	cam.queue_free()
	await process_frame
	quit(0 if result==OK else 1)
