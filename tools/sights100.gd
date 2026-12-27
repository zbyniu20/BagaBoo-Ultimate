extends SceneTree
var a
func _initialize(): call_deferred("run")
func shot(key):
	for j in 4: await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	print(key," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	img.save_png(OS.get_environment("BBU_SHOTS")+"/"+key+".png")
func run():
	seed(101)
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://frame100-"+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_process(false)
	a.set_physics_process(false)
	a.enter(-1)
	a.english=false
	var w=a.waves
	w.mount(a)
	w.english=false
	a.cam.fov=65
	var v=w.v
	for k in 3:
		w.open(a,"midnight")
		w.begin(a,10,k)
		a.hud.hide()
		for h in a.hands: h.hide()
		a.status.hide()
		a.hint.hide()
		a.cam.position=Vector3(0,1.58,-4)
		a.cam.rotation.x=.15
		v.story96.watcher.position=Vector3(0,0,3)
		v.tick(a,.02,Vector2.ZERO,0,[Vector3.ZERO,Vector3.ZERO],[0.,0.],[true,true],null)
		await shot("Midnight"+str(k+1))
		v.leave(a)
	a.cam.position=Vector3(0,1.55,0)
	a.cam.rotation.x=0.
	w.open(a,"home")
	await shot("Nightwire")
	w.go(a,"lab")
	await shot("Laboratorium")
	w.close(a)
	a.journal.mark("lock6")
	a.enter(36)
	a.city.foot=false
	a.city.pos=Vector3(0,0,-12)
	for i in 12:a._physics_process(.02)
	a.cam.position=Vector3(-.12,1.41,.2)
	a.cam.rotation=Vector3(-.43,-.21,0.)
	await shot("Cabin")
	quit()
