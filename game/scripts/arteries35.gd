extends RefCounted

# The same centreline drives paving, parcel clearance, steering and gates.
# Each 12 m station is interpolated with a horizontal Catmull-Rom spline.
const LENGTH:=144.
const Z=[-312.,-300.,-312.,-240.,-156.,-156.,-84.,-96.,-84.]
const BENDS=[
	[0,0,4,11,15,12,4,-5,-11,-9,-3,0,0],
	[0,0,-3,-9,-13,-13,-7,0,7,9,6,0,0],
	[0,0,6,9,5,-4,-9,-5,4,10,6,0,0],
	[0,0,-5,-10,-11,-9,-7,-9,-14,-13,-6,0,0],
	[0,0,-2,-6,-12,-17,-19,-16,-11,-8,-4,0,0],
	[0,0,4,8,7,0,-7,-12,-10,-3,2,0,0],
	[0,0,-5,-12,-16,-12,-6,-2,-1,-5,-5,0,0],
	[0,0,4,10,13,9,0,-6,-8,-6,-3,0,0],
	[0,0,1,6,14,20,20,14,7,2,1,0,0]]
const TINT=["ffca71","64dfff","fb90c4","ff8643","8db9ff","ce9bff","43efd1","f6ac65","7ee29a"]
const INK="162437"
const GOLD="ffbf57"
const LIGHT="fff6ac"
const CANAL=[1,8]
const TUNNEL=[3,5]
const HIGH=[4,6]

static func origin(id:int)->float:
	return (id%3-1)*240.-72.

static func curve(id:int,d:float)->float:
	var x:=clampf(d/12.,0.,12.)
	var i:=mini(11,floori(x))
	var s:=x-i
	var path:Array=BENDS[id]
	var a:float=path[maxi(i-1,0)]
	var b:float=path[i]
	var c:float=path[i+1]
	var e:float=path[mini(12,i+2)]
	return Z[id]+b+.5*s*(c-a+s*(2*a-5*b+4*c-e+s*(3*b-a-3*c+e)))

static func center(id:int,d:float)->Vector3:
	var h:=.066
	if id in CANAL: h=4.88
	if id in HIGH: h=5.1+(3.1 if id==4 else 1.65)*pow(sin(PI*d/LENGTH),2.)
	return Vector3(origin(id)+d,h,curve(id,d))

static func reserve(p:Vector3,id:int)->bool:
	var d:=p.x-origin(id)
	if d<0 or d>LENGTH: return false
	for k in [-6.,0.,6.]:
		if absf(p.z-curve(id,d+k))<10.65: return true
	return false

static func tangent(id:int,d:float)->float:
	var delta:=center(id,minf(d+1.,LENGTH))-center(id,maxf(d-1.,0.))
	return atan2(-delta.x,-delta.z)

static func span(w,a:Vector3,b:Vector3,width:float,height:float,hue:String):
	var dir:=b-a
	var rot:=Vector3(-asin(dir.y/dir.length()),atan2(dir.x,dir.z),0)
	w.block((a+b)*.5,Vector3(width,height,dir.length()+.045),hue,"box",rot)

# A single continuous strip avoids wedge gaps and overlapping deck faces.
static func strip(root:Node3D,id:int,ink):
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	mesh.set_normal(Vector3.UP)
	for i in 72:
		var a:=center(id,i*2.)
		var b:=center(id,i*2.+2.)
		var v:=Vector3.BACK*4.25
		for p in [a-v,b-v,b+v,a-v,b+v,a+v]: mesh.add_vertex(p)
	var road:=MeshInstance3D.new()
	root.add_child(road)
	road.mesh=mesh.commit()
	road.material_override=ink.paint("17618b" if id in CANAL else ["32405a","323144","543447"][id%3])
	road.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func build(root,id:int):
	strip(root,id,root.ink)
	var tone:String=TINT[id]
	for i in 48:
		var a:=center(id,i*3.)
		var b:=center(id,(i+1)*3.)
		var d:=i*3.
		var rot:=Vector3(0,tangent(id,d)+PI/2.,0)
		var high:=id in HIGH or id in CANAL
		var subway:=id in TUNNEL and i in range(2,46)
		if id in CANAL:
			if i%2==0:
				root.block(a+Vector3.UP*.021,Vector3(.09,.021,1.+i%5*.53),"459bbb","box",rot)
		elif i%2==0: span(root,a+Vector3.UP*.024,b+Vector3.UP*.024,.089,.028,LIGHT)
		for s in [-1,1]:
			var edge:=Vector3(0,.026,4.05*s)
			span(root,a+edge,b+edge,.16,.052,tone)
			if high:
				span(root,a+edge-Vector3.UP*.25,b+edge-Vector3.UP*.25,.44,.55,INK)
				span(root,a+edge+Vector3.UP*.79,b+edge+Vector3.UP*.79,.09,.13,tone)
				root.block(a+edge+Vector3.UP*.4,Vector3(.16,.88,.16),INK)
			if subway:
				var dv:=edge+Vector3.UP*3.86
				span(root,a+dv,b+dv,.25,1.56,INK)
				span(root,a+dv-Vector3.UP*.78,b+dv-Vector3.UP*.78,.13,.09,tone)
				if i%2==0:
					root.block(a+edge+Vector3.UP*2.99,Vector3(.38,1.8,.34),tone if id==3 else "704b94","box",Vector3(.55*s,0,0))
			if i%4==0 and high:
				root.block(a+edge-Vector3.UP*.56,Vector3(.4,.68,.49),tone)
		if subway:
			span(root,a+Vector3.UP*4.22,b+Vector3.UP*4.22,10.96,.28,INK)
			if i%2==0: root.block(a+Vector3.UP*4.,Vector3(.36,.15,4.4 if id==3 else 1.36),tone,"box",rot)
		if high and i%2==0:
			root.block(a-Vector3.UP*.29,Vector3(6.08,.46,8.48),INK)
		if id in HIGH and i in [8,24,40]:
			for s in [-1,1]:
				var top:=a+Vector3(0,7.3,s*4.12)
				span(root,a+Vector3.BACK*4.12*s,top,.49,.5,tone)
				for k in [-6,-3,3,6]:
					span(root,top,center(id,d+k*3)+Vector3.BACK*4.08*s,.067,.067,LIGHT)
			root.block(a+Vector3.UP*7.26,Vector3(.63,.42,8.74),tone)
		if id in CANAL and i%5==1:
			for s in [-1,1]:
				root.block(a+Vector3(0,.34,3.54*s),Vector3(.38,.79,.38),"ff6162" if s<0 else "37eed1","pole")
		if id==2 and i%4==2:
			root.block(a+Vector3.UP*5.5,Vector3(.07,.08,9.3),INK)
			for k in 5:
				var lantern:=a+Vector3(0,4.76+.22*absf(2.-k),1.69*(k-2))
				root.block(lantern,Vector3(.51,.81,.51),LIGHT if k%2 else tone,"pole")
				root.block(lantern+Vector3.DOWN*.43,Vector3(.24,.1,.24),GOLD)
		if id==7 and i%12==6:
			for k in 9:
				root.block(a+Vector3(0,4.6,k-4),Vector3(.41,.7,.98),INK if k%2 else LIGHT)
		if not high and not subway and i%4==1:
			root.block(a+Vector3.UP*.035,Vector3(.61,.04,5.87),tone,"box",rot)
	for end in [0.,LENGTH]:
		var entry:=center(id,end)
		var pos:=entry*Vector3(1,0,1)
		for k in 12:
			var angle:=TAU*k/12.
			root.block(pos+Vector3(2.4*cos(angle),.13,2.4*sin(angle)),Vector3(.19,.084,1.06),tone if k%2 else LIGHT,"box",Vector3(0,-angle,0))
		root.block(pos+Vector3.UP*3.26,Vector3(1.,.51,1.),tone,"gem")
	root.bake()

# Only close the sides while the tunnel is in use, leaving existing cross
# streets open for free roam, emergency services and traffic.
static func shell(root,id:int):
	for i in range(2,46):
		var a:=center(id,i*3.)
		var b:=center(id,(i+1)*3.)
		for s in [-1,1]:
			var edge:=Vector3(0,1.66,4.22*s)
			span(root,a+edge,b+edge,.19,3.35,"402d35" if id==3 else "282848")
			for h in [.37,2.52]:
				var stripe:=Vector3(0,h,4.03*s)
				span(root,a+stripe,b+stripe,.09,.075,TINT[id] if i%4 else LIGHT)
			if id==3 and i%3==0:
				for k in 4:
					root.block(a+Vector3(k*.4,1.39,3.94*s),Vector3(.19,1.43,.18),"ff8643","box",Vector3(0,0,-.25))
			if id==5 and i%2==0:
				root.block(a+Vector3(0,1.61,4.02*s),Vector3(.3,3.27,.35),"574581")
				root.block(a+Vector3(0,1.61,3.79*s),Vector3(.45,.82,.16),"ce9bff","gem")
	root.bake()
	root.hide()
