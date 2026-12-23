extends "res://scripts/bell.gd"
const Atlas = preload("res://scripts/atlas.gd")
const Walk = preload("res://scripts/walk.gd")
const Tide = preload("res://scripts/tide.gd")
const Locks = preload("res://scripts/locks.gd")
const Works = preload("res://scripts/works.gd")
const HOST_CHARS := "abcdefghijklmnopqrstuvwxyz0123456789.-"
const DIGITS := "0123456789"
var journal := preload("res://scripts/journal.gd").new()
var room := preload("res://scripts/room.gd").new()
var voice := preload("res://scripts/voice.gd").new()
var crew := preload("res://scripts/crew.gd").new()
var hud := preload("res://scripts/front.gd").new()
var panel := ""
var cursor := 0
var zone := 0
var puzzle := Locks.new()
var world
var walk
var city
var dash: Node3D
var cam: Camera3D
var host := ""
var input := ""
var prompt := ""
var flash := ""
var flash_time := 0.0
var stick := false
var down := false
var song := 0
var music := [0,2,4,1,5,3]
var post := ""
var offset := 0.0
var env: Environment
var keys := [false,false,false,false]
var stamp := 0.0
var prize := ""
var next_door := 0
var current_id := ""
var safety_timer := 0.0
var net_anchor := -1
var door_wait := false
var hud_delay := 0.0

func _ready():
	super._ready()
	if not (sim or xr): return
	cam = rig.get_child(0)
	if sim: cam.rotation.x = -.06
	cam.add_child(hud)
	add_child(voice)
	voice.room = room
	add_child(crew)
	crew.ink = island
	crew.voice = voice
	room.event.connect(network_event)
	room.voice.connect(crew.receive)
	env = island.get_child(0).environment
	env.sky.sky_material.sky_top_color = Color("101127")
	env.sky.sky_material.sky_horizon_color = Color("bd6555")
	env.sky.sky_material.ground_horizon_color = Color("bd6555")
	env.sky.sky_material.ground_bottom_color = Color("161333")
	if has_badge: enter(-1)
	redraw()

func go(menu: String, at := 0):
	flash_time = 0.0
	panel = menu
	cursor = at
	release_hands()
	if walk: walk.held.fill(false)
	redraw()

func notice(pl: String, en: String):
	flash = line(pl,en)
	flash_time = 2.8

func enter(id: int, custom := ""):
	if id>=30 and id<=36 and not journal.has("lock"+str(id-30)): return
	if world: world.free()
	world = null
	if dash: dash.free()
	dash = null
	city = null
	walk = null
	zone = id
	island.visible = id==0
	hint.visible = id==0
	status.visible = id==0
	rig.position = Vector3.ZERO
	rig.rotation.y = 0
	paused = false
	env.fog_enabled = id!=0
	env.fog_light_color = Color("383451")
	env.fog_density = .022
	env.ambient_light_energy = .66 if id==0 else .44
	island.get_child(1).light_energy = .97 if id==0 else .65
	if id==0:
		restart()
		go("")
		return
	world = Works.new()
	world.ink = island
	add_child(world)
	if id==-1:
		world.hub(journal.data.home)
		go("top")
		return
	if id==36:
		city = Tide.new()
		world.city()
		dash = Node3D.new()
		rig.add_child(dash)
		island.shape(dash,Vector3(0,.94,-.77),Vector3(1.58,.22,.59),"1c2335")
		island.shape(dash,Vector3(0,1.065,-.77),Vector3(.88,.02,.08),Island.MINT)
		for s in [-1,1]:
			island.shape(dash,Vector3(s*.75,1.41,-.92),Vector3(.055,.92,.07),"253042")
		go("")
		return
	current_id = "level"+str(id) if custom.is_empty() else "card"+post
	walk = Walk.new(Atlas.PATHS[id][2] if custom.is_empty() else custom,Atlas.PATHS[id][3])
	world.trail(walk,Atlas.world(id))
	go("")

func begin_gate(id: int):
	next_door = id
	if room.guest:
		door_wait = true
		go("wait")
		room.send(["ask",id])
	elif journal.has("lock"+str(id)):
		enter(30+id)
	else:
		puzzle.setup(id,journal.data.seed)
		go("key")

func opened():
	journal.mark("lock"+str(puzzle.index))
	sound.ring(3,rig.position)
	enter(30+puzzle.index)

func network_event(p: Array):
	match p[0]:
		"puzzle":
			if panel!="wait" or int(p[1])!=next_door: return
			door_wait = false
			puzzle.setup(next_door,journal.data.seed,{},p[2])
			puzzle.step = int(p[3])
			go("key")
		"step":
			if panel!="key" or int(p[1])!=puzzle.index: return
			puzzle.waiting = false
			if puzzle.step==int(p[2]): puzzle.misses+=1
			else:
				puzzle.misses=0
				puzzle.step=int(p[2])
				sound.ring(1,rig.position)
			if puzzle.step==6: opened()
		"welcome":
			go("network")
			notice("Połączono","Connected")
		"offline":
			voice.listen(false)
			voice.muted.clear()
			if panel in ["key","wait","admin","mute","kick"]: go("network")
			notice("Rozłączono • "+str(p[1]),"Disconnected • "+str(p[1]))
		"role":
			go("admin" if room.admin else "network")
			if not room.admin: notice("Brak uprawnień","No access")
		"concert":
			if zone==-1: journal.mark("choir")
			notice("Wspólny koncert!","Group concert!")
			sound.ring(3,rig.position)
		"wrong": notice("Inna nuta","Another note")

func menu_list() -> Array:
	match panel:
		"top": return [line("Wyprawy","Expeditions"),line("Tropy • 7","Rumours • 7"),line("Ekipa i głos","Crew & voice"),line("Orkiestra chmur","Cloud orchestra"),line("Mój schron","My shelter"),line("Pocztówki z jutra","Tomorrow's postcards"),line("Kalibracja","Calibrate"),"PL  /  EN",line("Rozejrzyj się","Look around")]
		"world":
			var all := []
			for item in Atlas.WORLD: all.append(item[int(english)])
			return all
		"level":
			var levels := []
			for k in 5: levels.append(Atlas.PATHS[next_door*5+k][int(english)])
			return levels
		"rumors":
			var result := []
			for i in 7:
				result.append(Atlas.PATHS[30+i][int(english)] if journal.has("lock"+str(i)) else (line("Odbitka z budki","Photo strip") if i==6 else Atlas.WORLD[i][int(english)]))
			return result
		"key": return ["1","2","3","4","5","6","7","8"]
		"home": return [line("Zmień światło","Change lighting"),line("Nakarm stworka","Feed companion"),line("Motocykl Zbynia","Zbyniu's bike")]
		"music": return ["DO","RE","MI","FA","SOL","LA"]
		"network":
			if not room.guest: return [line("Dołącz do pokoju","Join room"),line("Wróć","Back")]
			return [line("Słuchaj","Listen")+"  "+on_off(voice.hear),line("Mikrofon","Microphone")+"  "+on_off(voice.live),line("Wycisz osobę","Mute player"),"BoyIsGamer",line("Rozłącz","Disconnect")]
		"admin": return [line("Olbrzym","Giant"),line("Niewidzialność","Invisible"),line("Szybkość ×2","Speed ×2"),line("Młotek • usuń","Hammer • kick")]
		"kick","mute":
			var people := []
			for player in room.team:
				var pid := int(player[0])
				if pid!=room.guest: people.append(str(pid))
			return people
		"type":
			var items := []
			var chars := HOST_CHARS if prompt=="host" else DIGITS
			for c in chars: items.append(c)
			return items+["⌫","OK"]
		"post": return [line("Nowa trasa","New trail"),line("Wpisz kod","Enter code")]
		"win": return [line("Dalej","Next"),line("Powtórka","Retry"),line("Baza","Base")]
		"break": return [line("Wznów","Resume"),line("Ekipa i głos","Crew & voice"),line("Kalibracja","Calibrate"),line("Baza","Base")]
	return []

func on_off(value: bool) -> String:
	return "ON" if value else "OFF"

func typing(kind: String):
	input = ""
	prompt = kind
	go("type")

func submit_text():
	match prompt:
		"host":
			if input.length()<1: return
			host = input
			typing("room")
		"room":
			if input.length()!=6: return
			var prefix := "ws://" if host=="127.0.0.1" else "wss://"
			room.join_room(prefix+host+":18559",input)
			input = ""
			go("network")
		"pair":
			if input.length()!=10: return
			room.send(["pair",input])
			input = ""
			go("network")
		"card":
			var path := Atlas.from_card(input)
			if path.is_empty():
				notice("Sprawdź numer","Check the number")
				return
			post = input
			enter(1,path)

func parent_menu():
	input = ""
	match panel:
		"top","break": go("")
		"level": go("world",next_door)
		"key","wait": go("rumors",next_door)
		"admin","mute","kick": go("network")
		"type": go("post" if prompt=="card" else "network")
		"win": enter(-1)
		"": go("top" if zone==-1 else "break")
		_: go("top" if zone==-1 else "break")

func select():
	var items := menu_list()
	if items.is_empty(): return
	cursor = posmod(cursor,items.size())
	var choice: String = items[cursor]
	match panel:
		"top":
			match cursor:
				0: go("world")
				1: go("rumors")
				2: go("network")
				3: go("music")
				4: go("home")
				5: go("post")
				6: calibrate()
				7: english = not english
				8: go("")
		"world":
			next_door = cursor
			go("level")
		"level": enter(next_door*5+cursor)
		"rumors": begin_gate(cursor)
		"key":
			if puzzle.waiting: return
			if room.guest:
				puzzle.waiting = true
				room.send(["digit",puzzle.index,puzzle.step,cursor+1])
			else:
				var ok := puzzle.press(cursor+1)
				sound.ring(1 if ok else 4,rig.position)
				if puzzle.step==6: opened()
		"music":
			sound.ring(cursor,Vector3((cursor-2.5)*.65,.8,-1.7))
			if room.guest: room.send(["note",room.cycle,cursor])
			else:
				song = song+1 if cursor==music[song] else 0
				if song==6:
					journal.mark("solo_concert")
					notice("Odnaleziono melodię!","Melody recovered!")
					song=0
		"home":
			if cursor==0:
				journal.data.home = (journal.data.home+1)%mini(6,1+journal.stars())
				journal.save()
				enter(-1)
				go("home")
			elif cursor==1:
				journal.data.pet = mini(3,journal.data.pet+1)
				journal.save()
				sound.ring(2,world.friend.position)
			else:
				journal.mark("bike")
				add_bike()
		"network":
			if room.guest==0:
				if cursor==0: typing("host")
				else: parent_menu()
			else:
				match cursor:
					0: voice.listen(not voice.hear)
					1: voice.toggle_mic()
					2: go("mute")
					3:
						if room.admin: go("admin")
						else: typing("pair")
					4:
						voice.listen(false)
						voice.muted.clear()
						room.leave()
						parent_menu()
		"admin":
			if not room.admin: return
			if cursor==3: go("kick")
			else: room.send([["giant","hidden","sprint"][cursor]])
		"mute": voice.mute(int(choice))
		"kick":
			if room.admin: room.send(["kick",int(choice)])
			go("admin")
		"type":
			if choice=="OK": submit_text()
			elif choice=="⌫": input = input.left(-1)
			elif input.length()<64: input += choice
		"post":
			if cursor==0:
				post = Atlas.postcard(randi_range(0,9999))
				enter(1,Atlas.from_card(post))
			else: typing("card")
		"win":
			if cursor==2 or (cursor==0 and (zone>=29 or current_id.begins_with("card"))): enter(-1)
			elif cursor==1 and current_id.begins_with("card"): enter(1,Atlas.from_card(post))
			else: enter(zone+(1 if cursor==0 else 0))
		"break":
			match cursor:
				0: go("")
				1: go("network")
				2: calibrate()
				3: enter(-1)

func calibrate():
	if xr:
		offset = clampf(1.58-cam.position.y,-.5,.75)
		release_hands()
	notice("Wysokość ustawiona","Height calibrated")

func add_bike():
	if world.has_node("Zbyniu"): return
	var bike := Node3D.new()
	bike.name = "Zbyniu"
	world.add_child(bike)
	bike.position = Vector3(.9,1,-1.3)
	for s in [-1,1]:
		var tire := MeshInstance3D.new()
		tire.mesh = TorusMesh.new()
		tire.material_override = island.paint("121024")
		bike.add_child(tire)
		tire.position.x = s*.15
		tire.rotation.x = PI/2
		tire.scale = Vector3.ONE*.083
		island.shape(bike,Vector3(s*.11,.054,0),Vector3(.028,.22,.028),Island.BRASS).rotation.z = s*.46
	island.shape(bike,Vector3(0,.112,0),Vector3(.27,.12,.10),Island.CORAL,"gem")
	island.shape(bike,Vector3(.12,.17,0),Vector3(.08,.18,.1),Island.TEAL).rotation.z = .5

func redraw():
	var hints := line("Gałka  ‹ ›     A  wybierz     B  wstecz","Stick  ‹ ›     A  select     B  back") if xr else line("← →   wybór      Enter   OK      Esc   wstecz","← →   select      Enter   OK      Esc   back")
	var top := "STACJA 59    /    23  59  59" if not english else "STATION 59    /    23  59  59"
	if room.guest:
		top = ("★ BoyIsGamer" if room.admin else "#%d"%room.guest)+"    •    %d / 30    •    MIC %s"%[room.count,on_off(voice.live)]
	var title := ""
	var sub := ""
	var extra := ""
	var en := int(english)
	if panel!="":
		var items := menu_list()
		if not items.is_empty():
			cursor = posmod(cursor,items.size())
			title = "‹   "+str(items[cursor])+"   ›"
			sub = "%02d    /    %02d"%[cursor+1,items.size()]
		match panel:
			"break":
				extra = line("Chwytaj i pociągaj. Prawa gałka obraca.","Grip and pull. Right stick turns.")
			"top":
				extra = line("Ślady","Traces")+"   %d    •    "%journal.stars()+line("Mikrofon domyślnie wyłączony","Microphone off by default")
				if cursor==1: extra = Locks.RUMORS[6][en]
			"world":
				var n := 0
				for i in 5:
					if journal.has("level"+str(5*cursor+i)) or (cursor==0 and i==0 and has_badge): n+=1
				extra = "%d / 5     •     "%n+Locks.RUMORS[cursor][en]
			"level":
				var id := next_door*5+cursor
				extra = (line("Duet z echem","Echo duet") if id==0 else Atlas.GOAL[Atlas.PATHS[id][3]][en])+"\n"+line("Rekord   ","Best   ")+journal.best("level"+str(id))
			"rumors":
				extra = Locks.RUMORS[cursor][en]+"\n"+line("Każdy rozwiązuje swoją zagadkę","Each player solves their own puzzle")
			"key":
				sub = "1    2    3    4    5    6    7    8"
				extra = puzzle.help(en)
			"wait": title = "..."
			"home": extra = line("Poziom stworka   ","Companion level   ")+str(journal.data.pet)+" / 3"
			"music":
				var seq: Array = room.score if room.guest else music
				var now: int = room.notes if room.guest else song
				extra = ""
				for i in seq.size():
					extra += ("[ "+items[int(seq[i])]+" ]" if i==now else items[int(seq[i])])+"   "
				sub = line("Zagraj zaznaczoną nutę","Play the bracketed note")
			"network":
				extra = line("Prywatny serwer   •   2–30 osób","Private server   •   2–30 players")+"   "+room.status
				if room.guest and cursor==1: extra = line("Włączenie wysyła głos do osób w pobliżu","Turning on shares your voice with nearby players")
			"type":
				sub = {"host":line("Adres serwera","Server address"),"room":line("Numer pokoju","Room number"),"card":line("Kod trasy","Trail code"),"pair":"BoyIsGamer"}[prompt]
				extra = ("●".repeat(input.length()) if prompt=="pair" else input)+"_"
			"mute","kick":
				if items.is_empty(): title = line("Nikogo obok","Nobody else here")
				elif panel=="mute": extra = "MUTE   "+on_off(voice.muted.get(int(items[cursor]),false))
			"admin":
				if cursor<3: extra = on_off(room.powers[cursor])
			"win":
				sub = prize
				extra = line("Rekord   ","Best   ")+journal.best(current_id)
				if zone==29: extra = line("00:00:00    •    Słuchacz dokończył gest za ciebie.","00:00:00    •    The Listener finished your gesture.")
	elif zone==0:
		top = ("Y" if xr else "TAB")+"   •   "+line("Menu i baza","Menu & base")
		hints = ""
	elif zone==-1:
		hints = "B" if xr else "ESC"
	elif city:
		title = Tide.AREAS[city.district()][en]
		sub = "%02d km/h    •    %ds    •    "%[roundi(absf(city.speed)*3.6),ceili(city.remaining())]+(line("Przypływ","High tide") if city.flooded else line("Odpływ","Low tide"))
		extra = line("Wróć pod turkusowy dach","Return to the teal roof") if city.load_mask else line("Zabierz złotą skrzynię","Recover a gold crate")
		hints = line("Lewa gałka • jazda   A • hamulec   B • pauza","Left stick • drive   A • brake   B • pause") if xr else "WASD    •    SPACE    •    ESC"
	elif walk:
		title = Atlas.PATHS[zone][en] if not current_id.begins_with("card") else post
		var d: Vector3 = rig.basis.inverse()*(walk.target()-walk.pos)
		var arrow := ("→" if d.x>0 else "←") if absf(d.x)>absf(d.z) else ("↑" if d.z<0 else "↓")
		sub = "%s   %.1f m    •    %d / %d    •    %ds"%[arrow,d.length(),walk.goal,walk.points.size()-1,int(walk.time)]
		extra = Atlas.GOAL[walk.mode][en]
		if walk.trap: extra = line("Słuchacz! A • zwab go echem","Listener! A • send a decoy")
		if walk.warning(): extra = line("STÓJ • nasłuchuje","STOP • listening")
		hints = line("Chwyć i ciągnij   •   A  echo   •   B  pauza","Grip and pull   •   A  echo   •   B  pause") if xr else "WASD   •   ← →   •   Q / E   •   SPACE   •   ESC"
	if flash_time>0: extra = flash
	if journal.failed: extra = line("Błąd zapisu","Save error")
	hud.show_text([top,title,sub,extra,hints],panel!="")

func _unhandled_key_input(e: InputEvent):
	if not sim or not e is InputEventKey or not e.pressed or e.echo: return
	if e.keycode==KEY_TAB or e.keycode==KEY_ESCAPE:
		parent_menu()
	elif panel!="":
		if e.keycode in [KEY_LEFT,KEY_UP]: cursor -= 1
		elif e.keycode in [KEY_RIGHT,KEY_DOWN]: cursor+=1
		elif e.keycode==KEY_ENTER:
			if panel=="type" and input!="": submit_text()
			else: select()
		elif panel=="type" and e.keycode==KEY_BACKSPACE: input=input.left(-1)
		elif panel=="type" and e.unicode>0 and input.length()<64:
			var c := String.chr(e.unicode).to_lower()
			if c in (HOST_CHARS if prompt=="host" else DIGITS): input+=c
		elif panel=="key" and e.keycode>=KEY_1 and e.keycode<=KEY_8:
			cursor=e.keycode-KEY_1
			select()
	elif zone==0: super._unhandled_key_input(e)
	elif walk:
		if e.keycode==KEY_LEFT: turn(1)
		elif e.keycode==KEY_RIGHT: turn(-1)
		elif e.keycode==KEY_SPACE: decoy()
	redraw()

func turn(signum: int):
	var before := cam.global_position
	rig.rotate_y(signum*PI/6)
	var after := cam.global_position
	var next: Vector3 = walk.pos+before-after
	if walk.allowed(next): walk.pos = next
	else: rig.rotate_y(-signum*PI/6)
	walk.held.fill(false)

func decoy():
	if walk and walk.decoy<=0:
		walk.trap = false
		walk.decoy = 2.0
		sound.ring(4,walk.target())

func _notification(what: int):
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if voice: voice.stop()
		if walk: walk.held.fill(false)

func _physics_process(dt: float):
	if not (sim or xr): return
	room.poll()
	if blocked: return
	stamp+=dt
	flash_time-=dt
	hud_delay-=dt
	var axis := Vector2.ZERO
	var move_axis := Vector2.ZERO
	var accept := false
	var grips := [0.0,0.0]
	var tracked := [true,true]
	var palms := [Vector3(-.25,1.1,-.28),Vector3(.25,1.1,-.28)]
	if xr:
		axis = controllers[1].get_vector2("primary")
		move_axis = controllers[0].get_vector2("primary")
		accept = controllers[1].is_button_pressed("ax_button")
		var back := controllers[1].is_button_pressed("by_button")
		var menu := controllers[0].is_button_pressed("by_button")
		var current := accept or back or menu
		if not down:
			if menu or (back and (panel!="" or zone!=0)): parent_menu()
			elif accept and panel!="": select()
			elif accept and walk: decoy()
		down = current
		if axis.length()<.32: stick=false
		if not stick and axis.length()>.72:
			stick=true
			var shift := 1 if (axis.x if absf(axis.x)>absf(axis.y) else -axis.y)>0 else -1
			if panel!="": cursor+=shift
			elif walk: turn(-shift)
		for i in 2:
			tracked[i] = controllers[i].get_is_active() and controllers[i].get_has_tracking_data()
			palms[i] = controllers[i].position+Vector3.UP*offset
			grips[i] = controllers[i].get_float("grip")
			hands[i].basis = controllers[i].basis
	else:
		move_axis = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_W))-int(Input.is_key_pressed(KEY_S))).limit_length()
		accept = Input.is_key_pressed(KEY_SPACE)
		for i in 2:
			if not Input.is_key_pressed(KEY_Q if i==0 else KEY_E): palms[i].y = 1.94
	if zone==0 and panel=="":
		if xr:
			rig.position.y = offset
			if not paused and not controllers[0].is_button_pressed("by_button"):
				# Grab operates in calibrated space, render the palms in tracking space.
				step(dt,palms,grips,tracked)
				for k in 2: hands[k].position = controllers[k].position
			if not reset_down:
				if controllers[1].is_button_pressed("by_button"): restart()
				elif accept: game.cancel()
				elif controllers[0].is_button_pressed("ax_button"): toggle_pause()
			reset_down = down or controllers[0].is_button_pressed("ax_button")
		else: super._physics_process(dt)
		if game.phase==Rules.Phase.WON:
			journal.mark("level0")
			enter(-1)
			notice("Odznaka Dzwonnicy!","Bell Tower badge!")
	else:
		for i in 2:
			hands[i].visible = tracked[i] and panel==""
			hands[i].position = palms[i]-Vector3.UP*offset
		if zone==0:
			hint.hide()
			status.hide()
		elif zone==-1:
			world.shadow.visible = fmod(stamp,17)>14.2
			world.friend.position.y = .87+.06*sin(stamp*3)
			world.friend.scale = Vector3(.42,.31,.27)*(1+.12*journal.data.pet)
			if journal.has("bike"): add_bike()
			for i in 6:
				world.dials[i].position.y = .8+(.13 if panel=="music" and cursor==i else 0.)
		elif panel=="":
			if walk: trail_tick(dt,move_axis,palms,grips,tracked)
			elif city: city_tick(dt,move_axis,accept)
	if zone==0 and panel=="":
		hint.show()
		status.show()
	room.pose(dt,zone,rig.position,rig.basis*cam.position,rig.basis*hands[0].position,rig.basis*hands[1].position,cam.global_rotation.y)
	crew.update(room,zone,rig.position,dt)
	if hud_delay<=0:
		hud_delay=.07
		redraw()

func trail_tick(dt: float, axis: Vector2, hands_in: Array, grips: Array, tracked: Array):
	var delta: Vector3 = walk.pull(hands_in,grips,tracked,dt)
	if axis.length()>.2: delta = Vector3(axis.x,0,-axis.y)*dt*2.7
	var speed := 2.0 if room.admin and room.powers[2] else 1.0
	var contact := [null,null]
	for i in 2:
		if tracked[i]: contact[i]=rig.basis*hands_in[i]
	var result: String = walk.move(dt,rig.basis*delta*speed,contact,speed)
	rig.position = walk.pos+Vector3.UP*offset
	world.token.position = walk.target()+Vector3.UP*(1.1+.05*sin(stamp*3))
	world.token.rotation.y = stamp*1.4
	world.token.material_override = island.paint(Island.BRASS if walk.lit() else Island.DARK)
	world.monster.position = walk.target() if walk.trap else walk.sentry()
	world.monster.visible = walk.decoy<=0
	world.monster.rotation.y = atan2(walk.pos.x-world.monster.position.x,walk.pos.z-world.monster.position.z)
	world.gem.visible = not walk.found
	match result:
		"core":
			sound.ring(walk.count%4,rig.position)
			if xr: controllers[walk.echo.back() if walk.echo else 0].trigger_haptic_pulse("haptic",0,.28,.05,0)
		"find":
			sound.ring(5,rig.position)
			notice("Sekretny odłamek!","Secret shard!")
		"caught":
			sound.ring(4,rig.position)
			notice("Złapany • A odciąga Słuchacza","Caught • A sends a decoy")
		"win":
			journal.finish(current_id,walk.time,walk.falls==0,walk.found)
			prize = "+1"+("   ★" if walk.falls==0 else "")+("   ◆" if walk.found else "")
			sound.ring(3,rig.position)
			go("win")

func city_tick(dt: float, axis: Vector2, brake: bool):
	var result: String = city.tick(dt,axis.y,axis.x,brake)
	rig.position = city.pos+Vector3.UP*offset
	rig.rotation.y = city.yaw
	for i in 3: world.cargo[i].visible = not (city.load_mask & (1<<i))
	world.water.position.y = .18 if city.flooded else -1
	match result:
		"deliver":
			sound.ring(3,rig.position)
			journal.mark("cargo"+str(city.paid))
			notice("Ładunek dostarczony!","Delivered!")
		"alarm","water":
			sound.ring(4,rig.position)
			notice("Woda zalewa Dno!","Low town flooded!")
		"cargo": sound.ring(1,rig.position)
