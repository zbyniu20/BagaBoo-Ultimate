extends "courier101.gd"
func tackle():
	var b=v.extra110
	for sector in 3:
		var at=b.start+b.delta*(.2+.3*sector)
		var axis=b.delta.normalized()
		var ok=false
		for shift in [0.,1.,-1.,2.,-2.,3.,-3.]:
			var q=at+axis*shift
			if not v.land.clear_at(q) or grid.is_point_solid(vec(q)) or q.distance_to(v.goal)<3.35: continue
			if go(q,1):
				ok=true
				break
		if not ok: return false
		frame()
		for t in 12:
			frame(Vector2.ZERO,[1,2-(v.id+sector)%2,4][v.id%3])
		frame()
		if b.earned!=sector+1: return false
	return true

func run():
	var fn="user://pilot-"+str(randi())+".json"
	a=preload("res://scenes/station.tscn").instantiate()
	a.journal=J.new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	v=a.waves.v
	for i in 12:
		var w=a.waves
		w.open(a,"midnight")
		for n in 6: w.keypress(a,KEY_RIGHT)
		w.keypress(a,KEY_ENTER)
		for n in i: w.keypress(a,KEY_RIGHT)
		w.keypress(a,KEY_ENTER)
		ck(v.extra110 and v.id==i,i)
		map()
		ck(finish(0),i)
		var success=tackle()
		ck(success,[i,v.pos,v.goal,v.pilot_hint,v.extra110.delta.length()])
		ck(finish(1) and J.new(fn).has("pilot110_"+str(i)),["finish",i])
		v.leave(a)
		await process_frame
	for node in a.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.3).timeout
	a.free()
	await process_frame
	print("Pilot110 ",checks-bad,"/",checks," metres ",walked)
	quit(int(bad>0))
