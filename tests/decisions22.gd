extends "ultimate.gd"
const Dive=preload("res://scripts/undertow.gd")
const Route=preload("res://scripts/harbor_map.gd")
const Case=preload("res://scripts/last_run.gd")

# Two simple paths may share part of a corridor. If removing any edge of
# path A leaves a path, there is a distinct alternative to that destination.
func alternative(d,a,b)->bool:
	var v=a
	for hops in d.graph.size():
		if v==b: break
		var via=d.step_to(v,b)
		if via==v: break
		var first=d.graph[v].duplicate()
		var second=d.graph[via].duplicate()
		d.graph[v].erase(via)
		d.graph[via].erase(v)
		var ok=d.step_to(a,b)!=a
		d.graph[v]=first
		d.graph[via]=second
		if ok: return true
		v=via
	return false

func run():
	var fn:="user://decisions22-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var n=app.street.night
	c.foot=true
	for id in 10:
		var d=Dive.new()
		var alt:=0
		for seed22 in 100:
			d.generate(id,seed22)
			if alternative(d,d.order[2],d.start_cell): alt+=1
		print("site ",id," two returns ",alt,"/100")
		check(alt==100,"two routes")
		n.dive(app,id,false)
		d=app.hunt
		d.pos=d.center(d.order[0])
		d.quiet=2.
		for k in 6: d.action(app)
		check(d.stage==0 and d.lock.wrong>0,"A insufficient")
		for k in 3:
			d.turn(app.rig,app.cam,-.5)
			if d.lock.allowed(d): break
		d.action(app)
		check(d.stage==1,"retry accepted")
		if id==1:
			d.lock.tick(d,app,0.)
			check(d.lock.echo_at>0.,"delayed")
			d.clock+=1.51
			d.lock.tick(d,app,0.)
			check(d.remembered==d.lock.destination and d.alert>0.,"target")
		if id==2: check(d.effect==2 and d.expires>d.clock,"power")
		if id==4: check(d.lock.tanks[0]==1 and d.lock.tanks.count(3)==1,"transfer")
		d.leave(app)
	var w=app.street.watch
	var crowd=app.street.traffic.crowd
	c.pos=Route.BASE
	w.pursuit=true
	w.mode=2
	w.patrol.position=c.pos+Vector3.RIGHT*13
	w.waypoint=w.patrol.position
	app.phone.storm=false
	w.chase(app,.1)
	check(w.seen,"clear air")
	app.phone.storm=true
	w.chase(app,.1)
	check(not w.seen,"rain")
	w.patrol.position=c.pos+Vector3.RIGHT*48
	w.waypoint=w.patrol.position
	app.phone.storm=false
	crowd[0].body.position=c.pos+Vector3.RIGHT*2
	w.chase(app,.1)
	check(w.witness and not w.seen,"witness")
	w.changed=true
	w.hidden=2.
	for i in 21: w.chase(app,.1)
	check(not w.pursuit,"escape with disguise")
	w.pursuit=true
	w.changed=false
	w.hidden=0.
	app.phone.storm=true
	for i in 28: w.chase(app,.1)
	check(not w.pursuit,"escape in rain")
	w.clear()
	var story=n.apps.story
	app.journal.mark("run22_0")
	story.pairing=true
	var trip={"case_state":0,"case_call":0}
	story.sync(trip,{"car":[0,0,0,0,0,0,0,1,2],"until":120},120,true,app.journal)
	story.set_channel(1)
	check(not story.use(app),"expired partner")
	story.pairing=false
	check(story.use(app) and Case.progress(app.journal)==2,"resume solo")
	app.enter(-1)
	app.queue_free()
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Decisions22 ",passed,"/",passed+failed)
	quit(int(failed>0))
