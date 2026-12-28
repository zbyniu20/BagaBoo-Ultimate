extends RefCounted

# Read the symbol displayed by the instrument, including its release cue.
static func command(r):
	var s=r.hint()
	var p=1 if s.ends_with("←") else (2 if s.ends_with("→") else 0)
	if r.id==1 and s.contains("◀"): p=1 if s.ends_with("-2") else 2
	if r.last and not ("Hold" in s or "Trzymaj" in s): return 0
	return p

static func play(r,dt=.05):
	var tape=[]
	for i in 2000:
		if r.solved: break
		var p=command(r)
		tape.append(p)
		r.simulate(dt,p)
	return tape
