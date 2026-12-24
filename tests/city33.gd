extends "continuity.gd"
const Coast=preload("res://scripts/coast.gd")
const Route=preload("res://scripts/harbor_map.gd")
const Ride=preload("res://scripts/tide.gd")
const Wing=preload("res://scripts/wing33.gd")
var rooms:={}
var styles:={}
var locks:={}
var doors:=0
var blocks:=0

func reachable(q):
	# A 25 cm flood fill over the walkable body footprint. Keep both exits
	# and the cache accessible without relying on a fixture teleport.
	var start:=Vector2i(0,12)
	var frontier:=[start]
	var visited:={start:true}
	while not frontier.is_empty():
		var a:Vector2i=frontier.pop_back()
		for offset in [Vector2i.UP,Vector2i.LEFT,Vector2i.DOWN,Vector2i.RIGHT]:
			var b:Vector2i=a+offset
			if visited.has(b): continue
			if q.can(Vector3(b.x,0,b.y)*.25):
				visited[b]=true
				frontier.append(b)
	for dest in [q.GATE,q.LIFT,q.STAMP,q.socket27(),q.wing.box_at,q.wing.switch_at,q.wing.OUT]:
		check(visited.has(Vector2i(roundi(dest.x*4),roundi(dest.z*4))),"walkable %s  %s"%[q.wing.variant,dest])

func visit(p:Vector3):
	var c=app.city
	var st=app.street
	c.pos=p+Vector3.BACK*3.35
	st.use(app)
	var q=app.hunt
	check(q!=null and q.wing!=null,"front door %s"%p)
	if not q: return
	var v=q.wing.variant
	rooms[v]=true
	locks[q.wing.method]=true
	styles[q.wing.theme]=true
	reachable(q)
	var money=c.coins
	q.pos=q.wing.box_at
	q.action(app)
	check(c.coins==money,"locked")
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
	q.action(app)
	check(c.coins==money+12,"cache once")
	q.pos=q.wing.OUT
	q.action(app)
	check(not app.hunt and c.pos.z<p.z and c.clearance(c.pos,0.),"back exit")
	st.use(app)
	q=app.hunt
	check(q and q.from_rear and q.can(q.pos) and q.wing.looted,"return with saved cache")
	if q:
		q.pos=q.GATE
		q.action(app)
		check(not app.hunt and c.pos.z>p.z and c.clearance(c.pos,0.),"front exit")

func run():
	boot()
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var st=app.street
	var coast=app.world.coast
	var nav=Route.new()
	check(Coast.EAST-Coast.WEST==720 and Coast.SOUTH-Coast.NORTH==480,"map limits")
	check(coast.crowns.size()==9,"all landmarks")
	for n in coast.crowns:
		check(Coast.building(floori(n.position.x/12.),floori(n.position.z/12.)),"landmark foundation")
	for cell in Coast.squares:
		var at:=Vector3(12*cell.x+6,0,12*cell.y+6)
		check(c.clearance(at,0.),"plaza drive")
		c.online=true
		check(not c.clearance(at,0.),"old host")
		c.online=false
	for cell in Coast.links:
		c.pos=Vector3(cell.x*12,0,cell.y*12)
		var dest:Vector3=c.pos+Vector3.BACK*12
		check(not c.clearance(c.pos+Vector3.BACK*6,0.),"hall blocks")
		var path=nav.path(c,dest)
		check(path.size()>=4 and path[-1]==dest,"detour")
		for i in range(1,path.size()):
			var ok:=true
			for j in ceili(path[i].distance_to(path[i-1]))+1:
				if not Coast.passage(path[i-1].move_toward(path[i],j),false,false): ok=false
			check(ok,"legal GPS")
	for lap in app.world.tour.LAPS:
		var last:=Vector3.ZERO
		for dest in lap:
			for m in ceili(dest.distance_to(last))+1:
				check(c.clearance(last.move_toward(dest,m),0.),"race")
			last=dest
	c.foot=true
	for x in range(-30,30):
		for z in range(-36,4):
			if not Coast.building(x,z): continue
			var p:=Vector3(x*12+6,0,z*12+6)
			for side in [-1,1]:
				c.pos=p+Vector3.BACK*3.35*side
				st.update(app,0.)
				check(c.clearance(c.pos,0.) and st.near and st.address==p and st.rear==(side<0),"door %s"%p)
				doors+=1
			var variant=posmod(31*(x+30)+17*(z+36)+(x+30)*(z+36)*11,27)
			if not rooms.has(variant): visit(p)
			blocks+=1
		await process_frame
	check(locks.size()==4,"all locks")
	check(rooms.size()==27,"all partitions")
	print("City33 ",passed,"/",passed+failed," buildings ",blocks," doors ",doors," squares ",Coast.squares.size()," closures ",Coast.links.size()," plans ",rooms.size()," themes ",styles.size())
	app.queue_free()
	await create_timer(.4).timeout
	quit(int(failed>0))
