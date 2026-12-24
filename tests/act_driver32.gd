extends RefCounted

# Simulate tracked controller heights. The driver steers using only the public target.
static func palms(w)->Array:
	var cue:String=w.basin.act.cue() if w.basin.act else ""
	return [Vector3.UP*(1.02 if cue in ["R","D"] else 1.52),Vector3.UP*(1.02 if cue in ["L","D"] else 1.52)]
