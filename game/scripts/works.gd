extends Node3D
const GOLD := "ffbf57"
const LIGHT := "37eed1"
const BLACK := "0b1020"
const RED := "ff6162"
const PALETTE := ["21556a","224e49","69213c","283c60","451930","5c3931"]
var ink
var batches := {}
var motion:=preload("res://scripts/palm_motion.gd").new()
const Craft=preload("res://scripts/craft.gd")
var region:=-1
var token: Node3D
var apparition
var monster: Node3D
var device:Node3D
var arms:=[]
var keys:=[]
var seals:=[]
var shade:Node3D
var lens: Node3D
var socket: Node3D
var gem: Node3D
var egg: Node3D
var cruiser: Node3D
var parked: Node3D
var siren: Node3D
var jobs:=[]
var strand
var tour
var coast
var port_view
var water: Node3D
var cargo := []
var quiet_clue: Node3D
var shadow: Node3D
var friend: Node3D
var dials := []
var station
var cast_shadows:=true
var horizon
var compass
var lantern: OmniLight3D
var glow:=Color.WHITE
func light(tint: String):
	lantern=OmniLight3D.new()
	add_child(lantern)
	glow=Color(tint)
	lantern.light_color=glow
	lantern.light_energy=1.34
	lantern.omni_attenuation=1.26
	lantern.omni_range=6.2
	lantern.position=Vector3(0,2.7,-1.7)
	lantern.shadow_enabled=cast_shadows
	lantern.shadow_normal_bias=.06

func animate(stamp: float, at: Vector3, gentle:=false):
	if not lantern: return
	lantern.light_energy=1.34 if gentle else 1.34+.14*sin(stamp*3)+.04*sin(stamp*13)
	if station:
		if gentle: return
		var sweep:=fmod(stamp,60.)*TAU/60.
		station.pulse.rotation.z=-sweep
		station.pulse.position=Vector3(.57*sin(sweep),3.7+.57*cos(sweep),-5.24)
	else: lantern.position=at+Vector3(0,2.4,.3)

func solid(at:Vector3,dims:Vector3,col:String,kind:="box",angles:=Vector3.ZERO):
	motion.add_box(at,dims,angles)
	block(at,dims,col,kind,angles)

func block(at: Vector3, dims: Vector3, col: String, kind := "box", angles := Vector3.ZERO):
	var key := col+kind
	if not batches.has(key): batches[key] = []
	batches[key].append(Transform3D(Basis.from_euler(angles).scaled_local(dims),at))

# Static geometry only. Keep the original colliders and dynamic interactables.
# Share a draw across colours and keep a separate shader variant per substrate.
static var shapes31:={}
static func scenery_mesh(kind:String)->PrimitiveMesh:
	if not shapes31.has(kind):
		if kind=="box": shapes31[kind]=BoxMesh.new()
		elif kind=="gem":
			var stone:=SphereMesh.new()
			stone.radial_segments=7
			stone.rings=2
			shapes31[kind]=stone
		else:
			var drum:=CylinderMesh.new()
			drum.radial_segments=7
			drum.rings=0
			drum.height=1.
			drum.top_radius=.02 if kind=="roof" else .5
			shapes31[kind]=drum
	return shapes31[kind]

func bake():
	var groups:={}
	for key:String in batches:
		var kind:=key.substr(6)
		var style:int=Craft.layer(key.left(6),region) if kind=="box" else -1
		var group:=[kind,style]
		if not groups.has(group): groups[group]=[]
		groups[group].append(key)
	for group in groups:
		var inst:=MultiMeshInstance3D.new()
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_custom_data=true
		mm.mesh=scenery_mesh(group[0])
		var count:=0
		for key in groups[group]: count+=batches[key].size()
		mm.instance_count=count
		var i:=0
		for key in groups[group]:
			var hex:String=key.left(6)
			var color:=Color(hex)
			color.a=1. if hex in [LIGHT,RED,GOLD,"72bdff","fb90c4","fff6ac","ce9bff","ffe1ae"] else 0.
			for placement in batches[key]:
				mm.set_instance_transform(i,placement)
				mm.set_instance_custom_data(i,color)
				i+=1
		inst.multimesh=mm
		inst.material_override=Craft.material(group[1])
		if count>50 or group[1]==-1: inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(inst)
	batches.clear()

func moon(world: int, walk=null):
	var col: String = PALETTE[world]
	preload("res://scripts/observatory65.gd").moon(self,world)
	for i in 40:
		var a := i*TAU/40
		var p := Vector3(sin(a)*29,-3,cos(a)*29-11)
		if walk and walk.near_path(Vector3(p.x,0,p.z),3.7): continue
		if walk and walk.basin and (walk.basin.gallery.contains(p,2.7) or walk.basin.inside(p)): continue
		var h := 4+fposmod(44.3*i,15)
		if walk:
			preload("res://scripts/districts53.gd").new(self,p,a+PI).skyline(world,i,h)
			continue
		block(p,Vector3(3,h,3),BLACK)
		if i%3==0:
			for floor_id in 3:
				block(p-Vector3(sin(a),0,cos(a))*1.51+Vector3.UP*(h*.5-.8-floor_id*.72),Vector3(1.84,.12,.14),col if floor_id else "b57348","box",Vector3(0,a,0))
		block(p+Vector3.UP*h*.5,Vector3(3.1,.18,3.1),col)
		if i%2==1:
			block(p+Vector3.UP*(h*.5+2),Vector3(.09,4,.09),BLACK)
			block(p+Vector3.UP*(h*.5+4),Vector3.ONE*.2,RED,"gem")

func hub(style: int,en:=0,journal=null,defer_bake:=false):
	if journal: preload("res://scripts/lanterns.gd").trophies(self,journal)
	light("ffe099")
	station=preload("res://scripts/terminal.gd").new()
	station.build(self,en)
	preload("res://scripts/scenography53.gd").new(self).concourse()
	preload("res://scripts/atelier52.gd").station(self)
	preload("res://scripts/rooms64.gd").lobby(self)
	moon(style)
	var tone: String = PALETTE[style]
	for i in 35:
		block(Vector3(0,-.12,3-i*.32),Vector3(14,.24,.31),tone if i%4==0 else "253346")
	for i in 6:
		var angle:float=(i-2.5)*.81
		var point:=Vector3(4.93*sin(angle),3.37,4.93*cos(angle))
		preload("res://scripts/atelier52.gd").lamp(self,point,"ffe1ae")
		block(point+Vector3.UP*.58,Vector3(.043,1.14,.043),"b57348","pole")
	for i in 6:
		dials.append(ink.shape(self,Vector3(.65*(i-2.5),.8,-1.7),Vector3(.55,.28,.8),tone))
		dials[-1].hide()
	shadow = stalker()
	shadow.position = Vector3(3,0,-4)
	shadow.hide()
	quiet_clue=ink.shape(self,shadow.position+Vector3.UP*1.25,Vector3(.32,.54,.32),GOLD,"gem")
	quiet_clue.hide()
	friend = ink.shape(self,Vector3(-1,.8,-1.8),Vector3(.42,.31,.27),GOLD,"gem")
	for x in [-1,1]:
		ink.shape(friend,Vector3(.21*x,.10,.39),Vector3.ONE*.16,BLACK,"gem")
		ink.shape(friend,Vector3(.47*x,0,0),Vector3(.23,.45,.44),tone,"gem")
	if not defer_bake: bake()

func stalker() -> Node3D:
	var body := Node3D.new()
	add_child(body)
	ink.shape(body,Vector3(0,.88,0),Vector3(.83,1.92,.68),BLACK,"roof")
	ink.shape(body,Vector3(0,1.87,0),Vector3(.59,.80,.52),"141222","gem")
	for x in [-1,1]:
		ink.shape(body,Vector3(x*.14,1.93,.239),Vector3(.116,.055,.047),RED,"gem")
		ink.shape(body,Vector3(x*.38,1.04,0),Vector3(.14,1.39,.18),BLACK).rotation.z = x*.24
		ink.shape(body,Vector3(x*.55,.39,0),Vector3(.19,.26,.18),"96524a","gem")
		ink.shape(body,Vector3(x*.27,2.31,0),Vector3(.10,.52,.11),BLACK,"roof").rotation.z = -x*.4
	return body

func trail(walk, world: int):
	region=world
	walk.motion=motion
	if walk.basin:
		walk.basin.gallery.build_entrance(self)
		preload("res://scripts/landmarks32.gd").new().build(self,walk)
	Craft.trail(self,walk)
	preload("res://scripts/skyline165.gd").draw(self,world)
	if walk.basin:
		preload("res://scripts/atelier52.gd").portal(self,world,walk.stage_id,-2.36)
		preload("res://scripts/route64.gd").new(self).post(walk.stage_id)
	preload("res://scripts/scenery.gd").build(self,walk)
	preload("res://scripts/horizon.gd").landmark(self,walk)
	moon(world,walk)
	light(["87dcff","80fce0","ffb084","6dceff","ff7889","ffd186"][world])
	var tone: String = PALETTE[world]
	block(Vector3(0,-4,-12),Vector3(100,.22,100),"12243a")
	if walk.basin: walk.basin.build(self)
	for i in walk.points.size():
		var p: Vector3 = walk.points[i]
		block(p-Vector3.UP*.24,Vector3(2.9,.46,2.9),tone)
		block(p-Vector3.UP*2.1,Vector3(.9,4,.9),BLACK,"pole")
		if i==0 or (walk.basin and i>walk.basin.first and i<=walk.basin.last): continue
		var mid: Vector3 = (p+walk.points[i-1])*.5
		var d: Vector3 = (p-walk.points[i-1]).normalized()
		var side := d.cross(Vector3.UP)
		preload("res://scripts/observatory65.gd").bridge(self,world,mid,d,side,i)
		var style:int=walk.stage_id%7 if walk.basin else 0
		var boards:int=[9,4,6,8,2,5,7][style]
		for j in boards:
			var deck: Array=[["293849","384651"],["492d2d","603f34"],["472d42","873845"],["22324d","37496a"],["3e162d","60263c"],["2e2634","524239"]][world]
			var row:Vector3=mid+d*((j+.5)/boards-.5)*3.78
			var broad:float=2.63+(.16*sin(j*2.33) if style==2 else 0.)
			var length:=3.78/boards-.11
			var slab=Vector3.ONE*.10+side.abs()*broad+d.abs()*length
			var shift=Vector3.ZERO
			var yaw=0.
			match world:
				1: # Stagger the root edges, keeping the full walkable strip.
					shift=side*.09*sin(i+j*1.7)
					slab+=side.abs()*.22+d.abs()*.12
					yaw=.033*sin(j*1.7)
				2: # Paint alternating wedges on the fairground runway.
					slab+=d.abs()*.24
					yaw=.068 if j%2 else -.068
				3: # Alternating book spines
					shift=side*(.14 if j%2==0 else -.14)
					slab+=side.abs()*.28
				4: slab+=side.abs()*(.8*float(j)/boards)
				5: slab+=side.abs()*(.44 if j%2 else 0.)
			block(row+shift-Vector3.UP*.06,slab,deck[j%2],"box",Vector3(0,yaw,0))
			if style in [1,3,6] and j%2==0:
				block(row,Vector3(.062,.009,.062)+side.abs()*(1.9 if style==1 else .7),["72bdff","37eed1","ff6162","ce9bff","fb90c4","ffbf57"][world])
		for sg in [-1,1]:
			if walk.basin and i==1: continue
			var q: Vector3 = mid+side*1.35*sg
			block(q+Vector3.UP*.07,d.abs()*2.1+Vector3(.08,.14,.08),"b57348")
			solid(q+Vector3.UP*.5,Vector3(.11,1,.11),BLACK)
			# Ribs hug the original guard posts, below the luminous marker.
			for h in [.24,.76]:
				block(q+Vector3.UP*h,Vector3(.159,.06,.159),"b57348","box",Vector3(0,.35,0))
			if world in [0,5]:
				for k in 3: block(q+Vector3.UP*(.79+.071*k),Vector3(.184,.038,.184),"e0c49c","box",Vector3(0,.23*k,0))
			elif world==1: block(q+Vector3.UP*.45,Vector3(.164,.47,.165),"48684b","box",Vector3(0,.785,0))
			else: block(q+Vector3.UP*.5,Vector3(.171,.28,.171),["69213c","305562","8f3050"][world-2],"box",Vector3(0,.785,0))
			solid(q+Vector3.UP*1.04,Vector3(.13,.12,.13),preload("res://scripts/lanterns.gd").COLOURS[world])
			var out: Vector3 = q+side*sg*1.05
			# Keep chunky props away from adjacent bridges and inside turns.
			if walk.near_path(out,1.96) or (walk.basin and walk.basin.inside(out)): continue
			if absf(out.z+4.)<1.6 and absf(out.x)<4.6: continue
			if i in [1,2,3,walk.points.size()/2,walk.points.size()-2] or (i+walk.stage_id)%4==0: continue
			match world:
				0:
					for k in [-1,1]:
						block(out+Vector3.UP*2.8+d*.2*k,Vector3(.085,5.6,.085),BLACK)
					for k in 6: block(out+Vector3.UP*(k+.3),d.abs()*.5+Vector3.ONE*.07,tone)
					block(out+Vector3.UP*5.7,Vector3.ONE*.17,RED,"gem")
				1:
					block(out+Vector3.UP*3,Vector3(.55,7,.55),BLACK,"pole")
					block(out+Vector3.UP*5,Vector3(3,2.6,3),tone,"gem")
					for j in 4:
						block(out+Vector3.UP*(3+j*.26)+d*(j-1.6)*.46,Vector3(.25,.55,.25),RED if j==0 else "874157","gem")
				2:
					block(out+Vector3.UP*1.2,Vector3(1,2.4,1),tone,"pole")
					block(out+Vector3.UP*3,Vector3(2,1.6,2),"e8ad82","roof")
					for j in 8:
						var a := TAU*j/8
						block(out+Vector3(.57*sin(a),2.15,.57*cos(a)),Vector3.ONE*.13,GOLD if j%2 else RED,"gem")
				3:
					block(out+Vector3.UP*2,Vector3(1,5,1),BLACK)
					for j in 7:
						block(out+Vector3.UP*(.2+j*.59),Vector3(1.1,.51,1.1),tone)
						block(out+Vector3.UP*(.2+j*.59)-side*sg*.58,Vector3.ONE*.13,GOLD)
				4:
					for j in 5: block(out+Vector3.UP*2+d*.25*(j-2),Vector3(.33,5,.33),tone if j%2 else "4e1738","pole")
					block(out+Vector3.UP*2-side*sg*.34,Vector3(.4,.6,.4),"d8af92","gem")
					for j in [-1,1]: block(out+Vector3.UP*2.07-side*sg*.505+d*j*.085,Vector3(.08,.045,.08),BLACK)
				5:
					for j in 12:
						var a := TAU*j/12
						block(out+Vector3.UP*(1.9+cos(a)*1.25)+d*1.25*sin(a),Vector3.ONE*(.53 if j%3 else .66),tone if j%3 else GOLD)
					block(out+Vector3.UP*1.9,Vector3.ONE*.85,BLACK,"gem")
	device=Node3D.new()
	add_child(device)
	device.position=walk.points[3]
	var vector:Vector3=walk.points[2]-walk.points[3]
	device.rotation.y=atan2(vector.x,vector.z)
	ink.shape(device,Vector3(0,2.58,0),Vector3(2.62,.16,.32),BLACK)
	for s in [-1,1]:
		ink.shape(device,Vector3(s*1.25,1.3,0),Vector3(.15,2.65,.21),tone)
		motion.add_box(device.position+device.basis*Vector3(s*1.25,1.3,0),Vector3(.15,2.65,.21),device.rotation)
		var bar=ink.shape(device,Vector3(s*.61,1.18,0),Vector3(.26,.26,.26),GOLD,"gem")
		arms.append(bar)
		for j in 6:
			ink.shape(device,Vector3(s*1.25,.25+.4*j,.12),Vector3(.155,.045,.02),LIGHT)
	for i in 3: keys.append(ink.shape(device,Vector3(.32*(i-1),2.29,0),Vector3.ONE*.15,GOLD,"gem"))
	for j in 12:
		var a:=j*TAU/12
		var point:=Vector3(.84*sin(a),1.31+.84*cos(a),-.09)
		if world==1: point.y=1.96-absf(sin(a))*.3
		if world==3: point=Vector3((j-5.5)*.167,1.94+(j%2)*.13,0)
		ink.shape(device,point,Vector3(.09,.18,.09),tone,"roof" if world in [0,2] else "pole").rotation.z=-a
	var rope=walk.gear
	if walk.basin: rope.position_at(walk.basin.gallery)
	block(rope.ROPE+Vector3.UP*1.6,Vector3(.048,3.2,.048),GOLD,"pole")
	for i in 12:
		block(rope.ROPE+Vector3.UP*(.20+i*.23),Vector3(.082,.045,.082),LIGHT if i%2 else BLACK,"pole")
	block(rope.ROPE+Vector3.UP*3.23,Vector3(3.4,.15,.18),BLACK)
	lens=ink.shape(self,rope.LENS,Vector3.ONE*.2,LIGHT,"gem")
	socket=ink.shape(self,rope.SOCKET,Vector3(.3,.08,.3),GOLD,"pole")
	solid(rope.SOCKET-Vector3.UP*.56,Vector3(.1,1.1,.1),BLACK,"pole")
	# A second room behind the spawn. Follow the three lit ivory keys.
	block(Vector3(0,-.12,2.3),Vector3(2.3,.22,2.4),BLACK)
	block(Vector3(0,-.13,5),Vector3(4.95,.25,4.1),tone)
	for s in [-1,1]:
		block(Vector3(s*2.41,1.68,5.1),Vector3(.22,3.5,4.2),BLACK)
		block(Vector3(s*1.1,.4,2.15),Vector3(.09,.8,1.9),tone)
		block(Vector3(s*1.1,.87,2.15),Vector3(.09,.09,1.9),LIGHT)
	block(Vector3(0,1.7,7),Vector3(4.92,3.4,.13),BLACK)
	block(Vector3(0,3.45,5),Vector3(4.92,.1,4.2),BLACK)
	for k in 3:
		var at:=Vector3((k-1)*1.28,1.13,6.22)
		block(at+Vector3.BACK*.25,Vector3(.93,2.25,.25),"24314a")
		for i in 4: block(at+Vector3.UP*(.46+i*.18),Vector3(.64-i*.12,.063,.12),tone)
		seals.append(ink.shape(self,at,Vector3(.51,.48,.21),GOLD,"gem"))
	shade=stalker()
	shade.hide()
	apparition=preload("res://scripts/apparition.gd").new()
	monster=apparition.build(self,world,walk.hunter.kind,walk.stage_id)
	egg = ink.shape(self,walk.extra_artifact()+Vector3.UP*.15,Vector3(.31,.1,.19),"775041")
	for i in [-1,1]: ink.shape(egg,Vector3(.22*i,.55,0),Vector3(.22,.15,.38),GOLD,"pole")
	# Reuse the core and its two rings. Give each world its own hand target.
	var dims=[Vector3(.34,.52,.34),Vector3(.38,.47,.38),Vector3(.42,.42,.42),Vector3(.39,.46,.39),Vector3(.43,.48,.43),Vector3(.42,.34,.42)]
	token=ink.shape(self,Vector3.ZERO,dims[world],GOLD,["pole","gem","gem","box","gem","pole"][world])
	for j in 2:
		var s=j*2-1
		match world:
			0: ink.shape(token,Vector3(0,s*.32,0),Vector3(1.31,.09,1.31),LIGHT,"pole")
			1: ink.shape(token,Vector3(s*.23,.6,0),Vector3(.38,.48,.17),LIGHT,"gem").rotation.z=-s*.85
			2: ink.shape(token,Vector3.ZERO,Vector3(1.38,.066,1.38),LIGHT,"pole").rotation.z=s*.63
			3: ink.shape(token,Vector3(0,s*.39,0),Vector3(1.08,.063,1.08),LIGHT)
			4: ink.shape(token,Vector3(s*.31,.11,.37),Vector3(.37,.13,.26),LIGHT,"gem").rotation.z=s*.41
			5: ink.shape(token,Vector3(0,s*.58,0),Vector3(1.24,.13,1.24),LIGHT,"pole")
	gem = ink.shape(self,walk.relic()+Vector3.UP*.7,Vector3(.23,.37,.23),LIGHT,"gem")
	bake()

func city(local_city:=true):
	port_view=preload("res://scripts/harbour_view.gd").new()
	port_view.build(self)
	preload("res://scripts/atelier52.gd").port(self)
	light("a2dafa")
	coast=preload("res://scripts/coast.gd").new()
	coast.build(self,local_city)
	for i in 3:
		var mark=ink.shape(self,Vector3.ZERO,Vector3(.86,1.5,.86),LIGHT,"roof")
		for k in 3: ink.shape(mark,Vector3.UP*(.88+.23*k),Vector3(.95,.05,.95),GOLD,"pole")
		jobs.append(mark)
	water = ink.shape(self,Vector3(0,-1,-47),Vector3(60,.2,36),"147680")
	for p in preload("res://scripts/tide.gd").CARGO:
		var box=Node3D.new()
		add_child(box)
		box.position=p+Vector3.UP*.66
		ink.shape(box,Vector3.ZERO,Vector3.ONE*1.183,"945038")
		for side in [-1,1]:
			ink.shape(box,Vector3(0,side*.54,0),Vector3(1.23,.09,1.23),"ffb340")
			ink.shape(box,Vector3(side*.417,0,0),Vector3(.087,1.23,1.222),BLACK)
			ink.shape(box,Vector3(0,0,side*.417),Vector3(1.222,1.23,.087),BLACK)
		ink.shape(box,Vector3.ZERO,Vector3(1.24,.146,1.24),RED)
		for i in 4:
			var spin=Basis(Vector3.UP,i*PI*.5)
			for k in 3:
				var patch=ink.shape(box,spin*Vector3(0,0,.631+.018*k),Vector3(.481-.144*k,.481-.144*k,.032),[GOLD,BLACK,LIGHT][k])
				patch.basis=spin*patch.basis.rotated(Vector3.BACK,.7854)
		ink.combine(box,"cargo65")
		cargo.append(box)
	var tide_material=ShaderMaterial.new()
	tide_material.shader=preload("res://scripts/harbour53.gdshader")
	tide_material.set_shader_parameter("ripples",preload("res://assets/patina.png"))
	water.material_override=tide_material
	preload("res://scripts/districts53.gd").new(self).garage()
	bake()

func furnish(tier:int,vaults:int):
	for i in mini(5,tier):
		var p:=Vector3(-3.2+i*1.6,0,2.95)
		block(p+Vector3.UP*.45,Vector3(1,.9,.6),"293849")
		block(p+Vector3.UP*.93,Vector3(1.02,.08,.64),GOLD)
		block(p+Vector3.UP*1.3,Vector3(.48,.52,.45),PALETTE[i],"gem")
		for n in i+2:
			block(p+Vector3(.32*cos(n*TAU/(i+2)),1.54,.32*sin(n*TAU/(i+2))),Vector3(.12,.28,.12),LIGHT,"roof")
	for i in mini(35,vaults):
		block(Vector3(3.2*cos(i*TAU/35),3.12,3.2*sin(i*TAU/35)),Vector3(.12,.12,.12),GOLD,"gem")
	bake()

func tune(lock, hands:Array):
	device.visible=not lock.done
	if not device.visible: return
	for i in 3: keys[i].material_override=ink.paint(LIGHT if i<lock.index else GOLD)
	for i in 2:
		var wanted:bool=lock.pattern[lock.index] in [i,2]
		arms[i].position.y=1.54 if wanted else .96
		arms[i].material_override=ink.paint(LIGHT if lock.active and lock.high(hands[i])==wanted else GOLD)
