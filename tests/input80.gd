extends SceneTree
# Drive the actual station shortcut and phone by keyboard events, without menu helpers.
var a
var w
var failed=0
var checks=0
func ck(ok,label):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func press(key):
	var event=InputEventKey.new()
	event.keycode=key
	event.pressed=true
	a._unhandled_key_input(event)
	a._physics_process(.02)
func _initialize(): call_deferred("run")
func run():
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://input80-"+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	a.go("")
	w=a.waves
	press(KEY_V)
	ck(w.page=="home","phone")
	press(KEY_DOWN)
	ck(w.cur==3,"second row of app grid")
	press(KEY_LEFT)
	ck(w.cur==2,"missions")
	press(KEY_ENTER)
	ck(w.page=="root","selector")
	press(KEY_ENTER)
	ck(w.page=="" and w.v.at_sea(),"islands")
	if w.v.at_sea():
		var p=w.v.pos
		var forward=InputEventKey.new()
		forward.keycode=KEY_W
		forward.pressed=true
		Input.parse_input_event(forward)
		Input.flush_buffered_events()
		await process_frame
		for i in 12: a._physics_process(.02)
		forward=forward.duplicate()
		forward.pressed=false
		Input.parse_input_event(forward)
		Input.flush_buffered_events()
		await process_frame
		ck(w.v.pos.z<p.z-.8,["walk",p,w.v.pos])
		press(KEY_LEFT)
		ck(w.v.yaw!=0,"turn")
		press(KEY_ESCAPE)
		press(KEY_RIGHT)
		press(KEY_ENTER)
		press(KEY_ENTER)
		ck(w.v.active and w.v.kind==1,"first route")
		press(KEY_V)
		press(KEY_RIGHT)
		press(KEY_ENTER)
		press(KEY_ENTER)
		ck(w.page=="travel" and w.v.active,"mission travel guard")
		press(KEY_V)
		press(KEY_ESCAPE)
		press(KEY_LEFT)
		press(KEY_ENTER)
		ck(not w.v.land and a.world.visible and a.panel=="top","restore station")
	print("INPUT ",checks-failed,"/",checks)
	await create_timer(.28).timeout
	# Let deferred 3D playback reach the mixer before shutting down the scene.
	await physics_frame
	await process_frame
	for node in a.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.2).timeout
	a.free()
	await create_timer(.28).timeout
	quit(int(failed>0))
