extends RefCounted

# Cosmetic only, distances in metres. Limits keep the visual correction
# inside the existing palm. Never modify a controller, axis or gameplay pose.
const ITEMS=["rope","bell","aerial","points","lantern","branch","mask","wheel","steering","door","crate","phone"]
const WIDTH=[.032,.044,.025,.048,.036,.054,.018,.052,.04,.034,.07,.015]
const PINCH=[2,6,11]
var offset=Vector3.ZERO
var pressure=0.
var context=-1

func update(index,raw,target,grip,live,dt):
	if not live or not raw.is_finite() or not target.is_finite() or not is_finite(grip) or dt<=0 or dt>.1:
		offset=Vector3.ZERO
		pressure=0.
		context=-1
		return raw
	if index!=context:
		context=index
		offset=Vector3.ZERO
	var delta=target-raw
	var contact=grip>.32 and delta.length()<.09
	pressure=move_toward(pressure,clampf(grip,0.,1.) if contact else 0.,dt*9.)
	var correction=delta.limit_length(.034)*pressure if contact else Vector3.ZERO
	offset=offset.move_toward(correction,dt*.41)
	return raw+offset

static func fingers(index,grip,trigger):
	var amount=clampf(grip,0.,1.)
	if index<0 or index>=WIDTH.size(): return Vector2(amount,trigger)
	var curl=amount*clampf(1.15-WIDTH[index]*6.,.59,1.)
	if index in PINCH: return Vector2(curl*.67,maxf(amount,trigger))
	return Vector2(curl,maxf(curl*.83,trigger))
