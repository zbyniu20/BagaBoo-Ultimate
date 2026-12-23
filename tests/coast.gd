extends SceneTree
const City=preload("res://scripts/tide.gd")
const Coast=preload("res://scripts/coast.gd")
var passed:=0
var failed:=0
func check(ok,label):
	if ok: passed+=1
	else:
		if failed<5: printerr("FAIL "+label)
		failed+=1
func _initialize(): call_deferred("run")
func run():
	var c=City.new()
	for i in 9:
		var at:Vector3=Coast.SPOTS[i]
		check(Coast.district(at)==i,"index")
		c.foot=false
		check(not c.clearance(at,0.),"no car in building")
		c.foot=true
		for j in 121: check(c.clearance(at+Vector3.BACK*(j*.05-1.6),0.),"front door")
		check(not c.clearance(at+Vector3(1.6,0,2.),0.),"wall")
	for x in range(-29,30):
		for z in range(-35,4):
			c.foot=false
			for i in 6:
				c.vehicle=i
				check(c.clearance(Vector3(x*12,0,z*12),PI/4),"junction")
	for p in [Vector3(361,0,0),Vector3(-361,0,0),Vector3(0,0,49),Vector3(0,0,-433)]: check(not c.road(p),"bounds")
	c.vehicle=0
	c.pos=Vector3(120,0,-36)
	c.time=70
	check(c.tick(.01,0,0,false)!="water","upland")
	c.pos=Vector3(0,0,-36)
	check(c.tick(.01,0,0,false)=="water","flood")
	var w=preload("res://scripts/works.gd").new()
	var ink=preload("res://scripts/archipelago.gd").new()
	w.ink=ink
	root.add_child(w)
	w.city()
	var pool=w.coast
	check(pool.changed==225,"initial")
	for mm in [pool.walls,pool.roof,pool.detail,pool.things]:
		for at in Coast.SPOTS: check(mm.custom_aabb.has_point(at+Vector3.UP*30),"bounds after recovery")
	pool.update(Vector3(0,0,-2))
	check(pool.changed==15,"strip")
	pool.update(Vector3(0,0,-8))
	check(pool.changed==0,"stable")
	for p in Coast.SPOTS:
		pool.update(p)
		check(pool.houses[pool.area].visible,"visible")
		for i in 225:
			check(p.distance_to(pool.occupied[i])<120.,"cell index")
			if DisplayServer.get_name()=="headless": continue
			var a:Vector3=pool.walls.get_instance_transform(i).origin
			check(a.y<=-90 or p.distance_to(a)<137.,"pool wrapped")
	w.free()
	ink.free()
	print("Coast ",passed,"/",passed+failed)
	quit(int(failed>0))
