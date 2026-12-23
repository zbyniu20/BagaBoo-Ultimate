extends SceneTree
var passed:=0
var failed:=0
func check(ok,label):
	if ok: passed+=1
	else:
		failed+=1
		if failed<9: printerr("FAIL ",label)
func _initialize(): call_deferred("run")
func run():
	var filename:="user://lights-"+str(OS.get_process_id())
	var app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(filename)
	app.medal=preload("res://scripts/medal.gd").new(filename+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	for i in 7: app.journal.mark("lock"+str(i))
	for id in range(1,36):
		app.enter(id)
		var walk=app.walk
		var m=app.world.compass
		var dt:=1./90.
		walk.shield=40.
		walk.scene_lock.done=true
		for i in 3:
			var root_pos:Vector3=m.roots[i]-Vector3.UP*1.14
			check(walk.allowed(root_pos),"reachable")
			var tangent:Vector3=(walk.points[m.lights[i]]-walk.points[m.lights[i]-1]).normalized()
			walk.pos=root_pos-tangent*.34-tangent.cross(Vector3.UP)*m.sides[i]*.32
			walk.goal=m.lights[i]
			check(walk.allowed(walk.pos) and m.prompt(walk,0)!="","visible hint")
			for k in 59:
				if m.lit!=i: break
				var j:=int(m.sides[i]>0)
				var palms:=[Vector3.ZERO,Vector3.ZERO]
				palms[1-j if k<21 else j]=m.mark.position-walk.pos
				app.trail_tick(dt,Vector2.ZERO,palms,[0.,0.],[true,true])
				if k==20: check(m.lit==i,"wrong hand ignored")
			check(m.lit==i+1,"correct touch")
		check(m.finished and not m.mark.visible and app.journal.has("light"+str(id)),"rescued")
		await process_frame
	app.enter(-1)
	var saved=preload("res://scripts/journal.gd").new(filename)
	check(saved.total("light")==35,"persistent collection")
	app.enter(28)
	check(app.world.compass.finished and not app.world.compass.mark.visible,"already found")
	app.enter(1,"NENWN")
	check(app.world.compass==null,"no farm on custom route")
	app.queue_free()
	await create_timer(.6).timeout
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(filename+ext): DirAccess.remove_absolute(filename+ext)
	print("Lights ",passed,"/",passed+failed)
	quit(int(failed>0))
