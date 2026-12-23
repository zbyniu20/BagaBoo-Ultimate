extends RefCounted

var scene_lock
var hunter
var chamber:=false
var pieces:=0
var gear := preload("res://scripts/grapple.gd").new()
var kit:=[]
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
var checkpoint := [1,false,0]
var echo := []
var trap := false
var decoy := 0.0
var record := []
var count := 0
var noise := 0.0
var pace := Vector3.ZERO
var sector := 0
var beat_clock := 0.0
var shared_clock := false
var last_hand := -1
var flight := 0.0
var lift := 0.0
var motor := 0.0
var cargo_hand:=-1
var delivered:=false
var branch_taken:=false
var replay
var boss
var passage
var stage_id := 0
var hidden := false

var layout:String
var resumed:=false

func _init(path: String, kind: int, id := 0, custom:=false):
	stage_id = id
	hunter=preload("res://scripts/haunt.gd").new(id)
	if not custom and id>0 and path==preload("res://scripts/atlas.gd").PATHS[id][2]:
		path=preload("res://scripts/atlas.gd").campaign(id)
	layout=path
	sector = preload("res://scripts/atlas.gd").world(id)
	scene_lock=preload("res://scripts/transmission.gd").new(id,sector)
	points = preload("res://scripts/atlas.gd").route(path)
	mode = kind
	hunter.position=hunter.patrol(self)

func pull(hands: Array, grips: Array, valid: Array, dt: float, basis := Basis.IDENTITY) -> Vector3:
	if scene_lock.active or (boss and boss.active): return Vector3.ZERO
	gear.update(self,hands,grips,valid,basis,dt)
	var d := Vector3.ZERO
	var n := 0
	var missed_tracking := false
	var force := 0.0
	for i in 2:
		var hand: Vector3 = hands[i]
		var ok: bool = i!=gear.carrying and not gear.latched[i] and valid[i] and hand.is_finite() and hand.length()<3 and grips[i]>.45
		if not valid[i] or not hand.is_finite(): missed_tracking=true
		if held[i] and ok:
			var delta: Vector3 = prior[i]-hand
			if delta.length()<.23:
				d += Vector3(delta.x,0,delta.z)
				n += 1
				if hand.y<1.04 and hand.y>.56 and delta.y>0:
					force = maxf(force,delta.y/maxf(.001,dt))
			else:
				missed_tracking = true
				ok = false
		prior[i] = hand
		held[i] = ok
	if missed_tracking:
		pace=Vector3.ZERO
		force=0
	if gear.hanging:
		pace=Vector3.ZERO
		return pace
	if force>1.45 and lift<=0 and motor<=0:
		flight = clampf(force*1.8,2.7,3.8)+(.55 if 1 in kit else 0.)
		motor=.65
	if n:
		pace = (d*1.6/maxf(.001,n*dt)).limit_length(3)
	else:
		pace = pace.move_toward(Vector3.ZERO,dt*11)
	return pace*dt

func release():
	gear.reset()
	held.fill(false)
	pace = Vector3.ZERO

func danger_angle() -> float:
	return beat_clock*(1.0+sector*.06)

func guardian_point() -> Vector3:
	return points[points.size()/2]

func extra_artifact() -> Vector3:
	var d := (points[-1]-points[-2]).normalized()
	return points[-2]+d*1.86+d.cross(Vector3.UP)*(.97 if stage_id%2 else -.97)

func callout() -> int:
	# Cue for the six zone hazards, only at the actual crossing.
	if pos.distance_to(guardian_point())>4.0: return -1
	return sector

func allowed(at: Vector3) -> bool:
	if passage and passage.allows(at): return true
	if at.z>=0 and at.z<=6.65 and (absf(at.x)<.94 or (at.z>3.32 and absf(at.x)<2.12)): return true
	if replay and replay.opened and absf(at.z+4.)<1. and at.x*replay.side>0 and at.x*replay.side<3.5: return true
	return near_path(at,sqrt(1.50))

func near_path(at:Vector3,radius:float)->bool:
	for i in range(1,points.size()):
		if Geometry3D.get_closest_point_to_segment(at,points[i-1],points[i]).distance_squared_to(at)<radius*radius: return true
	return false

func warning() -> bool:
	return mode==2 and fmod(time,6.0)>4.4

func lit() -> bool:
	return mode!=4 or fmod(time,2.4)<(2.1 if 7 in kit else 1.6)

func sentry() -> Vector3:
	return hunter.position

func seal()->Vector3:
	return Vector3([-1.28,0.,1.28][(pieces+stage_id)%3],1.13,6.22)

func relic() -> Vector3:
	var i := points.size()/2
	return points[i]+(points[i]-points[i-1]).normalized().cross(Vector3.UP)*1.12

func target() -> Vector3:
	return points[goal]

func fail():
	falls += 1
	quiet=0.
	motor=0.
	cargo_hand=-1
	if replay: replay.clear_history()
	pos = last_safe
	goal = checkpoint[0]
	returning = checkpoint[1]
	count = checkpoint[2]
	echo.clear()
	trap = false
	release()
	flight = 0
	lift = 0
	shield = 4.0 if 19 in kit else 2.4
	noise = 0

func move(dt: float, delta: Vector3, palms: Array, speed := 1.0, blink:=false) -> String:
	if completed: return ""
	time += dt
	if not shared_clock: beat_clock=time
	if boss and boss.active:
		var before:int=boss.index
		if boss.step(dt,palms):
			shield=4.
			return "vanquished"
		return "note" if before!=boss.index else ""
	if scene_lock.active:
		var old:int=scene_lock.index
		if scene_lock.step(dt,palms):
			shield=2.
			return "decoded"
		return "note" if scene_lock.index!=old else ""
	motor -= dt
	flight = 0 if gear.hanging else maxf(-2.2 if 3 in kit else -5.,flight-9.81*dt)
	lift = maxf(0,lift+flight*dt)
	if lift<=0: flight=0
	shield -= dt
	decoy -= dt
	if mode==3 and cargo_hand<0 and pos.distance_to(last_safe)<.24: delta=Vector3.ZERO
	delta = delta.limit_length(.74 if blink and not shared_clock and not gear.hanging else 3.0*speed*dt)
	delta.y = 0
	gear.slide(self,delta,dt)
	if warning() and delta.length()>.3*dt:
		noise += dt*(.48 if 13 in kit else 1.)
	else:
		noise = maxf(0,noise-2*dt)
	hunter.tick(self,dt,delta.length()/maxf(dt,.001))
	if not chamber and pos.z>3.45:
		for hand in palms:
			if hand is Vector3 and (pos+hand).distance_to(seal())<.59:
				pieces+=1
				chamber=pieces==3
				return "chamber" if chamber else "seal"
	var near_monster := (pos+Vector3.UP*lift).distance_to(sentry())<.54
	if lift>.41 and sector in [0,2,5]: near_monster=false
	if shield<=0 and decoy<=0 and (noise>.32 or near_monster or (trap and pos.distance_to(target())<1.6)):
		trap = false
		fail()
		return "caught"
	if not hidden and pos.distance_to(extra_artifact())<.47:
		hidden=true
		return "egg"
	if not found and pos.distance_to(relic())<(.93 if 9 in kit else .58):
		found = true
		return "find"
	if goal==3 and not scene_lock.done and pos.distance_to(target())<1.28:
		release()
		# Never freeze the player in mid-air or count a jump as a gesture.
		lift=0.
		flight=0.
		scene_lock.active=true
		return "tune"
	if boss and not boss.done and goal==points.size()-2 and pos.distance_to(target())<1.2:
		release()
		lift=0.
		flight=0.
		boss.active=true
		return "duel"
	# A magnetic case clips to a wrist by touch at departure or a checkpoint.
	# Another hand can take it if tracking disappears.
	if mode==3:
		if cargo_hand<0:
			for i in 2:
				if palms[i]!=null and (pos+palms[i]).distance_to(last_safe+Vector3.UP*1.1)<.72:
					cargo_hand=i
					return "pickup"
			return ""
		if palms[cargo_hand]==null:
			if palms[1-cargo_hand]==null: return ""
			cargo_hand=1-cargo_hand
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
		if mode==3 and goal==points.size()-1 and i!=cargo_hand: continue
		if mode==5 and i!=(goal-1)%2: continue
		if (pos+palms[i]).distance_to(target()+Vector3.UP*1.1)<(.96 if 16 in kit else .70) and pos.distance_to(target())<1.3:
			which = i
			break
	if which<0: return ""
	hunter.last_touch=time
	last_hand = which
	count += 1
	if record.size()<48 and time<=12: record.append([time,goal,which])
	echo.append(which)
	var repeated:=4 if 14 in kit else 3
	if echo.size()>repeated: echo.pop_front()
	trap=echo.size()==repeated and echo.count(which)==repeated
	if trap: echo.clear()
	if goal==points.size()-1 or returning:
		if goal==0 or mode!=1:
			if mode==3: delivered=true
			completed = true
			return "win"
		returning = true
	var save_here := goal!=points.size()/2 and (goal%2==0 or 8 in kit)
	if save_here: last_safe = points[goal]
	goal += -1 if returning else 1
	if save_here: checkpoint=[goal,returning,count]
	return "core"
