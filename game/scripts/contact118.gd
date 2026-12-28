extends RefCounted

# Tool contact is independent of the cosmetic arm solve. A missing grip must
# become neutral before it can move a tool again.
var armed=false
var held=false
var anchor=Vector3.ZERO
var delta=Vector3.ZERO
var state="free"

func sample(point,grip,tracked,target,blocked,reach=.22):
	delta=Vector3.ZERO
	if not tracked or not point.is_finite() or not is_finite(grip) or blocked:
		held=false
		armed=false
		state="lost"
	elif grip<.32:
		state="release" if held else ("near" if point.distance_to(target)<=reach else "free")
		armed=true
		held=false
	elif held:
		delta=point-anchor
		if delta.length()>.57:
			armed=false
			held=false
			state="lost"
			delta=Vector3.ZERO
		else: state="use" if delta.length()>.025 else "hold"
	elif armed and grip>.65 and point.distance_to(target)<=reach:
		held=true
		armed=false
		state="grab"
		anchor=point
	else: state="free"
	return state
