extends "ultimate.gd"
func run():
	var fn:="user://yard-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	choose(28)
	check(app.zone==42,"build")
	var h=app.hunt
	h.tick(app,.03,Vector2.ZERO,[],OPEN,[false,false])
	for n in 3:
		h.action(app)
		check(h.tiles.get(h.focus)==n+1,"stack")
	check(not h.clear(h.cell(h.focus)),"solid")
	app.enter(42)
	h=app.hunt
	h.tick(app,.03,Vector2.ZERO,[],OPEN,[false,false])
	check(h.tiles.size()==1,"persistent")
	h.action(app)
	check(h.tiles.is_empty(),"remove")
	for n in range(10,18):
		var data=h.tiles.duplicate()
		data[n+200]=n%3+1
		h.apply_blocks(app.world,data,h.revision+1)
	await shoot("blocks")
	app.enter(43)
	h=app.hunt
	h.pos=Vector3(0,0,-6.5)
	h.tick(app,.03,Vector2.ZERO,[],OPEN,[false,false])
	h.action(app)
	check(h.velocity.z<0,"shot")
	for i in 200: h.practice(.01)
	check(h.points[0]==1,"goal")
	await shoot("ball")
	app.room.guest=1
	for z in range(39,44):
		app.enter(z)
		h=app.hunt
		app.room.arena=[z,2,1,80,2,{"1":0,"2":1},[],[0,0],-1,2,[0,-8],1,{}]
		h.tick(app,.02,Vector2.ZERO,[],OPEN,[false,false])
		app.redraw()
		check(h.ready and h.team==0 and h.frozen==(z==39),"role")
		app.room.arena[4]=0
		h.tick(app,.04,Vector2.RIGHT,[],OPEN,[false,false])
		check(h.pos.x>0,"movement")
		app.room.arena[1]=3
		app.room.arena[8]=0
		h.tick(app,.02,Vector2.ZERO,[],OPEN,[false,false])
		app.redraw()
		check(z==42 or app.journal.has("arena"+str(z)),"won")
	app.room.leave()
	app.queue_free()
	await create_timer(.2).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Social ",passed,"/",passed+failed)
	quit(int(failed>0))
