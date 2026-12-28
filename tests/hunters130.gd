extends "train106.gd"
const H=preload("res://scripts/stalker130.gd")
func run():
	for kind in 6:
		for i in 100:
			var side=1+i%2
			var sample=H.new()
			sample.setup(5*kind,i)
			sample.previous=side
			if kind==0: sample.previous=3-side
			sample.old_time=-.25
			sample.rhythm=.25
			sample.sense(Vector3.LEFT*.25,side,2.,["W","G","W","C","R","B"][kind],false)
			ck(sample.echo and sample.state==H.SUSPECT,"habitat")
			for frame in 32: sample.update(.05,side)
			ck(sample.state==H.PATROL and not sample.losses,"false alarm")
			var trace=Vector3(-.25 if side==1 else .25,0,-.02*(i%7))
			for defence in 4:
				var h=H.new()
				h.setup(5*kind+(i%5),i)
				h.sense(trace,side,2.,["W","G","W","C","R","B"][kind],true)
				ck(h.state==H.SUSPECT,"trace")
				for k in 20: h.update(.05,0,false)
				ck(h.state==H.SUSPECT,"tracking")
				for k in 30:
					h.update(.05,0)
					if h.state==H.WARN: break
				ck(h.state==H.WARN and h.seen==trace,"last signal")
				var result=0
				for k in 100:
					var action=[0,3-side,side,side if k<9 else 0][defence]
					result=h.update(.05,action)
					if result: break
				ck(result==(-1 if defence==2 else 1),"resolve")
				for k in 65: h.update(.05,0)
				ck(h.state==H.PATROL,"return")
		print("HUNTER130 ",kind," 400")
	for i in 100:
		var h=H.new()
		h.setup(i%30,i)
		h.result(false)
		h.result(false)
		ck(h.help,"assist")
		h.result(true)
		ck(h.help,"one")
		h.result(true)
		ck(not h.help,"two")
	for size in [1,2,4,5]:
		var ids=range(1,size+1)
		for turn in size:
			var roles=[]
			for i in ids: roles.append_array(Rail.duties(ids,i,turn))
			roles.sort()
			ck(roles==range(5),"roles")
	print("HUNTERS130 ",checks-bad,"/",checks)
	quit(int(bad>0))
