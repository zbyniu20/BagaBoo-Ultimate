extends RefCounted

var held := [false,false]
var prior := [Vector3.ZERO,Vector3.ZERO]
var points: Array[Vector3] = []
var pos := Vector3.ZERO
var time := 0.0
var goal := 1
var mode := 0
var quiet := 0.0
var found := false
var falls := 0
var completed := false
var returning := false
var shield := 0.0
var last_safe := Vector3.ZERO
var echo := []
var trap := false
var decoy := 0.0
var record := []
var count := 0
var noise := 0.0

func _init(path: String, kind: int):
	points = preload("res://scripts/atlas.gd").route(path)
	mode = kind

func pull(hands: Array, grips: Array, valid: Array, dt: float) -> Vector3:
	var d := Vector3.ZERO
	var n := 0
	for i in 2:
		var hand: Vector3 = hands[i]
		var ok: bool = valid[i] and hand.is_finite() and hand.length()<3 and grips[i]>.45
		if held[i] and ok:
			var delta: Vector3 = prior[i]-hand
			if delta.length()<.23:
				d += Vector3(delta.x,0,delta.z)
				n += 1
			else:
				ok = false
		prior[i] = hand
		held[i] = ok
	return (d*1.6/maxi(n,1)).limit_length(3*dt)

func allowed(at: Vector3) -> bool:
	for i in range(1,points.size()):
		if Geometry3D.get_closest_point_to_segment(at,points[i-1],points[i]).distance_squared_to(at)<1.50: return true
	return false

func warning() -> bool:
	return mode==2 and fmod(time,6.0)>4.4

func lit() -> bool:
	return mode!=4 or fmod(time,2.4)<1.6

func sentry() -> Vector3:
	var mid := points.size()/2
	var cross := (points[mid]-points[mid-1]).normalized().cross(Vector3.UP)
	return points[mid]+cross*2.35*sin(time*1.35)

func relic() -> Vector3:
	var i := points.size()/2
	return points[i]+(points[i]-points[i-1]).normalized().cross(Vector3.UP)*1.12

func target() -> Vector3:
	return points[goal]

func fail():
	falls += 1
	pos = last_safe
	held.fill(false)
	shield = 2.4
	noise = 0

func move(dt: float, delta: Vector3, palms: Array, speed := 1.0) -> String:
	if completed: return ""
	time += dt
	shield -= dt
	decoy -= dt
	delta = delta.limit_length(3.0*speed*dt)
	delta.y = 0
	for axis in [Vector3.RIGHT,Vector3.BACK]:
		var next: Vector3 = pos+delta*axis
		if allowed(next): pos = next
	if warning() and delta.length()>.3*dt:
		noise += dt
	else:
		noise = maxf(0,noise-2*dt)
	if shield<=0 and decoy<=0 and (noise>.32 or pos.distance_to(sentry())<.54 or (trap and pos.distance_to(target())<1.6)):
		trap = false
		fail()
		return "caught"
	if not found and pos.distance_to(relic())<.58:
		found = true
		return "find"
	if not lit(): return ""
	if mode==6 and goal==points.size()-1:
		if pos.distance_to(target())<.85 and delta.length()<.12*dt:
			quiet += dt
			if quiet>=3: completed = true
		else: quiet = 0
		return "win" if completed else ""
	var which := -1
	for i in 2:
		if not palms[i] is Vector3: continue
		if mode==5 and i!=(goal-1)%2: continue
		if (pos+palms[i]).distance_to(target()+Vector3.UP*1.1)<.70 and pos.distance_to(target())<1.3:
			which = i
			break
	if which<0: return ""
	count += 1
	if record.size()<48 and time<=12: record.append([time,goal,which])
	echo.append(which)
	if echo.size()>3: echo.pop_front()
	trap = echo.size()==3 and echo[0]==echo[1] and echo[1]==echo[2]
	if trap: echo.clear()
	if goal==points.size()-1 or returning:
		if goal==0 or mode!=1:
			completed = true
			return "win"
		returning = true
	if goal!=points.size()/2 and goal%2==0: last_safe = points[goal]
	goal += -1 if returning else 1
	return "core"
