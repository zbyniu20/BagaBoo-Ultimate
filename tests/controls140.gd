extends "signal120.gd"
const Drive=preload("driver125.gd")
func feed(r,p):
	r.play(a,.05,Vector2.LEFT if p==1 else Vector2.RIGHT,[],[],[true,true],p!=0)
func run():
	seed(140)
	fixture()
	for i in 6: a.journal.mark("lock"+str(i))
	for id in range(1,36):
		for b in [1,2]:
			a.enter(-1)
			a.start_signal(id)
			var r=a.instrument
			if not r: quit(1);return
			ck(not a.world.monster.visible and not r.reader.visible,"no overlap")
			ck(r.rig150.pair.size()==2 and r.rig150.root.visible and r.rig150.mode=="A","entry wheels")
			feed(r,0)
			feed(r,b)
			feed(r,0)
			for steps in 400:
				if not a.instrument: break
				feed(r,Drive.command(r))
			ck(not a.instrument and a.route120==b and a.walk.resumed and r.errors==0,str([id,b,r.errors]))
			if failed: break
		if failed: break
	await clean()
	print("CONTROL140 ",checks-failed,"/",checks)
	quit(int(failed>0))
