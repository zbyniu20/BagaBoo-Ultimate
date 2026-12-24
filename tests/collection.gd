extends "journey.gd"

# Same guest for the real tour, the optional activity fixtures and both halls.
# The fixtures put the rig near each object and keep the hunter away. They do
# not grant any marks, set completion flags or modify the journal directly.
const DT:=1./90
const OPEN:=[0.,0.]
const LOW:=[Vector3.ZERO,Vector3.ZERO]

func run():
	await voyage(72)
	print("Collection ",passed,"/",passed+faults)
	quit(int(faults>0))

func tick(palms:Array,grips:=OPEN):
	app.stamp+=DT
	app.trail_tick(DT,Vector2.ZERO,palms,grips,[true,true])

func after_tour():
	for id in range(1,36):
		app.enter(id)
		var w=app.walk
		w.shield=180.
		var reach:=Vector3(.34,0,-.24)
		w.pos=w.gear.ROPE-reach
		check(w.can_step(w.pos),"rope approach "+str(id))
		var hands:=[Vector3(.34,1.58,-.24),Vector3.ZERO]
		for frame in 91:
			hands[0].y=1.58-frame*DT
			tick(hands,[1.,0.])
		hands[1]=Vector3(.34,1.52,-.24)
		tick(hands,[1.,1.])
		for frame in 90: tick(hands,[0.,1.])
		w.pos=w.gear.SOCKET-Vector3(-.33,1.12,-.32)
		check(w.can_step(w.pos),"socket approach "+str(id))
		hands[1]=Vector3(-.33,1.12,-.32)
		tick(hands)
		check(app.journal.has("lens"+str(id)),"lens "+str(id))
		for piece in 3:
			w.pos=w.seal()-Vector3(0,1.13,.37)
			check(w.allowed(w.pos),"vault path")
			tick([Vector3(0,1.13,.37),Vector3.ZERO])
		check(app.journal.has("vault"+str(id)),"vault "+str(id))
		w.pos=Vector3(0,0,-1.62)
		for frame in 229:
			tick([Vector3(-.34,1.12,-.38) if frame<40 else Vector3.ZERO,Vector3(.34,1.12,-.38)])
		check(w.replay.opened and w.allowed(w.replay.alternate),"open side route")
		w.pos=w.replay.alternate
		tick([Vector3.UP*1.1,Vector3.ZERO])
		check(app.journal.has("bridge"+str(id)),"passage "+str(id))
		w.pos=w.extra_artifact()
		tick(LOW)
		check(app.journal.has("trace"+str(id)),"tape "+str(id))
		var m=app.world.compass
		for i in 3:
			w.pos=m.roots[i]-Vector3.UP*1.14
			w.goal=m.lights[i]
			for frame in 27:
				if m.lit!=i: break
				var palms:=LOW.duplicate()
				palms[int(m.sides[i]>0)]=m.mark.position-w.pos
				tick(palms)
		check(app.journal.has("light"+str(id)),"light "+str(id))
		if id%5==0: await process_frame
	app.enter(-1)
	for id in 16:
		app.arcade(id,99)
		preload("arcade_driver.gd").play(id,app.mini,app)
		check(app.journal.has("arcade"+str(id)),"arcade "+str(id))
	for id in 5: preload("sport_driver.gd").play_sport(app,check,id,72)
	var reloaded=preload("res://scripts/journal.gd").new(app.journal.path)
	var stats:=reloaded.collection()
	print("Guest collection ",stats)
	check(stats[0]==238 and stats[1]==238 and stats[2]==[36,6,16,5,35,35,35,35,35],"all objectives persist")
