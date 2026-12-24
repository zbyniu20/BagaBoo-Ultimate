extends "ultimate.gd"
const Dive=preload("res://scripts/undertow.gd")
const Lab=preload("res://scripts/monster_lab.gd")
const HANDS:=[Vector3.ZERO,Vector3.ZERO]
const NO_HANDS:=[false,false]
func follow(d)->bool:
	for iteration in 80:
		var v=d.cell(d.pos)
		var goal=d.order[d.stage]
		var step=d.step_to(v,goal)
		if step==v and v!=goal: return false
		var point=d.center(step)
		for frame in 30:
			var gap=point-d.pos
			if gap.length()<.135: break
			d.tick(app,.08,Vector2(gap.x,-gap.z).limit_length(),HANDS,OPEN,NO_HANDS)
		if d.pos.distance_to(point)>.135: return false
		if point!=d.center(d.order[d.stage]): continue
		var stage=d.stage
		if stage==2 and d.trial27 and not d.trial27.solved:
			if not preload("crossing_driver.gd").dive_input(d,app): return false
			if d.stage!=stage: continue
		d.action(app)
		if stage==3: return not app.hunt
		if not d.lock.opened: return false
		if d.site==6:
			for time in 20: d.tick(app,.08,Vector2.ZERO,HANDS,OPEN,NO_HANDS)
		for attempt in 3:
			if d.lock.allowed(d): break
			d.turn(app.rig,app.cam,-.5)
		d.action(app)
		if d.stage<=stage: return false
		if not d.training and d.stage==3 and not d.two_returns(d.cell(d.pos)): return false
	return false

func run():
	var fn:="user://dive22-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	var j=app.journal
	var probe=Dive.new()
	check(not Lab.store(j,[1,2,2,2,2]) and not Lab.store(j,[0,-1,1,1,1]) and not Lab.store(j,[0,0,0,1.9,0]),"catalog")
	for k in 243:
		var a:=[k%3,k/3%3,k/9%3,k/27%3,k/81]
		if not Lab.legal(a): continue
		probe.weak=a[4]
		probe.attack=a[3]
		probe.quiet=2. if probe.weak==0 else 0.
		probe.protected_now=probe.counter(probe.weak==1)
		check(probe.protected_now and probe.exposure(.1)<0.,"counter")
	for i in 3:
		j.data.design22=i
		Lab.store(j,[i,i,i,0,0])
	for i in 3:
		j.data.design22=i
		check(Lab.design(j,true)==Lab.design(j,false) and Lab.design(j,true)[0]==i,"slot")
	j.data.design22=0
	Lab.choose(app,6,false)
	check(app.hunt.training and follow(app.hunt) and app.panel=="creature" and not j.has("dive2"),"practice")
	j.mark("lock6")
	app.enter(36)
	app.city.foot=true
	var n=app.street.night
	n.dive(app,2,false)
	var d=app.hunt
	d.grace=0
	d.monster.position=d.pos
	d.fear=.999
	d.tick(app,.08,Vector2.ZERO,HANDS,OPEN,NO_HANDS)
	check(d.hits==1 and d.grace>d.clock and d.can(d.pos),"hit recovery")
	d.leave(app)
	var args=OS.get_cmdline_user_args()
	var count:=100 if args.is_empty() else int(args[0])
	for id in 10:
		var victories:=0
		for seed22 in count:
			app.hunt=Dive.new()
			d=app.hunt
			d.begin(app,id,seed22)
			if follow(d): victories+=1
			else:
				printerr("route ",[id,seed22,d.stage,d.pos,d.hits])
				if app.hunt: app.hunt.leave(app)
			if seed22%10==0: await process_frame
		print("site ",id," ",victories,"/",count)
		check(victories==count,"traversal "+str(id))
	app.enter(-1)
	app.queue_free()
	await create_timer(.35).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Undertow22 ",passed,"/",passed+failed)
	quit(int(failed>0))
