extends RefCounted
# Small shared mesh library. No imported scene stays in the live scene tree.
const Pack=preload("res://assets/props64.glb")
static var meshes:={}
static var finish:ShaderMaterial
const ARCADE=["Chronos","Bell","Compass","Parcel","Valve","Masque","Spool","Pear","Coil","Lantern","Reel","Pipes","Sand","Rosette","Codex","Horn"]
const TOKENS=["Coil","Pear","Rosette","Codex","Masque","Chronos","Diver","Reel"]
static func prepare():
	if finish: return
	var library=Pack.instantiate()
	for child in library.get_children():
		if child is MeshInstance3D: meshes[String(child.name)]=child.mesh
	library.free()
	finish=ShaderMaterial.new()
	finish.shader=preload("res://scripts/porcelain64.gdshader")

static func show_piece(parent:Node3D,key:String,pos:Vector3,size:float,heading:=0.,roll:=0.,end:=21.):
	prepare()
	var ob=MeshInstance3D.new()
	ob.name="Enamel"+key
	ob.mesh=meshes[key]
	ob.material_override=finish
	ob.visibility_range_end=end
	ob.visibility_range_end_margin=1.25
	ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(ob)
	ob.position=pos
	ob.rotation=Vector3(0,heading,roll)
	ob.scale=Vector3.ONE*size
	return ob

# One draw per motif. Local coordinates, also for streamed island roots.
static func repeat(parent:Node3D,key:String,poses:Array,end:=23.):
	if poses.is_empty(): return
	prepare()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=meshes[key]
	mm.instance_count=poses.size()
	for i in poses.size(): mm.set_instance_transform(i,poses[i])
	var ob=MultiMeshInstance3D.new()
	ob.multimesh=mm
	ob.material_override=finish
	ob.visibility_range_end=end
	ob.visibility_range_end_margin=1.
	ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(ob)
	return ob

static func place(p:Vector3,size:float,angle:=0.,roll:=0.):
	return Transform3D(Basis.from_euler(Vector3(0,angle,roll)).scaled_local(Vector3.ONE*size),p)
