extends "continuity.gd"
var board
var c
var st
func pulse(t:=.03):
	app.city_tick(t,Vector2.ZERO,false,[Vector3.ZERO,Vector3.ZERO],[true,true])
	app.redraw()

func select_job(which:int):
	app.go("break",14)
	app.select()
	check(app.panel=="cases33","pause access")
	app.cursor=which
	app.select()
	check(app.panel=="" and c.reserved33 and board.job>=0,"accept "+str(which))
	pulse()

func solve():
	var step=board.step
	c.pos=board.target
	c.speed=0.
	if step in [board.SEARCH,board.TRACE,board.HUNT,board.ESCORT] and not c.foot:
		check(c.action("park",-1)=="ok","park")
	match step:
		board.SEARCH:
			st.use(app)
			var q=app.hunt
			check(q!=null and q.contract_room(app),"assigned room")
			if not q: return
			q.pos=q.wing.box_at
			q.action(app)
			check(board.step==board.SEARCH,"cannot skip switch")
			q.pos=q.wing.switch_at
			if q.wing.method==1:
				q.update_scene(.9)
				q.pos=q.wing.OUT
				q.update_scene(.1)
				q.pos=q.wing.switch_at
				q.update_scene(.7)
				check(not q.wing.unlocked,"interrupted scan")
				q.update_scene(.9)
			elif q.wing.method==2:
				q.action(app)
				check(not q.wing.unlocked and q.can(q.wing.switch_at),"relay")
				q.pos=q.wing.switch_at
				q.action(app)
			elif q.wing.method==3:
				q.update_scene(1.6)
				q.action(app)
				check(not q.wing.unlocked,"early pulse")
				q.update_scene(.9)
				q.action(app)
			else: q.action(app)
			check(q.wing.unlocked,"power")
			q.pos=q.wing.box_at
			q.action(app)
			q.pos=q.GATE
			q.action(app)
		board.TRACE:
			for i in 61: pulse(.05)
		board.HUNT:
			pulse()
			var g=board.gear
			check(g.active,"hunt start")
			var start=c.pos+Vector3.UP*1.52
			for i in 3:
				for k in 6:
					if g.health[i]<=0: break
					g.shot(start,start.direction_to(g.bodies[i].position))
					var n=g.shots
					g.shot(start,Vector3.FORWARD)
					check(n==g.shots,"rate limit")
					for j in 7: pulse(.05)
			check(not g.active and g.kills==3,"defence")
		board.ESCORT:
			st.use(app)
			check(board.passenger and board.step==board.HANDOFF,"pickup")
		board.DRIVE:
			for i in 3:
				c.pos=board.target
				pulse()
		board.EVADE:
			for i in 108:
				if board.job<0: break
				pulse(.05)
		board.HANDOFF: pulse()
	if c.foot:
		c.pos=c.parking
		check(c.action("park",-1)=="ok","reboard")
	check(board.step!=step,"progress "+str(step))

func run():
	boot()
	app.journal.mark("lock6")
	app.enter(36)
	c=app.city
	st=app.street
	board=st.board
	app.go("phone",11)
	app.select()
	app.cursor=3
	app.select()
	check(app.panel=="cases33","dispatch app")
	for i in 3:
		app.cursor=6+i
		app.select()
		check(board.gear.equipped==i,"equip")
	app.cursor=6
	app.select()
	app.go("")
	for id in 7:
		c.home()
		var cash=c.coins
		select_job(1 if id<3 else id-1)
		check(board.job==id,"chapter "+str(id))
		for k in 4:
			if board.job<0: break
			solve()
		check(board.job==-1 and c.coins==cash+board.PAY[id],"reward "+str(id))
		board.advance(app)
		check(c.coins==cash+board.PAY[id],"no double pay")
		if board.job>=0: board.cancel(c)
		await process_frame
	var saved=Journal.new(fn)
	check(board.chapter(saved)==3 and saved.data.get("runs33",0)==4,"persistent career")
	c.home()
	select_job(5)
	var before=c.coins
	board.remaining=.001
	pulse()
	check(board.job==-1 and c.coins==before and not c.reserved33,"timeout")
	select_job(3)
	board.choose(app,0)
	check(board.job<0 and not board.gear.active and c.coins==before,"cancel")
	var g=board.gear
	for id in 3:
		g.equipped=id
		g.begin(Vector3.ZERO,0)
		for i in 3: g.bodies[i].position=Vector3((i-1)*.84,1.42,-4)
		g.shot(Vector3.UP*1.42,Vector3.FORWARD)
		if id==0: check(g.health==[2,2,2],"precision")
		if id==1: check(g.health==[0,1,0],"spread")
		if id==2: check(g.freeze==[2.,2.,2.],"area freeze")
	g.stop()
	c.coins=3000
	for model in [8,9]:
		app.go("garage",model)
		app.select()
		var copy=preload("res://scripts/tide.gd").new()
		copy.restore(Journal.new(fn).data.garage)
		check(copy.vehicle==model and copy.owned&(1<<model),"vehicle persisted")
		app.city_action("park")
		pulse()
		check(app.world.parked!=null,"model builds")
		app.city_action("park")
		pulse()
	print("Contracts33 ",passed,"/",passed+failed)
	app.queue_free()
	await create_timer(.4).timeout
	quit(int(failed>0))
