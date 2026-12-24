extends "continuity.gd"
const Coast=preload("res://scripts/coast.gd")
const Words=preload("res://scripts/words34.gd")
var c
var life
var event
var law
var b
func select34(i:int):
	app.cursor=i
	app.select()
	app.redraw()

func tick(dt:=.04):
	app.city_tick(dt,Vector2.ZERO,false)
	app.redraw()

func start(id:int):
	c.home()
	event.reset(c)
	event.next_kind=id
	app.go("break",15)
	app.select()
	check(app.panel=="life34","pause shortcut")
	select34(0)
	check(app.panel=="" and event.active and event.kind==id and c.busy34,"accepted")
	tick()

func run():
	boot()
	app.journal.mark("lock6")
	app.enter(36)
	c=app.city
	c.coins=5000
	life=app.street.life
	b=life.blocks
	event=life.event
	law=life.law
	tick()
	app.go("phone",11)
	app.select()
	select34(3)
	select34(9)
	check(app.panel=="life34","phone shortcut")
	for i in 8:
		app.apply_language(i)
		for key in Words.TEXT:
			check(Words.TEXT[key].split("|").size()==8 and not Words.t(key).is_empty(),"text "+key)
		for page in ["life34","atlas34","bay34","house34","choice34"]:
			app.go(page)
			for k in app.menu_list().size():
				app.cursor=k
				app.redraw()
				for label in app.hud.labels:
					for row in label.text.split("\n"):
						check(app.hud.measure(row,label.font_size)*label.pixel_size<=2.171,"overflow "+page+" "+row)
	app.go("")
	for id in 9:
		app.go("atlas34",id)
		app.select()
		check(life.route==2 and b.district==id,"GPS home")
		c.foot=true
		c.pos=b.door(id)
		tick()
		check(app.panel=="house34" and c.clearance(c.pos,0.) and Coast.district(c.pos)==id,"home "+str(id))
		var price=b.price(app.journal,id)
		var prev=c.coins
		select34(0)
		check(c.coins==prev-price and b.tier(app.journal,id)==1 and b.keys[id].visible,"ownership")
		select34(2)
		c.foot=false
		check(c.clearance(c.parking,PI/2) and not Coast.basin(c.parking),"vehicle recall")
		c.foot=true
		app.street.use(app)
		check(app.hunt!=null and app.hunt.wing.address==b.homes[id],"interior "+str(id))
		if app.hunt: app.hunt.leave(app)
		c.foot=false
		c.pos=b.bays[id]
		tick()
		check(c.clearance(c.pos,0.) and not Coast.basin(c.pos) and Coast.district(c.pos)==id,"bay "+str(id))
		app.go("life34",2)
		app.select()
		check(app.panel=="bay34","bay menu")
		app.go("")
		await process_frame
	app.go("life34",2)
	app.select()
	var money=c.coins
	select34(1)
	check(c.setup34==1 and c.coins==money-135,"sport")
	select34(4)
	select34(1)
	check(c.setup34==1 and c.coins==money-135,"already bought")
	select34(5)
	check(c.paint34==1 and c.coins==money-160,"paint")
	select34(2)
	check(c.setup34==2,"grip")
	select34(3)
	check(c.setup34==3,"protection")
	c.impact=6.
	b.tick(app,.03,true)
	check(c.damage34==0,"reinforced")
	c.impact=8.
	b.tick(app,.03,true)
	b.tick(app,.03,true)
	c.impact=0.
	check(c.damage34==1,"one collision one charge")
	money=c.coins
	select34(0)
	check(c.damage34==0 and c.coins==money-20,"repair")
	var saved=Journal.new(fn)
	check(saved.data.get("setup34_0",0)==3 and saved.data.get("paint34_0",0)==1,"save")
	c.vehicle=1
	b.refresh(app)
	check(c.setup34==0 and c.paint34==0,"separate vehicle")
	c.vehicle=0
	b.refresh(app)
	app.journal.damaged=true
	money=c.coins
	select34(5)
	check(app.journal.failed and c.coins==money and c.paint34==1,"rollback")
	app.journal.damaged=false
	app.journal.save()
	c.home()
	c.foot=true
	c.pos=b.door(7)
	app.go("life34",3)
	app.select()
	select34(0)
	check(b.tier(app.journal,7)==2,"upgrade")
	app.go("")
	c.home()
	for id in 5:
		start(id)
		var prev=c.coins
		var goal=event.target
		for k in 3:
			if not event.active: break
			c.foot=id!=event.RADAR
			c.pos=event.target
			match id:
				event.POWER,event.ECHO: app.street.use(app)
				event.MEDIC:
					for m in 62: event.tick(app,.05)
				event.RADAR:
					c.speed=8.
					event.tick(app,.03)
					check(event.phase==k,"speed rejected")
					c.speed=4.
					event.tick(app,.03)
					c.speed=0.
				event.STASH:
					app.street.use(app)
					check(app.panel=="choice34","choice menu")
					select34(0)
		check(not event.active and c.coins==prev+event.REWARD[id] and not c.busy34,"resolve "+str(id)+" "+str(goal))
	check(b.trust(app.journal,7)==3 and b.windows[7][2].visible,"neighbourhood lights")
	check(b.number(app.journal,"rent34_7",1200)==150,"local renovation")
	c.pos=b.door(7)
	c.foot=true
	app.go("life34",3)
	app.select()
	money=c.coins
	select34(1)
	select34(1)
	check(c.coins==money+150,"collect once")
	check(b.cost(c,app.journal,1)==0,"free switching")
	app.go("")
	start(event.STASH)
	c.pos=event.target
	c.foot=true
	app.street.use(app)
	select34(1)
	check(law.level==2 and c.busy34 and not event.active,"police response")
	law.report(app,1)
	check(law.level==3 and law.drone.visible,"air unit")
	var last=c.pos
	c.pos=Vector3(96,0,0)
	law.tick(app,.05)
	check(not law.seen and law.last==last,"last sighting")
	for k in 206: law.tick(app,.05)
	check(law.level==0 and not c.busy34,"escaped")
	law.report(app,1)
	c.pos=law.cars[0].body.position
	money=c.coins
	for k in 56: law.tick(app,.05)
	check(not law.level and c.coins==money-20,"fine")
	c.home()
	event.remaining.clear()
	event.delay=.01
	tick()
	check(event.kind>=0 and not event.active and not c.busy34,"optional call")
	var ids:={}
	for i in 5:
		ids[event.kind]=true
		life.choose(app,"life34",1)
	check(ids.size()==5,"no repeat")
	life.choose(app,"life34",0)
	event.left=.01
	event.tick(app,.03)
	check(not c.busy34 and not event.active,"timeout")
	start(0)
	app.street.night.paired=true
	tick()
	check(not c.busy34 and event.kind<0 and c.paint34==0 and not b.garages[7].visible,"paired safeguards")
	app.street.night.paired=false
	tick()
	check(c.setup34==3 and c.paint34==1,"solo restored")
	print("Life34 ",passed,"/",passed+failed)
	app.queue_free()
	await create_timer(.4).timeout
	quit(int(failed>0))
