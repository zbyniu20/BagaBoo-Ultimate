extends RefCounted

# One static roof monument at the centre of each district.
const Beam=preload("res://scripts/scenery.gd")
const INK="18253b"
const WARM="ffbf57"
const SEA="37eed1"
const PAPER="fff6ac"
const ROSE="fb90c4"
const RUST="b54d37"
const HEIGHT=[4.,6.,5.,4.,16.,12.,4.,4.,5.]

static func build(w,id:int):
	var y:float=HEIGHT[id]
	var base:=Vector3.UP*y
	w.block(base,Vector3(4.7,.3,4.7),INK)
	match id:
		0: # Salt works wind pump
			w.block(base+Vector3.UP*2.52,Vector3(3.96,5.,3.96),PAPER,"pole")
			w.block(base+Vector3.UP*5.6,Vector3(4.3,1.9,4.3),RUST,"roof")
			var pivot:=base+Vector3(0,4.2,2.4)
			for i in 4:
				var a:=.34+PI*.5*i
				var d:=Vector3(cos(a),sin(a),0)
				var n:=Vector3(-d.y,d.x,0)
				Beam.beam(w,pivot,pivot+d*5.45,.18,INK)
				for k in 9:
					Beam.beam(w,pivot+d*(2.+k*.42),pivot+d*(2.+k*.42)+n*.95,.28,WARM)
		1: # Shipyard truss crane
			for s in [-1,1]:
				Beam.beam(w,base+Vector3(s*1.9,0,0),base+Vector3(0,10,0),.44,WARM)
				w.block(base+Vector3(2.,9.+s*.57,0),Vector3(18.,.24,.68),WARM)
			for i in 16:
				w.block(base+Vector3(-5.5+i,9.,0),Vector3(.14,1.49,.18),RUST,"box",Vector3(0,0,.68 if i%2 else -.68))
			w.block(base+Vector3(-3.2,7.98,0),Vector3(3,1.72,2.4),INK)
			w.block(base+Vector3(-3.2,8.2,1.22),Vector3(2.5,.65,.1),SEA)
			Beam.beam(w,base+Vector3(8,9,0),base+Vector3(8,1,0),.085,INK)
			w.block(base+Vector3(8,.8,0),Vector3.ONE*.76,WARM,"gem")
		2: # Night bazaar pagoda
			for i in 3:
				var p:=base+Vector3.UP*i*2.7
				w.block(p+Vector3.UP,Vector3(3.8-.48*i,2.,3.8-.48*i),RUST)
				for k in range(-2,3):
					w.block(p+Vector3(k*.52,1.1,1.91-.24*i),Vector3(.32,1.24,.09),WARM)
				w.block(p+Vector3.UP*2.45,Vector3(7.-i,1.9,7.-i),INK,"roof")
				for s in [-1,1]: w.block(p+Vector3(s*(2.5-.44*i),1.7,1.46),Vector3(.65,1.23,.65),ROSE,"gem")
		3: # Furnace stacks
			for i in 3:
				for k in 7:
					var d:=1.52-.096*k
					w.block(base+Vector3((i-1)*1.48,(k+.5)*(1.2+.49*i),0),Vector3(d,1.23+.49*i,d),WARM if k==6 else RUST if k%2 else INK,"pole")
		4: # Setback tower and illuminated crown
			for i in 5:
				w.block(base+Vector3.UP*(.88+i*1.52),Vector3(4.-i*.69,1.6,4.-i*.69),INK)
				w.block(base+Vector3.UP*(1.55+i*1.52),Vector3(4.1-i*.69,.14,4.1-i*.69),SEA)
			w.block(base+Vector3.UP*9.,Vector3(.14,5.,.14),PAPER)
		5: # Bell tower
			for s in [-1,1]:
				w.block(base+Vector3(1.59*s,2,0),Vector3(.48,4.,1.4),INK)
				w.block(base+Vector3(1.59*s,5.,0),Vector3(1.52,4.6,1.52),WARM,"roof")
			w.block(base+Vector3.UP*4,Vector3(3.6,.41,1.82),INK)
			w.block(base+Vector3.UP*2.35,Vector3(2.57,2.9,2.57),WARM,"roof")
			w.block(base+Vector3.UP*.94,Vector3.ONE*.64,PAPER,"gem")
		6: # Observation wheel
			var axis:=base+Vector3.UP*7.
			for s in [-1,1]: Beam.beam(w,base+Vector3.RIGHT*s*2,axis,.31,INK)
			for i in 36:
				var a:=i*TAU/36
				var b:=a+TAU/36
				var p:=axis+Vector3(cos(a),sin(a),0)*6
				Beam.beam(w,p,axis+Vector3(cos(b),sin(b),0)*6,.19,SEA)
				if i%3==0:
					Beam.beam(w,axis,p,.074,PAPER)
					w.block(p+Vector3.DOWN*.43,Vector3(1.,1.,1.35),ROSE if i%2 else WARM)
		7: # Harbour clock facing the garage
			w.block(base+Vector3.UP*3.48,Vector3(3.65,7,3.65),"80443a")
			w.block(base+Vector3.UP*7,Vector3(4.56,.36,4.56),WARM)
			w.block(base+Vector3.UP*9.5,Vector3(4.68,5.1,4.68),"297a7d","roof")
			for s in [-1,1]:
				for t in [-1,1]:
					w.block(base+Vector3(1.711*t,3.54,1.81*s),Vector3(.174,7.072,.19),"a77249")
					w.block(base+Vector3(1.396*t,4.71,1.853*s),Vector3(.044,3.65,.083),WARM)
				for ring_y in [1.71,2.03,6.49,6.8]:
					w.block(base+Vector3(0,ring_y,1.832*s),Vector3(3.683,.079,.102),WARM)
				var p:=base+Vector3(0,4.93,1.86*s)
				w.block(p,Vector3(3.28,.13,3.28),INK,"pole",Vector3(PI*.5,0,0))
				for i in 12:
					var a:=i*TAU/12
					w.block(p+Vector3(1.29*sin(a),1.29*cos(a),s*.09),Vector3(.12,.34,.09),WARM,"box",Vector3(0,0,-a))
				Beam.beam(w,p+Vector3.BACK*s*.16,p+Vector3(.68,.76,s*.16),.14,PAPER)
				Beam.beam(w,p+Vector3.BACK*s*.16,p+Vector3(-.69,.2,s*.16),.16,PAPER)
		8: # A glass canopy floating over branching trunks
			for i in 7:
				var a:=i*TAU/7.
				var p:=base+Vector3(3*cos(a),4.+i%3,3*sin(a))
				Beam.beam(w,base,p,.36,"286666")
				w.block(p,Vector3(4.2,3.84,4.2),["247967","47977e","73c895"][i%3],"gem")
				w.block(p-Vector3.UP*1.41,Vector3.ONE*.58,SEA,"gem")
	# Strings terminate on the monument. Keep the low points above traffic.
	if id in [2,6]:
		for side in [-1,1]:
			var start:=base+Vector3(side*1.54,1.56,1.72)
			var end:=Vector3(side*13.,5.63,13.)
			var prev:=start
			for i in range(1,13):
				var t:=float(i)/12.
				var hook:=start.lerp(end,t)-Vector3.UP*sin(PI*t)*.92
				Beam.beam(w,prev,hook,.053,INK)
				if id==2:
					w.block(hook-Vector3.UP*.43,Vector3(.51,.81,.51),ROSE if i%2 else WARM,"pole")
					w.block(hook-Vector3.UP*.83,Vector3(.29,.12,.29),INK)
				else:
					w.block(hook-Vector3.UP*.31,Vector3(.45,.63,.45),[SEA,ROSE,WARM][i%3],"gem")
				prev=hook
			Beam.beam(w,end,base+Vector3(side*1.54,2.4,-1.7),.12,INK)
	w.bake()
