extends "signal120.gd"

# Feed the tracked path with synthetic palm positions and grip axes.
# Keep the real controller selection, task, detector and save code active.
func pose(r,button,travel):
	var points=[]
	var strength=[0.,0.]
	for i in 2:
		var s=2*i-1
		var point=Vector3(s*.23,-.14,.18)
		if button==i+1:
			strength[i]=.93
			if travel:
				match r.rig150.mode:
					"W","D","G": point.y+=.054
					"B","A","T": point.x+=s*.054
					_: point.z+=.054
		points.append(a.rig.to_local(r.rack.to_global(point))+Vector3.UP*a.offset)
	r.play(a,1./72.,Vector2.ZERO,points,strength,[true,true],false)

func run():
	seed(165)
	fixture()
	for i in 6: a.journal.mark("lock"+str(i))
	for id in range(1,36):
		for b in [1,2]:
			a.enter(-1)
			a.start_signal(id)
			var r=a.instrument
			a.xr=true
			pose(r,0,false)
			pose(r,b,false)
			ck(r.branch==0,"squeeze alone")
			pose(r,b,true)
			ck(r.branch==b,"travel")
			pose(r,0,false)
			for i in 1600:
				if not a.instrument: break
				var next=preload("driver125.gd").command(r)
				if next and not r.tools[next-1].held: pose(r,next,false)
				pose(r,next,true)
			a.xr=false
			ck(not a.instrument and r.errors==0 and a.route120==b,[id,b,r.errors,r.step])
			if failed: break
		if failed: break
	await clean()
	print("PALMS165 ",checks-failed,"/",checks)
	quit(int(failed>0))
