extends SceneTree
const C=preload("res://scripts/charts80.gd")
const V=preload("res://scripts/voyage80.gd")
var bad=0
var checks=0
func ck(ok,msg):
	checks+=1
	if not ok:
		bad+=1
		if bad<8: printerr("FAIL ",msg)
func _initialize(): call_deferred("run")
func run():
	var a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://b80-"+str(Time.get_unix_time_from_system())+'-'+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	var v=V.new()
	ck(v.start(a,1,1),"start")
	for i in 12:
		v.land.update_detail(i)
		for j in range(i,80,12): ck(v.land.clear_at(C.site(j)),j)
		for m in range(i,36,12):
			for t in 6: ck(v.land.clear_at(C.route(m,t)),[m,t])
	v.leave(a)
	for k in range(1,8):
		if k==5:
			a.journal.mark("lock6")
			a.enter(36)
		ck(v.start(a,k,0),k)
		v.tick(a,.01,Vector2.ZERO,0,[Vector3.ZERO,Vector3.ZERO],[0.,0.],[true,true],null)
		for i in [0,36,60,100,50,20,40,12][k]:
			v.id=i
			for j in v.count_steps():
				v.step=j
				v.locate(a)
				ck(v.action_code() in range(6 if k>=5 else 18),[i,j])
		v.next(a)
		ck(not v.active and a.journal.has("voy80_%d_%d"%[k,v.id]),"reward "+str(k))
		v.leave(a)
	for i in range(12,30):
		var body=a.crew.vehicle(a.world,false,i)
		ck(body.get_child_count()>0,i)
		body.free()
	print("VOYAGE ",checks-bad,"/",checks)
	# Let deferred 3D playback reach the mixer before shutting down the scene.
	await physics_frame
	await process_frame
	for node in a.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.2).timeout
	a.free()
	await create_timer(.2).timeout
	quit(int(bad>0))
