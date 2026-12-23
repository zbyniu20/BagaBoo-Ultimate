extends SceneTree
var failures:=0
func check(ok,label):
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func _initialize():
	var kinds:={}
	for id in range(1,36):
		var data=preload("res://scripts/atlas.gd").PATHS[id]
		var w=preload("res://scripts/walk.gd").new(data[2],data[3],id)
		var h=w.hunter
		kinds[h.kind]=true
		check(w.points.size()>data[2].length()+5,"length")
		for i in 3:
			w.pos=w.seal()-Vector3.UP*1.13
			check(w.allowed(w.pos),"room")
			check(w.move(.01,Vector3.ZERO,[Vector3.UP*1.13,null])==("seal" if i<2 else "chamber"),"seal")
		w.pos=w.guardian_point()+Vector3.RIGHT*2
		for i in 70: h.tick(w,.01,2.9)
		check(h.hunting and h.position.is_finite(),"pursuit")
		w.decoy=1
		h.tick(w,.01,0)
		check(not h.hunting,"escape")
		w.time=12
		h.tick(w,.01,0)
		check(h.total==1 and h.sudden>0,"event")
		w.shared_clock=true
		h.shared=[w.pos.x,w.pos.z,.4,1]
		h.tick(w,.01,0)
		check(h.hunting and h.position.distance_to(w.guardian_point())>0,"shared")
	check(kinds.size()==16,"roster")
	print("35 chambers, 16 behaviours, failures ",failures)
	quit(int(failures>0))
