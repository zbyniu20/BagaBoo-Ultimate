extends SceneTree
var checks=0
var failed=0
var a
var v
var h=[Vector3.ZERO,Vector3.ZERO]
func ck(ok,label):
	checks+=1
	if not ok:
		failed+=1
		if failed<15: printerr("FAIL ",label)
func _initialize(): call_deferred("run")
func press(bits=0,dt=.05):
	v.tick(a,dt,Vector2.ZERO,bits,h,[float(bits&1),float((bits>>1)&1)],[true,true],null)
func task(code):
	var c=a.city
	c.pos=v.goal
	c.speed=0.
	c.foot=code in [4,7]
	c.yaw=0.
	v.prev=0
	v.time=3.
	match code:
		0: press(0,.61)
		1: c.speed=-1.;press()
		2: press(3,1.1)
		3: press(1);press(2);press(1)
		4: a.cam.global_position=c.pos+Vector3.UP*1.52;press(0,1.4)
		5: c.speed=4.;press()
		6: press(4)
		7: c.speed=2.;press()
		8: press(3);press(1);press(3);press(1);press(3)
		9: press(4,1.5);press()
		10: c.speed=3.;press()
		11: press(0,3.15)
		12: press(3);press()
		13: c.speed=7.;press()
		14: press(3,1.5)
		15: c.speed=2.;press()
func run():
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://variety-"+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	v=a.waves.v
	var layouts=[]
	for i in 12:
		ck(v.start(a,9,i),"venue")
		ck(v.land.clear_at(v.pos) and v.land.clear_at(Vector3.ZERO),"spawn")
		ck(v.land.obstacles.size()<=32 and v.land.obstacles.size()>=5,"cover count "+str(i))
		ck(not v.land.obstacles in layouts,"different layout")
		layouts.append(v.land.obstacles.duplicate())
		for j in v.land.obstacles.size():
			ck(not v.land.clear_at(v.land.obstacles[j]),"solid")
			v.land.broken[j]=true
			ck(v.land.clear_at(v.land.obstacles[j]),"gone")
		for sign81 in [-1,1]:
			var p=Vector3(0,0,sign81*7)
			ck(v.land.clear_at(p) and v.game.pace81(v,p)!=1.,"pad")
		v.leave(a)
	a.journal.mark("lock6")
	a.enter(36)
	var c=a.city
	var codes={}
	var nav=preload("res://scripts/harbor_map.gd").new()
	for n in range(40,52):
		ck(v.start(a,6,n),"start")
		for j in 4:
			c.foot=false
			var action=v.operation.code
			codes[action]=true
			ck(c.Coast.passage(v.goal,false,false) and c.Coast.passage(v.goal,true,true),["legal",n,j,v.goal])
			ck(nav.path(c,v.goal).size()>0,["reachable",n,j,v.goal])
			c.pos=v.goal+Vector3.RIGHT*8
			press(3)
			ck(v.step==j and not v.ping,"no skip")
			task(action)
			ck(v.step==j+1,["complete",n,j,action])
		ck(a.journal.has("voy80_6_"+str(n)) and not v.active,["credit",n])
		if v.active: v.leave(a)
	ck(codes.size()==16,"verbs")
	var models=[]
	for i in range(12,30):
		var body=a.crew.vehicle(a.world,false,i)
		var copy=a.crew.vehicle(a.world,false,i)
		ck(body.get_child_count()==2 and copy.get_child(0).mesh==body.get_child(0).mesh,"shared")
		var box=body.get_child(1).mesh.get_aabb()
		ck(box.size.x>1. and box.size.z>=3. and box.size.y>.45,["dimensions",i,box])
		ck(not box in models,"unique profile")
		models.append(box)
		c.vehicle=i
		c.pos=Vector3.ZERO
		c.speed=0.
		c.foot=false
		c.yaw=0.
		for j in 25: c.tick(.02,1.,0.,false)
		ck(c.speed>1 and c.pos.z<0,"drive")
		for j in 25: c.tick(.02,0.,0.,true)
		ck(c.speed==0.,"brake")
		copy.free()
		body.free()
	# Let deferred 3D playback reach the mixer before shutting down the scene.
	await physics_frame
	await process_frame
	for node in a.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.28).timeout
	a.free()
	await create_timer(.28).timeout
	print("VARIETY81 ",checks-failed,"/",checks)
	quit(int(failed>0))
