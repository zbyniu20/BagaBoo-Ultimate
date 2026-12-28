extends RefCounted

# A rope and a recessed cache at the first arch of every expedition.
var ROPE := Vector3(.94,0,-1.45)
var LENS := Vector3(.94,2.52,-1.45)
var SOCKET := Vector3(-.84,1.12,-.32)
var latched := [false,false]
var previous := [Vector3.ZERO,Vector3.ZERO]
var carrying := -1
var last_velocity := 0.0
var installed := false
var bounce := Vector3.ZERO
var hanging := false
var tapped := false
var assist112:=false

# Only extend an intentional grip. Test the swept hand segment against the
# same padded boxes as locomotion, including adjacent cells.
static func reachable(motion,tip:Vector3,target:Vector3)->bool:
	if not tip.is_finite() or not target.is_finite() or tip.distance_squared_to(target)>.46*.46: return false
	for i in 5:
		var tile=motion.cell(tip.lerp(target,i*.25))
		for shape in motion.grid.get(tile,[]):
			var a:Vector3=shape[1]*tip
			var b:Vector3=shape[1]*target
			if shape[2].has_point(a) or shape[2].intersects_segment(a,b)!=null: return false
	return true

func position_at(landing):
	if landing.level==1: return
	var sign_x:=1 if landing.level%2==0 else -1
	ROPE=Vector3(sign_x*(landing.extent-.83),0,-1.62+.23*(landing.level%4))
	LENS=ROPE+Vector3.UP*2.52
	SOCKET=Vector3(-sign_x*(landing.extent-1.11),1.12,-.56)

func reset():
	latched.fill(false)
	carrying = -1
	hanging = false
	bounce=Vector3.ZERO
	last_velocity=0

func update(w, hands: Array, grips: Array, tracked: Array, basis: Basis, dt: float):
	tapped=false
	if not is_finite(dt) or dt<=0. or dt>.055 or not basis.is_finite():
		reset()
		return
	var shift := 0.0
	var anchors := 0
	var was := hanging
	var release := true
	for i in 2:
		var hand: Vector3 = basis*hands[i] if hands[i] is Vector3 else Vector3.ZERO
		var point: Vector3 = w.pos+Vector3.UP*w.lift+hand
		var ok: bool = tracked[i] and hands[i] is Vector3 and is_finite(grips[i]) and hand.is_finite() and hand.length()<3
		# Separate grab and release thresholds to prevent launches on grip jitter.
		var pressed: bool = ok and grips[i]>(.35 if latched[i] or carrying==i else .48)
		var slip: Vector3 = previous[i]-hand
		if latched[i] and (not ok or slip.length()>minf(.23,dt*13.+.035)):
			release=false
			pressed=false
		if carrying==i:
			if not pressed:
				if ok and point.distance_to(SOCKET)<.46: installed=true
				carrying=-1
		elif pressed and not latched[i] and not installed and carrying==-1 and point.distance_to(LENS)<(.61 if 2 in w.kit else .36):
			carrying=i
			latched[i]=false
			tapped=true
		var reach := point-ROPE
		var contact := Vector2(reach.x,reach.z).length()<(.45 if latched[i] else (.4 if 0 in w.kit else .26))
		if assist112 and pressed and not latched[i] and not contact and grips[i]>.7 and Vector2(reach.x,reach.z).length()<=.42:
			contact=reachable(w.motion,point,Vector3(ROPE.x,point.y,ROPE.z))
		if pressed and carrying!=i and contact and point.y>.37 and point.y<3.12:
			if latched[i]:
				shift += clampf(slip.y,-3*dt,3*dt)
			else: tapped=true
			latched[i]=true
			anchors+=1
		else:
			# Losing contact with a closed hand is not an intentional throw.
			if latched[i] and pressed: release=false
			latched[i]=false
		previous[i]=hand
	hanging=anchors>0
	if hanging:
		var previous_lift:float=w.lift
		w.lift=clampf(w.lift+shift/anchors,0,1.9)
		w.flight=0
		w.motor=.22
		last_velocity=(w.lift-previous_lift)/maxf(.001,dt)
	elif was:
		w.flight=clampf(last_velocity,-1.5,2.4) if release else 0.0

func slide(w, delta: Vector3, dt: float):
	var motion := delta+bounce*dt
	bounce=bounce.move_toward(Vector3.ZERO,dt*6.8)
	var slices := maxi(1,ceili(motion.length()/.075))
	for step in slices:
		for axis in [Vector3.RIGHT,Vector3.BACK]:
			var span: Vector3 = motion*axis/slices
			if span.is_zero_approx(): continue
			if w.can_step(w.pos+span):
				w.pos+=span
			elif not w.motion.ready.has(true) and w.lift>.08 and absf(delta.dot(axis))>dt*.85 and bounce.length()<.05:
				bounce=-span.normalized()*2.2
				w.flight=maxf(w.flight,1.4)
				tapped=true
			else:
				w.pace-=axis*w.pace.dot(axis)
