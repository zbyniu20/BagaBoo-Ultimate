extends SceneTree
var path=""
var game
var waves
var checks=0
var failed=0
class Lobby:
	var self_id=1
	var owner=1
	var coordinator=1
	var zone=36
	var generation=541
	var members={1:true,2:true,3:true}
	var hidden={}
	func allows(id,g): return members.has(id) and g==generation
func _initialize(): call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func capture(label):
	for k in 4: await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	ck(image.save_png(path+"/"+label+".png")==OK,label)
	print(label," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
func aim(p,to,fov):
	game.cam.fov=fov
	game.cam.global_position=p
	game.cam.look_at(to)
func run():
	path=OS.get_environment("BBU_SHOTS")
	if path=="" or DisplayServer.get_name()=="headless": quit(1);return
	game=preload("res://scenes/station.tscn").instantiate()
	var fn="user://frame81-"+str(randi())+".json"
	game.journal=preload("res://scripts/journal.gd").new(fn)
	game.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.enter(-1)
	game.english=false
	waves=game.waves
	waves.mount(game)
	waves.english=false
	var original=game.cam.transform
	var rng=game.cam.fov
	for i in 12:
		game.cam.transform=original
		waves.open(game,"monster")
		waves.role=2
		waves.form=i%10
		waves.begin(game,9,i)
		ck(waves.v.game!=null,"arena")
		for t in 122: game._physics_process(.02)
		game.cam.fov=67
		game.cam.rotation.x=.16 if i not in [0,5,7] else .32
		await capture("Arena%02d"%(i+1))
		waves.v.leave(game)
	game.cam.fov=rng
	game.cam.transform=original
	game.journal.mark("lock6")
	game.enter(36)
	game.english=false
	var c=game.city
	game.phone.clock=77
	game.phone.next_sky=0.
	c.foot=true
	c.parking=Vector3(24,0,-12)
	c.pos=c.parking+Vector3(2.94,0,-3.22)
	c.parked_yaw=0.
	for i in range(12,30):
		if game.world.parked:
			game.world.parked.free()
			game.world.parked=null
		c.vehicle=i
		c.parked_yaw=PI if i>=24 else 0.
		game.cam.transform=original
		for t in 4: game._physics_process(.02)
		game.hud.hide()
		game.dash.hide()
		var view=Vector3(2.17,1.52,-4.47)
		if i>=24: view=Vector3(-3.01,2.1,-3.96)
		elif i>=18: view=Vector3(-3.92,1.94,-2.73)
		aim(c.parking+view,c.parking+Vector3(0,.67,0),38.)
		await capture("Auto%02d"%i)
	game.cam.transform=original
	game.cam.fov=rng
	c.foot=false
	c.pos=Vector3(0,0,0)
	c.yaw=-PI/2
	for t in 3: game._physics_process(.02)
	game.go("garage",15)
	await capture("Garage")
	game.go("")
	waves.open(game,"city")
	waves.cur=8
	waves.choose(game)
	ck(waves.page=="operations","menu")
	await capture("Operations")
	waves.cur=3
	waves.choose(game)
	ck(waves.v.operation!=null,"mission")
	c.foot=true
	c.pos=waves.v.goal+Vector3.BACK*6
	c.yaw=0
	for t in 10: game._physics_process(.02)
	await capture("Lock")
	waves.v.leave(game)
	var s=Lobby.new()
	var sync=game.street.shared
	game.street.night.paired=true
	waves.net.bind_session(s,0)
	sync.bind(game,s)
	c.foot=true
	c.pos=Vector3(0,0,-16)
	c.parking=Vector3(3,0,-12)
	c.parked_yaw=-PI/2
	game.cam.transform=original
	for i in [2,3]:
		var data=sync.local(game)
		data.park=Vector3(-3.1 if i==2 else 0.,0,-12.)
		data.heading=0.
		data.vehicle=13 if i==2 else 12
		data.paint=0
		data.t=1000
		data.pos=c.pos+Vector3(i*3,0,4)
		data.kind=0
		data.land=false
		data.id=0
		data.pinned=false
		waves.net.peers[i]=data
	for j in 10:
		game._physics_process(.02)
		sync.advance(game,s,.05,1100+j*50)
	game.hud.hide()
	game.dash.hide()
	waves.hud.hide()
	aim(c.parking+Vector3(-2.7,2.13,-8.6),c.parking+Vector3(-3.,.95,0),43.)
	ck(sync.parking.size()==2 and game.world.parked.visible,"three cars on site")
	await capture("City")
	var incident=game.street.life.event
	incident.next_kind=incident.MEDIC
	incident.offer(game)
	incident.active=true
	c.pos=incident.target+Vector3(0,0,4)
	for j in 6:
		game._physics_process(.02)
		sync.advance(game,s,.05,1650+j*50)
	aim(incident.target+Vector3(2.7,1.73,4.2),incident.target+Vector3.UP*1.14,56.)
	await capture("Medic")
	sync.stop(game)
	for node in game.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D: node.stop()
	await create_timer(.2).timeout
	game.free()
	await process_frame
	print("FRAMES81 ",checks-failed,"/",checks)
	quit(int(failed>0))
