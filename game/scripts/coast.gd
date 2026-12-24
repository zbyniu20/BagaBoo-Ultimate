extends RefCounted

# A moving pool indexed by world cell. A one-block shift updates just one strip.
# Geometry and the foot-only signal houses use identical coordinates on the host.
const WEST:=-360.
const EAST:=360.
const NORTH:=-432.
const SOUTH:=48.
const RADIUS:=7
const SIDE:=2*RADIUS+1
const SLOTS:=SIDE*SIDE
const NAMES:=[["Solniska","Salt Flats"],["Stocznia","Shipyard"],["Targ Nocny","Night Market"],
	["Spalarnia","Incinerator"],["Cytadela","Citadel"],["Katedra Mgły","Fog Cathedral"],
	["Zachodni Falochron","West Pier"],["Stary Port","Old Port"],["Szklane Ogrody","Glass Gardens"]]
const SPOTS:=[Vector3(-330,0,-402),Vector3(-6,0,-390),Vector3(318,0,-402),
	Vector3(-294,0,-186),Vector3(6,0,-210),Vector3(294,0,-186),
	Vector3(-294,0,18),Vector3(42,0,-6),Vector3(318,0,18)]
const TINT:=["6ba4c7","669bba","db7598","dc824b","859df5","ac7ee6","78d2df","ea996c","60cba5"]
const HAZE:=["364c6a","214255","532e52","582d33","30305b","3b2550","244e61","383451","13413d"]
var center:=Vector2i(-200,-200)
var walls:MultiMesh
var roof:MultiMesh
var detail:MultiMesh
var things:MultiMesh
var changed:=0
var area:=-1
var occupied:=PackedVector3Array()
var houses:=[]
var lamps:=[]
var markers:=[]
var lighthouse:Node3D
var region_mat:ShaderMaterial
var road_mat:ShaderMaterial

static func district(p:Vector3)->int:
	return clampi(floori((p.x+360.)/240.),0,2)+3*clampi(floori((p.z+432.)/160.),0,2)

static func basin(p:Vector3)->bool:
	return absf(p.x)<=30. and p.z< -29. and p.z>=-65.

static func deck(p:Vector3)->bool:
	return absf(p.x-12.)<=1.55 and p.z>=-72 and p.z<=-24

static func passage(p:Vector3,foot:bool,flooded:bool)->bool:
	if not road(p,foot): return false
	if basin(p) and absf(p.x-12.)<3.6:
		if foot and deck(p): return true
		if absf(wrapf(p.z,-6.,6.))>3.: return false
	return not flooded or not basin(p)

static func sight(a:Vector3,b:Vector3)->bool:
	if absf(a.y-b.y)>1.5: return false
	var steps:=maxi(1,ceili(a.distance_to(b)*3))
	for i in steps+1:
		if not road(a.lerp(b,float(i)/steps),true): return false
	return true

static func annex(id:int)->Vector3:
	return SPOTS[id]+Vector3.RIGHT*12.

static func house(p:Vector3)->bool:
	var v:Vector3=p-SPOTS[district(p)]
	if v.x>6.: v.x-=12.
	return (absf(v.x)<=1.79 and absf(v.z)<=1.79) or (absf(v.x)<=.65 and v.z>=1.6 and v.z<=3.1)

static func road(p:Vector3,foot:bool)->bool:
	if p.x<WEST or p.x>EAST or p.z<NORTH or p.z>SOUTH: return false
	if absf(wrapf(p.x,-6.,6.))<3.6 or absf(wrapf(p.z,-6.,6.))<3.6: return true
	return foot and house(p)

static func pool(parent,material:Material)->MultiMesh:
	var node:=MultiMeshInstance3D.new()
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=BoxMesh.new()
	mm.instance_count=SLOTS
	# Avoid a stale automatic bound on the first frame after a garage reset.
	# All four pools follow the viewer and contain only the 15 x 15 local grid.
	mm.custom_aabb=AABB(Vector3(WEST,-1.,NORTH),Vector3(EAST-WEST,36.,SOUTH-NORTH))
	node.multimesh=mm
	node.material_override=material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return mm

func build(w):
	occupied.resize(SLOTS)
	region_mat=ShaderMaterial.new()
	region_mat.shader=preload("res://scripts/facade.gdshader")
	road_mat=ShaderMaterial.new()
	road_mat.shader=preload("res://scripts/asphalt.gdshader")
	var floor_node=w.ink.shape(w,Vector3(0,-.135,-192),Vector3(721,.25,481),"253547")
	floor_node.material_override=road_mat
	floor_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	walls=pool(w,region_mat)
	roof=pool(w,region_mat)
	detail=pool(w,region_mat)
	things=pool(w,region_mat)
	for signum in [-1,1]:
		w.block(Vector3(360.45*signum,.4,-192),Vector3(.62,.85,481),"233042")
		w.block(Vector3(360.45*signum,.86,-192),Vector3(.63,.08,481),"ffbf57")
		w.block(Vector3(0,.4,-192+240.45*signum),Vector3(721,.85,.62),"233042")
		w.block(Vector3(0,.86,-192+240.45*signum),Vector3(721,.08,.63),"ffbf57")
	for i in 9:
		signal_house(w,i)
	for i in 9: signal_house(w,i,true)
	update(Vector3.ZERO)

func signal_house(w,id:int,extra:=false):
	var ink=w.ink
	var h:=Node3D.new()
	h.position=annex(id) if extra else SPOTS[id]
	w.add_child(h)
	houses.append(h)
	var hue:String=TINT[(id+3)%9 if extra else id]
	for s in [-1,1]:
		ink.shape(h,Vector3(s*2.15,1.56,0),Vector3(.14,3.16,4.4),"293849")
		ink.shape(h,Vector3(s*1.54,1.5,2.14),Vector3(1.34,3,.14),"26354c")
		ink.shape(h,Vector3(s*.87,1.14,2.23),Vector3(.09,2.28,.07),"ffbf57")
		for j in 5:
			ink.shape(h,Vector3(s*2.01,.36+j*.46,0),Vector3(.17,.067,3.96),"c57947")
			for k in 6:
				ink.shape(h,Vector3(s*2.,.57+j*.46,(k-2.5)*.57),Vector3(.15,.31,.49),hue if (j+k)%3 else "18213c")
	ink.shape(h,Vector3(0,1.54,-2.16),Vector3(4.4,3.1,.1),"18213c")
	ink.shape(h,Vector3(0,3.1,0),Vector3(4.48,.21,4.5),"905038")
	ink.shape(h,Vector3(0,2.68,2.14),Vector3(2,.84,.14),"293849")
	for k in 9:
		ink.shape(h,Vector3((k-4)*.31,2.69,2.24),Vector3(.18,.28,.05),hue if k<=id else "11162b")
	if extra:
		# Distinct skyline and wall displays for the nine spectral exhibits.
		for i in 7:
			var angle:=TAU*i/7.
			var rise:=.4+.22*((i+id*3)%5)
			ink.shape(h,Vector3((i-3)*.51,3.2+rise*.5,0),Vector3(.32,rise,.6),hue,"pole" if id%2 else "box")
			ink.shape(h,Vector3(1.47*sin(angle),1.54+cos(angle),-2.),Vector3(.21,.32,.13),"ce9bff","gem").rotation.z=angle+id*.43
		for i in 3:
			ink.shape(h,Vector3((i-1)*.92,1.3,-1.98),Vector3(.64,.42+(i+id)%3*.35,.12),hue,["roof","box","gem"][(i+id)%3])
		ink.combine(h,"exhibit"+str(id))
		return
	ink.shape(h,Vector3(0,5.75,-1.7),Vector3(.12,5.4,.12),"c57947")
	for k in 6:
		ink.shape(h,Vector3(0,4.+k*.72,-1.72),Vector3(3.2-.38*k,.065,.09),hue)
	for k in 20:
		var a:=k*TAU/20.
		ink.shape(h,Vector3(.87*sin(a),1.6+.87*cos(a),-2.03),Vector3(.22,.073,.09),"ffbf57" if k%5 else hue).rotation.z=-a
	ink.combine(h,"signal-hut"+str(id))
	lamps.append(ink.shape(h,Vector3(0,1.58,-1.92),Vector3(.38,.57,.29),"ffbf57","gem"))
	markers.append(ink.shape(h,Vector3(0,8.52,-1.72),Vector3(.53,.73,.53),"fb90c4","gem"))

func update(at:Vector3):
	changed=0
	var next:=Vector2i(floori(at.x/12.),floori(at.z/12.))
	if next==center: return
	area=district(at)
	road_mat.set_shader_parameter("tint",Color(TINT[area]))
	for h in houses: h.visible=at.distance_squared_to(h.position)<108.*108.
	for x in range(next.x-RADIUS,next.x+RADIUS+1):
		for z in range(next.y-RADIUS,next.y+RADIUS+1):
			if absi(x-center.x)<=RADIUS and absi(z-center.y)<=RADIUS: continue
			update_slot(x,z)
			changed+=1
	center=next

static func building(x:int,z:int)->bool:
	var p:=Vector3(12*x+6,0,12*z+6)
	return not (x< -30 or x>=30 or z< -36 or z>=4 or p==SPOTS[district(p)] or p==annex(district(p)) or p==Vector3(6,0,-66) or (x==-3 and z in range(-5,0)))

func update_slot(x:int,z:int):
	var idx:=posmod(x,SIDE)*SIDE+posmod(z,SIDE)
	var p:=Vector3(12*x+6,0,12*z+6)
	occupied[idx]=p
	if not building(x,z):
		for mm in [walls,roof,detail,things]:
			mm.set_instance_transform(idx,Transform3D(Basis.IDENTITY,Vector3(0,-100,0)))
		return
	var id:=district(p)
	var pick:=posmod(x*52189+z*7349+x*z*37,997)
	var h:float=[3.,6.,5.,4.,11.,8.,3.,5.,5.][id]+(pick%5)*[.9,1.6,1.4,1.2,3.7,2.6,.7,1.6,.92][id]
	# Each parcel has a street floor and whole storeys above it.
	var storeys:=maxi(0,roundi((h-3.)/2.42))
	if id==7: storeys=[1,3,2,1,2,4,0][pick%7]
	h=3.0+storeys*2.42
	var hue:=Color(TINT[id])
	var dx:=4.24 if pick%3 else 3.98
	var shift:=1.26 if pick%2 else -1.26
	var top:=p+Vector3.UP*h
	set_box(walls,idx,p+Vector3.UP*h*.5,Vector3(dx,h,4.24),hue,0.)
	var pitched:=id in [0,5,6,7] and pick%3!=0
	if pitched:
		# The vertex shader folds this box into a pitched roof.
		set_box(roof,idx,top+Vector3.UP*.83,Vector3(dx+.29,1.78,4.58),hue,.38)
		set_box(detail,idx,top+Vector3(-1.16,.94,.84),Vector3(.52,2.1,.55),hue,.50)
		set_box(things,idx,p+Vector3.UP*2.37,Vector3(dx+.48,.24,4.67),hue,.86)
		return
	set_box(roof,idx,top,Vector3(dx+.24,.25,4.47),hue,.25)
	if id in [0,3,5]:
		set_box(detail,idx,top+Vector3(shift,1.72,1.21),Vector3(.58,3.58,.59),hue,.5)
		set_box(things,idx,top+Vector3(shift,3.39,1.21),Vector3(.66,.22,.66),hue,.75)
	elif id in [1,4,7]:
		set_box(detail,idx,top+Vector3.UP*.74,Vector3(2.89,1.44,2.8),hue,.5)
		set_box(things,idx,top+Vector3(shift,2.,-.8),Vector3(.08,3.21,.08),hue,.75)
	else:
		set_box(detail,idx,top+Vector3.UP*.82,Vector3(2.9,1.74,2.9),hue,.5,PI*.25)
		set_box(things,idx,p+Vector3.UP*2.44,Vector3(4.54,.18,4.57),hue,.75)

func set_box(mm:MultiMesh,i:int,p:Vector3,s:Vector3,c:Color,kind:float,yaw:=0.):
	mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,yaw).scaled_local(s),p))
	mm.set_instance_custom_data(i,Color(c.r,c.g,c.b,kind))
