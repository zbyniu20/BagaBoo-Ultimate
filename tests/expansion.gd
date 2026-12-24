extends "ultimate.gd"
const Coast=preload("res://scripts/coast.gd")
func run():
	var fn:="user://expansion-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.journal.mark("lock6")
	app.enter(36)
	app.go("break",10)
	app.select()
	check(app.panel=="tour","tour via menu")
	var c=app.city
	var w=app.world
	var tour=w.tour
	app.select()
	check(tour.mode==0,"beacons")
	var palms:=[Vector3(0,1.58,-.52),Vector3.ZERO]
	for i in 9:
		var q:Vector3=tour.target()
		c.pos=q+Vector3.BACK*6.
		app.city_tick(.01,Vector2.ZERO,true)
		if i==0: await shoot("beacon")
		check(c.action("park",-1)=="ok","park")
		c.drive_step(7.4,0.)
		check(c.pos.distance_to(q+Vector3.FORWARD*1.4)<.02,"walk through door")
		app.city_tick(.4,Vector2.ZERO,true,palms,[false,true])
		check(tour.count==i,"invalid hand")
		if i==0: await shoot("inside")
		for t in 36: app.city_tick(1./90.,Vector2.ZERO,true,palms,OK_HANDS)
		check(tour.count==i+1 and app.journal.has("wave"+str(tour.ORDER[i])),"lit")
		c.drive_step(-7.4,0.)
		check(c.action("park",-1)=="ok","back to vehicle")
	check(tour.mode==-1,"campaign complete")
	c.home()
	for id in range(1,4):
		app.go("tour",id)
		app.select()
		check(tour.mode==id,"lap started")
		for gate in tour.LAPS[id-1]:
			var direction:Vector3=(gate-c.pos).normalized()
			var angle:=atan2(-direction.x,-direction.z)
			c.yaw=angle
			for k in 540:
				if c.pos.distance_to(gate)<.1: break
				c.drive_step(minf(.96,c.pos.distance_to(gate)),angle)
				if tour.mode<0:
					c.speed=0.
					continue
				app.stamp+=.12
				if id==2 and tour.next==tour.LAPS[id-1].find(gate):
					c.speed=3.
					app.city_tick(.12,Vector2.ZERO,false)
				else:
					c.speed=0.
					app.city_tick(.12,Vector2.ZERO,true)
				if id==1 and k==77 and gate.x==96 and gate.z==0: await shoot("street")
			if id==3 and tour.mode>0 and tour.next==tour.LAPS[id-1].find(gate):
				for t in 6: app.city_tick(.12,Vector2.ZERO,true)
			check(c.pos.distance_to(gate)<.11,"clear road %s %s"%[gate,c.pos])
		check(tour.mode==-1 and app.journal.has("circuit"+str(id)),"finish "+str(id))
	c.home()
	tour.start(1,c)
	c.pos=Vector3(96,0,0)
	app.city_tick(.01,Vector2.ZERO,true)
	check(tour.mode<0,"teleport cancels")
	app.enter(36)
	check(app.world.tour.count==9,"restored lamps")
	await extras()
	app.queue_free()
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Expansion ",passed,"/",passed+failed)
	quit(int(failed>0))

func extras():
	app.enter(-1)
	await shoot("station")
	for i in 6:
		app.enter(1+i*5)
		app._physics_process(.02)
		await shoot("area"+str(i))
	app.enter(-1)
	app.cursor=24
	preload("station_nav.gd").choose(app)
	check(app.zone==38 and app.hunt!=null,"arena from menu")
	var h=app.hunt
	h.pos=h.enemy
	h.solo(.1)
	check(h.phase==2,"no tag during grace")
	h.pos=Vector3.ZERO
	app._physics_process(.02)
	await shoot("blackout")
	for i in 230: h.tick(app,.01,Vector2(0,1),[],[0,0],[false,false])
	check(h.pos.z>=-6.43 and h.pos.z< -5.9,"collision")
	for p in h.PADS:
		h.pos=p
		for i in 70: h.tick(app,.01,Vector2.ZERO,[],[0,0],[false,false])
	check(h.winner==2 and app.journal.has("blackoutsolo"),"crew victory")
	for i in 510: h.tick(app,.01,Vector2.ZERO,[],[0,0],[false,false])
	check(h.step==0 and h.phase==2,"reset")
	for i in 2450:
		if h.phase==3: break
		h.tick(app,.01,Vector2.ZERO,[],[0,0],[false,false])
	check(h.winner==1 and h.elapsed<25,"hunter navigated")
