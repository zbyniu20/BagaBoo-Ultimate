extends RefCounted
const Beam=preload("res://scripts/scenery.gd")
const GOLD:="ffbf57"
const LIGHT:="fff6ac"
const DARK:="1b2540"
const BLUE:="37eed1"

# The skyline is a backdrop, not a second streamed city. Static parts share materials.
static func night(w,hue:String,deck:float):
	var rng:=RandomNumberGenerator.new()
	rng.seed=451
	for i in 26:
		var theta:=i*TAU/26.
		var p:=Vector3(17*sin(theta),deck-5.,17*cos(theta))
		var h:=rng.randf_range(5.5,12.)
		w.block(p+Vector3.UP*h*.5,Vector3(3.9,h,3.8),DARK)
		w.block(p+Vector3.UP*h,Vector3(4.1,.19,4.04),hue)
		if i%4==0:
			w.block(p+Vector3.UP*(h+1.6),Vector3(.09,3.2,.09),DARK)
			w.block(p+Vector3.UP*(h+3.2),Vector3.ONE*.22,GOLD,"gem")
		var outward:=Vector3(sin(theta),0,cos(theta))
		var side:=Vector3(cos(theta),0,-sin(theta))
		for y in range(4,int(h)):
			for x in [-1,0,1]:
				if rng.randf()<.4: continue
				var q:Vector3=p+Vector3.UP*(y+.17)+side*x
				if absf(outward.z)>absf(outward.x): q.z=p.z-signf(outward.z)*1.92
				else: q.x=p.x-signf(outward.x)*1.96
				w.block(q,Vector3(.4,.45,.39),GOLD if (i+y)%4 else BLUE)
	var moon:=Vector3(-7,deck+8.65,-22)
	w.block(moon,Vector3.ONE*4.55,LIGHT,"gem")
	for i in 48:
		var a:=TAU*i/48
		w.block(moon+Vector3(2.82*cos(a),2.82*sin(a),0),Vector3(.082,.27,.12),GOLD,"box",Vector3(0,0,a))
		var star:=Vector3(rng.randf_range(-24,24),deck+rng.randf_range(6.,16.),-25)
		w.block(star,Vector3.ONE*rng.randf_range(.04,.16),LIGHT,"gem")
	for s in [-1,1]:
		var start:=Vector3(s*4.8,deck+4.4,-5.24)
		w.block(start-Vector3.UP*2.2,Vector3(.14,4.4,.15),DARK)
		var prev:=start
		for i in range(1,13):
			var t:=i/12.
			var pt:=start+Vector3(-s*4.8*t,-.73*sin(PI*.5*t),0)
			Beam.beam(w,prev,pt,.035,DARK)
			if i%2: w.block(pt+Vector3.DOWN*.19,Vector3(.19,.39,.19),GOLD if i%4==1 else BLUE,"gem")
			prev=pt

static func trim(w,hue:String,wing:=false):
	for s in [-1,1]:
		for i in 7:
			if wing and s<0 and i==3: continue
			var p:=Vector3(4.84*s,0,1.56*(i-3))
			w.block(p+Vector3.UP*1.93,Vector3(.18,3.86,.18),DARK)
			for y in [.21,2.38,3.47]: w.block(p+Vector3.UP*y,Vector3(.23,.12,.27),GOLD)
			Beam.beam(w,p+Vector3.UP*2.46,p+Vector3(-1.3*s,3.69,0),.15,DARK)
			w.block(p+Vector3(-.25*s,2.13,0),Vector3(.33,.51,.33),LIGHT,"gem")
		if not wing or s==1: w.block(Vector3(4.79*s,.46,0),Vector3(.1,.91,10.7),DARK)
		w.block(Vector3(1.43*s,.019,0),Vector3(.093,.025,10.68),GOLD)
		for j in 14:
			w.block(Vector3(1.26*s,.026,j*.74-4.9),Vector3(.19,.028,.19),hue,"box",Vector3(0,.78,0))
		for j in 3:
			w.block(Vector3(s*(1.15+j*1.45),3.64,0),Vector3(.15,.23,10.7),DARK)
			w.block(Vector3(s*(1.15+j*1.45),3.51,0),Vector3(.06,.046,10.7),GOLD)
	for i in 5: w.block(Vector3(0,3.62,(i-2)*2.12),Vector3(9.51,.19,.15),DARK)
