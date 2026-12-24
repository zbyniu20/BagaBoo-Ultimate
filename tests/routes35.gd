extends "continuity.gd"
const Coast=preload("res://scripts/coast.gd")
const Road=preload("res://scripts/arteries35.gd")
const Tide=preload("res://scripts/tide.gd")
func run():
	boot()
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var run35=app.street.drive
	check(app.world.coast.roads35.size()==9,"all districts")
	for i in 9:
		var valid:=true
		for n in 289:
			var p:=Road.center(i,n*.5)
			for offset in [-4.,-2.,0.,2.,4.]:
				var v=p+Vector3.BACK*offset
				if not Coast.passage(v,false,true) or Coast.district(v)!=i:
					if valid: print("Obstruction ",i," ",v)
					valid=false
		check(valid,"road clearance "+str(i))
		var money=c.coins
		for side in [1,-1]:
			c.home()
			c.pos=Road.center(i,0. if side==1 else 144.)*Vector3(1,0,1)
			app.go("break",16)
			app.select()
			check(app.panel=="routes35","menu")
			app.cursor=i+1
			app.select()
			app.city_tick(.03,Vector2.ZERO,false)
			check(run35.running and c.road35 and run35.forward==side,"start")
			check(c.action("park",-1)=="busy","no exit at height")
			check(app.cabin35.visible==(i not in [0,1,5,8]),"cockpit")
			var chassis=c.vehicle
			var max_y:=0.
			var all_inside:=true
			var n:=0
			for frame in 1400:
				if not run35.running: break
				var lane:float=run35.LANES[i][mini(4,run35.gate)]
				var steer:=clampf((lane-run35.lateral)*1.25-run35.slide*.33,-1.,1.)
				var gas:=.55 if run35.RULE[i]==2 else 1.
				var distance:float=run35.GATES[mini(run35.gate,4)]-run35.along
				if i==4 and run35.gate%2==0: gas=.43
				if i==6 and distance<.9 and distance>0: gas=0.
				app.city_tick(.04,Vector2(steer,gas),i==1 and distance==0.)
				if frame%40==0: app.redraw()
				if not Coast.passage(c.pos,false,true) or absf(run35.lateral)>3.4: all_inside=false
				max_y=maxf(max_y,run35.height)
				n+=1
			print("Run ",i," dir ",side," ",run35.hits,"/5 ",snappedf(run35.elapsed,.01),"s bumps ",run35.bumps)
			check(all_inside and n>=230 and not c.road35,"course")
			check(max_y>4.5 if i in Road.HIGH or i in Road.CANAL else max_y<.15,"grade")
			var end=Road.center(i,144. if side==1 else 0.)*Vector3(1,0,1)
			check(c.pos.is_equal_approx(end) and c.vehicle==chassis and c.clearance(c.pos,c.yaw),"exit")
			check(run35.hits==5 and c.coins==money+120,"score and unique reward")
		await process_frame
	check(app.journal.total("road35_")==9,"all wins")
	c.home()
	c.coins=3000
	for model in [10,11]:
		app.go("garage",model)
		app.select()
		var saved=Tide.new()
		saved.restore(Journal.new(fn).data.garage)
		check(saved.vehicle==model and saved.owned&(1<<model),"garage")
		c.action("park",-1)
		app.city_tick(.03,Vector2.ZERO,false)
		check(is_instance_valid(app.world.parked),"parked")
		c.action("park",-1)
		app.city_tick(.03,Vector2.ZERO,false)
		await process_frame
	c.pos=Road.center(1,0.)*Vector3(1,0,1)
	run35.choose(app,2)
	app.city_tick(.03,Vector2.ZERO,false)
	for i in 100: app.city_tick(.03,Vector2.ONE,false)
	check(run35.bumps>0,"bank collision")
	run35.choose(app,0)
	check(not c.road35 and run35.height==0. and c.pos.y==0 and c.speed==0,"abort")
	app.journal.data.gentle_drive=true
	c.vehicle=5
	c.damage34=3
	for i in [3,4,6,7]:
		c.home()
		c.pos=Road.center(i,0.)*Vector3(1,0,1)
		run35.choose(app,i+1)
		app.city_tick(.03,Vector2.ZERO,false)
		var before=c.coins
		for frame in 1800:
			if not run35.running: break
			var k:=mini(run35.gate,4)
			var lane:float=run35.LANES[i][k]
			var steer:=clampf((lane-run35.lateral)*1.25-run35.slide*.33,-1.,1.)
			var gas:=1.
			if i==4 and k%2==0: gas=.68
			var distance:float=run35.GATES[k]-run35.along
			if i==6 and distance<.7 and distance>0: gas=0.
			app.city_tick(.04,Vector2(steer,gas),false)
		check(not run35.running and run35.hits==5 and (i==4 or run35.elapsed<=run35.deadline),"gentle "+str(i))
		check(c.coins==before,"no duplicate reward")
	print("Routes35 ",passed,"/",passed+failed)
	app.queue_free()
	await create_timer(.4).timeout
	quit(int(failed>0))
