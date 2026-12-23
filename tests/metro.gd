extends "ultimate.gd"
func run():
	var fn:="user://quay-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(49)
	check(app.zone!=49,"locked")
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var street=app.street
	var coast=app.world.coast
	var types:={}
	var count:=0
	for x in range(-30,30):
		for z in range(-36,4):
			if not coast.building(x,z): continue
			count+=1
			var p:=Vector3(12*x+6,0,z*12+6)
			types[coast.district(p)*6+street.kind(p)]=p
			check(cast_door(coast,p),"street entrance")
	print("Addresses ",count)
	check(types.size()==54,"district styles")
	street.use(app)
	check(not app.hunt,"no car entrance")
	c.action("park",-1)
	app.hud.hide()
	for i in 6:
		c.pos=types[42+i]+Vector3.BACK*3.2
		var prev=c.pos
		street.use(app)
		var q=app.hunt
		check(q and q.style==i,"door")
		q.tick(app,.03,Vector2.ZERO,[],[0,0],[false,false])
		if i==0:
			app.cam.global_position=Vector3(0,1.66,4.2)
			app.cam.look_at(Vector3(0,1.6,-4),Vector3.UP)
			await shoot("hall")
		q.pos=q.STAMP
		var cash=c.coins
		q.action(app)
		q.action(app)
		check(c.coins==cash+15,"unique stamps")
		q.pos=q.LIFT
		q.action(app)
		check(q.roof and q.can(q.pos),"terrace")
		q.pos=q.DIAL
		q.action(app)
		check(q.stop==0,"next")
		if i==5:
			q.pos=q.TRAM
			q.action(app)
			check(c.pos==coast.SPOTS[0]+Vector3.BACK*4,"fast transit")
		else:
			app.go("break",4)
			app.select()
			check(c.pos==prev,"return")
		check(not app.hunt and c.parking==Vector3.ZERO and app.world.visible,"car retained")
	app.queue_free()
	await create_timer(.55).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Metro ",passed,"/",passed+failed)
	quit(int(failed>0))

func cast_door(coast,p:Vector3):
	return coast.road(p+Vector3.BACK*3,true)
