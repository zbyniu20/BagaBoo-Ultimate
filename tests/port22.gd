extends "ultimate.gd"
const Wire=preload("res://scripts/night_wire.gd")
const J=preload("res://scripts/journal.gd")
const Run=preload("res://scripts/last_run.gd")
const Route=preload("res://scripts/harbor_map.gd")
const Car=preload("res://scripts/tide.gd")
var files:=[]
func profile():
	var fn:="user://port22-%d-%d"%[OS.get_process_id(),randi()]
	files.append(fn)
	return J.new(fn)

func fault(j):
	DirAccess.make_dir_absolute(j.path+".new")

func repair(j):
	DirAccess.remove_absolute(j.path+".new")

func save_test():
	var j=profile()
	for row in J.GOALS:
		for i in range(row[1],row[2],row[3]): j.data.marks[row[0]+str(i)]=true
	j.save()
	var old=J.new(j.path)
	check(old.collection().slice(0,2)==[238,238],"old")
	for i in 45: old.data.marks["wire"+str(i)]=true
	old.save()
	var modern=J.new(j.path)
	check(modern.collection().slice(0,2)==[238,238] and modern.has("wire44"),"21")
	var f=FileAccess.open(j.path,FileAccess.WRITE)
	f.store_string("{")
	f.close()
	check(J.new(j.path).collection()[0]==238,"backup")
	var fresh=profile()
	var a=fresh.snapshot()
	fresh.data.marks.test=true
	fresh.path=old.path
	check(not fresh.commit(a) and not J.new(old.path).has("test"),"profile changed")
	check(not profile().has("wire0"),"guest")

func play(end:int,pair:bool):
	var profiles:=[]
	var links:=[]
	var stories:=[]
	for i in 2:
		var j=profile()
		var s=Run.new()
		s.pairing=pair
		stories.append(s)
		profiles.append({"journal":j,"city":Car.new(),"sound":app.sound})
		links.append({"case_state":0,"case_call":0})
		j.mark("run22_0")
		check(not s.use(profiles[i]),"locked")
		j.mark("lock6")
	for n in range(1,4):
		for k in 2:
			profiles[k].city.pos=Run.STOPS[n-1]
			stories[k].set_channel(n if n<3 else end)
		if pair:
			for m in 6:
				for k in [1,0]:
					var other=links[1-k]
					stories[k].sync(links[k],{"until":500,"car":[0,0,0,0,0,0,0,other.case_state,other.case_call]},100,k==0,profiles[k].journal)
					if Run.progress(profiles[k].journal)==n: stories[k].use(profiles[k])
		else: check(stories[0].use(profiles[0]),"solo")
		for i in (2 if pair else 1): check(Run.progress(profiles[i].journal)==n+1,"chapter %d %d"%[i,n])
	for i in (2 if pair else 1):
		var player=profiles[i]
		var coins=player.city.coins
		check(J.new(player.journal.path).has("tower22" if end else "ferry22"),"persisted end")
		check(not stories[i].use(player) and coins==player.city.coins,"no replay")

func run():
	save_test()
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=profile()
	app.medal=preload("res://scripts/medal.gd").new(app.journal.path+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	app.go("run22",int(app.journal.data.seed)%3)
	app.select()
	check(Run.progress(app.journal)==1 and not app.journal.has("lock6"),"station")
	for i in 2:
		play(i,false)
		play(i,true)
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var j=app.journal
	var os=app.street.night
	c.foot=true
	c.coins=1000
	os.page=5
	fault(j)
	os.choose(app,0)
	check(j.failed and c.coins==1000 and not j.has("lease0"),"purchase rolled back")
	repair(j)
	os.choose(app,0)
	os.yield_income()
	j.save()
	fault(j)
	os.choose(app,0)
	check(j.failed and c.coins==890 and os.value("due0",100)==12,"receipt rolled back")
	repair(j)
	os.choose(app,0)
	os.choose(app,0)
	check(c.coins==902 and J.new(j.path).data.garage[3]==902,"once")
	os.page=10
	os.choose(app,1)
	check(os.apps.unread(j)==7,"inbox")
	os.page=11
	for i in 7: os.choose(app,i%3)
	check(os.apps.recent(j).size()==5,"calls")
	for water in [false,true]:
		c.flooded=water
		for foot in [true,false]:
			c.foot=foot
			c.pos=Route.BASE
			for i in 71:
				os.pin(i)
				var dest=os.destination()
				var path=os.navigation.path(c,dest)
				var ok=path.size()>0 and path[-1]==dest
				for k in range(1,path.size()):
					var a=path[k-1]
					var b=path[k]
					for m in ceili(a.distance_to(b))+1:
						if not Wire.Coast.passage(a.move_toward(b,m),foot,water): ok=false
				check(ok,"route "+str([i,foot,water]))
		for i in 45:
			var at=Wire.signal_at(i)
			var dir=Vector3.RIGHT if at.x<=0 else Vector3.LEFT
			check(os.visible_signal(i,at+dir*os.radius(i)) and not os.visible_signal(i,at+dir*(os.radius(i)+.1)),"edge")
			# Crossing the opposite corner is now possible on public plazas.
			var diagonal:=Vector3(12,0,-12)
			var across:bool=Wire.Coast.court(at+diagonal*.5) and diagonal.length()<=os.radius(i)
			check(not os.visible_signal(i,at+Vector3.UP*2.) and os.visible_signal(i,at+diagonal)==across,"floor/wall")
	c.foot=false
	check(not c.clearance(Vector3(12,0,-42),0),"deck")
	c.foot=true
	c.pos=Vector3(12,0,-42)
	c.time=70
	check(c.tick(.01,0,0,false)!="water","dry path")
	c.pos=Route.BASE
	os.pin(-1)
	app.street.use(app)
	check(app.hunt!=null,"home")
	if app.hunt: app.hunt.leave(app)
	for i in 2:
		os.page=14
		os.choose(app,1)
	check(c.parking==Route.BASE and c.coins==902,"one car")
	c.pos=Route.MARKET
	app.street.use(app)
	var hall=app.hunt
	check(hall!=null,"market")
	if hall:
		for to in [Vector3(0,0,3.8),Vector3(-3.48,0,3.8),Vector3(-3.48,0,-6.5),Vector3(3.35,0,-6.5),Vector3(-3.48,0,-6.5),Vector3(-3.48,0,3.8),Vector3(0,0,3.8)]:
			for step in 90:
				var gap=to-hall.pos
				gap.y=0
				if gap.length()<.14: break
				hall.tick(app,.08,Vector2(gap.x,-gap.z).limit_length(),[],OPEN,[false,false])
			check((hall.pos*Vector3(1,0,1)).distance_to(to)<.14,"ramp "+str(hall.pos))
			if to.x>0: hall.action(app)
		hall.action(app)
		check(j.has("marketRoof22") and app.hunt==null,"roof and exit")
		if app.hunt: hall.leave(app)
	os.page=14
	var cash=c.coins
	os.choose(app,2)
	c.pos=Route.JOBS[0]
	app.street.use(app)
	check(c.coins==cash,"no pickup")
	c.pos=Route.BASE
	app.street.use(app)
	c.pos=Route.JOBS[0]
	app.street.use(app)
	app.street.use(app)
	check(c.coins==cash+24 and j.has("delivery22_0"),"single delivery")
	app.enter(-1)
	app.enter(53)
	var d=app.hunt
	d.stage=3
	d.pos=d.center(d.start_cell)
	fault(j)
	d.action(app)
	check(j.failed and not j.has("dive0") and app.hunt==d,"exit retry")
	repair(j)
	d.action(app)
	check(j.has("dive0") and not app.hunt,"exit")
	app.set_physics_process(false)
	app.set_process(false)
	await physics_frame
	await process_frame
	for node in app.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.2).timeout
	app.queue_free()
	await create_timer(.25).timeout
	for fn in files:
		for ext in ["",".cfg",".bak",".new"]:
			if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Port22 ",passed,"/",passed+failed)
	quit(int(failed>0))
