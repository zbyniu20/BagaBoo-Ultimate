extends RefCounted
# Local display frame. The only output is static scenery, never a collider.
const INK="182537"
const IRON="33465b"
const BRASS="b57348"
const BONE="ffe1ae"
const IVORY="e0c49c"
const OAK="603f34"
const DARK="0b1020"
const GLASS="305562"
const LAMP="ffbf57"
const A=preload("res://scripts/atelier52.gd")
var w
var base:Vector3
var yaw:float
func _init(world,origin:=Vector3.ZERO,angle:=0.):
	w=world
	base=origin
	yaw=angle

func put(x:float,y:float,z:float,sx:float,sy:float,sz:float,col:String,kind:="box",tilt:=0.,pitch:=0.):
	var pos=base+Vector3(x,y,z).rotated(Vector3.UP,yaw)
	w.block(pos,Vector3(sx,sy,sz),col,kind,Vector3(pitch,yaw,tilt))

func disk(x:float,y:float,z:float,r:float,h:float,col:String):
	put(x,y,z,r*2,h,r*2,col,"pole",0.,PI/2.)

func arch(x:float,y:float,z:float,r:float,height:float,width:float,depth:float,col:String,steps:=14):
	var last:=Vector2(r,0)
	for i in range(1,steps+1):
		var a:=PI*i/steps
		var point:=Vector2(r*cos(a),height*sin(a))
		var p:=(point+last)*.5
		put(x+p.x,y+p.y,z,last.distance_to(point)+width*.18,width,depth,col,"box",(point-last).angle())
		last=point

func cogs(x:float,y:float,z:float,r:float,n:int,phase:float,col:String):
	disk(x,y,z,r,.14,col)
	disk(x,y,z+.08,r*.78,.054,INK)
	for i in n:
		var t:=phase+TAU*i/n
		put(x+sin(t)*r,y+cos(t)*r,z,r*2.9/n,.23*r,.13,col,"box",-t)
		if i%2==0:
			put(x+sin(t)*r*.42,y+cos(t)*r*.42,z+.103,r*.12,r*.84,.044,col,"box",-t)
	disk(x,y,z+.15,.23*r,.134,IRON)
	disk(x,y,z+.226,.116*r,.038,IVORY)

func window(x:float,y:float,z:float,r:float,h:float,c:String):
	put(x,y,z,r*2,h,.11,c)
	arch(x,y+h*.5,z,r,r*.79,.09,.13,BRASS,8)
	for s in [-1,1]:
		put(x+s*r,y,z+.045,.095,h,.16,INK)
		put(x+s*r*.47,y,z+.085,.046,h,.065,IRON)
		put(x+s*r*.51,y+h*.5+r*.17,z,.92*r,r*.38,.073,c)
	put(x,y,z+.09,.052,h+r*.71,.072,BRASS)
	for f in [-.5,.05,.5]:
		put(x,y+f*h,z+.085,r*2,.056,.075,INK)

func booth(i:int,accent:String):
	var paint=["5a3037","284a60","743951","284540","3c5a50","42375c","593c31"][i]
	put(0,1.43,.094,1.77,1.03,.049,paint)
	put(0,2.13,.14,1.86,.34,.1,INK)
	for y in [.11,.75,.91,1.942,2.315]:
		put(0,y,.62 if y<1. else .18,1.85,.034,.055,BRASS)
	for s in [-1,1]:
		put(s*.904,1.2,.19,.12,2.4,.15,OAK)
		for y in [.21,.88,1.97,2.32]: put(s*.904,y,.19,.18,.084,.195,BRASS)
		put(s*.907,1.46,.274,.021,.84,.019,accent)
		put(s*.73,.43,.58,.051,.77,.081,BRASS)
	arch(0,2.33,.16,.9,.28 if i%2 else .46,.085,.19,BRASS,9)
	for n in 9:
		put((n-4)*.154,.431,.58,.135,.55,.051,paint if n%2 else OAK)
	put(0,.451,.631,.57,.292,.068,INK)
	for q in 3: put((q-1)*.139,.45,.67,.085,.14 if q==1 else .06,.027,BRASS)
	match i:
		0: # Valve radio, tuning scale, speakers
			for s in [-1,1]:
				disk(s*.47,1.51,.19,.302,.11,DARK)
				disk(s*.47,1.51,.252,.248,.041,BRASS)
				disk(s*.47,1.51,.281,.197,.035,IRON)
				disk(s*.47,1.51,.304,.092,.032,DARK)
			for j in 5: put(.067*(j-2),1.46,.19,.04,.32+.24*sin(j*.91),.067,IVORY)
		1: # Porcelain coils and an old field aerial
			for j in 3:
				var x=(j-1)*.46
				var h=.36 if j==1 else .0
				put(x,1.36+h*.5,.31,.09,.71+h,.09,BRASS,"pole")
				for k in 4: put(x,1.15+h+k*.1,.31,.245,.052,.245,IVORY,"pole")
				put(x,1.59+h,.31,.15,.13,.15,GLASS,"gem")
		2: # Wardrobe mirror and hangers
			disk(0,1.48,.21,.446,.09,BRASS)
			disk(0,1.48,.27,.39,.069,GLASS)
			for s in [-1,1]:
				put(s*.63,1.53,.23,.25,.48,.12,"c58573" if s==1 else "504659","roof")
				put(s*.63,1.814,.23,.046,.16,.062,BRASS)
				put(s*.067,1.52,.316,.044,.44,.015,"7497a1","box",-.67)
		3: # Mechanical interlocking, with three switch levers
			for j in 3:
				var x=(j-1)*.46
				put(x,1.48,.18,.36,.78,.093,INK)
				disk(x,1.671,.248,.133,.05,IVORY)
				put(x,1.68,.288,.019,.17,.025,DARK,"box",.47*(j-1))
				put(x,1.19,.315,.049,.45,.052,BRASS,"pole",0.,-.56+.43*j)
				put(x,1.34,.31-.1*j,.12,.12,.12,"c44d3b" if j==0 else IVORY,"gem")
		4: # Brass vault latch
			disk(0,1.46,.19,.435,.11,IRON)
			disk(0,1.46,.25,.358,.081,DARK)
			for j in 3: put(0,1.46,.31,.052,.84,.051,BRASS,"box",j*PI/3.)
			disk(0,1.46,.356,.133,.089,BRASS)
			for s in [-1,1]: put(s*.602,1.46,.217,.43,.106,.12,IVORY)
		5: # Twin tape reels
			for s in [-1,1]:
				disk(s*.38,1.576,.201,.322,.111,IVORY)
				for k in 5:
					var t=k*TAU/5.
					disk(s*.38+.192*sin(t),1.576+.192*cos(t),.27,.065,.037,INK)
				disk(s*.38,1.576,.287,.064,.043,BRASS)
			put(0,1.126,.21,1.33,.136,.14,DARK)
		6:
			for n in 4:
				for j in 3:
					var x=(n-1.5)*.394
					var y=1.124+.28*j
					put(x,y,.213,.362,.258,.115,OAK)
					put(x,y,.289,.144,.069,.042,IVORY)
					disk(x,y-.05,.313,.033,.036,BRASS)

func concourse():
	# Dark masonry stops outside the seven original touch volumes.
	put(0,4.05,-6.84,14.,8.18,.54,"582337")
	arch(0,3.54,-6.42,3.39,3.35,.37,.45,INK,24)
	arch(0,3.54,-6.16,3.39,3.35,.047,.093,BRASS,24)
	for s in [-1,1]:
		window(s*4.68,3.03,-6.44,.876,3.64,GLASS)
		for j in 4:
			put(s*(2.88+j*.34),3.7,-6.05,.165,5.51,.164,IRON,"pole")
			put(s*(2.88+j*.34),5.24-j*.26,-6.02,.224,.16,.26,BRASS,"pole")
		cogs(s*2.46,4.36,-6.08,.687,14,s*.39,BRASS)
		cogs(s*1.93,5.36,-6.07,.39,10,.21,IRON)
		for z in [-4.6,-1.7,1.2,4.1]:
			put(s*5.82,2.92,z,.47,6.1,.42,INK)
			put(s*5.82,4.39,z,.65,.14,.61,BRASS)
			put(s*4.87,4.88,z,2.5,.195,.16,IRON,"box",-s*.61)
	for j in 4:
		var z=4.2-j*3.13
		arch(0,4.29,z,5.83,2.52,.237,.21,IRON,17)
		arch(0,4.19,z,5.8,2.24,.063,.098,BRASS,17)
	for j in 13:
		var x=(j-6)*.86
		var h=6.8-.069*x*x
		put(x,h,-.33,.916,.13,11.38,"284051" if j%2 else "365965","box",-.135*x)
		put(x,h-.16,-.33,.093,.13,11.38,INK)
	# Platform edge, brass borders, and a quiet composition behind the player.
	for s in [-1,1]:
		put(4.385*s,.014,-2,.053,.019,10.,BRASS)
		put(4.53*s,.014,-2,.14,.019,10.,IVORY)
		for j in 11:
			put((j-5)*.81,1.82,5.42+.32*s,.65,1.28,.071,"4d8495" if j%3 else "db9157")
	put(0,1.42,5.52,12.,3.,.56,INK)
	put(0,3.14,5.52,12.32,.42,1.17,"283e4c","pole")
	put(0,.71,5.18,12.,.11,.04,BRASS)
