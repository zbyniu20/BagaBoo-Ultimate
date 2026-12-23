extends SceneTree
const Rules = preload("res://scripts/duet.gd")
const Grab = preload("res://scripts/grab.gd")
const Medal = preload("res://scripts/medal.gd")
var total := 0
var faults := 0

func check(result: bool, label: String) -> void:
	total += 1
	if not result:
		faults += 1
		printerr("FAIL  ", label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var bindings := load("res://openxr_action_map.tres") as OpenXRActionMap
	var actions := []
	for action in bindings.get_action_sets()[0].get_actions():
		actions.append(action.resource_name)
	for expected in ["grip","grip_pose","haptic","ax_button","by_button"]:
		check(expected in actions, "action " + expected)
	var g := Rules.new()
	check(not g.strike(1),"wrong order")
	check(g.strike(0) and not g.strike(0),"no double tap")
	check(not g.strike(1),"cannot complete on recording beat")
	g.tick(2.69)
	check(not g.in_sync(),"too early")
	g.tick(.01)
	check(g.in_sync(),"window opens")
	g.tick(.60)
	check(g.in_sync(),"window closes inclusively")
	g.tick(.01)
	check(not g.in_sync(),"too late")
	g.strike(1)
	g.strike(1)
	check(g.misses == 3 and g.in_sync(),"tutorial assist")
	g.cancel()
	check(g.phase == Rules.Phase.RECORD and g.misses == 0 and g.elapsed == 0.0,"cancel")
	for hz in [72,90,120]:
		var dt: float = 1.0 / hz
		g.reset()
		g.strike(0)
		for _t in hz*6: g.tick(dt)
		check(g.beat()==8 and g.loops==2 and g.strike(1),"repeat at %d Hz"%hz)
		g.advance(-10)
		check(g.z == Rules.EDGE,"bridge must unfold first")
		g.tick(.91)
		g.advance(-10)
		check(g.phase == Rules.Phase.WON and not g.strike(1),"one finish")
	var grip := Grab.new()
	var h := [Vector3(-.49,1.04,-.3),Vector3(.49,1.04,-.3)]
	var ok := [true,true]
	check(grip.step(h,[1,1],ok,.01)==0,"grip begins without jump")
	h[0].z += .02
	h[1].z += .02
	check(is_equal_approx(grip.step(h,[1,1],ok,.01),-.02),"two pulls are averaged")
	grip.step(h,[1,1],[false,false],.01)
	h[0].z = .2
	check(grip.step(h,[1,1],ok,.01)==0,"reacquire without jump")
	h[0].z = -.7
	check(grip.step(h,[1,0],ok,.01)==0,"reject position discontinuity")
	check(Grab.hit(Vector3.LEFT*.19,Vector3.RIGHT*.19,Vector3.ZERO),"swept hand")
	check(not Grab.hit(Vector3.LEFT,Vector3.RIGHT,Vector3.ZERO),"teleport not a tap")
	for hz in [72,90]:
		await play(hz)
		await rails_only(hz)
	print("BagaBoo Ultimate  ", total-faults, "/", total, " checks passed")
	quit(1 if faults else 0)

func play(hz: int) -> void:
	var scene = load("res://scenes/bell.tscn").instantiate()
	var path := "user://test-%d-%d.cfg" % [OS.get_process_id(), hz]
	scene.medal = Medal.new(path)
	root.add_child(scene)
	scene.set_physics_process(false)
	var dt: float = 1.0 / hz
	var ok := [true,true]
	var hands := [Vector3(-.49,1.04,-.5),Vector3(.49,1.34,-.53)]
	check(not scene.has_badge,"fresh profile")
	# Pull using the same rail driver as XR. No direct state or position writes.
	for cycle in 9:
		hands[0].z = -.5
		scene.step(dt,hands,[0,0], [false,true])
		scene.step(dt,hands,[1,0],ok)
		for i in 20:
			hands[0].z += .025
			scene.step(dt,hands,[1,0],ok)
	check(scene.game.phase == Rules.Phase.REPLAY,"left pad contact")
	check(scene.game.z > Rules.EDGE,"approach")
	scene.toggle_pause()
	var frozen: float = scene.game.elapsed
	scene._physics_process(.25)
	check(scene.game.elapsed == frozen,"pause")
	scene.toggle_pause()
	# Approach the closed edge. Move back so the right pad is within hand reach.
	for i in hz: scene.step(dt,hands,[0,0],ok,-1.5*dt)
	check(scene.game.z == Rules.EDGE and not scene.island.bridge[0].visible,"closed edge")
	for i in hz: scene.step(dt,hands,[0,0],ok,1.48*dt)
	for i in hz:
		if not scene.game.in_sync(): break
		scene.step(dt,hands,[0,0],ok)
	hands[1].y = 1.12
	scene.step(dt,hands,[0,0],ok)
	for i in hz*4: scene.step(dt,hands,[0,0],ok)
	check(scene.game.misses==1,"held contact is not repeated")
	# A fast departure still intersects the pad. It must not count as another hit.
	hands[1].y = 1.36
	scene.step(dt,hands,[0,0],ok)
	check(scene.game.misses==1, "fast release is not a second hit")
	hands[1].y = 1.34
	scene.step(dt,hands,[0,0],ok)
	for i in hz*4:
		if scene.game.in_sync(): break
		scene.step(dt,hands,[0,0],ok)
	hands[1].y = 1.12
	scene.step(dt,hands,[0,0],ok)
	check(scene.game.phase == Rules.Phase.BRIDGE,"right pad duet at %d Hz"%hz)
	for i in hz: scene.step(dt,hands,[0,0],ok)
	check(scene.island.bridge[6].visible,"last plank in place")
	for i in hz*5: scene.step(dt,hands,[0,0],ok,-dt*1.6)
	check(scene.game.phase==Rules.Phase.WON and not scene.save_error,"finish via movement")
	var restored := Medal.new(path)
	check(restored.earned() and restored.award()==OK,"badge persisted, repeat safe")
	scene.restart()
	check(scene.game.z==Rules.START and scene.medal.earned(),"replay with badge")
	scene.queue_free()
	await process_frame
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)

func rails_only(hz: int) -> void:
	var scene = load("res://scenes/bell.tscn").instantiate()
	var path := "user://rail-%d-%d.cfg" % [OS.get_process_id(), hz]
	scene.medal = Medal.new(path)
	root.add_child(scene)
	scene.set_physics_process(false)
	var dt := 1.0 / hz
	var ok := [true,true]
	var hands := [Vector3(-.49,1.04,-.5),Vector3(.49,1.34,-.53)]
	for cycle in 20:
		# Release and extend the hand for another stroke while tracking remains active.
		for i in 20:
			hands[0].z = -.025*(i+1)
			scene.step(dt,hands,[0,0],ok)
		scene.step(dt,hands,[1,0],ok)
		for i in 20:
			hands[0].z += .025
			scene.step(dt,hands,[1,0],ok)
		if cycle == 6:
			check(scene.game.phase==Rules.Phase.REPLAY,"arm movement triggers recording")
			for i in 4*hz:
				if scene.game.in_sync(): break
				scene.step(dt,hands,[0,0],ok)
			hands[1].y = 1.12
			scene.step(dt,hands,[0,0],ok)
			check(scene.game.phase==Rules.Phase.BRIDGE,"echo reached using pulls")
			hands[1].y = 1.34
			for i in hz: scene.step(dt,hands,[0,0],ok)
	check(scene.game.phase==Rules.Phase.WON and scene.medal.earned(),"full rail-only traversal %d"%hz)
	scene.queue_free()
	await process_frame
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
