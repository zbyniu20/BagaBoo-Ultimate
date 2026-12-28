extends "traveller101.gd"
func play_route(id:int,hz:int,dt:float,ok:Array)->bool:
	app.enter(-1)
	app.start_signal(id)
	var r=app.instrument
	check(r!=null,"entry "+str(id))
	if not r: return false
	r.simulate(dt,0)
	r.simulate(dt,1 if hz==72 else 2)
	r.simulate(dt,0)
	preload("driver125.gd").play(r,dt)
	check(r.solved and not r.errors,"panel "+str(id))
	if not r.solved: return false
	r.finish(app)
	var win=super(id,hz,dt,ok)
	check(app.journal.has("signal_end_%d_%d"%[id,r.branch]),"ending "+str(id))
	return win
