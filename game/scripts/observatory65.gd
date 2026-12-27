extends RefCounted
# Opaque moon and static fixtures. The route and its collision solids are unchanged.
const PALETTE=["acd9ff","f2dfa0","ffc688","cdf1ff","ffd6c9","ffde9a"]
const LAMP=preload("res://scripts/lanterns.gd")
static var sphere:SphereMesh
static var finish:={}
static func moon(w,region:int):
	if not sphere:
		sphere=SphereMesh.new()
		sphere.radial_segments=20
		sphere.rings=8
	if not finish.has(region):
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://scripts/luna65.gdshader")
		mat.set_shader_parameter("tint",Color(PALETTE[posmod(region,6)]))
		mat.set_shader_parameter("stone",preload("res://assets/fibres64.png"))
		finish[region]=mat
	var disk=MeshInstance3D.new()
	disk.name="Moon65"
	disk.mesh=sphere
	disk.material_override=finish[region]
	disk.position=Vector3(9,9,-35)
	disk.scale=Vector3.ONE*7.7
	disk.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(disk)

static func bridge(w,world:int,mid:Vector3,d:Vector3,side:Vector3,index:int):
	var accent=LAMP.COLOURS[world]
	var ang=atan2(-d.x,-d.z)
	var rot=Vector3(0,ang,0)
	# Inlays are confined to the edges of existing spans. The centre stays
	# unmarked so a chase or return journey works in either direction.
	for s in [-1,1]:
		var edge=mid+side*(s*1.153)
		w.block(edge,Vector3(.034,.009,3.717),"b57348","box",rot)
		var p=edge+d*(1.34*s)
		w.block(p,Vector3(.113,.012,.327),accent,"box",rot)
		var crown=mid+side*(s*1.35)+Vector3.UP*1.04
		w.block(crown+Vector3.UP*.082,Vector3(.207,.032,.207),"293849","box",rot)
		match world:
			0,3:
				w.block(crown+Vector3.UP*.13,Vector3(.094,.068,.094),"b57348","box",rot)
			1,4:
				for j in [-1,1]:
					w.block(crown+Vector3.UP*.134+side*.048*j,Vector3(.043,.134,.081),"b57348","box",Vector3(0,ang,j*.618))
			2,5:
				w.block(crown+Vector3.UP*.144,Vector3(.096,.096,.096),accent,"box",Vector3(0,ang+index*.311,.785))
