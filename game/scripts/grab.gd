extends RefCounted

# Project physical pulls onto the two parallel rails. Reacquire after tracking loss.
const MAX_SPEED := 3.2
const RADIUS := 0.155
var held := [false, false]
var last := [Vector3.ZERO, Vector3.ZERO]

func reset() -> void:
	held.fill(false)

func step(positions: Array, squeeze: Array, tracking: Array, dt: float) -> float:
	if not is_finite(dt) or dt <= 0. or dt > .055:
		reset()
		return 0.
	var total := 0.0
	var count := 0
	for i in 2:
		var hand: Vector3 = positions[i]
		var grip: float = squeeze[i]
		var near := Vector2(absf(hand.x) - 0.49, hand.y - 1.04).length()
		var valid: bool = tracking[i] and is_finite(grip) and hand.is_finite() and absf(hand.z) <= 1.0
		if not valid or grip < 0.35 or near > RADIUS * (1.55 if held[i] else 1.0):
			held[i] = false
			continue
		if held[i]:
			var delta: Vector3 = hand - last[i]
			if delta.length() < minf(.25, dt * 13. + .035):
				total -= delta.z
				count += 1
			else:
				held[i] = false
		elif grip > 0.62:
			held[i] = true
		last[i] = hand
	return clampf(total / maxf(1, count), -MAX_SPEED * dt, MAX_SPEED * dt)

static func hit(previous: Vector3, current: Vector3, center: Vector3) -> bool:
	if not previous.is_finite() or not current.is_finite() or previous.distance_to(current) > 0.4:
		return false
	var closest := current
	if not previous.is_equal_approx(current):
		closest = Geometry3D.get_closest_point_to_segment(center, previous, current)
	return closest.distance_to(center) <= 0.17
