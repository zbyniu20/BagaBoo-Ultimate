extends "signal120.gd"
func run():
	seed(155)
	fixture()
	a.room.access.category="ADULT"
	for k in 6:
		a.enter(-1)
		a.start_signal(5*k+1)
		var r=a.instrument
		var h=r.hunter
		var modes={}
		for i in 12:
			h.state=h.PATROL
			h.sense(Vector3.LEFT*.25,1,1,"",true)
			for j in 17:
				h.update(.05,0)
				r.visitor.tick(a,r,.05)
				if h.active(): break
			ck(h.active() and h.symbols()!="","warn")
			modes[h.tactic155]=1
			for p in h.pattern155:
				h.update(.05,0)
				h.update(.05,p)
			ck(h.repel155==i+1 and h.state==h.SEARCH,"counter")
		ck(modes.size()==3,"paths")
		r.visitor.wait=0.
		r.visitor.tick(a,r,.04)
		ck(r.visitor.aura.visible,"aura")
		a.journal.data.quiet_effects=true
		r.visitor.tick(a,r,.04)
		ck(not r.visitor.aura.visible,"quiet")
		a.journal.data.quiet_effects=false
	await clean()
	print("VISIT155 ",checks-failed,"/",checks)
	quit(int(failed>0))
