extends RefCounted

var scene_lock
var hunter
var chamber:=false
var pieces:=0
var gear := preload("res://scripts/grapple.gd").new()
var kit:=[]
var motion:=preload("res://scripts/palm_motion.gd").new()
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
var trial
var trial_grips:=[0.,0.]
var trial_roll:=0
var trial_world
var trial_goal:=-1
var gentle:=false

var basin
func ground_height()->float:
	return basin.gallery.elevation(pos) if exploring() else 0.

func exploring()->bool:
	return basin!=null and not returning and count==basin.first

var crossed:=false
var trials_done:=0

# Only the travelled spans, the active span and unlocked side rooms are solid.
# A gap, even if it is narrower than a blink, cannot be crossed in one turn.
var spur150=0
var used150=false
func spur_point(t:float)->Vector3:
	var d=points[0].direction_to(points[1])
	# The deck, palm probes and crossing checks share the same centreline.
	var edge:=minf(t,1.-t)
	var width:=minf(1.,edge*3.4)
	match sector:
		1: width=sin(PI*t)
		2: width=minf(1.,edge*4.)*(1.-.24*cos(TAU*t)*cos(TAU*t))
		3: width=minf(1.,minf(t*3.9,(1.-t)*2.5))
		4: width=minf(1.,minf(t*2.5,(1.-t)*3.9))
		5: width=2.*edge
	return points[0].lerp(points[1],t)+d.cross(Vector3.UP)*spur150*width*2.12

func on_spur(at:Vector3)->bool:
	if not spur150 or goal!=1 or returning or exploring(): return false
	var d=points[1]-points[0]
	var t=d.dot(at-points[0])/d.length_squared()
	return t>=0 and t<=1 and at.distance_squared_to(spur_point(t))<.32

func can_step(at:Vector3)->bool:
	if on_spur(at): return true
	if basin and basin.gallery.entrance(at): return true
	if exploring():
		if basin.inside(at) or basin.gallery.contains(at): return true
		if basin.gallery.along(pos)>.08 and basin.gallery.contains(pos): return false
	if not allowed(at): return false
	if returning or at.z>=0 or (passage and passage.allows(at)): return true
	if replay and replay.opened and absf(at.z+4.)<1. and at.x*replay.side>0 and at.x*replay.side<3.5: return true
	for i in range(goal,0,-1):
		if Geometry3D.get_closest_point_to_segment(at,points[i-1],points[i]).distance_squared_to(at)<1.50: return true
	return false

func turn_allowed(at:Vector3)->bool:
	var n:=maxi(1,ceili(pos.distance_to(at)/.075))
	if n>20: return false
	for i in range(1,n+1):
		if not can_step(pos.lerp(at,float(i)/n)): return false
	return true

func visit_span():
	var start:=points[goal+(1 if returning else -1)]
	var along:=(pos-start).dot(start.direction_to(points[goal]))
	if along>=1.65 and along<=2.35 and on_spur(pos):
		crossed=true
		used150=true
		if spur150==1: decoy=maxf(decoy,18.)
		else: shield=maxf(shield,15.)
	if along>=1.45 and along<=2.51 and Geometry3D.get_closest_point_to_segment(pos,start,points[goal]).distance_squared_to(pos)<1.50:
		crossed=true

func ordered()->bool:
	var end:=points.size()-1
	if returning and mode!=1: return false
	if count!=(end*2-goal-1 if returning else goal-1): return false
	if not crossed or (goal==3 and not scene_lock.done): return false
	if boss and goal==end-1 and not boss.done: return false
	if trial_world:
		var required:=1 if count>=3 else 0
		if count>=end/2: required|=2
		if goal==(0 if mode==1 else end): required|=4
		if trials_done&required!=required: return false
	return true

func link_trial():
	if not trial_world: return
	if trial_goal==count: return
	if trial: trial.dispose()
	trial=null
	trial_goal=count
	var end:=points.size()-1
	var leg:=[4,end/2+1,end*2 if mode==1 else end].find(count+1)
	if leg<0: return
	var approach:Vector3=points[goal+(1 if returning else -1)]
	trial=preload("res://scripts/crossing.gd").new(stage_id,leg,trial_roll,target(),approach.direction_to(target()))
	trial.gentle=gentle
	trial.build(trial_world)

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

func pull(hands:Array,grips:Array,valid:Array,dt:float,basis:=Basis.IDENTITY,head:=Vector3(0,1.58,0),stick_input:=false)->Vector3:
	if not is_finite(dt) or dt<=0. or dt>.055 or not basis.is_finite() or not head.is_finite():
		release()
		return Vector3.ZERO
	if scene_lock.active or (boss and boss.active):
		motion.reset()
		return Vector3.ZERO
	gear.update(self,hands,grips,valid,basis,dt)
	if gear.hanging or stick_input:
		motion.reset()
		pace=Vector3.ZERO
		return pace
	var free:=[valid[0] and gear.carrying!=0,valid[1] and gear.carrying!=1]
	var delta:=motion.sample(hands,free,dt,head,basis,pos,lift,palm_floor)
	pace=motion.drift
	if motion.launch>0 and motor<=0 and (lift<=0 or (motion.wall_push and flight<=0)):
		flight=motion.launch+(.55 if 1 in kit else 0.)
		motor=.18
	return basis.inverse()*delta

func release():
	gear.reset()
	motion.reset()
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

# A palm centred just outside the path can still overlap the deck.
# Only the hand probe gets this allowance. The body and blink use can_step.
func palm_floor(at:Vector3)->bool:
	if allowed(at): return true
	if exploring() or at.z>=0.: return false
	var radius:=sqrt(1.50)+preload("res://scripts/palm_motion.gd").RADIUS
	var start:int=goal+(1 if returning else -1)
	if start<0 or start>=points.size() or goal<0 or goal>=points.size(): return false
	return Geometry3D.get_closest_point_to_segment(at,points[start],points[goal]).distance_squared_to(at)<radius*radius

func allowed(at: Vector3) -> bool:
	if on_spur(at): return true
	if basin and basin.gallery.entrance(at): return true
	if exploring():
		if basin.inside(at) or basin.gallery.contains(at): return true
		if basin.gallery.along(pos)>.08 and basin.gallery.contains(pos): return false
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
	return basin.target(pos) if exploring() else points[goal]

func fail():
	if basin: basin.reset()
	falls += 1
	trial_goal=-1
	if trial:
		trial.dispose()
		trial=null
	quiet=0.
	motor=0.
	cargo_hand=-1
	if replay: replay.clear_history()
	pos = last_safe
	goal = checkpoint[0]
	returning = checkpoint[1]
	count = checkpoint[2]
	crossed=false
	trials_done=preload("res://scripts/bookmark.gd").gates(count,points.size()-1)
	echo.clear()
	trap = false
	release()
	flight = 0
	lift = 0
	shield = 4.0 if 19 in kit else 2.4
	noise = 0

func move(dt: float, delta: Vector3, palms: Array, speed := 1.0, blink:=false) -> String:
	if completed or not is_finite(dt) or dt<=0. or not delta.is_finite(): return ""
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
	delta = delta.limit_length(.74 if blink and not shared_clock and not gear.hanging else (3.0 if shared_clock else motion.MAX_HORIZONTAL)*speed*dt)
	delta.y = 0
	gear.slide(self,delta,dt)
	visit_span()
	motion.drift=pace
	if warning() and delta.length()>.3*dt:
		noise += dt*(.48 if 13 in kit else 1.)
	else:
		noise = maxf(0,noise-2*dt)
	var actual_speed:=delta.length()/maxf(dt,.001)
	var event:=""
	if exploring() and (mode!=3 or cargo_hand>=0):
		event=basin.tick(self,dt,palms,actual_speed)
		if event=="caught": return event
		if event=="tick27" and falls>=2: shield=maxf(shield,2.4)
	hunter.tick(self,dt,actual_speed)
	if not chamber and pos.z>3.45:
		for hand in palms:
			if hand is Vector3 and (pos+hand).distance_to(seal())<.59:
				pieces+=1
				chamber=pieces==3
				return "chamber" if chamber else "seal"
	var near_monster := (pos+Vector3.UP*(lift+ground_height())).distance_to(sentry())<.54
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
	if exploring() and (mode!=3 or cargo_hand>=0):
		if not basin.done or pos.distance_to(basin.finish)>.78: return event
		goal=basin.last
		count=goal-1
		crossed=true
		basin.active=false
		basin.visible(false)
		shield=maxf(3.2 if falls>=2 else 1.65,shield)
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
	link_trial()
	if trial and not trial.solved:
		var old_errors:int=trial.errors
		var previous:int=trial.phase
		if pos.distance_to(target())<=1.42: shield=maxf(shield,.28)
		if not trial.update(dt,pos,palms,trial_grips):
			if trial.errors>old_errors:
				if trial.errors>=3:
					fail()
					return "caught"
				return "fault"
			return "tick27" if previous!=trial.phase else ""
		trials_done|=1<<trial.leg
		shield=maxf(2.,shield)
	if not ordered() or not lit(): return ""
	if mode==6 and goal==points.size()-1:
		if pos.distance_to(target())<.85 and delta.length()<.12*dt:
			quiet += dt
			if quiet>=3: completed = true
		else: quiet = 0
		return "win" if completed else ""
	var which := -1
	# Past the radio, ordinary spans are traversed on foot. Keep wrist,
	# alternating hand, pulse and silence rules at the hand-off points.
	if trial_world and count>=3 and pos.distance_to(target())<.85 and mode not in [3,5]:
		which=count%2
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
	crossed=false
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
	# Never send a runner back through a solved basin when its exit
	# happens to land on an odd-numbered deck.
	var save_here:bool=goal!=points.size()/2 and (goal%2==0 or 8 in kit or (basin and goal==basin.last and not returning))
	if save_here: last_safe = points[goal]
	goal += -1 if returning else 1
	if save_here: checkpoint=[goal,returning,count]
	return "core"
