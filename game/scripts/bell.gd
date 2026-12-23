extends Node3D
const Rules = preload("res://scripts/duet.gd")
const Grab = preload("res://scripts/grab.gd")
const Island = preload("res://scripts/archipelago.gd")
const Chime = preload("res://scripts/chime.gd")
const Medal = preload("res://scripts/medal.gd")

var gentle_haptics:=false
var game := Rules.new()
var grab := Grab.new()
var medal := Medal.new()
var island := Island.new()
var sound := Chime.new()
var rig := XROrigin3D.new()
var controllers: Array[XRController3D] = []
var hands: Array[Node3D] = []
var prev := [Vector3.ZERO, Vector3.ZERO]
var valid := [false, false]
var latched := [false, false]
var hint := Label3D.new()
var status := Label3D.new()
var xr := false
var sim := false
var time := 0.0
var paused := false
var blocked := false
var reset_down := false
var has_badge := false
var save_error := false
const Lang=preload("res://scripts/locale_book.gd")
var english := true
var reply := 0.0

func _ready() -> void:
	var runtime := XRServer.find_interface("OpenXR")
	xr = runtime != null and runtime.is_initialized()
	sim = not xr and OS.has_feature("editor") and not OS.has_feature("android")
	if not xr and not sim:
		push_error("BagaBoo Ultimate requires OpenXR")
		get_tree().quit(2)
		return
	add_child(island)
	add_child(sound)
	add_child(rig)
	if xr:
		get_viewport().use_xr = true
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		var eyes := XRCamera3D.new()
		rig.add_child(eyes)
		eyes.near = .045
		eyes.current = true
		for i in 2:
			var c := XRController3D.new()
			c.tracker = &"left_hand" if i == 0 else &"right_hand"
			c.pose = &"grip"
			rig.add_child(c)
			controllers.append(c)
	else:
		var camera := Camera3D.new()
		rig.add_child(camera)
		camera.position.y = 1.62
		camera.rotation_degrees.x = -12
		camera.fov = 77
		camera.current = true
	for i in 2:
		hands.append(island.hand(rig,-1.0 if i == 0 else 1.0,Island.DARK))
		hands[i].hide()
	for label in [hint,status]:
		rig.add_child(label)
		label.outline_modulate = Color(Island.DARK)
		label.font_size = 48
		label.outline_size = 12
		label.pixel_size = .00133
		label.no_depth_test = false
	hint.position = Vector3(0,1.94,-2.16)
	status.position = Vector3(0,1.81,-2.16)
	status.pixel_size = .00096
	status.modulate = Color(Island.CREAM)
	has_badge = medal.earned()
	rig.position.z = game.z
	update_text()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		blocked = true
		release_hands()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
		blocked = false
		release_hands()

func release_hands() -> void:
	if grab != null:
		grab.reset()
		valid.fill(false)
		latched.fill(false)

func _unhandled_key_input(event: InputEvent) -> void:
	if not sim or not event.is_pressed() or event.is_echo():
		return
	match event.keycode:
		KEY_R: restart()
		KEY_C: game.cancel()
		KEY_P: toggle_pause()
		KEY_L: switch_language()

func restart() -> void:
	game.reset()
	rig.position.z = game.z
	reply = 0.0
	save_error = false
	release_hands()
	paused = false

func toggle_pause() -> void:
	paused = not paused
	release_hands()
	update_text()

func _physics_process(dt: float) -> void:
	if blocked or (not sim and not xr):
		return
	var positions := [Vector3.ZERO,Vector3.ZERO]
	var grips := [0.0,0.0]
	var tracked := [true,true]
	var distance := 0.0
	if xr:
		var action := controllers[0].is_button_pressed("ax_button")
		var reset := controllers[1].is_button_pressed("by_button")
		var lang := controllers[0].is_button_pressed("by_button")
		var cancel := controllers[1].is_button_pressed("ax_button")
		if not reset_down:
			if reset: restart()
			elif action: toggle_pause()
			elif lang: switch_language()
			elif cancel: game.cancel()
		reset_down = action or reset or lang or cancel
		for i in 2:
			var c := controllers[i]
			positions[i] = c.position
			tracked[i] = c.get_is_active() and c.get_has_tracking_data()
			grips[i] = c.get_float("grip")
			hands[i].basis = c.basis
	else:
		distance = (int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))*dt*1.65
		for i in 2:
			var down := Input.is_key_pressed(KEY_Q if i == 0 else KEY_E)
			positions[i] = Vector3(-.49 if i==0 else .49,1.12 if down else 1.34,-.53)
	if paused:
		return
	step(dt, positions, grips, tracked, distance)

func step(dt: float, positions: Array, grips: Array, tracked: Array, distance := 0.0) -> void:
	time += dt
	var beat_before := game.beat()
	game.tick(dt)
	if game.phase == Rules.Phase.REPLAY and beat_before != game.beat():
		var b := game.beat() % 4
		sound.ring(b,Rules.LEFT)
		if xr and not gentle_haptics: controllers[0].trigger_haptic_pulse("haptic",0.0,.38 if b==0 else .16,.045,0)
	var was_done := game.phase == Rules.Phase.WON
	game.advance(distance + grab.step(positions,grips,tracked,dt))
	rig.position.z = game.z
	if not was_done and game.phase == Rules.Phase.WON:
		save_error = medal.award() != OK
		has_badge = medal.earned()
		sound.ring(3, island.keeper.position)
	for i in 2:
		hands[i].position = positions[i] - Vector3.UP*rig.position.y
		hands[i].visible = tracked[i]
		var point := hands[i].global_position
		if tracked[i] and valid[i]:
			check_contact(i,point)
		prev[i] = point
		valid[i] = tracked[i]
	if reply > 0.0:
		reply -= dt
		if reply <= 0.0:
			sound.ring(4,island.keeper.position)
	island.display(game,time)
	update_text()

func check_contact(i: int, point: Vector3) -> void:
	if game.phase >= Rules.Phase.BRIDGE:
		return
	var target := Rules.LEFT if game.phase == Rules.Phase.RECORD else Rules.RIGHT
	# A departure segment intersects the pad too. Re-arm only for the next sample.
	if latched[i]:
		if point.distance_to(target) > .235:
			latched[i] = false
		return
	if Grab.hit(prev[i],point,target):
		latched[i] = true
		var success := game.strike(game.phase)
		if xr and not gentle_haptics: controllers[i].trigger_haptic_pulse("haptic",0.0,.55,.09,0.0)
		if success and game.phase == Rules.Phase.BRIDGE:
			sound.ring(3,target)
			reply = .74
		else:
			sound.ring(0 if success else 4,target)

func switch_language():
	Lang.select(Lang.CODES[(Lang.index+1)%Lang.CODES.size()])
	english=Lang.index!=1
	update_text()

func line(pl: String, en: String) -> String:
	return Lang.word(en) if english else pl

func update_text() -> void:
	var title := ""
	var sub := ""
	if paused:
		title = line("Pauza","Paused")
		sub = "X" if xr else "P"
	elif game.phase == Rules.Phase.RECORD:
		title = line("Dotknij lewego stroika","Touch the left pad")
		sub = line("Chwyć i pociągnij poręcz lub użyj lewej gałki","Pull the rail or use the left stick") if xr else line("W / S   ruch      Q   lewa dłoń      L   język","W / S   move      Q   left hand      L   language")
	elif game.phase == Rules.Phase.REPLAY:
		title = line("TERAZ!  Prawy stroik","NOW!  Right pad") if game.in_sync() else line("Prawy stroik za ","Right pad in ") + str(4-game.beat()%4)
		sub = line("Unieś i opuść dłoń w rytmie echa","Lift and tap in time with your echo") if xr else line("E   uderz      C   skasuj echo","E   strike      C   cancel echo")
	elif game.phase == Rules.Phase.BRIDGE:
		title = line("Duet!  Podejdź do Strażnika","Duet!  Meet the Keeper")
		sub = line("Kto zagrał trzeci dźwięk?","Who played the third note?")
	else:
		title = line("Zdobywasz odznakę Dzwonnicy","Bell Tower badge earned") if has_badge else line("Dzwonnica ukończona","Bell Tower cleared")
		sub = line("Błąd zapisu","Save failed") if save_error else ("B" if xr else "R") + line("   zagraj jeszcze raz","   play again")
	if not paused and game.phase < Rules.Phase.BRIDGE:
		var target := Rules.LEFT if game.phase == Rules.Phase.RECORD else Rules.RIGHT
		if game.z < target.z + .20:
			sub = line("Cofnij się do stroika","Move back to the pad") if xr else line("S   cofnij się do stroika","S   move back to the pad")
	if hint.text != title: hint.text = title
	if status.text != sub: status.text = sub
