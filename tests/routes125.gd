extends "signal120.gd"
const Drive=preload("driver125.gd")
func begin(k,b):
	var r=Probe.new()
	r.id=k
	r.seed_id=137+k
	r.simulate(.05,0)
	r.simulate(.05,b)
	r.simulate(.05,0)
	return r

func run():
	fixture()
	var tapes=[]
	for k in range(1,36):
		var both=[]
		for b in [1,2]:
			var r=begin(k,b)
			var moves=Drive.play(r)
			ck(r.solved and not r.errors,"clean "+str([k,b,r.errors]))
			both.append(moves)
			r=begin(k,b)
			for i in 5:
				r.simulate(.05,3)
				r.simulate(.05,0)
			Drive.play(r)
			ck(r.errors>0 and r.solved,"fault "+str([k,b]))
			r=begin(k,b)
			for i in 80:
				r.simulate(.05,Drive.command(r))
				if r.step: break
			if r.score: r.checkpoint(a.journal)
			r=begin(k,b)
			if r.score:
				r.resume_score(preload("res://scripts/journal.gd").new(a.journal.path))
				ck(r.step==1,"saved "+str(k))
			Drive.play(r)
			ck(r.solved,"resume "+str(k))
		tapes.append(both)
		print("TAPE125 ",k," ","".join(both[0].map(func(v):return str(v)))," ","".join(both[1].map(func(v):return str(v))))
	var pairs=[]
	for i in tapes.size():
		for j in i:
			for b in [1,2]:
				for d in [[i,j],[j,i]]:
					var other=begin(d[1]+1,b)
					for key in tapes[d[0]][b-1]: other.simulate(.05,key)
					if other.solved and not other.errors: pairs.append([d[0]+1,d[1]+1,b])
	print("CROSS125 ",pairs)
	await clean()
	print("ROUTES125 ",checks-failed,"/",checks)
	quit(int(failed>0))
