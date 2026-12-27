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
const Batch=preload("res://scripts/city_batch65.gd")
var batch:Batch
var walls:Batch.Layer
var roof:Batch.Layer
var detail:Batch.Layer
var things:Batch.Layer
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
	if absf(wrapf(p.z,-6.,6.))>=3.6 and joined(p): return false
	return standard(p,foot) or court(p)

static func standard(p:Vector3,foot:bool)->bool:
	if p.x<WEST or p.x>EAST or p.z<NORTH or p.z>SOUTH: return false
	if absf(wrapf(p.x,-6.,6.))<3.6 or absf(wrapf(p.z,-6.,6.))<3.6: return true
	return foot and house(p)

const Skyline=preload("res://scripts/skyline33.gd")
var crowns:=[]
var annexes:Batch.Layer
var civic:Batch.Layer

var terraces=preload("res://scripts/terraces65.gd").new()
var frontage64=preload("res://scripts/frontage64.gd").new()
func build(w,local_city:=true):
	frontage64.build(w)
	terraces.build(w)
	expanded=local_city
	prepare()
	occupied.resize(SLOTS)
	region_mat=ShaderMaterial.new()
	region_mat.shader=preload("res://scripts/facade.gdshader")
	region_mat.set_shader_parameter("frontage",load("res://assets/arcades65.svg"))
	road_mat=ShaderMaterial.new()
	road_mat.shader=preload("res://scripts/asphalt.gdshader")
	road_mat.set_shader_parameter("tarmac",preload("res://assets/fibres64.png"))
	var floor_node=w.ink.shape(w,Vector3(0,-.135,-192),Vector3(721,.25,481),"253547")
	floor_node.material_override=road_mat
	floor_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	batch=Batch.new(w,region_mat,SLOTS*(6 if expanded else 4),AABB(Vector3(WEST,-1.,NORTH),Vector3(EAST-WEST,36.,SOUTH-NORTH)))
	walls=Batch.Layer.new(batch,0)
	roof=Batch.Layer.new(batch,SLOTS)
	detail=Batch.Layer.new(batch,SLOTS*2)
	things=Batch.Layer.new(batch,SLOTS*3)
	if expanded:
		civic=Batch.Layer.new(batch,SLOTS*4)
		annexes=Batch.Layer.new(batch,SLOTS*5)
		for id in 9:
			var lane=w.get_script().new()
			lane.ink=w.ink
			w.add_child(lane)
			Roads.build(lane,id)
			roads35.append(lane)
		for tile in landmarks:
			var crown=w.get_script().new()
			crown.ink=w.ink
			w.add_child(crown)
			crown.position=Vector3(tile.x*12+6,0,tile.y*12+6)
			Skyline.build(crown,landmarks[tile])
			crowns.append(crown)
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
	# Vents, cladding, a deep sill and lights on the previously blank side walls.
	for side in [-1,1]:
		for z in [-1.91,1.91]:
			ink.shape(h,Vector3(side*2.235,1.452,z),Vector3(.12,2.91,.158),"ad734c")
		ink.shape(h,Vector3(side*2.232,1.546,0),Vector3(.091,1.471,3.16),"10162a")
		for n in 5:
			ink.shape(h,Vector3(side*2.288,1.54,(n-2)*.598),Vector3(.024,1.244,.511),hue if n in [0,4] else "254b64")
		for y in [.846,1.89,2.235,2.94]:
			ink.shape(h,Vector3(side*2.316,y,0),Vector3(.11,.061,3.35),"d89a57")
		ink.shape(h,Vector3(side*2.31,2.62,0),Vector3(.427,.066,4.14),"513039").rotation.z=side*-.24
		for n in 3:
			ink.shape(h,Vector3(side*2.31,.27+n*.139,0),Vector3(.095,.05,2.864),"416177")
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
	for id in roads35.size():
		var d:=clampf(at.x-Roads.origin(id),0.,144.)
		roads35[id].visible=at.distance_squared_to(Roads.center(id,d))<114.*114.
	for h in crowns: h.visible=at.distance_squared_to(h.position)<96.*96.
	for h in houses: h.visible=at.distance_squared_to(h.position)<108.*108.
	for x in range(next.x-RADIUS,next.x+RADIUS+1):
		for z in range(next.y-RADIUS,next.y+RADIUS+1):
			if absi(x-center.x)<=RADIUS and absi(z-center.y)<=RADIUS: continue
			update_slot(x,z)
			changed+=1
	batch.mesh.visible_instance_count=batch.count
	frontage64.update(self,next)
	terraces.update(self,next)
	center=next

# The city has a fixed street plan. Edge keys are the centres of streets
# between two neighbouring parcels, in parcel coordinates.
static var squares:Dictionary={}
static var links:Dictionary={}
static var landmarks:Dictionary={}
var expanded:=true
const Roads=preload("res://scripts/arteries35.gd")
var roads35:=[]

static func prepare():
	if not landmarks.is_empty(): return
	for id in 9:
		var hub:=Vector2i((id%3-1)*20,[-29,-16,-1][id/3])
		var anchor:=hub+Vector2i(1,-2) if id!=7 else Vector2i(-1,-3)
		while not parcel(anchor.x,anchor.y): anchor.x-=1
		landmarks[anchor]=id
	# Different public spaces around each landmark, plus smaller courtyards.
	for x in range(-30,30):
		for z in range(-36,4):
			var cell:=Vector2i(x,z)
			if not parcel(x,z) or cell in landmarks: continue
			var p:=Vector3(12*x+6,0,12*z+6)
			var id:=district(p)
			var hub:=Vector2i((id%3-1)*20,[-29,-16,-1][id/3])
			var d:=cell-hub
			var open:bool=false
			match id:
				0: open=absi(d.x+d.y)<=1 and absi(d.y)<=5
				1: open=d.x in [-2,-1] and d.y in range(-4,4)
				2: open=d.length_squared()<=6
				3: open=absi(d.x)<=4 and d.y==posmod(d.x,3)-1
				4: open=absi(d.x)+absi(d.y)<=3
				5: open=absi(d.x-d.y)<=1 and absi(d.x)<=4
				6: open=d.y in [-2,-1] and absi(d.x)<=6
				7: open=d.x in [-2,-1,0,1] and d.y in [-1,0,1]
				8: open=absi(d.x)+absi(d.y) in [2,3]
			if id==7 and (cell in [Vector2i(0,-1),Vector2i(0,0)] or basin(p)): continue
			if Roads.reserve(p,id) or open or posmod(x*31+z*13+x*z*7,23)<3: squares[cell]=id
	# Join two shops across selected north-south roads. Keep racing lines,
	# the floodplain, the railway and the perimeter clear.
	for x in range(-25,26):
		if absi(x) in [0,8,15]: continue
		for z in range(-32,1):
			if absi(x)<=4 and z>=-7: continue
			var a:=Vector2i(x,z)
			var b:=a-Vector2i.RIGHT
			if a in landmarks or b in landmarks or a in squares or b in squares: continue
			if not parcel(x,z) or not parcel(x-1,z): continue
			var id:=district(Vector3(x*12,0,z*12+6))
			if posmod(x*11+z*7+id*3,9)<[2,4,2,4,3,2,3,2,1][id]: links[a]=id

static func building(x:int,z:int)->bool:
	prepare()
	return parcel(x,z) and not squares.has(Vector2i(x,z))

static func court(p:Vector3)->bool:
	prepare()
	return squares.has(Vector2i(floori(p.x/12.),floori(p.z/12.)))

static func joined(p:Vector3)->bool:
	prepare()
	return links.has(Vector2i(roundi(p.x/12.),floori(p.z/12.)))

static func parcel(x:int,z:int)->bool:
	var p:=Vector3(12*x+6,0,12*z+6)
	return not (x< -30 or x>=30 or z< -36 or z>=4 or p==SPOTS[district(p)] or p==annex(district(p)) or p==Vector3(6,0,-66) or (x==-3 and z in range(-5,0)))

static func storeys(id:int,pick:int)->int:
	var h:float=[3.,6.,5.,4.,11.,8.,3.,5.,5.][id]+(pick%5)*[.9,1.6,1.4,1.2,3.7,2.6,.7,1.6,.92][id]
	# Each parcel has a street floor and whole storeys above it.
	var floors:=maxi(0,roundi((h-3.)/2.42))
	if id==7: floors=[1,3,2,1,2,4,0][pick%7]
	return floors

func update_slot(x:int,z:int):
	var idx:=posmod(x,SIDE)*SIDE+posmod(z,SIDE)
	var p:=Vector3(12*x+6,0,12*z+6)
	occupied[idx]=p
	var cell:=Vector2i(x,z)
	var id:=district(p)
	var pick:=posmod(x*52189+z*7349+x*z*37,997)
	var hue:=Color(TINT[id])
	if expanded:
		var join:=cell+Vector2i.RIGHT
		if not links.has(join): annexes.clear(idx)
		if links.has(join):
			var height:float=[3.,6.,4.,5.,9.,6.,3.,5.,4.][id]+pick%3*2.42
			set_box(annexes,idx,p+Vector3(6,height*.5,0),Vector3(8.06,height,4.14),hue,.118)
			set_box(civic,idx,p+Vector3(6,height,0),Vector3(8.17,.23,4.48),hue,.25)
		elif squares.has(cell):
			set_box(civic,idx,p+Vector3.DOWN*.026,Vector3(12.,.046,12.),hue,.91+.01*id)
		elif parcel(x,z):
			# Cantilevers, deep eaves and projecting balconies above head height.
			var size:Vector3=[Vector3(4.58,.23,5.6),Vector3(4.54,.46,4.65),Vector3(4.39,.14,6.1)][pick%3]
			set_box(civic,idx,p+Vector3.UP*2.84,size,hue,.86 if id==2 else .25)
		else: civic.clear(idx)
	if not parcel(x,z) or (expanded and squares.has(cell)):
		for mm in [walls,roof,detail,things]:
			mm.clear(idx)
		return
	var h:float=3.0+storeys(id,pick)*2.42
	var landmark:bool=expanded and landmarks.has(cell)
	if landmark: h=Skyline.HEIGHT[id]
	var dx:=4.24 if pick%3 or expanded else 3.98
	var shift:=1.26 if pick%2 else -1.26
	var top:=p+Vector3.UP*h
	set_box(walls,idx,p+Vector3.UP*h*.5,Vector3(dx,h,4.24),hue,(id+1)*.01 if expanded else 0.)
	if landmark:
		for mm in [roof,detail,things]:
			mm.clear(idx)
		return
	if expanded and id in [1,3] and pick%4!=0:
		set_box(roof,idx,top,Vector3(4.42,.27,4.45),hue,.25)
		set_box(detail,idx,top+Vector3(-1.28,1.31,0),Vector3(.51,3.2,3.86),hue,.5)
		set_box(things,idx,top+Vector3(.57,.53,0),Vector3(2.91,1.08,3.87),hue,.25)
		return
	if expanded and id in [4,8] and pick%3!=0:
		set_box(roof,idx,top,Vector3(4.44,.2,4.44),hue,.75)
		set_box(detail,idx,top+Vector3.UP*1.35,Vector3(3.21,2.7,3.21),hue,.50)
		set_box(things,idx,top+Vector3.UP*2.93,Vector3(2.5,.46,2.51),hue,.75)
		return
	var pitched:=(id in [0,5,6,7] or (expanded and id==2 and pick%2==0)) and pick%3!=0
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

func set_box(mm:Batch.Layer,i:int,p:Vector3,s:Vector3,c:Color,kind:float,yaw:=0.):
	mm.place(i,Transform3D(Basis(Vector3.UP,yaw).scaled_local(s),p),Color(c.r,c.g,c.b,kind))
