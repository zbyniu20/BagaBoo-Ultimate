extends "continuity.gd"
const Coast=preload("res://scripts/coast.gd")
const Route=preload("res://scripts/harbor_map.gd")
const Tide=preload("res://scripts/tide.gd")
func run():
	boot()
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var life=app.street.life
	var law=life.law
	var flow=app.street.traffic
	var e=life.event
	var route=Route.new()
	var previous:=-1
	var batches:={}
	for seq in 20:
		var hand:=[]
		for k in 5:
			e.draw()
			check(e.kind!=previous and e.kind not in hand,"shuffled queue")
			previous=e.kind
			hand.append(e.kind)
		batches[str(hand)]=true
	check(batches.size()>8,"distinct batches")
	e.reset(c)
	var origins:=[Vector3(-348,0,36),Vector3(-348,0,-420),Vector3(348,0,36),Vector3(348,0,-420),Vector3(-72,0,-48),Vector3(84,0,-36)]
	for i in 9: origins.append(app.street.night.hub(i))
	for start in origins:
		for id in 5:
			for seq in 6:
				c.pos=start
				c.flooded=true
				e.next_kind=id
				e.serial=seq
				e.accept(app)
				c.foot=id!=e.RADAR
				for at in e.points:
					var v=route.path(c,at)
					check(not v.is_empty() and v[-1]==at,"route "+str(at))
					check(c.clearance(at,PI/2) and Coast.passage(at,c.foot,true),"spawn "+str(at))
					c.pos=at
				e.reset(c)
		await process_frame
	c.home()
	c.flooded=false
	flow.tick(app,.03,true)
	for a in flow.crowd: a.body.hide()
	c.impact=6.
	law.tick(app,.03)
	check(law.level==0,"no report without sight")
	var actor=flow.crowd[0]
	actor.body.position=Vector3(4.,0,0)
	actor.body.show()
	law.tick(app,.03)
	check(law.level==1 and law.witness==0,"reported")
	flow.tick(app,.03,false)
	check(actor.mood=="report","calls patrol")
	c.impact=0.
	law.flash=0.
	flow.tick(app,.03,false)
	check(actor.mood=="flee","retreat")
	for i in 360:
		law.tick(app,1./60.)
		if not law.level: break
		check(Coast.passage(law.cars[0].body.position,false,false),"patrol on road")
	check(law.level==0,"moving patrol can catch stationary car")
	law.clear()
	c.busy34=false
	c.foot=true
	life.progress(app,7)
	life.progress(app,7)
	actor.body.position=Vector3(2.,0,0)
	flow.tick(app,.03,true)
	check(actor.mood=="wave","resident recognises player")
	e.next_kind=e.MEDIC
	e.offer(app)
	var helper=flow.crowd[1]
	c.pos=e.target
	helper.body.position=c.pos+Vector3.RIGHT*2.
	flow.tick(app,.03,false)
	check(helper.mood=="assist","first responder")
	e.reset(c)
	for i in 9:
		c.pos=app.street.night.hub(i)
		for a in flow.crowd: flow.route(a,c.pos,true)
		law.level=1
		var ok:=true
		for k in 110:
			flow.tick(app,1./30.,false)
			for a in flow.crowd:
				if a.body.visible and not Coast.passage(a.body.position,true,false): ok=false
		check(ok,"resident paths "+str(i))
		law.clear()
		await process_frame
	var stock=Tide.new()
	var sport=Tide.new()
	var dent=Tide.new()
	var grip=Tide.new()
	sport.setup34=1
	dent.damage34=3
	grip.setup34=2
	for t in [stock,sport,dent,grip]:
		t.busy34=true
		for k in 80: t.tick(.03,1.,0.,false)
	check(sport.speed>stock.speed and stock.speed>dent.speed,"engine and damage")
	for t in [stock,grip]: t.tick(.12,1.,0.,true)
	check(grip.speed<stock.speed,"braking")
	c.home()
	c.time=0.
	for i in 3:
		c.time=80.*i
		life.tick(app,.04)
		check(life.shift==i,"shift")
	# Continuous pass: drive through all three checkpoints without snapping between gates.
	c.home()
	c.yaw=PI/2
	e.serial=0
	e.next_kind=e.RADAR
	e.accept(app)
	var cash=c.coins
	for i in 590:
		app.city_tick(1./30.,Vector2(0.,.45),false)
		if not e.active: break
	check(not e.active and c.coins==cash+95 and c.pos.x< -47.,"live gates "+str(c.pos))
	print("Streets34 ",passed,"/",passed+failed)
	app.queue_free()
	await create_timer(.4).timeout
	quit(int(failed>0))
