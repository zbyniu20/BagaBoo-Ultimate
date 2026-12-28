extends Node3D
const Rules = preload("res://scripts/duet.gd")
const BRASS := "ffb844"
const DARK := "293058"
const MINT := "37eed1"
const CORAL := "ff6162"
const TEAL := "11687c"
const WOOD := "b76545"
const CREAM := "fff0cf"

var paints := {}
var geometry := {}
var bridge: Array[Node3D] = []
var beats: Array[Node3D] = []
var pads: Array[Node3D] = []
var bell: Node3D
var keeper: Node3D
var pulse: Node3D

func paint(hex: String) -> StandardMaterial3D:
	if not paints.has(hex):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(hex)
		mat.roughness = .86
		if hex in [BRASS,"cc823b","c57947","ffbf57"]:
			mat.metallic=.55
			mat.roughness=.38
		elif hex in ["32557c","20747b","244539"]:
			mat.metallic=.16
			mat.roughness=.49
		if hex in [MINT, CORAL, "fff6ac","72bdff","fb90c4","ffbf57","ce9bff"]:
			mat.emission_enabled = true
			mat.emission = Color(hex)
			mat.emission_energy_multiplier = 0.5
		paints[hex] = mat
	return paints[hex]

func shape(parent: Node3D, at: Vector3, size: Vector3, hex: String, kind := "box") -> MeshInstance3D:
	var part := MeshInstance3D.new()
	if geometry.has(kind):
		part.mesh=geometry[kind]
	elif kind == "box":
		part.mesh = BoxMesh.new()
	elif kind == "gem":
		var gem := SphereMesh.new()
		gem.radial_segments = 8
		gem.rings = 4
		part.mesh = gem
	else:
		var drum := CylinderMesh.new()
		drum.radial_segments = 10
		drum.rings = 0
		drum.height = 1.0
		drum.top_radius = 0.02 if kind == "roof" else 0.5
		part.mesh = drum
	geometry[kind]=part.mesh
	part.material_override = paint(hex)
	parent.add_child(part)
	part.position = at
	part.scale = size
	if size.length_squared()<.039:
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return part

func hand(parent: Node3D, side: float, color: String) -> Node3D:
	var palm := Node3D.new()
	parent.add_child(palm)
	shape(palm, Vector3.ZERO, Vector3(.144,.099,.156), color, "gem")
	for i in range(-1,2):
		shape(palm,Vector3(.044*i,0,-.083),Vector3(.047,.06,.113-.018*abs(i)),color,"gem")
	shape(palm,Vector3(-.068*side,.004,-.027),Vector3(.061,.067,.088),color,"gem")
	shape(palm,Vector3(0,0,.055),Vector3(.14,.04,.113),BRASS,"pole").rotation.x = PI/2
	shape(palm,Vector3(0,.041,.013),Vector3(.106,.022,.09),TEAL,"gem")
	for k in 3: shape(palm,Vector3(.035*(k-1),.052,.014),Vector3(.009,.009,.05),MINT)
	for s in [-1,1]:
		shape(palm,Vector3(.063*s,.022,.059),Vector3(.021,.022,.027),"ce9955","gem")
	shape(palm,Vector3(0,.02,.093),Vector3(.128,.067,.039),"302437","pole").rotation.x=PI/2
	# The cuff is one cached mesh. Keep all original fingertip indices for flex().
	var cuff=Node3D.new()
	palm.add_child(cuff)
	for z in [.038,.074]:
		shape(cuff,Vector3(0,0,z),Vector3(.149,.006,.118),"815333","pole").rotation.x=PI/2
	for s in [-1,1]:
		shape(cuff,Vector3(.058*s,.031,.05),Vector3(.016,.017,.05),"cf8a4b")
		for i in 3: shape(cuff,Vector3(.056*s,.042,.034+.016*i),Vector3(.006,.006,.007),CREAM,"gem")
		shape(cuff,Vector3(.044*s,-.038,-.012),Vector3(.036,.024,.062),"613f40","gem")
	# Raised leather seams and a brass compass bezel share one surface.
	for s in [-1,1]:
		shape(cuff,Vector3(.048*s,.044,.008),Vector3(.006,.009,.067),"ffcc7c").rotation.y=-s*.12
		for j in 4:
			shape(cuff,Vector3(.025*s,.048,.045+j*.01),Vector3(.033,.007,.004),"be8256").rotation.y=-s*.42
	combine(cuff,"operator-cuff64")
	return palm

func flex(palm: Node3D,strength: float,index_curl:=-1.):
	var t:=clampf(strength,0,1)
	for i in range(1,4):
		t=clampf(index_curl if i==1 and index_curl>=0 else strength,0.,1.)
		var finger: Node3D=palm.get_child(i)
		finger.rotation.x=-1.38*t
		finger.position.y=-.048*t
		finger.position.z=-.083+.033*t
	palm.get_child(4).position.y=.004-.054*t

func _ready() -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var colors := ProceduralSkyMaterial.new()
	colors.sky_top_color = Color("316fc8")
	colors.sky_horizon_color = Color("ffdab2")
	colors.ground_horizon_color = Color("ffdab2")
	colors.ground_bottom_color = Color("818ed4")
	sky.sky_material = colors
	# Matte finish throughout the islands. Keep the visible sky texture intact.
	sky.radiance_size=Sky.RADIANCE_SIZE_64
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("e5edff")
	env.ambient_light_energy = 0.65
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-34,0)
	sun.light_energy = 1.12
	add_child(sun)
	shape(self, Vector3(8,5,-25),Vector3.ONE*5,"fff6ac","gem")
	for i in 16:
		var angle := TAU*i/16
		var point := Vector3(sin(angle)*16, -5+sin(i*4.4)*1.6, cos(angle)*16-3)
		shape(self,point,Vector3(11,4,9),"685985","gem")
		if i % 3 != 0:
			tower(point + Vector3(0,4.0,0), i)
	for i in 2:
		var z := 0.0 if i == 0 else -8.1
		shape(self,Vector3(0,-.62,z),Vector3(4.5,1.08,6),DARK)
		for j in 17:
			shape(self,Vector3(0,-.05,z+2.8-j*.35),Vector3(4.58,.1,.343),"633d43" if j%2 else "78494a")
		for side in [-1,1]:
			shape(self,Vector3(side*2.15,.045,z),Vector3(.13,.12,6),BRASS)
			for k in [-2,0,2]:
				shape(self,Vector3(side*2.15,.55,z+k),Vector3(.23,1.3,.23),TEAL,"pole")
				shape(self,Vector3(side*2.15,1.25,z+k),Vector3(.27,.085,.27),BRASS,"gem")
			shape(self,Vector3(side*.49,1.04,z),Vector3(.047,.054,6),MINT)
			for k in [-2.7,2.7]:
				shape(self,Vector3(side*.49,.51,z+k),Vector3(.065,1.02,.065),DARK)
	for i in 7:
		var plank := Node3D.new()
		add_child(plank)
		plank.position.z = -3.15 - i*.30
		shape(plank,Vector3(0,-.075,0),Vector3(1.63,.15,.297),TEAL)
		for side in [-1,1]:
			shape(plank,Vector3(side*.49,1.04,0),Vector3(.063,.075,.30),MINT)
			shape(plank,Vector3(side*.763,.018,0),Vector3(.065,.04,.28),BRASS)
		plank.visible = false
		bridge.append(plank)
	for point in [Rules.LEFT, Rules.RIGHT]:
		shape(self, point - Vector3.UP*.54, Vector3(.135,1,.135),DARK,"pole")
		shape(self, point, Vector3(.40,.09,.40),BRASS,"pole")
		pads.append(shape(self,point+Vector3.UP*.063,Vector3(.33,.054,.33),CORAL,"pole"))
	for i in 4:
		beats.append(shape(self,Vector3((i-1.5)*.24,1.63,-3.18),Vector3.ONE*.138,CREAM,"gem"))
	for side in [-1,1]:
		shape(self,Vector3(side*1.65,2.45,-6.8),Vector3(.44,4.95,.44),TEAL,"pole")
		shape(self,Vector3(side*1.65,4.76,-6.8),Vector3(.61,.26,.61),BRASS,"pole")
		shape(self,Vector3(side*1.65,5.4,-6.8),Vector3(.90,1.1,.90),CORAL,"roof")
	shape(self,Vector3(0,4.79,-6.8),Vector3(3.28,.25,.32),DARK)
	bell = Node3D.new()
	add_child(bell)
	bell.position = Vector3(0,4.7,-6.8)
	for layer in [[.15,.23,.26],[.46,.65,.49],[.89,1.0,.38],[1.16,1.28,.21]]:
		shape(bell,Vector3(0,-layer[0],0),Vector3(layer[1],layer[2],layer[1]),BRASS,"pole")
	shape(bell,Vector3(0,-1.34,0),Vector3.ONE*.36,CORAL,"gem")
	keeper = preload("res://assets/keeper.glb").instantiate()
	add_child(keeper)
	keeper.position = Vector3(0,1.26,-9.6)
	keeper.scale = Vector3.ONE*1.23
	pulse = hand(self,-1,MINT)
	pulse.position = Rules.LEFT + Vector3.UP*.15
	pulse.hide()
	# Bell pavilion and nautical pennants outside the two tutorial platforms.
	for s in [-1,1]:
		shape(self,Vector3(s*1.17,4.17,-6.8),Vector3(.153,1.42,.156),WOOD).rotation.z=-.76*s
		for i in 9:
			var x=s*(2.09+.49*i)
			var y=4.26-.54*sin(.422*i)
			shape(self,Vector3(x,y,-7.42),Vector3(.54,.048,.048),WOOD).rotation.z=-.46*s*cos(.422*i)
			shape(self,Vector3(x,y-.23,-7.42),Vector3(.411,.461,.076),[TEAL,CREAM,CORAL][i%3],"roof").rotation.z=PI
		for z in [0,-8.1]:
			for j in 4:
				shape(self,Vector3(s*1.84,.01,z+1.66-j*1.14),Vector3(.096,.019,.36),CREAM).rotation.y=.63*s
	# Dark inlaid walkways and suspended lamps, all static and instanced.
	for side in [-1,1]:
		for z in [0.,-8.1]:
			for offset in [.84,1.56]:
				shape(self,Vector3(side*offset,.004,z),Vector3(.055,.007,5.97),BRASS)
			for k in [-2,0,2]:
				for h in [.16,1.12]:
					shape(self,Vector3(side*2.15,h,z+k),Vector3(.29,.08,.29),BRASS,"pole")
				shape(self,Vector3(side*2.15,1.26,z+k),Vector3(.21,.32,.21),CREAM,"pole")
				shape(self,Vector3(side*2.15,1.48,z+k),Vector3(.4,.25,.4),DARK,"roof")
			for k in 8:
				var pos=Vector3(side*1.2,.009,z+2.42-.69*k)
				shape(self,pos,Vector3(.12,.009,.12),BRASS).rotation.y=PI/4
				shape(self,pos+Vector3.UP*.01,Vector3(.056,.009,.056),TEAL).rotation.y=PI/4
		for h in [.25,.42,3.54,4.52]:
			shape(self,Vector3(side*1.65,h,-6.8),Vector3(.59,.13,.59),BRASS,"pole")
	batch_tower()
	var library=preload("res://scripts/props64.gd")
	var lights=[]
	for s in [-1,1]:
		for z in [-6.31,-8.66]:
			lights.append(library.place(Vector3(2.53*s,3.55,z),.89))
	library.repeat(self,"Lantern",lights)
	library.show_piece(self,"Compass",Vector3(0,4.98,-6.59),.85)

# Group repeated static pieces while keeping pads, beat indicators and moving
# scenery as independent objects. Use their original materials, including glow.
func batch_tower():
	var groups:={}
	for node in get_children():
		if not node is MeshInstance3D or node in pads or node in beats or node==keeper: continue
		var key:=[node.mesh,node.material_override]
		if not groups.has(key): groups[key]=[]
		groups[key].append(node)
	for key in groups:
		var pieces:Array=groups[key]
		if pieces.size()<3: continue
		var multi:=MultiMesh.new()
		multi.transform_format=MultiMesh.TRANSFORM_3D
		multi.mesh=key[0]
		multi.instance_count=pieces.size()
		for i in pieces.size():
			multi.set_instance_transform(i,pieces[i].transform)
			pieces[i].free()
		var batch:=MultiMeshInstance3D.new()
		batch.material_override=key[1]
		batch.multimesh=multi
		add_child(batch)

func tower(p: Vector3, index: int) -> void:
	var roof_color := TEAL if index % 2 else "953958"
	shape(self,p-Vector3.UP*3.1,Vector3(2.4,9,2.4),"584465","pole")
	shape(self,p+Vector3.UP*1.5,Vector3(2.94,.3,2.94),DARK,"pole")
	shape(self,p+Vector3.UP*3,Vector3(3.2,3.2,3.2),roof_color,"roof")
	shape(self,p+Vector3.UP*4.67,Vector3.ONE*.40,BRASS,"gem")
	for h in [-1.12,1.30]:
		shape(self,p+Vector3.UP*h,Vector3(2.64,.125,2.64),BRASS,"pole")
	for j in 6:
		var a := TAU*j/6
		var place:=p+Vector3(sin(a)*1.25,.25,cos(a)*1.25)
		shape(self,place,Vector3(.22,.96,.095),CREAM).rotation.y=a
		shape(self,place+Vector3.UP*.1,Vector3(.39,.075,.11),DARK).rotation.y=a
		shape(self,p+Vector3(sin(a)*1.14,.28,cos(a)*1.14),Vector3(.39,1.38,.26),DARK).rotation.y = a

func display(game, seconds: float) -> void:
	pulse.visible = game.phase == Rules.Phase.REPLAY
	pulse.position.y = 1.21 + .25 * absf(sin(game.elapsed*PI/Rules.LOOP))
	for i in 2:
		pads[i].material_override = paint(MINT if game.phase > i else CORAL)
	for i in 4:
		var lit: bool = game.phase >= Rules.Phase.BRIDGE or (pulse.visible and (game.in_sync() or i < game.beat()%4))
		beats[i].material_override = paint(MINT if lit else DARK)
	for i in bridge.size():
		var f := clampf((game.bridge_time/Rules.UNFOLD)*9-i,0,1)
		bridge[i].visible = f>0
		bridge[i].position.y = -1.8 * (1-f)*(1-f)
	bell.rotation.z = .27*sin(seconds*4) if game.phase >= Rules.Phase.BRIDGE else 0.0
	keeper.position.y = 1.26 + .07*sin(seconds*2)

# Rigid children can share one coloured mesh. Animated hands and elbows remain independent.
var rigid_cache:={}
var surface_cache:={}
var colored: StandardMaterial3D
func combine(root:Node3D,key:String):
	if not rigid_cache.has(key):
		var surface:=SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for p in root.get_children():
			if not p is MeshInstance3D: continue
			if not surface_cache.has(p.mesh): surface_cache[p.mesh]=p.mesh.surface_get_arrays(0)
			var data=surface_cache[p.mesh]
			var vertices:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
			var normals:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
			var indices:PackedInt32Array=data[Mesh.ARRAY_INDEX]
			var normal_xform:Basis=p.basis.inverse().transposed()
			var color:Color=p.material_override.albedo_color
			surface.set_color(color)
			for i in indices:
				surface.set_normal((normal_xform*normals[i]).normalized())
				surface.add_vertex(p.transform*vertices[i])
		surface.index()
		rigid_cache[key]=surface.commit()
	for part in root.get_children():
		if part is MeshInstance3D: part.free()
	if not colored:
		colored=StandardMaterial3D.new()
		colored.vertex_color_use_as_albedo=true
		colored.vertex_color_is_srgb=true
		colored.roughness=.83
	var fused:=MeshInstance3D.new()
	root.add_child(fused)
	fused.mesh=rigid_cache[key]
	fused.material_override=colored
