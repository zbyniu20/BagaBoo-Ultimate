extends RefCounted

# Construct outside the first walkable span. Use the same static material
# groups as the level so the decoration creates no per-frame callbacks.
static func draw(w,k):
	var c=["72bdff","37eed1","ffbf57","beacf5","d990aa","d99d57"][k]
	var dark=["223652","21483f","713b52","403356","592644","524437"][k]
	for s in [-1,1]:
		# Break the paired portal silhouette without adding scenery.
		var origin=Vector3(s*3.48,2.95,-5.7)
		match k:
			1: origin=Vector3(s*2.92,2.5+.47*s,-4.75+1.35*s)
			2: origin=Vector3(s*3.94,3.35+.8*s,-6.+1.2*s)
			3: origin=Vector3(s*2.72,2.65,-6.8+1.97*s)
			4: origin=Vector3(s*3.12,2.4,-5.1)
			5: origin=Vector3(s*4.12,3.08-.86*s,-6.3-1.6*s)
		match k:
			0: # stacked radio insulators with drooping cables
				for i in 9:
					w.block(origin+Vector3.UP*(i*.31-.74),Vector3(.51,.095,.51),c if i%3==0 else dark,"pole")
					w.block(origin+Vector3.UP*(i*.31-.6),Vector3(.19,.27,.19),dark,"pole")
				if s==1: continue
				for i in 21:
					var f=i*.05
					w.block(Vector3(6.96*f-3.48,4.52-2.1*f*(1.-f),-5.68),Vector3(.39,.046,.046),c if i%5==0 else dark,"box",Vector3(0,0,(f-.5)*.57))
			1: # seed pods
				for i in 6:
					var tip=origin+Vector3(sin(i*2.)*.48,cos(i*3.)*.72,-i*.79)
					w.block(tip+Vector3.UP*1.14,Vector3(.042,2.3,.042),dark)
					w.block(tip,Vector3(.35,.68,.39),c if i%2 else "efab49","gem")
					w.block(tip+Vector3.UP*.36,Vector3(.5,.32,.49),dark,"roof")
			2: # pinwheel marquee
				for j in 18:
					var f=TAU*j/18
					var p=origin+Vector3(sin(f),cos(f),0)*1.44
					w.block(p,Vector3(.48,.16,.15),c if j%2 else "cd4757","box",Vector3(0,0,-f))
					if j%3==0: w.block((p+origin)*.5,Vector3(.055,1.48,.07),dark,"box",Vector3(0,0,-f))
			3: # broken pages caught in an updraft
				for i in 17:
					var f=i*.67
					w.block(origin+Vector3(cos(f)*.57,i*.22-1.42,sin(f)*.62),Vector3(.39,.038,.27),c if i%4==0 else "8397c0","box",Vector3(.32,f,.41*cos(f)))
			4: # layered velvet curtains
				for i in 12:
					w.block(origin+Vector3(s*(i*.17-.53),0.,.23*sin(i*1.57)),Vector3(.27,4.15,.28),dark if i%2 else "a53457","pole")
					w.block(origin+Vector3(s*(i*.17-.53),.67+.54*sin(i*.31),.42),Vector3(.23,.18,.18),c,"gem")
			5: # alternating escapement teeth
				for i in 24:
					var f=i*TAU/24
					w.block(origin+Vector3(sin(f),cos(f),0)*1.41,Vector3(.22,.55 if i%3==0 else .32,.19),c if i%3==0 else "be7833","box",Vector3(0,0,-f))
				for i in 3: w.block(origin,Vector3(.11,2.55,.14),dark,"box",Vector3(0,0,s*.38+i*PI/3))
