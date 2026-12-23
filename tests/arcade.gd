extends SceneTree
const Arcade = preload("res://scripts/arcade.gd")
var good := 0
var bad := 0

func _initialize():
	for id in 16:
		for seed_value in [5,99,303]:
			play(id,seed_value)
		var idle := Arcade.new(id,1)
		for i in 62: idle.tick(1)
		if not idle.closed or idle.victory: bad+=1
		else: good+=1
	print("Arcade ",good,"/",good+bad)
	quit(1 if bad else 0)

func play(id: int, n: int):
	var g := Arcade.new(id,n)
	var pattern := [0,1,1,0,1]
	var memory := []
	var counter := 0.0
	for frame in range(60*90):
		if g.closed: break
		g.tick(1./90)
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
			10: side=int(g.a>g.b)
			11: side=int(g.a<g.b)
			12: side=int(g.cue.split("   ")[5-g.hits]=="←")
			13: side=int(g.cue=="◆")
			15:
				if g.beat<.7: continue
				side=int(g.hits>=5)
		g.tap(side)
		counter=0
	if not g.victory:
		printerr("FAIL arcade ",id," ",n," ",g.hits)
		bad+=1
	else: good+=1
