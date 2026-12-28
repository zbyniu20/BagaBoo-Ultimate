extends "ultimate.gd"
const Wire=preload("res://scripts/night_wire.gd")
const Dive=preload("res://scripts/undertow.gd")
func run():
	var fn:="user://wire-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	app.go("top",0)
	app.select()
	app.cursor=9
	app.select()
	check(app.panel=="undertow" and app.menu_list().size()==10,"station doors")
	for id in 10:
		app.cursor=id
		app.select()
		check(app.zone==53 and not app.city and app.hunt.site==id and app.hunt.shell==app.world,"independent site")
		app._physics_process(.01)
		for j in 4:
			var dive=app.hunt
			dive.pos=dive.center(dive.order[j])
			if j==2: check(preload("crossing_driver.gd").dive_input(dive,app),"physical lock "+str(id))
			dive.quiet=2.
			dive.action(app)
			if j<3:
				for k22 in 3:
					if dive.lock.allowed(dive): break
					dive.turn(app.rig,app.cam,-.5)
				dive.action(app)
		check(app.zone==-1 and app.panel=="undertow" and app.journal.has("dive"+str(id)) and not app.journal.has("lock6"),"separate reward")
	app.parent_menu()
	check(app.panel=="section" and app.cursor==9,"station return")
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var n=app.street.night
	c.foot=true
	c.coins=2500
	for k in Wire.APPS.size():
		app.go("phone",4+k)
		app.select()
		check(n.page==k and app.panel=="handset" and n.screen.visible and not app.hud.visible,"app "+str(k))
		for j in app.menu_list().size():
			app.go("handset",j)
			check(n.screen.lines[3].text==app.menu_list()[j],"menu item")
		app.parent_menu()
		check(app.cursor==4+k and app.panel=="phone","back")
		app.toggle_handset()
		check(not n.screen.visible and app.hud.visible and app.panel=="","close")
	app.toggle_handset()
	app.cursor=7
	app.select()
	app.cursor=2
	app.select()
	check(n.destination()==Wire.gate(2) and n.active(app),"pin")
	c.pos=Wire.signal_at(0)+Vector3.RIGHT*17
	n.tick(app,.51)
	check(n.sample==0 and n.memory.seen.size()==1,"story priority")
	n.tick(app,24.)
	check(n.sample==0,"cooldown")
	n.tick(app,1.1)
	check(n.sample==9 and n.memory.seen.size()==2,"egg")
	n.tick(app,61.)
	check(n.hint_time==0. and n.memory.seen.size()==2,"expires and no spam")
	n.page=2
	n.choose(app,0)
	app.go("")
	c.pos=Wire.signal_at(10)
	n.tick(app,1.)
	check(not n.memory.seen.has(10),"silent")
	n.choose(app,0)
	app.go("")
	n.page=9
	n.digits=Wire.DIGITS
	n.choose(app,10)
	check(not app.journal.has("wireWhale") and not n.whale.visible,"no sequence bypass")
	app.go("")
	var visited:=[]
	for i in 45:
		c.pos=Wire.signal_at(i)
		check(Wire.Coast.road(c.pos,true) and not Wire.Coast.basin(c.pos) and c.pos not in visited,"reachable "+str(i))
		visited.append(c.pos)
		app.rig.rotation.y=PI if i>=36 else 0.
		app.street.update(app,.55)
		check(n.focus==i,"focus")
		if i in range(18,27):
			app.street.use(app)
			check(not app.journal.has("wire"+str(i)),"stay still")
			n.tick(app,2.1)
		if i in range(9,18):
			n.tune=[-1,0,-1,-1,-1,2,-1,-1,1][i-9]
			if i==12: app.rig.rotation.y=PI
			if i in [13,17]: n.tick(app,3.2)
			if i==15:
				app.street.use(app)
				n.tick(app,1.2)
		for j in (3 if i==9 else 1): app.street.use(app)
		check(app.journal.has("wire"+str(i)),"found "+str(i))
		n.tick(app,1.)
		check(n.focus==-1 and not n.marker.visible,"consumed")
	check(n.chapter==9 and n.total==45,"case complete")
	n.page=9
	for digit in Wire.DIGITS: n.choose(app,Wire.PHONE_KEYS.find(digit))
	n.choose(app,10)
	check(app.journal.has("wireWhale") and n.whale.visible and n.digits=="","ghost call")
	n.page=8
	n.choose(app,4)
	check(n.tune==3 and app.journal.has("wireTomorrow"),"final broadcast")
	n.page=5
	var coins:int=c.coins
	n.choose(app,0)
	var jobs=app.street.watch
	jobs.choose(app,0)
	jobs.finish(app,true)
	check(jobs.mode==0,"early reward rejected")
	for point in jobs.goals:
		c.pos=point
		for k in 15: jobs.tick(app,.05)
	check(n.value("due0",9999)==12 and c.coins==coins-110+70,"business")
	n.choose(app,0)
	n.choose(app,0)
	check(c.coins==coins-28,"no double pay")
	jobs.choose(app,2)
	c.pos=jobs.goals[0]
	jobs.tick(app,.1)
	jobs.alarm=50
	jobs.seen=true
	n.page=6
	n.choose(app,1)
	check(n.skin==0 and jobs.rank()==5,"wanted")
	jobs.seen=false
	n.choose(app,1)
	n.choose(app,2)
	check(n.skin==1 and jobs.changed and jobs.hidden==2.,"one disguise")
	jobs.clear()
	n.page=4
	for i in 3: n.choose(app,i)
	app.go("")
	for id in 10:
		var dive=Dive.new()
		var variants:={}
		for roll in 100:
			dive.generate(id,roll)
			var ok:=true
			var reachable:=[dive.start_cell]
			var todo:=reachable.duplicate()
			while todo.size():
				var a=todo.pop_back()
				for b in dive.graph[a]:
					if a not in dive.graph[b]: ok=false
					if not b in reachable:
						todo.append(b)
						reachable.append(b)
					for j in 11:
						if not dive.can(dive.center(a).lerp(dive.center(b),j*.1)): ok=false
			var route=dive.start_cell
			for goal in dive.order:
				for step in dive.graph.size():
					if route==goal: break
					route=dive.step_to(route,goal)
				if route!=goal: ok=false
			check(ok and reachable.size()==dive.graph.size(),"connected "+str(id)+" "+str(roll))
			variants[hash(dive.graph)]=true
		check(variants.size()>1,"variation")
		c.pos=Wire.gate(id)
		app.street.use(app)
		dive=app.hunt
		check(dive and dive.site==id and not app.world.visible and dive.skin==1 and dive.gait==1,"door "+str(id))
		if not dive: continue
		for i in 200: dive.tick(app,.08,Vector2.ZERO,[Vector3.ZERO,Vector3.ZERO],OPEN,OK_HANDS)
		check(dive.next_event>14. and dive.monster.position.is_finite(),"haunting")
		for i in 4:
			dive.pos=dive.center(dive.order[i])
			if i==2: check(preload("crossing_driver.gd").dive_input(dive,app),"physical lock "+str(id))
			dive.quiet=2.
			app.redraw()
			dive.action(app)
			if i<3:
				for k22 in 3:
					if dive.lock.allowed(dive): break
					dive.turn(app.rig,app.cam,-.5)
				dive.action(app)
		check(not app.hunt and app.world.visible and app.journal.has("undertow"+str(id)),"exit")
	app.enter(-1)
	app.enter(36)
	check(app.street.night.total==45 and app.street.night.chapter==9 and app.street.night.skin==1,"restore")
	var fresh=preload("res://scripts/journal.gd").new(fn)
	check(fresh.has("wireWhale") and fresh.has("wire44") and fresh.has("undertow9") and fresh.has("lease0"),"disk")
	app.enter(-1)
	for node in app.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.3).timeout
	app.queue_free()
	await create_timer(.2).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Nightwire ",passed,"/",passed+failed)
	quit(int(failed>0))
