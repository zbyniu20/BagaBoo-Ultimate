extends RefCounted
const OK_HANDS:=[true,true]
const OPEN:=[0.,0.]
static func play_sport(app,check:Callable,id:int,hz:int):
	app.go("motion",id)
	app.select()
	var m=app.court
	var dt:=1./hz
	var p:=[Vector3(-.25,1.1,-.38),Vector3(.25,1.1,-.38)]
	m.step(dt,p,OPEN,OK_HANDS)
	m.step(dt,p,[1.,1.],[false,true])
	check.call(not m.ready and not m.flying and m.held==-1,"untracked resets "+str(id))
	for round_id in 5:
		if app.panel!="court": break
		app.court_tick(dt,p,OPEN,OK_HANDS)
		var i:=round_id%2
		for j in 4*hz:
			var grip:=[0.,0.]
			match id:
				0:
					p[i]=Vector3(m.side*.22,1.08,-.32)
					if j<4: grip[i]=1.
				1:
					p[i]=Vector3(m.side*.22,1.12,-.32)
					grip[i]=1.
				2: p=[m.rings[0].position+Vector3.LEFT*.07,m.rings[0].position+Vector3.RIGHT*.07]
				3:
					p[i]=Vector3(m.side*.23,1.31-j*dt*.61,-.34)
					grip[i]=1.
				4:
					grip=[1.,1.]
					for hand in 2:
						p[hand]=Vector3((2*hand-1)*.23,1.05,-.36).lerp(m.rings[hand].position,minf(1.,j*dt*2.))
			app.court_tick(dt,p,grip,OK_HANDS)
			if app.panel!="court" or m.hits>round_id: break
	check.call(app.panel=="motion" and app.journal.has("motion"+str(id)),"sport %d @ %d"%[id,hz])
