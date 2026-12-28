extends RefCounted

# Simulate tracked controller heights. The driver steers using only the public target.
static func palms(w)->Array:
	var cue:String=w.basin.act.cue() if w.basin.act else ""
	if w.basin.kind==w.basin.MIRROR and not w.basin.act: cue=["L","R"][w.basin.step%2]
	if cue=="?": cue="R"
	if w.basin.act and w.basin.act.route==28:
		var act=w.basin.act
		if not act.phase: cue="D"
		elif act.index<3: cue=["L","L","R"][act.index]
	return [Vector3.UP*(1.02 if cue in ["R","D"] else 1.52),Vector3.UP*(1.02 if cue in ["L","D"] else 1.52)]
