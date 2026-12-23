extends Node3D
const GOLD := "ffbf57"
const LIGHT := "37eed1"
const BLACK := "0b1020"
const RED := "ff6162"
const PALETTE := ["20747b","397263","902d47","32557c","752853","84532a"]
var ink
var batches := {}
var token: Node3D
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
var port_view
var water: Node3D
var cargo := []
var shadow: Node3D
var friend: Node3D
var dials := []
var station
var cast_shadows:=true
var lantern: OmniLight3D
var glow:=Color.WHITE
func light(tint: String):
	lantern=OmniLight3D.new()
	add_child(lantern)
	glow=Color(tint)
	lantern.light_color=glow
	lantern.light_energy=2.2
	lantern.omni_range=6.2
	lantern.position=Vector3(0,2.7,-1.7)
	lantern.shadow_enabled=cast_shadows
	lantern.shadow_normal_bias=.06

func animate(stamp: float, at: Vector3):
	if not lantern: return
	lantern.light_energy=1.85+.22*sin(stamp*3)+.04*sin(stamp*13)
	if station:
		station.pulse.rotation.z=-stamp
		station.pulse.position=Vector3(.65*sin(stamp),3.7+.65*cos(stamp),-5.24)
	else: lantern.position=at+Vector3(0,2.4,.3)

func block(at: Vector3, dims: Vector3, col: String, kind := "box", angles := Vector3.ZERO):
	var key := col+kind
	if not batches.has(key): batches[key] = []
	batches[key].append(Transform3D(Basis.from_euler(angles).scaled_local(dims),at))

func bake():
	for key: String in batches:
		var inst := MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var m = ink.shape(self,Vector3.ZERO,Vector3.ONE,key.left(6),key.substr(6))
		mm.mesh = m.mesh
		inst.material_override = m.material_override
		m.free()
		mm.instance_count = batches[key].size()
		for i in mm.instance_count: mm.set_instance_transform(i,batches[key][i])
		inst.multimesh = mm
		add_child(inst)
	batches.clear()

func moon(world: int):
	var col: String = PALETTE[world]
	block(Vector3(9,8,-33),Vector3.ONE*6,"fff6ac","gem")
	for i in 48:
		var a := i*TAU/48
		var p := Vector3(sin(a)*29,-3,cos(a)*29-11)
		var h := 4+fposmod(44.3*i,15)
		block(p,Vector3(3,h,3),BLACK)
		block(p+Vector3.UP*h*.5,Vector3(3.1,.18,3.1),col)
		if i%2==1:
			block(p+Vector3.UP*(h*.5+2),Vector3(.09,4,.09),BLACK)
			block(p+Vector3.UP*(h*.5+4),Vector3.ONE*.2,RED,"gem")

func hub(style: int,en:=0):
	light("ffe099")
	station=preload("res://scripts/terminal.gd").new()
	station.build(self,en)
	moon(style)
	var tone: String = PALETTE[style]
	for i in 35:
		block(Vector3(0,-.12,3-i*.32),Vector3(14,.24,.31),tone if i%4==0 else "253346")
	for x in [-1,1]:
		for i in range(-2,4):
			var p := Vector3(x*4.8,0,-2*i)
			block(p+Vector3.UP*2.7,Vector3(.3,5.4,.28),BLACK)
			block(p+Vector3.UP*3.1,Vector3(.35,.15,.35),RED)
			block(p+Vector3.UP*4.8,Vector3(.14,1.3,.14),GOLD)
			block(p+Vector3.UP*.95,Vector3(.09,.1,2.1),GOLD)
			block(p+Vector3.UP*.4,Vector3(.07,.06,2.1),tone)
		block(Vector3(x*3.7,1.1,-4),Vector3(1.7,2.2,.65),BLACK)
		for y in 7:
			block(Vector3(x*3.7,.32+y*.26,-3.65),Vector3(1.35,.055,.05),GOLD if y%3 else RED)
	for i in 13:
		var x := (i-6)*.42
		block(Vector3(x,1.4,-5.7),Vector3(.28,2.8+cos(i*1.13),.28),tone,"pole")
		block(Vector3(x,2.78+.5*cos(i*1.13),-5.7),Vector3(.31,.1,.31),GOLD,"pole")
	for i in range(32):
		var angle := TAU*i/32
		block(Vector3(2.4*sin(angle),3.7+2.4*cos(angle),-5.1),Vector3(.07,.26 if i%4 else .48,.08),RED if i%4 else GOLD,"box",Vector3(0,0,-angle))
	for i in 6:
		dials.append(ink.shape(self,Vector3(.65*(i-2.5),.8,-1.7),Vector3(.55,.28,.8),tone))
	shadow = stalker()
	shadow.position = Vector3(3,0,-4)
	friend = ink.shape(self,Vector3(-1,.8,-1.8),Vector3(.42,.31,.27),GOLD,"gem")
	for x in [-1,1]:
		ink.shape(friend,Vector3(.21*x,.10,.39),Vector3.ONE*.16,BLACK,"gem")
		ink.shape(friend,Vector3(.47*x,0,0),Vector3(.23,.45,.44),tone,"gem")
	bake()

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
	moon(world)
	light(["87dcff","80fce0","ffb084","6dceff","ff7889","ffd186"][world])
	var tone: String = PALETTE[world]
	block(Vector3(0,-4,-12),Vector3(100,.22,100),"12243a")
	for i in walk.points.size():
		var p: Vector3 = walk.points[i]
		block(p-Vector3.UP*.24,Vector3(2.9,.46,2.9),tone)
		block(p-Vector3.UP*2.1,Vector3(.9,4,.9),BLACK,"pole")
		if i==0: continue
		var mid: Vector3 = (p+walk.points[i-1])*.5
		var d: Vector3 = (p-walk.points[i-1]).normalized()
		var side := d.cross(Vector3.UP)
		for j in 9:
			block(mid+d*(j-4)*.42-Vector3.UP*.06,Vector3.ONE*.10+side.abs()*2.68+d.abs()*.31,"293849" if j%2 else "3b4754")
		for sg in [-1,1]:
			var q: Vector3 = mid+side*1.35*sg
			block(q+Vector3.UP*.07,d.abs()*2.1+Vector3(.08,.14,.08),GOLD)
			block(q+Vector3.UP*.5,Vector3(.11,1,.11),BLACK)
			block(q+Vector3.UP*1.04,Vector3(.13,.12,.13),LIGHT)
			var out: Vector3 = q+side*sg*1.05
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
	var rope := preload("res://scripts/grapple.gd")
	block(rope.ROPE+Vector3.UP*1.6,Vector3(.048,3.2,.048),GOLD,"pole")
	for i in 12:
		block(rope.ROPE+Vector3.UP*(.20+i*.23),Vector3(.082,.045,.082),LIGHT if i%2 else BLACK,"pole")
	block(rope.ROPE+Vector3.UP*3.23,Vector3(3.4,.15,.18),BLACK)
	lens=ink.shape(self,rope.LENS,Vector3.ONE*.2,LIGHT,"gem")
	socket=ink.shape(self,rope.SOCKET,Vector3(.3,.08,.3),GOLD,"pole")
	block(rope.SOCKET-Vector3.UP*.56,Vector3(.1,1.1,.1),BLACK,"pole")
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
	monster = stalker()
	var style:int=walk.hunter.kind
	for s in [-1,1]:
		var color:String=[RED,"37eed1","ffbf57","ce9bff"][style%4]
		var signet=ink.shape(monster,Vector3(s*.35,1.86,.02),Vector3(.07,.38+.115*(style%4),.15),color,"roof")
		signet.rotation.z=s*(.25+.29*(style/4))
		for j in 1+style/4:
			ink.shape(monster,Vector3(s*(.29-j*.04),.62+j*.21,.19),Vector3(.18,.044,.08),color).rotation.z=s*.48
		ink.shape(monster,Vector3(s*.12,1.71,.245),Vector3(.048,.18,.04),"fff6ac","roof").rotation.z=PI
	match world:
		1:
			for side_sign in [-1,1]:
				for row in 3:
					ink.shape(monster,Vector3(side_sign*.6,1.3+row*.27,0),Vector3(1,.08,.08),tone).rotation.z=side_sign*(row-1)*.52
		2:
			ink.shape(monster,Vector3(0,2.46,0),Vector3(.58,.68,.58),RED,"roof")
			ink.shape(monster,Vector3(0,1.83,.287),Vector3.ONE*.15,RED,"gem")
		3:
			for k in 6:
				ink.shape(monster,Vector3(0,2.55+k*.16,0),Vector3(.5,.12,.4),tone if k%2 else GOLD).rotation.y=k*.45
		4:
			ink.shape(monster,Vector3(0,1.73,.26),Vector3(.27,.2,.08),"e4b898","gem")
			ink.shape(monster,Vector3(0,2.2,0),Vector3(.84,.09,.63),RED,"pole")
		5:
			for k in 12:
				ink.shape(monster,Vector3(.53*sin(k*PI/6),1.85+.53*cos(k*PI/6),0),Vector3.ONE*.18,GOLD,"gem")
	egg = ink.shape(self,walk.extra_artifact()+Vector3.UP*.15,Vector3(.31,.1,.19),"775041")
	for i in [-1,1]: ink.shape(egg,Vector3(.22*i,.55,0),Vector3(.22,.15,.38),GOLD,"pole")
	token = ink.shape(self,Vector3.ZERO,Vector3.ONE*.44,GOLD,"gem")
	for j in 2:
		ink.shape(token,Vector3(0,.94+j*.28,0),Vector3(.65,.12,.65),LIGHT,"pole")
	gem = ink.shape(self,walk.relic()+Vector3.UP*.7,Vector3(.23,.37,.23),LIGHT,"gem")
	bake()

func city():
	port_view=preload("res://scripts/harbour_view.gd").new()
	port_view.build(self)
	light("a2dafa")
	block(Vector3(10,19,-64),Vector3.ONE*11,"fff6ac","gem")
	for x in range(-2,3):
		block(Vector3(12*x,-.23,-30),Vector3(8,.44,69),"233042")
		for i in range(34): block(Vector3(12*x,.015,3-i*2),Vector3(.09,.025,1),GOLD)
	for z in 6: block(Vector3(0,-.26,-12*z),Vector3(55,.48,8),"253547")
	for x in [-18,-6,6,18]:
		for z in range(-54,0,12):
			var h := 10+sin(x+z*.3)*4
			block(Vector3(x,h*.5,z),Vector3(4.1,h,4.1),BLACK)
			block(Vector3(x,h,z),Vector3(4.35,.13,4.35),RED)
			for i in range(1,int(h)):
				for j in [-1,1]:
					block(Vector3(x+j,i,z+2.07),Vector3(.78,.32,.04),GOLD if (i+j)%3==0 else "32667a")
					block(Vector3(x+2.07*j,i,z),Vector3(.04,.32,2.9),LIGHT if i%4==0 else "32667a")
			var col: String=[LIGHT,"ff6162","72bdff","fb90c4","ffbf57"][absi(z)/12]
			for signum in [-1,1]:
				var curb:=Vector3(x+signum*2.15,0,z)
				block(curb+Vector3.UP*2.86,Vector3(.11,.18,4.35),col)
				block(curb+Vector3.UP*1.1,Vector3(.12,2.2,1.05),"33496b")
				for k in 6:
					block(curb+Vector3(signum*.04,3.5+k*.28,1.7),Vector3(.14,.1,.48),col)
				for k in [-1,1]:
					var lamp:=Vector3(x+signum*2.17,0,z+k*2.17)
					block(lamp+Vector3.UP*1.72,Vector3(.075,3.44,.075),BLACK)
					block(lamp+Vector3.UP*3.48,Vector3(.28,.11,.28),"fff6ac","pole")
	for i in 3:
		var mark=ink.shape(self,Vector3.ZERO,Vector3(.86,1.5,.86),LIGHT,"roof")
		for k in 3: ink.shape(mark,Vector3.UP*(.88+.23*k),Vector3(.95,.05,.95),GOLD,"pole")
		jobs.append(mark)
	water = ink.shape(self,Vector3(0,-1,-47),Vector3(60,.2,36),"147680")
	for p in preload("res://scripts/tide.gd").CARGO:
		var box = ink.shape(self,p+Vector3.UP*.66,Vector3.ONE*1.2,GOLD)
		ink.shape(box,Vector3.ZERO,Vector3(1.02,.16,1.02),RED)
		cargo.append(box)
	block(Vector3(0,2.95,2),Vector3(7,.5,4),LIGHT)
	for x in [-3,3]: block(Vector3(x,1.5,2),Vector3(.28,3,.28),LIGHT)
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
