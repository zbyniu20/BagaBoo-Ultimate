extends RefCounted

# World-space impulses from tracked hands. Collision shapes are registered by the
# scene builders so a decorative mesh or an invisible path limit cannot push back.
const RADIUS := .078
const MAX_HORIZONTAL := 4.65
const MAX_VERTICAL := 4.9
const WINDOW := .055
const CELL := 2.0
enum Surface { WOOD, STEEL, ICE, WET }
const TRACTION:=[1.,.83,.24,.55]
const DRAG:=[10.,6.,.95,3.8]
var floor_kind:=Surface.WOOD
var material:=[0,0]
var sliding:=0
var rail_time:=0.
var rail_cool:=0.
var grid := {}
var previous := [Vector3.ZERO,Vector3.ZERO]
var ready := [false,false]
var normals := [Vector3.ZERO,Vector3.ZERO]
var display := [Vector3.ZERO,Vector3.ZERO]
var anchors:=[Vector3.ZERO,Vector3.ZERO]
var impact := [0.,0.]
var cooldown := [0.,0.]
var drift := Vector3.ZERO
var average := Vector3.ZERO
var age := 0.
var pushing := false
var launch := 0.
var wall_push := false
var height := 0.
var rise := 0.

func reset():
	ready.fill(false)
	rail_time=0.
	rail_cool=0.
	sliding=0
	normals.fill(Vector3.ZERO)
	impact.fill(0.)
	drift=Vector3.ZERO
	average=Vector3.ZERO
	age=0.
	pushing=false
	launch=0.
	wall_push=false

func cell(p:Vector3)->Vector2i:
	return Vector2i(floori(p.x/CELL),floori(p.z/CELL))

func add_box(center:Vector3,size:Vector3,rotation:=Vector3.ZERO,surface:=Surface.WOOD):
	var xf:=Transform3D(Basis.from_euler(rotation),center)
	var box:=AABB(-size*.5,size).grow(RADIUS)
	var bounds:AABB=(xf*box).grow(.26)
	var a:=cell(bounds.position)
	var b:=cell(bounds.end)
	var item:=[xf,xf.inverse(),box,clampi(surface,0,3)]
	for x in range(a.x,b.x+1):
		for z in range(a.y,b.y+1):
			var key:=Vector2i(x,z)
			if not grid.has(key): grid[key]=[]
			grid[key].append(item)

# Only low reaches are extended. Puzzle, lens and high-five coordinates remain 1:1.
static func reach(hand:Vector3,head:Vector3)->Vector3:
	var t:=smoothstep(.38,.93,head.y-hand.y)
	var tip:=hand
	tip.y-=.53*t
	tip.x+=(hand.x-head.x)*.42*t
	tip.z+=(hand.z-head.z)*.42*t
	return tip

func contact(i:int,point:Vector3,start:Vector3,floor_y:float,ground:Callable)->Vector3:
	display[i]=point
	material[i]=floor_kind
	var normal:=Vector3.ZERO
	var on_floor:=point.y<=floor_y+RADIUS
	if on_floor and (not ground.is_valid() or ground.call(Vector3(point.x,floor_y,point.z))):
		normal=Vector3.UP
		display[i].y=floor_y+RADIUS
	var key:=cell(point)
	if not grid.has(key): return normal
	for item in grid[key]:
		var box:AABB=item[2]
		var local:Vector3=item[1]*point
		var touch:Vector3=local
		var old:Vector3=item[1]*start
		if old!=local and not box.has_point(old):
			var first_hit=box.intersects_segment(old,local)
			if first_hit!=null: touch=first_hit
			elif not box.has_point(local): continue
		elif not box.has_point(local):
			var hit=box.intersects_segment(item[1]*start,local)
			if hit==null or normals[i]!=Vector3.ZERO: continue
			touch=hit
		var gap:=INF
		var side:=Vector3.ZERO
		for axis in 3:
			var dist:=box.size[axis]*.5-absf(touch[axis])
			if dist<gap:
				gap=dist
				side=Vector3.ZERO
				side[axis]=1. if touch[axis]>=0 else -1.
		material[i]=item[3]
		normal=item[0].basis*side
		display[i]=item[0]*(touch+side*gap)
		break
	return normal

func sample(hands:Array,valid:Array,dt:float,head:Vector3,basis:Basis,origin:Vector3,lift:float,ground:=Callable())->Vector3:
	launch=0.
	wall_push=false
	impact.fill(0.)
	if not is_finite(dt) or dt<=0 or dt>.055 or not head.is_finite() or not basis.is_finite() or not origin.is_finite() or not is_finite(lift):
		reset()
		return Vector3.ZERO
	rail_time=maxf(0.,rail_time-dt)
	rail_cool=maxf(0.,rail_cool-dt)
	var count:=0
	var sum:=Vector3.ZERO
	var lost:=false
	var base:=origin+Vector3.UP*lift
	for i in 2:
		cooldown[i]=maxf(0.,cooldown[i]-dt)
		if not valid[i] or not hands[i] is Vector3 or not hands[i].is_finite() or hands[i].distance_to(head)>2.35:
			lost=lost or ready[i]
			ready[i]=false
			normals[i]=Vector3.ZERO
			continue
		var tip:=basis*reach(hands[i],head)
		var d:Vector3=tip-previous[i]
		var seen:bool=ready[i]
		var discontinuity:bool=seen and d.length()>minf(.245,dt*13.+.035)
		ready[i]=true
		previous[i]=tip
		var point:=base+tip
		var before:Vector3=normals[i]
		var n:=contact(i,point,anchors[i] if seen and not discontinuity and before!=Vector3.ZERO else (point-d if seen and not discontinuity else point),origin.y,ground)
		normals[i]=n
		if discontinuity:
			anchors[i]=display[i]
			lost=lost or before!=Vector3.ZERO
			continue
		if not seen or n==Vector3.ZERO:
			anchors[i]=display[i]
			continue
		# Pin the visible palm in world space while the body moves around it.
		# Limited slip prevents rubber arms when blocked or pushing with both hands.
		if before.dot(n)>.98:
			var error:Vector3=anchors[i]-display[i]
			display[i]+=error.slide(n).limit_length(.095)
		anchors[i]=display[i]
		var velocity:Vector3=-d/dt
		if before==Vector3.ZERO and velocity.dot(n)>.28 and cooldown[i]<=0.:
			impact[i]=clampf(velocity.dot(n)*.08,.1,.48)
			cooldown[i]=.09
		# Lifting a hand away from a surface cannot drag the body backwards.
		if velocity.dot(n)<-.22 or velocity.length()<.105: continue
		var outward:=maxf(0.,velocity.dot(n))
		var tangent:=velocity.slide(n)
		var wall:=absf(n.y)<.5
		if wall:
			wall_push=true
			tangent*=.84
			tangent.y=maxf(0.,tangent.y-.45)
		else:
			tangent*=1.08
		sliding=material[i]
		var grip:float=TRACTION[sliding]
		if wall and tangent.length()>1.4 and lift>.04 and grip>.5 and rail_cool<=0.:
			rail_time=.28
			rail_cool=.42
		sum+=tangent*grip+n*outward*(1.12 if wall else 1.)
		count+=1
	if lost:
		# Never blend an interrupted stroke into the surviving hand's next push.
		average=Vector3.ZERO
		age=0.
	if lost and count==0:
		rail_time=0.
		drift=Vector3.ZERO
		pushing=false
		return Vector3.ZERO
	if count:
		var v:=sum/count
		var weight:=dt/(minf(age,WINDOW-dt)+dt)
		average=average.lerp(v,weight)
		age=minf(WINDOW,age+dt)
		drift=Vector3(v.x,0,v.z).limit_length(MAX_HORIZONTAL)
		pushing=true
		# The body rises during the press, then follows a ballistic arc.
		if average.y>maxf(1.15,drift.length()*.7) and (lift<.025 or wall_push):
			launch=minf(MAX_VERTICAL,average.y*1.16)
	else:
		if pushing:
			drift=Vector3(average.x,0,average.z).limit_length(MAX_HORIZONTAL/1.12)*1.12
			pushing=false
			average=Vector3.ZERO
			age=0.
		drift=drift.move_toward(Vector3.ZERO,dt*(.85 if lift>.01 else DRAG[sliding]))
	return drift*dt

func bounce(dt:float):
	if launch>0. and (height==0. or (wall_push and rise<0.)): rise=launch
	rise=maxf(-5.,rise-(3.4 if rail_time>0. and rise<0. else 9.81)*dt)
	height=maxf(0.,height+rise*dt)
	if height<=0.: rise=0.
