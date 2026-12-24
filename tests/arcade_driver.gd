extends RefCounted
static func play(id:int,g,app=null):
	var pattern := [0,1,1,0,1]
	var memory := []
	var counter := 0.0
	for frame in range(60*90):
		if g.closed: break
		if app: app.round_tick(1./90,[Vector3.ZERO,Vector3.ZERO],[true,true])
		else: g.tick(1./90)
		counter+=1./90
		if counter<.25: continue
		var side := 0
		match id:
			0,14:
				if g.phase==0:
					if counter<.87: continue
					side=pattern[g.tape.size()]
				elif id==0:
					if g.cue=="…": continue
					side=int(g.cue=="←")
				else: side=int(g.cue.begins_with("▣"))
			1:
				if g.phase==0:
					if not memory: memory=Array(g.cue.split("   "))
					continue
				side=int(memory[g.hits]=="→")
			2: side=int(g.cue.ends_with("■"))
			3: side=int(g.a>0)
			4: side=int(g.a==g.b)
			5: side=int(g.cue=="←")
			6: side=int(g.a>g.b)
			7: side=int(g.cue.begins_with("→"))
			8:
				if g.beat<.55: continue
				side=int(g.cue.begins_with("‹"))
			9: side=int(g.cue.begins_with("☀"))
			10: side=int(g.frames.front()>g.frames.back())
			11: side=int(g.a<g.b)
			12: side=int(g.cue.split("   ")[5-g.hits]=="←")
			13: side=int(g.cue.begins_with("◆") and g.credit>=g.cost)
			15:
				if g.beat<.7: continue
				side=int(g.hits>=5)
		if app: app.strike(side)
		else: g.tap(side)
		counter=0
	if app and app.panel=="round": app.round_tick(1./90,[Vector3.ZERO,Vector3.ZERO],[true,true])
