extends SceneTree
var path=""
func _initialize(): call_deferred("run")
func shot(label):
	for k in 5: await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	if image.save_png(path+"/"+label+".png")!=OK: quit(1)
	print(label," ",image.get_size())
func run():
	path=OS.get_environment("BBU_SHOTS")
	if path=="" or DisplayServer.get_name()=="headless": quit(1);return
	var a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://screen-"+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	a.english=false
	a.go("network")
	for j in 3: a._physics_process(.02)
	await shot("Rooms")
	a.select()
	a.select()
	for ch in "Pilot_59": a.type82(ch)
	await shot("Nick")
	a.type82("OK")
	for ch in "demo-qa-82": a.type82(ch)
	await shot("Login")
	a.parent_menu()
	a.cursor=1
	a.redraw()
	await shot("Wifi")
	a.free()
	await create_timer(.3).timeout
	print("FRAMES82 OK")
	quit()
