extends RefCounted

const Decor=preload("res://scripts/scenery.gd")
const Palette=preload("res://scripts/lanterns.gd")
const DARK:="11162b"
const COPPER:="c57947"
const PAPER:="ffe1ae"
var sector:int
var particles:MultiMeshInstance3D
var weather:ShaderMaterial
var next:=0.
var motif:=0
var beat:=0.
var reactive:=0.
var hue:String
var rest:Color
var score
const TUNES:=[
	[0,-1,1,2,-1,3,1,-1],[4,2,0,-1,1,0,2,-1],[1,2,3,5,3,-1,2,0],
	[4,-1,4,0,-1,2,-1,1],[5,3,-1,1,2,-1,0,1],[0,2,1,3,5,3,2,1],
	[4,0,-1,1,0,2,-1,3]]
func build(scene,w,audio):
	sector=w.sector if w else 6
	hue=Palette.COLOURS[sector] if w else "37eed1"
	rest=Color(Palette.MIST[sector] if w else "383451")
	score=audio
	var rng:=RandomNumberGenerator.new()
	rng.seed=895+sector
	particles=MultiMeshInstance3D.new()
	scene.add_child(particles)
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.instance_count=96
	var box:=BoxMesh.new()
	box.size=Vector3(.018,.19,.018) if sector in [0,3,6] else Vector3(.045,.037,.025)
	mm.mesh=box
	for i in mm.instance_count:
		var at:=Vector3(rng.randf_range(-11,11),rng.randf_range(-3,9),rng.randf_range(-11,11))
		mm.set_instance_transform(i,Transform3D(Basis(Vector3.FORWARD,rng.randf_range(-.24,.24)),at))
	particles.multimesh=mm
	particles.custom_aabb=AABB(Vector3(-380,-10,-452),Vector3(760,28,530))
	particles.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	weather=ShaderMaterial.new()
	weather.shader=preload("res://scripts/drift.gdshader")
	weather.set_shader_parameter("tint",Color(hue))
	weather.set_shader_parameter("rate",[4.,.54,.8,6.,.32,-.64,4.7][sector])
	particles.material_override=weather

func tick(t:float,at:Vector3,env,alert:bool,quiet:bool):
	if t<next: return
	next=t+.08
	if alert: reactive=1.
	else: reactive=maxf(0.,reactive-.055)
	particles.visible=not quiet
	if not quiet:
		var front:=.5+.5*sin(t*.17+sector)
		weather.set_shader_parameter("origin",at)
		weather.set_shader_parameter("coverage",.25+.75*front)
		env.fog_density=.014+.013*front
		env.fog_light_color=rest.lerp(Color("9e493e"),reactive*.21)
	else:
		env.fog_density=.019
		env.fog_light_color=rest
	if t>=beat:
		beat=t+[.62,.75,.39,.66,.54,.48,.59][sector]*(.8 if alert else 1.)
		var note:int=TUNES[sector][motif%8]
		if note>=0:
			score.melody(note,at+Vector3(sin(motif*PI*.25)*3,1.8,-2),quiet)
		motif+=1

static func landmark(w,walk):
	var region:int=walk.sector
	var col:String=Palette.COLOURS[region]
	var p:=Vector3(0,7,-17)
	# Keep the entire skyline above the climbable zone.
	match region:
		0:
			for s in [-1,1]:
				var mast:=p+Vector3(s*6.,-3,0)
				for k in [-1,1]:
					Decor.beam(w,mast+Vector3.RIGHT*k,mast+Vector3.UP*11,.22,COPPER)
				for j in 10:
					w.block(mast+Vector3.UP*j,Vector3(2.-j*.13,.09,.18),col if j%3==0 else DARK)
				w.block(mast+Vector3.UP*11,Vector3.ONE*.46,"ff6162","gem")
			for j in 25:
				var x:float=(j-12)*.5
				w.block(p+Vector3(x,.13*x*x,0),Vector3(.56,.14,.15),col,"box",Vector3(0,0,atan(.26*x)))
		1:
			for j in 11:
				var q:=p+Vector3((j-5)*2.,2.+sin(j*3.),cos(j)*3)
				w.block(q,Vector3(5,3,5),"397263","gem")
				for k in 4:
					var v:=q+Vector3(k-.5,-2.5+.52*cos(j+k),k*.54)
					Decor.beam(w,q,v,.059,COPPER)
					w.block(v,Vector3(.53,1.1,.53),col if j%3 else "ff6162","gem")
		2:
			p.y=10.
			for i in 48:
				var a:=i*TAU/48
				var q:=p+Vector3(5*sin(a),5*cos(a),0)
				w.block(q,Vector3(.7,.19,.31),PAPER if i%2 else col,"box",Vector3(0,0,-a))
				if i%4==0:
					Decor.beam(w,p,q,.11,COPPER)
					w.block(q+Vector3.DOWN*.43,Vector3(1,.81,.9),col,"roof",Vector3(PI,0,0))
			w.block(p,Vector3.ONE*1.7,"ffbf57","gem")
		3:
			for k in 21:
				var point:=p+Vector3(k-10,cos(k*2)*.7,sin(k)*2.)
				w.block(point,Vector3(.8,2.7,.76),"32557c","roof",Vector3(PI,0,0))
				var bend:=point+Vector3(.8,2.,0)
				Decor.beam(w,point,bend,.092,col)
				Decor.beam(w,bend,point+Vector3.UP*5.,.13,PAPER)
		4:
			for s in [-1,1]:
				for i in 11:
					w.block(p+Vector3(s*(4+i*.52),3.,sin(i)),Vector3(.83,11.,.74),"752853" if i%2 else "4e1738","pole")
				var eye:=p+Vector3(s*1.23,.7,0)
				w.block(eye,Vector3(2.4,.86,.54),PAPER,"gem",Vector3(0,0,s*.34))
				w.block(eye+Vector3.BACK*.23,Vector3.ONE*.58,DARK,"gem")
				Decor.beam(w,eye+Vector3.DOWN,eye+Vector3(-s*.92,-2,0),.18,col)
		5:
			for j in 3:
				var q:=p+Vector3((j-1)*6,2.,-3*abs(j-1))
				var r:=3. if j==1 else 2.4
				for i in 32:
					var a:=i*TAU/32
					w.block(q+Vector3(sin(a),cos(a),0)*r,Vector3(.46,.22 if i%2 else .65,.48),COPPER if i%2 else col,"box",Vector3(0,0,-a))
				Decor.beam(w,q,q+Vector3((j-1)*1.5,1.74,0),.14,PAPER)
				Decor.beam(w,q,q+Vector3(-1.32,-.74,0),.19,PAPER)
