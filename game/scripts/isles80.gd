extends Node3D
const C=preload("res://scripts/charts80.gd")
const NAVY="192440"
const WHITE="ffe6ae"
var layers={}
var focus=-1
var arena=-1
var obstacles=[]
var decor
var signpost
var target
var halo
var ink
var broken={}
var quiet=false
var lamp
func part(p,s,color,k=0,yaw=0.,tilt=0.):
	if not layers.has(k): layers[k]=[]
	layers[k].append([Transform3D(Basis(Vector3.UP,yaw)*Basis(Vector3.FORWARD,tilt)*Basis.from_scale(s),p),Color(color)])
static var shared145={}
func bake(root):
	for k in layers:
		var inst=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		if not shared145.has(k):
			var m
			match k:
				1,2:
					m=CylinderMesh.new()
					m.radial_segments=9
					m.rings=0
					m.height=1
					m.top_radius=.04 if k==1 else .5
				3:
					m=SphereMesh.new()
					m.radial_segments=8
					m.rings=3
				_: m=BoxMesh.new()
			var mat=StandardMaterial3D.new()
			mat.vertex_color_use_as_albedo=true
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED if k==4 else BaseMaterial3D.SHADING_MODE_PER_VERTEX
			m.material=mat
			shared145[k]=m
		mm.mesh=shared145[k]
		mm.instance_count=layers[k].size()
		for i in layers[k].size():
			mm.set_instance_transform(i,layers[k][i][0])
			mm.set_instance_color(i,layers[k][i][1])
		inst.multimesh=mm
		inst.cast_shadow=0
		inst.custom_aabb=mm.get_aabb()
		root.add_child(inst)
	layers.clear()
func spire(p,c,h):
	part(p+Vector3.UP*h*.48,Vector3(2.4,h,2.4),NAVY,2)
	for y in [.16,.73,.96]:
		part(p+Vector3.UP*h*y,Vector3(2.85,.21,2.85),c,2)
	part(p+Vector3.UP*h,Vector3(3.55,.48,3.55),"484569",2)
	part(p+Vector3.UP*(h+1.16),Vector3(1.7,1.93,1.7),c,3)
	part(p+Vector3.UP*(h+3.46),Vector3(3.7,3.2,3.7),NAVY,1)
func build(a,room=-1):
	ink=a.island
	quiet=a.setting("quiet_effects")
	arena=room
	a.add_child(self)
	var moon=DirectionalLight3D.new()
	moon.rotation_degrees=Vector3(-39,-38,0)
	moon.light_color=Color("f1e5ff")
	moon.light_energy=1.36
	moon.shadow_enabled=false
	add_child(moon)
	decor=Node3D.new()
	add_child(decor)
	if room<0:
		part(Vector3.DOWN*.87,Vector3(900,1,900),"19506b")
		for i in 12:
			var p=C.centre(i)
			part(p-Vector3.UP,Vector3(114,2,152),["30405a","323952","293f4b"][i%3])
			if i%4!=3: bridge(p+Vector3.RIGHT*62,0.)
			if i<8: bridge(p+Vector3.BACK*83,PI/2.)
			for s in [-1,1]:
				for d in [-1,1]:
					var q=p+Vector3(s*54,0,d*70)
					spire(q,C.TINT[i],7+i%4*3)
		for j in 80:
			var p=C.site(j)
			var col=C.TINT[j%12]
			part(p+Vector3.DOWN*.04,Vector3(7,.22,7),NAVY,2)
			part(p+Vector3.UP*.087,Vector3(5,.04,5),col,2)
			for s in [-1,1]: part(p+Vector3(s*2.7,1.86,0),Vector3(.32,3.8,.32),"464560")
			part(p+Vector3.UP*3.86,Vector3(6,.28,.48),col,4)
	elif room>=12:
		preload("res://scripts/echo96.gd").scenery(self,room-12)
	else:
		build_room(room)
	bake(self)
	beacon(a)
func beacon(a):
	target=Node3D.new()
	add_child(target)
	halo=ink.shape(target,Vector3(0,1.5,0),Vector3(.65,.65,.65),"ffbf57")
	halo.rotation.z=PI*.25
	ink.shape(target,Vector3(0,.035,0),Vector3(2.65,.06,2.65),"37eed1","pole")
	ink.shape(target,Vector3(0,3.9,0),Vector3(.074,4.5,.074),"ffbf57","pole")
	signpost=Label3D.new()
	target.add_child(signpost)
	signpost.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	signpost.position.y=2.57
	signpost.font_size=42
	signpost.pixel_size=.007
	signpost.outline_size=11
	target.hide()
func bridge(p,r):
	var b=Basis(Vector3.UP,r)
	part(p-Vector3.UP*.31,Vector3(15,.62,8),"995a4d",0,r)
	for s in [-1,1]: part(p+b*Vector3(0,.04,3.86*s),Vector3(15,.08,.19),WHITE,4,r)
func update_detail(i):
	if i==focus or arena>=0: return
	focus=i
	for o in decor.get_children(): o.free()
	obstacles.clear()
	var p=C.centre(i)
	var accent=C.TINT[i]
	harbour(p,accent,i)
	# Distinct skyline at each port, inside the existing boundary. Shared instance batches.
	for side in [-1,1]:
		var origin=p+Vector3(side*46,0,-59)
		var height=10.+i*.75
		match i%4:
			0:
				for x in 5:
					part(origin+Vector3(2*x-4,height*.5+2*sin(x),0),Vector3(1.7,height+4*sin(x),2.4),NAVY,2)
					part(origin+Vector3(2*x-4,height+2*sin(x),0),Vector3(2,.38,2.7),accent,4)
			1:
				for ring in 3:
					for n in 16:
						var r=n*TAU/16.
						part(origin+Vector3(sin(r)*5,6+cos(r)*5,ring),Vector3(2,.42,.55),accent if ring==1 else NAVY,0,0,r)
			2:
				for n in 6:
					part(origin+Vector3.UP*(n*2.1+1.),Vector3(8.-n,2.,8.-n),NAVY,0,n*.3)
					part(origin+Vector3.UP*(n*2.1+2.),Vector3(8.15-n,.2,8.15-n),accent,4,n*.3)
			3:
				for n in 8:
					part(origin+Vector3(n-4,height*.38,0),Vector3(1.15,height+cos(n)*3,1.15),accent if n%3==0 else NAVY,1,0,(n-4)*.23)
	for axis in [0.,PI/2]:
		var side=Basis(Vector3.UP,axis)
		for s in [-1,1]: part(p+side*Vector3(0,.02,3.2*s),Vector3(110,.03,.13),accent,4,axis)
	for j in range(i,80,12):
		var q=C.site(j)
		var rot=(q-p).signed_angle_to(Vector3.BACK,Vector3.UP)
		for side in [-1,1]:
			var x=q+Vector3(2.72*side,0,0)
			part(x+Vector3.UP*3.3,Vector3(.69,.7,.69),WHITE,3)
			part(x+Vector3.UP*4.29,Vector3(1.2,1.1,1.2),accent,1)
		for step in 10:
			var at=p.lerp(q,(step+1)/11.)
			part(at+Vector3.UP*.023,Vector3(.83,.03,1.36),accent,0,-rot)
	for j in 68:
		var z=Vector3(sin(29.3*j+i)*52,0,cos(12.13*j+i)*67)
		if minf(absf(z.x),absf(z.z))<6: continue
		var q=p+z
		var keep=true
		for route_id in range(i,36,12):
			for task in 6:
				if q.distance_squared_to(C.route(route_id,task))<12: keep=false
		for k in range(i,80,12):
			if q.distance_squared_to(C.site(k))<28: keep=false
		if not keep: continue
		var h=2.+absf(cos(j*2.7))*4
		match i%4:
			0:
				part(q+Vector3.UP*h*.42,Vector3(2,h,2),"565779",1,0.,.1)
				part(q+Vector3.UP*h*.85,Vector3(.59,1.6,.59),accent,1)
			1:
				part(q+Vector3.UP*h*.45,Vector3(.54,h,.54),"552d46",2)
				part(q+Vector3.UP*h,Vector3(3.5,2.8,3.5),accent,3)
				part(q+Vector3(.8,h+.9,0),Vector3(2.6,2.,2.6),"76376a",3)
			2:
				part(q+Vector3.UP*h*.47,Vector3(.82,h,.82),"57739a",0,j,.32)
				part(q+Vector3.UP*h,Vector3(1.8,.23,1.8),accent,2)
			3:
				part(q+Vector3.UP*h*.45,Vector3(2.,h,2.),"5e4561",2)
				part(q+Vector3.UP*h,Vector3(3.,2,3.),accent,1)
		obstacles.append(q)
	bake(decor)
func build_room(i):
	var col=C.TINT[i]
	preload("res://scripts/venues81.gd").build(self,i,col)
	# Keep the arena shell separate from the destructible cover.
	bake(self)
	refresh()
func refresh():
	for node in decor.get_children(): node.free()
	for j in obstacles.size():
		if broken.has(j): continue
		var q=obstacles[j]
		preload("res://scripts/venues81.gd").cover(self,q,arena,C.TINT[arena],j)
	bake(decor)
func clear_at(p):
	if arena<0 and not C.clear_land(p): return false
	if arena>=0 and maxf(absf(p.x),absf(p.z))>19.9: return false
	for i in obstacles.size():
		if not broken.has(i) and p.distance_squared_to(obstacles[i])<1.6: return false
	return true

# All trim and lights are part of the existing five instance batches.
func harbour(p,c,i):
	var base=Color(c)
	var wood=base.lerp(Color("51254c"),.64)
	var stone=Color("30334c")
	var radius=9.4
	for j in 24:
		var r=j*TAU/24
		var b=Basis(Vector3.UP,r)
		part(p+b*Vector3(0,.026,-radius*.69),Vector3(radius*.174,.024,.14),c,4,r)
		part(p+b*Vector3(0,.028,-radius*.63),Vector3(.25,.03,.58),WHITE if j%3==0 else wood,0,r)
		if j%3==0: continue
		var q=p+b*Vector3(0,0,-radius)
		var h=2.8+float((j+i)%3)*.51
		part(q+Vector3.UP*h*.48,Vector3(.4,h,.4),stone,0,r)
		part(q+Vector3.UP*.38,Vector3(.87,.75,.87),wood,0,r)
		for y in [.81,h-.15]: part(q+Vector3.UP*y,Vector3(.61,.12,.61),c,4,r)
		part(q+Vector3.UP*(h+.34),Vector3(.61,.84,.61),WHITE,4,r,.08)
		part(q+Vector3.UP*(h+.94),Vector3(1.28,.6,1.28),wood,1,r)
		obstacles.append(q)
	for k in 4:
		var r=k*PI*.5
		var b=Basis(Vector3.UP,r)
		var q=p+b*Vector3(0,0,-radius)
		var col=Color("ffa959") if k==0 else base
		for side in [-1,1]:
			var x=q+b*Vector3(side*3.86,0,0)
			part(x+Vector3.UP*2.85,Vector3(.76,5.7,.76),wood,0,r)
			for y in [.23,1.,4.7,5.42]:
				part(x+Vector3.UP*y,Vector3(.94,.15,.94),col,4,r)
			part(x+b*Vector3(-side*.65,4.19,0),Vector3(.21,2.38,.26),col,4,r,-side*.67)
			obstacles.append(x)
			for n in 3:
				var tip=q+b*Vector3(side*(4.4+n*.4),5.98+n*.31,0)
				part(tip,Vector3(1.25,.25,1.73),wood,0,r,-side*.43)
				part(tip+Vector3.UP*.14,Vector3(1.25,.09,1.77),col,4,r,-side*.43)
		for n in 3:
			part(q+Vector3.UP*(4.95+n*.52),Vector3(9+n,.43,1.33),wood if n<2 else stone,0,r)
			part(q+Vector3.UP*(5.17+n*.52),Vector3(9+n,.065,1.36),col,4,r)
		part(q+Vector3.UP*5.61,Vector3(1.62,1.62,1.65),stone,0,r,PI/4)
		part(q+Vector3.UP*5.61,Vector3(1.18,1.18,1.71),col,4,r,PI/4)
		part(q+Vector3.UP*5.61,Vector3(.64,.64,1.77),stone,0,r,PI/4)
		for n in 31:
			var u=p+b*Vector3(0,.017,-(n+1)*1.61)
			part(u,Vector3(5.85,.02,1.55),stone.lerp(wood,.12*(n%3)),0,r)
			for side in [-1,1]:
				part(u+b*Vector3(2.74*side,.026,0),Vector3(.11,.022,1.28),WHITE if n%4==0 else c,4,r)
	for j in 24:
		var r=(j+.5)*TAU/24
		var b=Basis(Vector3.UP,r)
		var q=p+b*Vector3(0,0,-(27+7*sin(j*9.8)))
		if (q-p).abs().x<5 or (q-p).abs().z<5: continue
		for n in 5:
			var x=q+b*Vector3(n*.39,0,sin(n*2.))
			var h=1.+.65*sin(j*25+n)+n*.16
			part(x+Vector3.UP*h*.5,Vector3(.36,h,.32),wood.lerp(base,n*.16),1,r,.18*(n-2))
			part(x+Vector3.UP*h,Vector3(.12,.15,.12),WHITE,4,r)
