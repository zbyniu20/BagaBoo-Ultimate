extends SceneTree
const C=preload("res://scripts/crossing.gd")
const D=preload("crossing_driver.gd")
const Words=preload("res://scripts/crossing_words.gd")
var bad:=0
var checks:=0
func check(ok,msg):
	checks+=1
	if not ok:
		bad+=1
		if bad<20: printerr("FAIL ",msg)
func _initialize():
	for row in Words.ROWS:
		check(row.split("|",false).size()==8,row)
	for i in range(1,46):
		for n in 12:
			for leg in range(3 if i<=35 else 1):
				var c=C.new(i,leg,n,Vector3.ZERO,Vector3.FORWARD)
				for frame in 50:
					c.update(.04,Vector3.ZERO,[Vector3.UP*1.1,Vector3.UP*1.1])
				check(not c.solved,["old taps",i,n,leg])
				c=C.new(i,leg,n,Vector3.ZERO,Vector3.FORWARD)
				for frame in 350:
					var p:=D.position(c)
					if c.update(.04,p,D.hands(c,p)): break
				check(c.solved and not c.errors,[i,n,leg,c.phase,c.value,c.cue,c.errors])
	var load_case=C.new(1,0,1,Vector3.ZERO,Vector3.FORWARD)
	var source:int=load_case.side
	var weight:int=load_case.value
	var a:=[load_case.pad(source),null]
	load_case.update(.05,Vector3.ZERO,a,[1.,0.])
	check(load_case.carrier==0 and load_case.value==weight,"grasp")
	load_case.update(.05,Vector3.ZERO,[null,null],[1.,0.])
	check(load_case.carrier==-1 and load_case.value==weight,"tracking loss")
	load_case.update(.05,Vector3.ZERO,a,[1.,0.])
	load_case.update(.05,Vector3.ZERO,[Vector3.UP,null],[0.,0.])
	check(load_case.carrier==-1 and load_case.value==weight,"dropped ballast")
	load_case.update(.05,Vector3.ZERO,a,[1.,0.])
	load_case.update(.05,Vector3.ZERO,[load_case.pad(1-source),null],[0.,0.])
	for frame in 22: load_case.update(.05,Vector3.ZERO,[null,null])
	check(load_case.solved,"carriage after transfer")
	print("Crossings ",checks-bad,"/",checks)
	quit(int(bad>0))
