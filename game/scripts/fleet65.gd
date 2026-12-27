extends RefCounted
const LIBRARY=preload("res://assets/fleet65.glb")
const IDS=[0,1,2,3,4,5,8,9]
static var shells:={}
static var finishes:={}

static func mount(car:Node3D,id:int,paint:String):
	if shells.is_empty():
		var pack=LIBRARY.instantiate()
		for n in pack.get_children():
			if n is MeshInstance3D: shells[str(n.name).to_int()]=n.mesh
		pack.free()
	if not finishes.has(paint):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://scripts/lacquer65.gdshader")
		mat.set_shader_parameter("paint",Color(paint))
		finishes[paint]=mat
	var body=MeshInstance3D.new()
	body.name="Coachwork"
	body.mesh=shells[id]
	body.material_override=finishes[paint]
	body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	car.add_child(body)
