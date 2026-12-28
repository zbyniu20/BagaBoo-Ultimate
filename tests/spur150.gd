extends "signal120.gd"
func run():
	seed(150)
	fixture()
	for i in 6: a.journal.mark("lock"+str(i))
	for id in range(1,36):
		for b in [1,2]:
			a.enter(-1)
			a.start_signal(id)
			var r=a.instrument
			for p in [0,b,0]: r.simulate(.05,p)
			preload("driver125.gd").play(r)
			ck(r.solved,"solve")
			r.finish(a)
			var walk=a.walk
			for i in 41:
				var p=walk.spur_point(i/40.)
				ck(walk.turn_allowed(p),[id,i])
				walk.pos=p
				walk.visit_span()
			ck(walk.crossed and walk.used150,"span")
			walk.goal=2
			ck(not walk.on_spur(walk.spur_point(.5)),"no shortcut")
	var arm=preload("res://scripts/apparatus150.gd").new()
	for k in "AWDGBTCRVSP":
		for i in 2:
			var c=Probe.Contact.new()
			c.held=true
			ck(not arm.pull(i,c,k),"needs travel")
			c.delta=Vector3(.05*(i*2-1),.05,.05)
			ck(arm.pull(i,c,k),"detent")
			c.held=false
			ck(not arm.pull(i,c,k),"lost")
	await clean()
	print("SPUR150 ",checks-failed,"/",checks)
	quit(int(failed>0))
