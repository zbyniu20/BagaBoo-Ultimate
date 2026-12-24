extends "headset.gd"
# Exercise the real shipping input path from a desktop scene with synthetic Touch events.
func click(button:String,frames:=2):
	trackers[1].set_input(button,true)
	pulse(frames)
	trackers[1].set_input(button,false)
	pulse(2)

func corridor(room,a:Vector3,b:Vector3)->bool:
	var n=ceili(a.distance_to(b)/.075)
	for k in n+1:
		if not room.can(a.lerp(b,k/float(n))): return false
	return true

func run():
	var filename:="user://harbor-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(filename)
	app.medal=preload("res://scripts/medal.gd").new(filename+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	attach_trackers()
	for i in 2:
		trackers[i].set_pose(&"grip",Transform3D(Basis.IDENTITY,Vector3(.32*(i*2-1),1.1,-.38)),Vector3.ZERO,Vector3.ZERO,XRPose.XR_TRACKING_CONFIDENCE_HIGH)
	await process_frame
	pulse(85)
	click("ax_button")
	check(not app.checkin.locked and not app.room.active,"solo check")
	app.journal.mark("lock6")
	app.enter(36)
	pulse(4)
	click("by_button")
	check(app.panel=="break","port pause")
	app.cursor=7
	click("ax_button")
	check(app.city.foot and app.panel=="","exit driver seat")
	var c=app.city
	var street=app.street
	var coast=app.world.coast
	var places:={}
	for x in range(-30,30):
		for z in range(-36,4):
			if not coast.building(x,z): continue
			var p:=Vector3(12*x+6,0,z*12+6)
			var key:int=6*coast.district(p)+street.kind(p)
			if not coast.basin(p): places[key]=p
	var start_nodes:int=app.get_child_count()
	var initial:=int(c.coins)
	for i in 54:
		app.apply_language(i%8)
		c.pos=places[i]+Vector3.BACK*3.1
		pulse(4)
		check(street.near,"active door")
		click("ax_button",5)
		check(app.hunt!=null and not app.dash.visible and not app.world.visible,"no dashboard")
		if not app.hunt: break
		var inside=app.hunt
		check(corridor(inside,inside.pos,inside.GATE) and corridor(inside,inside.pos,inside.STAMP),"door to stamp")
		check(corridor(inside,inside.pos,inside.socket27()),"clue reachable")
		check(corridor(inside,Vector3.ZERO,inside.LIFT),"lift corridor")
		check(not inside.can(inside.LIFT+Vector3.RIGHT*.63),"no ladder clipping")
		check(not inside.can(inside.DIAL),"solid controls")
		check(not inside.can(inside.TRAM+Vector3.FORWARD*.32),"solid tram")
		inside.pos=inside.STAMP
		click("ax_button")
		check(inside.souvenir.visible and c.coins==initial+i*15,"no skip")
		preload("seal_driver.gd").solve(inside,func(): click("ax_button"),func(): pulse())
		check(inside.ready27(),"spatial evidence")
		click("ax_button",8)
		check(not inside.souvenir.visible and c.coins==initial+(i+1)*15,"one reward")
		inside.pos=inside.LIFT
		click("ax_button",12)
		check(inside.roof and inside.pos.y==4,"no repeated lift")
		check(corridor(inside,inside.pos,inside.DIAL+Vector3.RIGHT*.85),"dial reachable")
		check(corridor(inside,Vector3.UP*4,inside.TRAM),"tram reachable")
		inside.pos=inside.TRAM
		click("ax_button",5)
		check(app.hunt==null and app.world.visible and c.pos.distance_to(coast.SPOTS[i/6 if i%6==1 else (i/6+1)%9])<5.,"arrival")
		check(c.clearance(c.pos,c.yaw),"arrival clearance")
		check(app.get_child_count()==start_nodes and not app.dash.visible,"room disposed")
		if i%6==0: await process_frame
	check(app.journal.total("seal")==54 and app.journal.save(),"full stamp book")
	var saved=preload("res://scripts/journal.gd").new(filename)
	check(saved.total("seal")==54 and int(saved.data.garage[3])==c.coins,"reload")
	for i in 3:
		app.enter(54+i)
		pulse(5)
		trackers[0].set_input("primary",Vector2.RIGHT)
		pulse(23)
		trackers[0].set_input("primary",Vector2.ZERO)
		check(app.hunt.aim>.3,"aim")
		click("ax_button",22)
		check(app.hunt.shots==1,"one throw")
		click("by_button")
		var v=app.hunt.ball.position
		pulse(55)
		check(app.hunt.ball.position==v,"pause physics")
		click("by_button")
		pulse(280)
		check(app.panel=="" and not app.hunt.flight,"resume")
	app.enter(1)
	click("by_button")
	app.cursor=4
	click("ax_button")
	check(app.ritual.enabled and not app.room.active and not app.voice.live,"ritual from pause")
	app.queue_free()
	await process_frame
	for t in trackers: XRServer.remove_tracker(t)
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(filename+ext): DirAccess.remove_absolute(filename+ext)
	print("Harbor XR ",passed,"/",passed+failed)
	quit(int(failed>0))
