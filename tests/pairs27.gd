extends SceneTree
# Cross-play recorded physical samples, with the same initial leading side.
# A coincidental pass on one seed is allowed. Look for interchangeable policies.
const C=preload("res://scripts/crossing.gd")
const D=preload("crossing_driver.gd")
func board(id:int,seed27:int):
	return C.new(id,2,seed27+id%2,Vector3.ZERO,Vector3.FORWARD)
func record_inputs(id:int,n:int)->Array:
	var c=board(id,n)
	var tape:=[]
	for frame in 200:
		var p:Vector3=D.position(c)
		var hands:=D.hands(c,p)
		tape.append([p,hands])
		if c.update(.06,p,hands): return tape
	return []
func _initialize():
	var bad:=0
	var same:={}
	for a in range(1,46):
		var others:=[]
		for b in range(1,46):
			if a!=b: others.append(b)
		for n in [0,1,3,4,7,9,12,17]:
			var tape:=record_inputs(a,n)
			if not tape:
				printerr("FAIL recording ",[a,n])
				bad+=1
				break
			for b in others.duplicate():
				var c=board(b,n)
				for frame in tape:
					if c.update(.06,frame[0],frame[1]): break
				if not c.solved: others.erase(b)
		same[a]=others
		for b in others:
			if b<a and a in same[b]:
				printerr("FAIL interchangeable ",[a,b])
				bad+=1
		if others: print("One-way ",a," -> ",others)
	print("Pairs27 990 pairs, failures ",bad)
	quit(int(bad>0))
