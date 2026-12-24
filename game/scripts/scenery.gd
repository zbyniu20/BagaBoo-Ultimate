extends RefCounted
const Decor=preload("res://scripts/lanterns.gd")
const DARK:="11162b"
const RUST:="905038"
const BRASS:="c57947"
const PAPER:="ffe1ae"

# Static geometry goes through Works' shared material batches.
static func beam(w,a:Vector3,b:Vector3,width:float,tone:String):
	var span:=b-a
	var rot:=Basis(Quaternion(Vector3.UP,span.normalized())).get_euler()
	w.block((a+b)*.5,Vector3(width,span.length(),width),tone,"box",rot)

static func build(w,walk):
	var world:int=walk.sector
	var hue:String=Decor.COLOURS[world]
	var rng:=RandomNumberGenerator.new()
	rng.seed=walk.stage_id+521
	for i in range(1,walk.points.size()):
		if walk.basin and (i==1 or (i>walk.basin.first and i<=walk.basin.last)): continue
		var end:Vector3=walk.points[i]
		var d:Vector3=(end-walk.points[i-1]).normalized()
		var p:=end-2.*d
		var side:=d.cross(Vector3.UP)
		for s in [-1,1]:
			var foot:Vector3=p+side*1.31*s
			# Brass studs, inlaid direction markers and under-deck cross braces.
			for k in [-1,1]:
				w.block(foot+d*k*.78+Vector3.UP*.154,Vector3(.076,.03,.076),PAPER,"pole")
				beam(w,foot-Vector3.UP*.24,foot+d*k*1.63-Vector3.UP*1.51,.115,DARK)
			beam(w,p+side*s*.21-d*.98+Vector3.UP*.013,p-d*.78+Vector3.UP*.013,.025,hue)
		if (i+walk.stage_id)%[5,7,5,6,4,6][world]!=1: continue
		var crown:=p+Vector3.UP*(4.4+rng.randf_range(0,.65))
		for s in [-1,1]:
			var edge:Vector3=p+side*s*1.67
			var arch:Vector3=crown+side*s*1.65
			beam(w,edge-Vector3.UP*.7,arch,.17,DARK)
			beam(w,edge+Vector3.UP*2.98,crown,.14,BRASS)
			w.block(edge+Vector3.UP*2.36,Vector3(.24,.16,.24),hue)
			match world:
				0:
					# Power insulators, cables and two counterweights.
					for j in 4:
						w.block(edge+Vector3.UP*(2.63+j*.14),Vector3(.34,.095,.34),PAPER,"pole")
					for j in 5:
						var a:Vector3=arch-side*s*j*.33-Vector3.UP*(sin(j*PI/10)*.64)
						var b:Vector3=arch-side*s*(j+1)*.33-Vector3.UP*(sin((j+1)*PI/10)*.64)
						beam(w,a,b,.043,DARK)
					beam(w,arch,arch+d*1.8-Vector3.UP*.29,.06,DARK)
				1:
					for j in 6:
						var a:Vector3=arch+side*s*rng.randf_range(-1.28,.6)+d*rng.randf_range(-.93,.93)
						var b:=a-Vector3.UP*rng.randf_range(.55,1.3)
						beam(w,a,b,.034,RUST)
						w.block(a,Vector3(1.35,.8,1.17),"244539","gem")
						w.block(b,Vector3(.17,.28,.17),"ff6162" if j%3==0 else "97516b","gem")
				2:
					for j in 5:
						var a:Vector3=arch-side*s*(j+.5)*.33
						w.block(a-Vector3.UP*.42,Vector3(.33,.77,.33),PAPER if j%2 else "b9244a","roof",Vector3(PI,0,0))
						w.block(a-Vector3.UP*.88,Vector3.ONE*.12,hue,"gem")
					for j in 9: w.block(edge+Vector3.UP*(.39+j*.215),Vector3(.2,.07,.2),PAPER if j%2 else RUST,"pole")
				3:
					for j in 7:
						var a:Vector3=arch-side*s*(j+.5)*.23
						var b:=a-Vector3.UP*(1.+.42*cos(j*1.2))
						beam(w,a,b,.057,hue if j%3==0 else "32557c")
						w.block(b,Vector3(.12,.28,.12),PAPER,"roof",Vector3(PI,0,0))
				4:
					for j in 7:
						var a:Vector3=arch-side*s*(j+.5)*.235
						w.block(a-Vector3.UP*.48,Vector3(.54,1.46-j*.14,.54),"752853" if j%2 else "4e1738","gem")
						w.block(a-Vector3.UP*(1.18-j*.07),Vector3(.09,.21,.09),BRASS,"roof")
				5:
					for j in 10:
						var angle:=j*PI/10
						var a:Vector3=crown+side*s*1.5*sin(angle)+Vector3.UP*1.43*cos(angle)
						w.block(a,Vector3.ONE*(.36 if j%2 else .25),BRASS if j%3 else hue)
					beam(w,crown,crown+side*s*1.52,.083,RUST)
			if i==1 or i%4==0:
				# Oil lanterns flank the path. Light comes from emissive glass.
				var hook:Vector3=edge-side*s*.19
				beam(w,hook+Vector3.UP*1.9,hook+Vector3.UP*2.35,.022,BRASS)
				for k in [-1,1]:
					w.block(hook+Vector3.UP*(1.71+k*.19),Vector3(.29,.084,.29),BRASS,"pole")
				w.block(hook+Vector3.UP*1.71,Vector3(.18,.34,.18),hue,"pole")
		beam(w,crown-side*2.1,crown+side*2.1,.19,DARK)
	# Distant lights and constellations. No per-star scene nodes or lights.
	for i in 105:
		var a:=rng.randf_range(0.,TAU)
		var star:=Vector3(cos(a)*32,rng.randf_range(6.,22.),sin(a)*32-15)
		w.block(star,Vector3.ONE*rng.randf_range(.04,.15),PAPER if i%5 else hue)
