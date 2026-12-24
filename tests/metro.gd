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
			app.cam.global_position=Vector3(3.6,5.63,3.8)
			app.cam.look_at(Vector3(0,5,-4),Vector3.UP)
			await shoot("terrace")
		q.pos=q.STAMP
		var cash=c.coins
		q.action(app)
		check(c.coins==cash and q.souvenir.visible,"cannot collect on arrival")
		preload("seal_driver.gd").solve(q,func(): q.action(app),func(): q.tick(app,1./90.,Vector2.ZERO,[],OPEN,[false,false]))
		check(q.ready27(),"earned stamp")
		q.action(app)
		q.action(app)
		check(c.coins==cash+15,"unique stamps")
		q.pos=q.LIFT
		q.action(app)
		check(q.roof and q.can(q.pos),"terrace")
		q.pos=q.DIAL+Vector3.RIGHT*.85
		q.action(app)
		check(q.stop==(8 if i==1 else 0),"next")
		if i==5:
			q.pos=q.TRAM
			q.action(app)
			check(c.pos==coast.SPOTS[0]+Vector3.BACK*4,"fast transit")
		else:
			app.go("break",4)
			app.select()
			check(c.pos==prev,"return")
		check(not app.hunt and c.parking==Vector3.ZERO and app.world.visible,"car retained")
	var flow=street.traffic
	c.pos=Vector3.ZERO
	for n in 600: street.update(app,.05)
	print("Traffic ",[flow.corners,flow.stops,flow.visits])
	check(flow.corners>10 and flow.stops>0 and flow.visits>1,"cars, lights and pedestrians")
	app.city_tick(.016,Vector2.ZERO,false)
	check(coast.center==Vector2i.ZERO and not app.dash.visible,"return view refreshed")
	check(flow.steps in range(899,902),"bounded update rate")
	app.cam.global_position=Vector3(.77,1.68,-3.3)
	app.cam.look_at(Vector3(-3,2.7,-14),Vector3.UP)
	await shoot("port")
	check(flow.fleet.size()==8 and flow.crowd.size()==12,"bounded traffic")
	for a in flow.fleet:
		check(coast.road(a.body.position,false),"inside road")
	for x in [-360,360]:
		for z in [-432,48]:
			for car in flow.fleet:
				flow.route(car,Vector3(x,0,z),false)
				check(car.path.size()==4,"shore loop")
				for point in car.path: check(coast.road(point,false),"shore waypoint")
	var person=flow.crowd[0]
	flow.route(person,Vector3.ZERO,true)
	c.pos=person.body.position+Vector3.RIGHT*1.4
	flow.tick(app,.01,true)
	check(flow.hire(),"escort")
	var pay=c.coins
	for n in 350:
		var walker=flow.crowd[flow.guest]
		c.pos=walker.body.position+Vector3.BACK*1.3
		flow.tick(app,.05,true)
		if flow.guest<0: break
	check(flow.rewards==1 and c.coins==pay+25,"walk home once")
	var w=street.watch
	c.pos=Vector3.ZERO
	c.coins=0
	app.go("break",13)
	app.select()
	check(app.panel=="district","pause board")
	app.cursor=1
	app.select()
	check(c.coins==0 and w.mode<0,"no credit")
	for i in 4:
		app.go("district",i)
		var before=c.coins
		app.select()
		check(w.mode==i and app.panel=="","start job")
		var gain=w.pay-w.price
		for point in w.goals:
			c.pos=point
			var prevphase=w.phase
			w.tick(app,.03)
			if i==0:
				check(w.phase==prevphase,"moving through evidence")
				for k in 15: w.tick(app,.05)
			if i==1 and prevphase!=1:
				check(w.phase==prevphase and w.mode==i,"receipt required")
				street.use(app)
				w.tick(app,.03)
			if i==3 and prevphase==1:
				street.use(app)
				w.tick(app,.03)
				check(w.mode==3,"central drop rejected")
				c.pos.x+=.83 if w.zone%2 else -.83
				street.use(app)
				w.tick(app,.03)
			if w.pursuit:
				check(w.patrol.visible,"pursuit")
				c.pos=point+Vector3.BACK*36
				for f in 100: w.tick(app,.05)
				check(not w.pursuit and w.mode==i,"hide and escape")
		check(w.mode<0 and c.coins==before+gain,"payment")
		c.pos=Vector3.ZERO
	check(w.number(app,"rep2")==0 and w.number(app,"rep3")==1,"rival influence")
	w.choose(app,2)
	c.pos=w.goals[0]
	w.tick(app,.03)
	var cash0=c.coins
	for f in 360: w.tick(app,.05)
	check(w.mode<0 and c.coins<cash0 and c.coins>=0,"police capture")
	check(not w.visible_from(Vector3(0,0,0),Vector3(10,0,10)),"building occlusion")
	check(w.visible_from(Vector3(0,0,0),Vector3(-10,0,10)),"open square sight")
	check(w.visible_from(Vector3(0,0,0),Vector3(0,0,12)),"straight sight")
	app.queue_free()
	await create_timer(.55).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Metro ",passed,"/",passed+failed)
	quit(int(failed>0))

func cast_door(coast,p:Vector3):
	return coast.road(p+Vector3.BACK*3,true)
