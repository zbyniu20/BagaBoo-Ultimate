extends RefCounted
# Sliding 5 x 5 grid. Each live row is ten beams on a facing wall.
# Keep matching rows in place and fill holes with incoming walls.
const WIDTH=5
const RAD=2
const PARTS=20
const DARK=Color("202439")
const PALE=Color("ffe3a2")
const HIDDEN=Transform3D(Basis.IDENTITY,Vector3(0,-100,0))
var mm:=MultiMesh.new()
var index:=0
var writes:=0
var occupied:Array[Vector3i]=[]
const PER_FACE=PARTS/2

func build(w):
	var group=MultiMeshInstance3D.new()
	group.name="Shopfronts"
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.mesh=BoxMesh.new()
	mm.instance_count=WIDTH*WIDTH*PARTS
	for i in mm.instance_count: mm.set_instance_transform(i,HIDDEN)
	mm.visible_instance_count=0
	group.multimesh=mm
	var finish=StandardMaterial3D.new()
	finish.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	finish.vertex_color_use_as_albedo=true
	group.material_override=finish
	group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(group)

func beam(p:Vector3,size:Vector3,tone:Color,roll:=0.):
	mm.set_instance_transform(index,Transform3D(Basis(Vector3.BACK,roll).scaled_local(size),p))
	mm.set_instance_color(index,tone)
	index+=1

func update(c,next:Vector2i):
	writes=0
	var needed:={}
	for x in range(next.x-RAD,next.x+RAD+1):
		for z in range(next.y-RAD,next.y+RAD+1):
			if absi(x-c.center.x)>RAD or absi(z-c.center.y)>RAD: writes+=1
			var lot=Vector2i(x,z)
			if not c.parcel(x,z) or (c.expanded and (c.squares.has(lot) or c.landmarks.has(lot))): continue
			if z<=next.y: needed[Vector3i(x,1,z)]=true
			if z>=next.y: needed[Vector3i(x,-1,z)]=true
	var total=needed.size()
	var previous=occupied.size()
	occupied.resize(total)
	var gaps:PackedInt32Array=[]
	for i in total:
		if i<previous and needed.erase(occupied[i]): continue
		gaps.append(i)
	var slot=0
	for key in needed:
		var row=gaps[slot]
		occupied[row]=key
		index=row*PER_FACE
		face(c,key.x,key.z,key.y)
		assert(index==(row+1)*PER_FACE)
		slot+=1
	for i in range(total*PER_FACE,previous*PER_FACE): mm.set_instance_transform(i,HIDDEN)
	mm.visible_instance_count=total*PER_FACE
	mm.custom_aabb=AABB(Vector3(next.x*12-24,-.1,next.y*12-24),Vector3(60,3.3,60))

func face(c,x:int,z:int,s:int):
	var p=Vector3(x*12+6,0,z*12+6)
	var district=c.district(p)
	var pick=posmod(x*52189+z*7349+x*z*37,997)
	var tint=Color(c.TINT[district])
	var accent=tint.lerp(PALE,.36 if pick%2 else .06)
	var door=p+Vector3(0,0,s*2.15)
	beam(door+Vector3(0,2.52,s*.26),Vector3(4.29,.19,.62),tint.darkened(.53))
	beam(door+Vector3(0,2.43,s*.585),Vector3(4.32,.042,.054),accent)
	for h in [-1,1]:
		var post=door+Vector3(1.946*h,0,0)
		beam(post+Vector3.UP*1.22,Vector3(.171,2.44,.125),DARK)
		beam(post+Vector3(0,1.52,s*.079),Vector3(.054,1.68,.04),accent)
		beam(door+Vector3(1.39*h,.265,0),Vector3(1.13,.14,.149),tint.darkened(.35))
	var sign=door+Vector3(1.47 if pick%2==0 else -1.47,2.72,s*.623)
	beam(sign,Vector3(.406,.406,.092),DARK,PI/4.)
	beam(sign+Vector3(0,0,s*.055),Vector3(.24,.24,.039),PALE if pick%3 else tint,PI/4.+district*PI/6.)
