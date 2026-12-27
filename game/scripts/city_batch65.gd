extends RefCounted
# Six logical building layers share one opaque draw. Only live boxes are
# submitted. Slot addresses are stable even when a building leaves the grid.
var mesh:=MultiMesh.new()
var rows:=PackedInt32Array()
var keys:=PackedInt32Array()
var poses:Array[Transform3D]=[]
var styles:=PackedColorArray()
var count:=0
const EMPTY=Transform3D(Basis.IDENTITY,Vector3(0,-100,0))

func _init(parent,mat:Material,capacity:int,bounds:AABB):
	rows.resize(capacity)
	rows.fill(-1)
	keys.resize(capacity)
	poses.resize(capacity)
	styles.resize(capacity)
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	mesh.use_custom_data=true
	mesh.mesh=BoxMesh.new()
	mesh.instance_count=capacity
	mesh.visible_instance_count=0
	mesh.custom_aabb=bounds
	var node=MultiMeshInstance3D.new()
	node.name="CityBlocks65"
	node.multimesh=mesh
	node.material_override=mat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)

func write(key:int,pose:Transform3D,style:Color):
	var row:=rows[key]
	if row<0:
		row=count
		count+=1
		rows[key]=row
		keys[row]=key
	poses[key]=pose
	styles[key]=style
	mesh.set_instance_transform(row,pose)
	mesh.set_instance_custom_data(row,style)

func erase(key:int):
	var row:=rows[key]
	if row<0: return
	count-=1
	if row!=count:
		# Fill the gap from our CPU cache, never read back the GPU buffer.
		var last:=keys[count]
		keys[row]=last
		rows[last]=row
		mesh.set_instance_transform(row,poses[last])
		mesh.set_instance_custom_data(row,styles[last])
	rows[key]=-1

class Layer:
	var batch
	var offset:int
	var custom_aabb:AABB
	func _init(owner_batch,first:int):
		batch=owner_batch
		offset=first
		custom_aabb=batch.mesh.custom_aabb
	func get_instance_transform(i:int)->Transform3D:
		return EMPTY if batch.rows[offset+i]<0 else batch.poses[offset+i]
	func clear(i:int):
		batch.erase(offset+i)
	func place(i:int,pose:Transform3D,style:Color):
		batch.write(offset+i,pose,style)
