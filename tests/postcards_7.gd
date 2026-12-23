extends "ultimate.gd"
# Optional gallery, not a performance benchmark. Use a fresh profile and
# override the camera to show the structures beyond the driver's seat.
func frame(name:String,at:Vector3,target:Vector3):
	app.cam.global_position=at
	app.cam.look_at(target,Vector3.UP)
	await shoot(name)

func run():
	if OS.get_cmdline_user_args().is_empty():
		quit(2)
		return
	var fn:="user://gallery-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.hud.hide()
	app.journal.mark("lock6")
	app.enter(36)
	app.apply_language(1)
	app.dash.hide()
	var exhibit:Vector3=app.world.coast.annex(7)
	app.city.pos=exhibit+Vector3.BACK*6
	app.city_tick(.01,Vector2.ZERO,true)
	app.dash.hide()
	var bike=app.crew.vehicle(app.world,false,6)
	bike.position=exhibit+Vector3(-1.,0,4)
	bike.rotation.y=-1.
	var boat=app.crew.vehicle(app.world,true,7)
	boat.position=exhibit+Vector3(1.7,0,4.7)
	boat.rotation.y=-.56
	await frame("fleet",exhibit+Vector3(-2,1.58,8.2),exhibit+Vector3(.1,1.22,3.8))
	app.city.foot=true
	app.city.parking=app.city.pos
	app.city.pos=exhibit+Vector3.BACK*.42
	app.phone.choose(0,app.city)
	app.city_tick(.01,Vector2.ZERO,true)
	await frame("ghost",app.city.pos+Vector3.UP*1.53,app.phone.subject.global_position)
	app.enter(7)
	var p=app.walk.passage
	app.walk.pos=p.origin+p.side*.8
	p.tick(app,.55,[p.sign_pos-app.walk.pos,null])
	var rot:Vector3=p.side.cross(Vector3.UP)
	await frame("passage",p.origin-p.side*1.3+Vector3.UP*1.44+rot*.55,p.prize.position)
	app.enter(42)
	var h=app.hunt
	var tiles:={}
	for z in range(3,14):
		for x in [5,14]: tiles[z*20+x]=1+(x+z)%3
	for x in range(6,14):
		if x not in [9,10]: tiles[100+x]=3
		tiles[160+x]=1 if x in [9,10] else 2
	for x in [7,12]: tiles[220+x]=3
	h.apply_blocks(app.world,tiles,999)
	h.cursor.hide()
	await frame("blocks",Vector3(1.,4.7,1.),Vector3(0,1.1,-9))
	app.enter(43)
	for i in 3:
		var actor=app.crew.model([5,1,6][i],false)
		actor.tag.hide()
		actor.root.position=Vector3([-1.57,1.53,.1][i],0,-9-i*2.7)
		actor.root.rotation.y=[PI+.64,PI-.53,PI][i]
		for hand in 2:
			actor.palms[hand].position=Vector3((hand*2-1)*.52,.47+hand*.48,-.47)
			app.crew.solve_arm(actor,hand)
	await frame("ball",Vector3(-.6,1.4,-5.7),Vector3(0,1.16,-9.6))
	app.queue_free()
	await create_timer(.32).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Gallery ",passed,"/",passed+failed)
	quit(int(failed>0))
