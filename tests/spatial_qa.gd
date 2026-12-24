extends "continuity.gd"

# Exercise the real world builders, including return-leg save points.
var checkpoints:=0
var edges:=0
var conflicts:=0
var tunnels:=0

func room_for_step(w):
	for d in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		if w.turn_allowed(w.pos+d*.38): return true
	return false

func campaign(id):
	app.enter(id)
	var w=app.walk
	check(w.pos==Vector3.ZERO and w.can_step(w.pos) and room_for_step(w),"start %d"%id)
	check(w.turn_allowed(w.pos+Vector3.FORWARD*.65),"exit %d"%id)
	for p in [w.gear.ROPE,w.gear.SOCKET*Vector3(1,0,1)]:
		for k in range(1,21):
			check(w.can_step(p*k/20.),"accessible equipment %d"%id)
	var choices=preload("res://scripts/whisper.gd").candidates(w)
	check(not choices.is_empty() and is_instance_valid(w.passage.gate),"branch %d"%id)
	for pair in choices:
		var b=w.basin
		for k in range(14,50):
			var at=pair[0]+pair[1]*k*.1
			check(not b.inside(at) and not b.gallery.contains(at),"overlap %d"%id)
		tunnels+=1
	var end=w.points.size()-1
	for n in range(1,end*(2 if w.mode==1 else 1)):
		var data={"v":2,"gates":Book.gates(n,end),"id":id,"path":w.layout,"mode":w.mode,"count":n,
			"ms":100,"falls":0,"found":false,"hidden":false,"lit":0,"pieces":0,"lens":false,"bridge":false,"taken":false}
		if not Book.valid(data,id): continue
		var tag="%d / %d"%[id,n]
		check(Book.restore(data,w,app.world.compass),"load "+tag)
		var start=w.pos
		check(w.can_step(start) and w.allowed(start) and room_for_step(w) and w.ground_height()==0,"spawn "+tag)
		check(w.goal>=0 and w.goal<=end and w.target().is_finite(),"goal "+tag)
		if w.exploring() and w.passage.gate:
			var p=w.passage
			if w.can_step(p.origin+p.side*4.): conflicts+=1
			check(not w.can_step(p.origin+p.side*4.),"locked passage "+tag)
		w.pos+=Vector3(1,0,1)
		w.lift=1.
		w.flight=-2.
		w.cargo_hand=0
		w.gear.carrying=1
		w.fail()
		check(w.pos==start and w.can_step(start) and w.count==n and w.shield>0 and w.lift==0 and w.flight==0 and w.cargo_hand==-1 and w.gear.carrying==-1,"reset "+tag)
		checkpoints+=1

func workshop():
	var h=app.hunt
	var c=h.cell(170)
	h.pos=c
	h.apply_blocks(app.world,{170:2},h.revision+1)
	check(h.clear(h.pos),"board updated under player")
	check(not h.clear(c+Vector3(.54,0,.54)),"workshop corner")
	check(h.clear(c+Vector3(.70,0,.70)),"free diagonal")
	h.pos=c+Vector3.LEFT
	h.tick(app,.69,Vector2.RIGHT,[null,null],OPEN,[false,false])
	check(h.pos.x<c.x and h.clear(h.pos),"frame hitch at wall")

func run():
	boot()
	seed(32119)
	for i in 7: app.journal.mark("lock"+str(i))
	for id in range(1,36):
		campaign(id)
		await process_frame
	app.enter(36)
	var c=app.city
	for invalid in [-3,37,46,47,48,57,999]:
		app.enter(invalid)
		check(app.zone==36 and app.city==c,"reject invalid scene %d"%invalid)
	check(c.clearance(c.pos,c.yaw),"garage spawn")
	for vehicle in [5,7]:
		c.vehicle=vehicle
		c.pos=Vector3(0,0,-36)
		c.time=70.
		c.tick(.01,0,0,false)
		check(c.flooded and c.action("park",-1)!="ok" and not c.foot,"no underwater dismount")
		c.home()
	for id in [38,39,40,41,42,43,44,45,49,50,51,52,54,55,56]:
		app.enter(id)
		var h=app.hunt
		var ok=h.free_at(h.pos) if id==38 else h.clear(h.pos) if id<=45 else h.can(h.pos)
		check(app.zone==id and ok and h.pos.is_finite(),"side start %d"%id)
		if id==42: workshop()
		await process_frame
	for site in 10:
		app.undertow_site=site
		app.enter(53)
		var h=app.hunt
		check(h.can(h.pos),"dive start %d"%site)
		for a in h.graph:
			for b in h.graph[a]:
				var valid=true
				for i in 51:
					if not h.can(h.center(a).lerp(h.center(b),i/50.)): valid=false
				check(valid,"corridor %d %s %s"%[site,a,b])
				edges+=1
		await process_frame
	print("Spatial ",passed,"/",passed+failed," checkpoints ",checkpoints," tunnels ",tunnels," conflicts ",conflicts," corridor directions ",edges)
	app.queue_free()
	await create_timer(.2).timeout
	quit(int(failed>0))
