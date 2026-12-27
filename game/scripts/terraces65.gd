extends RefCounted
# Opaque architectural kits, rebuilt only when crossing a block boundary.
# Local to the 5 x 5 storefront pool. Nothing here participates in movement.
const INK="182136"
const COPPER="ac603e"
const GOLD="ffbd6a"
const IVORY="f7deb2"
const STEEL="405070"
const TEAL="37eed1"
const RED="ff5460"
var pools:=[]
var count:=[0,0,0,0]
const AXES=[Vector2i(0,1),Vector2i(1,0),Vector2i(0,-1),Vector2i(-1,0)]
const CAPACITY=[24,24,24,36] # near 3 x 3 has 24 sides, outer ring 36
var spins:=[]
var reduced:=false
var elapsed:=0.
var slow:=0.
var healthy:=0.

# Sustained missed 72 Hz budgets shorten only the decorative ring. Restore
# slowly to avoid alternating detail on consecutive streets. Skip pauses.
func frame(dt:float,c):
	if dt<=0. or dt>.25: return
	elapsed+=dt
	if dt>.016: slow+=dt
	if elapsed<1.5: return
	var ratio:=slow/elapsed
	healthy=healthy+elapsed if ratio<.035 else 0.
	elapsed=0.
	slow=0.
	if not reduced and ratio>.22: reduced=true
	elif reduced and healthy>=12.: reduced=false
	else: return
	healthy=0.
	update(c,c.center)

static var templates:=[]
static var finish:StandardMaterial3D

static func template(ink,k:int):
	var g=Node3D.new()
	var bar=func(x,y,z,a,b,c,hue,roll=0.,pitch=0.):
		var part=ink.shape(g,Vector3(x,y,z),Vector3(a,b,c),hue)
		part.basis=Basis.from_euler(Vector3(pitch,0,roll)).scaled_local(Vector3(a,b,c))
	# In the outer ring retain a silhouette, light and lintel. The
	# individual rails and canvas folds reappear on the next block.
	if k==3:
		bar.call(-1.844,3.015,2.768,.105,.093,1.395,INK)
		bar.call(-1.844,2.531,3.37,.266,.52,.269,IVORY)
		bar.call(0,2.83,2.441,3.91,.132,.702,INK)
		bar.call(0,2.84,2.806,3.921,.071,.044,COPPER)
	else:
		# A wall lantern occupies a corner over the sidewalk, never a doorway.
		bar.call(-1.844,3.015,2.768,.105,.093,1.395,INK)
		bar.call(-1.844,3.293,2.423,.081,.099,.939,INK,0,.78)
		bar.call(-1.844,2.878,3.37,.105,.32,.11,COPPER)
		bar.call(-1.844,2.716,3.37,.43,.075,.433,INK)
		bar.call(-1.844,2.491,3.37,.266,.39,.269,IVORY)
		bar.call(-1.844,2.263,3.37,.354,.065,.351,INK)
		for s in [-1,1]:
			bar.call(-1.844+s*.134,2.493,3.52,.033,.429,.027,COPPER)
		match k:
			0: # iron balustrades, corner brackets and limestone lips
				bar.call(0,3.05,2.38,3.62,.147,.76,INK)
				bar.call(0,3.11,2.763,3.71,.072,.077,IVORY)
				bar.call(0,3.86,2.69,3.55,.069,.076,COPPER)
				bar.call(0,3.46,2.69,3.52,.057,.058,INK)
				for j in 9:
					bar.call((j-4)*.43,3.48,2.69,.041,.753,.044,INK)
				for s in [-1,1]:
					bar.call(s*1.72,3.86,2.39,.075,.069,.59,COPPER)
					bar.call(s*1.46,2.77,2.4,.11,.73,.106,STEEL,0,.81)
					bar.call(s*1.71,3.929,2.69,.093,.092,.093,GOLD)
			1: # folded canvas canopies with hanging scallops
				for j in 9:
					var cloth=IVORY if j%2 else "993749"
					bar.call((j-4)*.465,2.625,2.595,.462,.072,1.116,cloth,0,.319)
					bar.call((j-4)*.465,2.403,3.108,.462,.136,.07,cloth)
				for s in [-1,1]:
					bar.call(1.95*s,2.36,2.56,.055,.057,1.023,COPPER,0,-.196)
			2: # fins, signage and suspended light strips
				for s in [-1,1]:
					bar.call(1.841*s,3.9,2.272,.191,2.854,.277,INK)
					bar.call(1.841*s,3.87,2.419,.061,2.813,.045,TEAL)
					bar.call(1.46*s,2.55,2.49,.117,.086,.937,STEEL)
				for j in 3:
					bar.call(0,3.13+j*.129,2.183,3.631,.065,.132,STEEL if j!=1 else IVORY)
				bar.call(-1.59,4.35,2.69,.169,1.717,.96,INK)
				for j in 4:
					bar.call(-1.59,3.803+j*.361,2.69,.19,.133,.613,RED if j==0 else GOLD,0,-.35)
	# Flat unlit colour requires position and colour only. Weld shared
	# corners of each box (8 vertices instead of 24 with hard normals).
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var box=g.get_child(0).mesh.surface_get_arrays(0)
	var xyz:PackedVector3Array=box[Mesh.ARRAY_VERTEX]
	var indices:PackedInt32Array=box[Mesh.ARRAY_INDEX]
	for child in g.get_children():
		st.set_color(child.material_override.albedo_color)
		for index in indices: st.add_vertex(child.transform*xyz[index])
	st.index()
	var mesh=st.commit()
	g.free()
	return mesh

func build(w):
	for i in 4: spins.append(Basis(Vector3.UP,i*PI*.5))
	if not finish:
		finish=StandardMaterial3D.new()
		finish.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		finish.vertex_color_use_as_albedo=true
		finish.vertex_color_is_srgb=true
		for k in 4: templates.append(template(w.ink,k))
	for k in 4:
		var node=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=templates[k]
		mm.instance_count=CAPACITY[k]
		mm.visible_instance_count=0
		node.multimesh=mm
		node.name="Terrace"+str(k)
		node.material_override=finish
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(node)
		pools.append(mm)

func update(c,at:Vector2i):
	count.fill(0)
	var r=1 if reduced else 2
	for x in range(at.x-r,at.x+r+1):
		for z in range(at.y-r,at.y+r+1):
			if not c.parcel(x,z) or (c.expanded and (c.landmarks.has(Vector2i(x,z)) or c.squares.has(Vector2i(x,z)))): continue
			var p=Vector3(x*12+6,0,z*12+6)
			var id=c.district(p)
			var pick=posmod(x*52189+z*7349+x*z*37,997)
			var floors=c.storeys(id,pick)
			var k=1 if floors==0 or (id in [2,6,7] and pick%3==0) else (2 if id in [1,3,4,8] or pick%4==0 else 0)
			# From the entire current cell, each opposite wall faces away.
			# Keep both long sides if the observer can cross their planes.
			var dx=x-at.x
			var dz=z-at.y
			if maxi(absi(dx),absi(dz))==2: k=3
			for i in 4:
				if dx*AXES[i].x+dz*AXES[i].y>0: continue
				pools[k].set_instance_transform(count[k],Transform3D(spins[i],p))
				count[k]+=1
	for k in 4:
		pools[k].visible_instance_count=count[k]
		pools[k].custom_aabb=AABB(Vector3(at.x*12-24,2.,at.y*12-24),Vector3(60,4.,60))
