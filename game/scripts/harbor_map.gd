extends RefCounted
const Coast=preload("res://scripts/coast.gd")
const BASE:=Vector3(-84,0,-12)
const MARKET:=Vector3(240,0,-348)
const JOBS:=[Vector3(-144,0,-12),Vector3(-84,0,-120),Vector3(48,0,-12)]
var grid:=AStarGrid2D.new()
var key:=[]
var previous:=[]
var route:=PackedVector3Array()
var props:=[]

static func tile(v:Vector3)->Vector2i:
	return Vector2i(clampi(roundi(v.x/12),-29,29),clampi(roundi(v.z/12),-35,3))

static func point(v:Vector2i)->Vector3:
	return Vector3(v.x*12,0,v.y*12)

func path(c,to:Vector3)->PackedVector3Array:
	var mode:=[c.foot,c.flooded,c.online]
	var origin:=tile(c.pos)
	var end:=tile(to)
	var request:=[mode,origin,end]
	if request==previous: return route
	if mode!=key:
		grid.region=Rect2i(-58,-70,117,77)
		grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
		grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_MANHATTAN
		grid.update()
		# Mid-edge nodes let GPS close just one street without losing
		# either intersection. Parcel centres cannot be used as shortcuts.
		for x in range(-57,58,2):
			for z in range(-69,6,2):
				grid.set_point_solid(Vector2i(x,z))
		if not c.online:
			Coast.prepare()
			for k in Coast.links: grid.set_point_solid(k*2+Vector2i.DOWN)
		for x in range(-2,3):
			for z in [-5,-4,-3]:
				var id:=Vector2i(x,z)
				var p:=point(id)
				grid.set_point_solid(id*2,(x==1 and not c.foot) or not Coast.passage(p,c.foot,c.flooded))
		key=mode
	previous=request
	route.clear()
	for id in grid.get_id_path(origin*2,end*2):
		var v:=point(id)*.5
		var n:=route.size()
		if n>=2 and (route[n-1]-route[n-2]).normalized()==(v-route[n-1]).normalized(): route.remove_at(n-1)
		route.append(v)
	return route

func next(c,to:Vector3)->Vector3:
	var road:=path(c,to)
	if road.size()<2: return to
	var delta:=road[1]-road[0]
	if absf(delta.normalized().cross(c.pos-road[0]).y)>2. or delta.dot(c.pos-road[0])<0: return road[0]
	return road[1]

func build(w,j):
	for p in [BASE,MARKET,Vector3(12,0,-48)]:
		var node:=Node3D.new()
		w.add_child(node)
		node.position=p
		props.append(node)
		if p==BASE:
			for s in [-1,1]:
				w.ink.shape(node,Vector3(3*s,1.9,0),Vector3(.32,3.8,.32),"476984")
			w.ink.shape(node,Vector3(0,4,0),Vector3(7,.45,.6),"62ebbf")
			for i in 10:
				if j.has("undertow"+str(i)): w.ink.shape(node,Vector3((i-4.5)*.51,4.7,0),Vector3(.31,.67,.31),"ffd375","gem")
		elif p==MARKET:
			for i in 11:
				w.ink.shape(node,Vector3(0,4.5,i*1.1-5.5),Vector3(8,.17,1.12),"ffd096" if i%2 else "cd4878")
				for s in [-1,1]:
					w.ink.shape(node,Vector3(s*3.25,3.75,i-5),Vector3(.33,.56,.33),"f28766","pole")
		else:
			w.ink.shape(node,Vector3(0,.21,0),Vector3(3.2,.09,48),"966645")
			for s in [-1,1]:
				for i in 13: w.ink.shape(node,Vector3(s*1.65,.42,i*4-24),Vector3(.12,.84,.12),"6cdadb")
		var tag:="pier22"+str(props.size())
		if p==BASE:
			for i in 10: tag+=str(int(j.has("undertow"+str(i))))
		w.ink.combine(node,tag)

func facade(w,arch,id:int):
	match id:
		0:
			for s in [-1,1]: w.ink.shape(arch,Vector3(s*1.6,4.7,0),Vector3(3.9,.26,1.25),"dcb876","gem").rotation.z=s*.31
		1:
			for s in [-1,1]:
				for k in 6: w.ink.shape(arch,Vector3(2.6*s+(k%3)*.43,5.+floori(k/3.)*.45,0),Vector3(.38,.38,.18),"fff3d4")
		2:
			for i in 2: w.ink.shape(arch,Vector3(0,4.86,.03*i),Vector3(.48+i*1.38,1.86-i*1.38,.22),"ff5476")
		3:
			for i in 7: w.ink.shape(arch,Vector3((i-3)*.64,4.74,0),Vector3(.6,.58,1.87),"89eacf" if i%2 else "dc6695")
