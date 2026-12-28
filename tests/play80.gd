extends SceneTree
var a
var w
var failed=0
var checks=0
var shots=""
func _initialize(): call_deferred("run")
func ck(ok,msg):
	checks+=1
	if not ok:
		failed+=1
		if failed<9: printerr("FAIL ",msg)
func capture(id):
	if shots=="": return
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	ck(image.save_png(shots+"/"+id+".png")==OK,"png")
	print(id," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
func press(i):
	w.cur=i
	w.choose(a)
func nav(p,n):
	w.open(a,p)
	ck(w.page==p,p)
	press(n)
func exit_to_station():
	w.open(a,"root")
	ck(w.page=="root","root")
	var index=w.rows.find(w.localize("Exit to station|Wyjdź na stację"))
	ck(index==w.ROOT.size()-1 and index>=0,"station exit is the last action")
	if index>=0: press(index)
	ck(a.world.visible and not w.v.land,"returned from current activity")

func tick(n):
	for i in n: a._physics_process(.02)
func run():
	if OS.get_environment("BBU_SHOTS")!="": shots=OS.get_environment("BBU_SHOTS")
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://plays-"+str(Time.get_unix_time_from_system())+'-'+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	a.english=false
	w=a.waves
	a.group=0
	a.go("section",a.GROUPS[0].find(51))
	a.select()
	ck(w.page=="root","entry")
	press(7)
	ck(a.zone==-1,"locked")
	press(0)
	tick(15)
	ck(w.v.at_sea() and not a.world.visible and w.v.land.visible,"free")
	a.cam.rotation.x=.16
	await capture("Islands")
	if shots!="":
		var friend=w.v.pos+Vector3(0,0,-1.82)
		w.net.peers[5]={"land":true,"kind":0,"id":0,"curls":36428,"pos":friend,"hands":[friend+Vector3(.51,1.68,.22),friend+Vector3(-.44,1.16,.35)]}
		a.cam.rotation.x=-.14
		w.v.show_crew(a,w.net,.8)
		await capture("Friend")
		w.net.peers.clear()
		w.v.show_crew(a,w.net,.1)
		a.cam.rotation.x=.16
	w.open(a,"home")
	tick(10)
	await capture("Phone")
	press(0)
	await capture("Atlas")
	if shots!="":
		w.open(a,"photo")
		press(1)
		for frame in 7: await process_frame
		ck(w.page=="album" and FileAccess.file_exists(w.path),"selfie")
		await capture("Selfie")
		w.open(a,"home")
		press(0)
	press(0)
	press(3)
	w.back(a)
	press(1)
	press(2)
	ck(w.page=="travel","unknown")
	a.journal.mark("port80_2")
	press(2)
	ck(w.v.pos==w.C.centre(2),"travel")
	nav("routes",8)
	tick(9)
	var pos=w.v.pos
	nav("travel",0)
	ck(w.v.pos==pos and w.v.active,"mission lock")
	w.close(a)
	w.v.yaw=atan2((w.v.pos-w.v.goal).x,(w.v.pos-w.v.goal).z)
	w.mode=2
	tick(20)
	await capture("Trail")
	exit_to_station()
	ck(a.world.visible and not w.v.land,"back to station")
	nav("monster",1)
	press(0)
	a.cam.rotation.x=.07
	tick(225)
	ck(w.v.game!=null and w.v.game.selected,"round")
	await capture("Arena")
	if shots!="":
		exit_to_station()
		nav("monster",1)
		press(0)
		tick(220)
		var beast=null
		for r in w.v.game.players.values():
			if r.beast: beast=r
		if beast:
			# Move the test observer to a clear viewpoint by the live AI player.
			for i in 16:
				var vec=Vector3.BACK.rotated(Vector3.UP,i*TAU/16)*2.65
				if w.v.land.clear_at(beast.pos+vec) and w.v.land.clear_at(beast.pos+.5*vec):
					w.v.pos=beast.pos+vec
					break
			w.v.yaw=atan2((w.v.pos-beast.pos).x,(w.v.pos-beast.pos).z)
			a.cam.rotation.x=-.04
			tick(2)
			await capture("Beast")
	exit_to_station()
	a.journal.mark("lock6")
	a.enter(36)
	tick(3)
	nav("story",0)
	tick(18)
	ck(w.v.active,"story")
	nav("travel",9)
	ck(w.v.active and w.page=="travel","block action")
	w.close(a)
	nav("city",7)
	a.street.life.law.level=1
	nav("travel",9)
	ck(w.page=="travel","chase")
	a.street.life.law.level=0
	press(9)
	ck(w.page=="","garage")
	nav("orders",3)
	tick(18)
	await capture("Port")
	if shots!="":
		nav("city",7)
		var loft=preload("res://scripts/loft.gd").new()
		a.city.foot=true
		tick(2)
		loft.start(a,a.city.pos,1)
		loft.roof=true
		loft.pos=loft.BROKER+Vector3(0,0,-1.25)
		a.rig.position=loft.pos+Vector3.UP*a.offset
		a.rig.rotation.y=PI
		a.dash.hide()
		a.cam.rotation.x=-.04
		a.world.hide()
		a.hud.hide()
		w.hud.hide()
		w.mini.surface.hide()
		await capture("Courier")
		a.world.show()
		loft.shell.free()
		a.rig.rotation.y=0
		a.hud.show()
	w.open(a)
	for i in 26:
		if w.page!="": w.close(a)
		a.go("")
		w.open(a)
		press(i)
		tick(1)
	if w.page!="": w.close(a)
	a.enter(-1)
	print("PLAY ",checks-failed,"/",checks)
	# Let deferred 3D playback reach the mixer before shutting down the scene.
	await physics_frame
	await process_frame
	for node in a.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.25).timeout
	a.free()
	await create_timer(.3).timeout
	quit(int(failed>0))
