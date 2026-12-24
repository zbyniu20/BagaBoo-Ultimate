extends "ultimate.gd"
const Wire=preload("res://scripts/night_wire.gd")
const Lab=preload("res://scripts/monster_lab.gd")
const Dive=preload("res://scripts/undertow.gd")
const Journal=preload("res://scripts/journal.gd")
func run():
	var fn="user://audit23-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	var j=Journal.new(fn)
	app.journal=j
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	check(Wire.Lang.index==0,"fresh English")
	j.mark("lock6")
	j.mark("read22_0")
	app.enter(36)
	var c=app.city
	var n=app.street.night
	c.foot=true
	n.page=10
	var xp=j.xp()
	check(n.apps.unread(j)==7,"legacy receipt")
	for pass23 in 2:
		for i in 8: n.choose(app,i)
	check(j.xp()==xp and n.apps.unread(Journal.new(fn))==0,"mail receipts")
	for code in 8:
		app.apply_language(code)
		n.page=7
		check(n.rows(app).size()==4 and not n.rows(app)[3].is_empty(),"dispatch")
		if code==1: check(n.rows(app)[1]=="Skaner policji","PL")
		n.page=3
		if code==1: check(n.detail(app,2).begins_with("Przywróć puls"),"task PL")
	app.apply_language(0)
	for i in 9:
		n.page=1
		n.choose(app,0)
		var dest=n.destination()
		check(n.visible_signal(i,dest) and dest!=n.points[i] and dest!=Wire.Route.MARKET,"letter approach "+str(i))
		for water in [true,false]:
			c.flooded=water
			for foot in [true,false]:
				c.foot=foot
				var path=n.navigation.path(c,dest)
				check(path.size()>0 and path[-1]==dest,"approach routing")
		c.pos=dest
		c.foot=false
		n.tick(app,.1)
		check(n.target>=26,"park before dismount")
		n.memory.wait=21.
		c.foot=true
		j.data.wire_silent=int(i%2==0)
		n.tick(app,.51)
		check(n.sample==i and n.target==-1,"letter visual cooldown")
		c.pos=n.points[i]
		n.tick(app,.51)
		app.street.use(app)
		check(j.has("wire"+str(i)),"letter pickup")
	n.page=4
	for i in [0,5,0,5,5]: n.choose(app,i)
	var saved=Lab.design(Journal.new(fn),true)
	app.enter(-1)
	for id in [50,51,52]:
		app.enter(id)
		check(app.hunt.skin==saved.slice(0,3),"episode appearance")
	app.enter(53)
	check(app.hunt.skin==saved[0],"dive appearance")
	app.enter(-1)
	var scores=[]
	var melodies={}
	for site in 10:
		var patterns={}
		for roll in 1000:
			var d=Dive.new()
			d.generate(site,roll)
			var edges=[]
			for p in d.graph:
				for v in d.graph[p]:
					var x=p.x+p.y*10
					var y=v.x+v.y*10
					if x>y: edges.append(100*x+y)
			edges.sort()
			patterns[str(edges)]=true
			check(d.two_returns(d.order[2]),"two returns")
			if site==7:
				d.lock.open(d,self)
				melodies[str(d.lock.route)]=true
		scores.append(patterns.size())
		check(patterns.size()>=20,"layouts "+str(site))
	check(melodies.size()==18,"choir")
	print("layouts per 1000 ",scores," melodies ",melodies.size())
	app.queue_free()
	await create_timer(.4).timeout
	print("Audit23 ",passed,"/",passed+failed)
	quit(int(failed>0))
func setting(_key): return true
