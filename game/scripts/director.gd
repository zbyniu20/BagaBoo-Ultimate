extends "res://scripts/bell.gd"
const Atlas = preload("res://scripts/atlas.gd")
const Lanterns=preload("res://scripts/lanterns.gd")
const Bookmark=preload("res://scripts/bookmark.gd")
const Walk = preload("res://scripts/walk.gd")
const Tide = preload("res://scripts/tide.gd")
const Locks = preload("res://scripts/locks.gd")
const Kit=preload("res://scripts/kit.gd")
var kit:=[]
var draft:="N"
const Wardrobe=preload("res://scripts/wardrobe.gd")
const STORIES := [
	["Zaginiona sekunda","The lost second","Ostatnia transmisja wymaga ukończenia Serca Minuty.","Finish Heart of a Minute to hear the final transmission."],
	["Cisza","Silence","Zegar ruszył. Na peronie została jedna para śladów. Twoja.","The clock ticks. One set of footprints remains. Yours."],
	["Drugi głos","Second voice","Ocalone nagrania odpowiadają twoim głosem. Kto teraz prowadzi audycję?","Rescued tapes answer in your voice. Who is hosting now?"],
	["Ostatni prom","The last ferry","Wszystkie drzwi są otwarte. W głośniku słychać kroki. Wrócili.","Every door opens. Footsteps on the radio. They made it back."]]
var cap_type:=0
var deep52=preload("res://scripts/deep52.gd").new()
var waves=preload("res://scripts/waves80.gd").new()
var relay52=preload("res://scripts/relay52.gd").new()
var coach=preload("res://scripts/academy.gd").new()
var lessons:=[]
var worn:=0
var shop=preload("res://scripts/atelier.gd").new()

func sync_outfit():
	shop.saved=shop.load_style(journal,worn,glove_id)
	crew.local_style=shop.saved
	if room.guest: room.send(["look",shop.saved])

var last_rotation:=-60.
const Relics = preload("res://scripts/relics.gd")
const Arcade = preload("res://scripts/arcade.gd")
const Works = preload("res://scripts/works.gd")
const HOST_CHARS := "abcdefghijklmnopqrstuvwxyz0123456789.-"
const DIGITS := "0123456789"
const Journal = preload("res://scripts/journal.gd")
var journal: Journal
var vault30=preload("res://scripts/vault30.gd").new()
var room := preload("res://scripts/room.gd").new()
var voice := preload("res://scripts/voice.gd").new()
var crew := preload("res://scripts/crew.gd").new()
var wrist=preload("res://scripts/wrist_map.gd").new()
var hud := preload("res://scripts/front.gd").new()
var panel := ""
var cursor := 0
var zone := 0
var puzzle := Locks.new()
var world
var walk
var city
var street
var ritual
var dash: Node3D
var cabin35: Node3D
var console65=preload("res://scripts/console65.gd").new()
var cam: Camera3D
const Txt=preload("res://scripts/phrases.gd")
var subject:=0
var receipt_due:=0
var rest_clock:=0.
var blink_ready:=false
var host := ""
var input := ""
var prompt := ""
var flash := ""
var flash_time := 0.0
var stick := false
var down := false
const Reels=preload("res://scripts/reels.gd")
var rewind_count:=0
var cinema_hold:=0.
var playhead:=-1
var last_chord:=0.
var song := 0
var music := [0,2,4,1,5,3]
var post := ""
var offset := 0.0
var env: Environment
var stamp := 0.0
var prize := ""
var next_door := 0
var current_id := ""
var hunt
var case_model:Node3D
var last_result:=[]
var visits:=0
var offline_run:=false

func trail_mark(kind:String)->String:
	return current_id+"/"+kind if current_id.begins_with("card") else kind+str(zone)

func init_trail(id:int,resuming:bool):
	offline_run=not room.guest
	var visits_key:="visits"+str(id)
	visits=maxi(1,int(journal.data.get(visits_key,0))+int(not resuming))
	journal.data[visits_key]=visits
	if not room.guest:
		journal.data.last_trail=id
		if not resuming: journal.data.erase("checkpoint")
	journal.save()
	walk.replay=preload("res://scripts/afterimage.gd").new(walk)
	walk.replay.build(world,walk,visits)
	walk.passage=preload("res://scripts/whisper.gd").new()
	var path_seed:int=id*467 if room.guest else journal.data.seed+visits+id*467
	walk.passage.build(world,walk,path_seed,crew,journal.has("whisper"+str(id)))
	walk.trial_world=world
	walk.trial_roll=path_seed
	walk.gentle=setting("quiet_effects")
	if not room.guest: walk.hunter.variation=posmod(path_seed,5)
	if id<30 and id%5==4:
		walk.boss=preload("res://scripts/conductor.gd").new(walk.sector)
		walk.boss.build(world,walk)
	if walk.mode==3:
		case_model=Node3D.new()
		world.add_child(case_model)
		island.shape(case_model,Vector3.ZERO,Vector3(.22,.15,.17),"c57947")
		for i in [-1,1]:
			island.shape(case_model,Vector3(.064*i,0,0),Vector3(.025,.16,.18),"37eed1")
		case_model.position=Vector3.UP*1.1

func loop_tick(dt:float,contact:Array):
	if not walk.replay: return
	if walk.boss:
		walk.boss.animate(stamp,setting("quiet_effects"))
		if walk.boss.active:
			walk.replay.scout.hide()
			return
	if walk.mode==3:
		var hand:int=walk.cargo_hand
		case_model.position=walk.pos+contact[hand]+Vector3.UP*.1 if hand>=0 and contact[hand]!=null else walk.last_safe+Vector3.UP*1.1
	if walk.scene_lock.active: return
	var event:String=walk.replay.step(walk,dt,contact,setting("quiet_effects"))
	if event=="": return
	sound.ring(5,walk.pos)
	match event:
		"bridge": notice("Przejście otwarte","Passage open")
		"rare","passage":
			journal.mark(trail_mark("bridge"))
			if event=="rare": journal.mark(trail_mark("aurora"))
			notice("Odnaleziono ślad","Trace recovered")
		"trap": notice("Echo zatrzymało łowcę","Echo trapped the hunter")

var last_echo := -5.0
var mini
var circles := []
var pads_down := [false,false]
var game_id := 0
var tournament:=0
var cup_seen:=false
var was_close := false
var cuff: Node3D
var preview: Node3D
var calibrated := false
var goal_timer := 0.0
var last_steer:=0.
var contract_pending := 0
var guide65=preload("res://scripts/guide65.gd").new()
var hud_delay := 0.0
var checkin:=preload("res://scripts/flight_check.gd").new()
var xr_focused:=true
var app_active:=true
var app_focused:=true
var ride_moving:=false
var gate_buttons:=false
var left_safe:=true
var right_safe:=true
var guided_pad:=false
var rail_motion:=preload("res://scripts/palm_motion.gd").new()
var pad_pressed:=[true,true]

func _ready():
	if not journal: journal=Journal.new()
	deep52.restore_settings(self)
	vault30.attach(journal)
	journal.rotate()
	kit=Kit.loadout(journal.data)
	if journal.data.get("draft") is String and Atlas.valid_edit(journal.data.draft): draft=journal.data.draft
	worn=clampi(int(journal.data.get("hat",0)),0,200)
	Lang.select(journal.data.get("language","en"))
	english=Lang.index!=1
	super._ready()
	if not (sim or xr): return
	cam = rig.get_child(0)
	tracking66.settings(journal)
	for side in [-1,1]:
		for z in [0.,-8.1]:
			rail_motion.add_box(Vector3(.49*side,1.04,z),Vector3(.063,.075,6))
	if sim: cam.rotation.x = -.06
	cam.add_child(hud)
	add_child(wrist)
	if xr:
		var iface=XRServer.find_interface("OpenXR")
		if iface.has_signal("session_visible") and (iface.has_signal("session_focussed") or iface.has_signal("session_focused")): iface.connect("session_visible",xr_suspend)
		if iface.has_signal("session_focussed"): iface.connect("session_focussed",xr_resume)
		elif iface.has_signal("session_focused"): iface.connect("session_focused",xr_resume)
		else: xr_focused=true
		print("STATION59 XR initialized ",ProjectSettings.get_setting("application/config/version"))
		if OS.has_feature("android"): print("BBU111_XR")
	add_child(voice)
	voice.room = room
	room.access.bind()
	apply_volume()
	add_child(crew)
	crew.ink = island
	crew.voice = voice
	gloves(clampi(int(journal.data.get("gloves",0)),0,7))
	sync_outfit()
	room.identity_path=journal.path
	room.quiet=setting("private_play")
	room.event.connect(network_event)
	room.voice.connect(crew.receive)
	room.mutes.connect(voice.sync_mutes)
	env = island.get_child(0).environment
	var view=get_viewport()
	if view.positional_shadow_atlas_size>1024: view.positional_shadow_atlas_size=1024
	env.sky.sky_material.sky_top_color = Color("101127")
	env.sky.sky_material.sky_horizon_color = Color("bd6555")
	env.sky.sky_material.ground_horizon_color = Color("bd6555")
	env.sky.sky_material.ground_bottom_color = Color("161333")
	var fresh_prologue:=not (has_badge or journal.has("level0"))
	guided_pad=journal.data.get("guided_pad",fresh_prologue)==true
	if has_badge: journal.mark("level0")
	if has_badge or journal.has("level0"):
		enter(-1)
		if journal.data.get("course_active28",false)==true and coach.progress(self)<7:
			coach.open(self,true)
	equip(int(journal.data.get("equipped",0)))
	redraw()

func reload30():
	deep52.restore_settings(self)
	journal.rotate()
	kit=Kit.loadout(journal.data)
	draft=journal.data.draft if journal.data.get("draft") is String and Atlas.valid_edit(journal.data.draft) else "N"
	worn=clampi(int(journal.data.get("hat",0)),0,200)
	guided_pad=journal.data.get("guided_pad",false)==true
	enter(-1)
	equip(int(journal.data.get("equipped",0)))
	sync_outfit()
	go("saves30")

func apply_volume():
	AudioServer.set_bus_volume_db(0,-12. if setting("low_sound") else 0.)

func equip(id: int):
	if cuff: cuff.free()
	if id<0 or id>=Relics.COLLECTION.size() or journal.stars()<Relics.COLLECTION[id][2]: id=0
	cuff = Relics.make(island,hands[0],id)
	cuff.position=Vector3(0,.073,.065)
	cuff.scale=Vector3.ONE*.066

var cabinet64:Node3D
func arcade(id: int,seed_value:=-1):
	game_id = id
	mini = Arcade.new(id,randi() if seed_value<0 else seed_value)
	go("round")
	var library=preload("res://scripts/props64.gd")
	cabinet64=library.show_piece(rig,library.ARCADE[id],Vector3(0,1.24,-.911),.321)
	if not circles:
		for i in 2:
			var pad := island.shape(rig,Vector3((i*2-1)*.31,1.08,-.42),Vector3(.32,.08,.32),Island.BRASS,"pole")
			circles.append(pad)
	pads_down.fill(false)

func strike(side: int):
	if panel!="round" or mini.closed: return
	var ok: bool = mini.tap(side)
	sound.ring(1+side if ok else 4,rig.position)
	if xr and not setting("quiet_effects"): input_hand(side).trigger_haptic_pulse("haptic",0,.25,.06,0)

func round_tick(dt: float, palms: Array, tracked: Array):
	mini.tick(dt)
	for i in 2:
		var pad: Node3D = circles[i]
		pad.position.y = 1.08-offset
		# Sixteen existing trials retain their scoring and cup seeds.
		pad.position.x=(2*i-1)*.31
		pad.position.z=-.42
		if not tournament and not setting("quiet_effects"):
			if game_id==4: pad.position.y+=.045*mini.b
			if game_id==6: pad.position.z+=.02*(4-(mini.a if i==0 else mini.b))
			if game_id==13: pad.position.y+=.04*(mini.credit-2) if i==0 else .04*(mini.cost-2)
			match game_id:
				7,8: pad.position.y+=.135*sin(mini.age*2+i*PI)
				9,10: pad.position.z+=.105*cos(mini.age*1.6+i*PI)
				3,11: pad.position.y+=.16*(1-i*2)*cos(mini.age)
				5,14: pad.position.x+=.084*sin(mini.age*1.9)
		var distance := 5.0
		for k in 2:
			if tracked[k]: distance = minf(distance,palms[k].distance_to(pad.position+Vector3.UP*offset))
		if distance<.17 and not pads_down[i]:
			pads_down[i]=true
			strike(i)
		elif distance>.23: pads_down[i]=false
		circles[i].material_override = island.paint(Island.CORAL if mini.pulse==i else (Island.MINT if pads_down[i] else Island.BRASS))
	if mini.closed:
		if mini.victory:
			last_result=journal.complete(1,"arcade"+str(game_id),mini.age,mini.missed==0,false)
			sound.ring(3,rig.position)
		if tournament:
			room.send(["cup",tournament,mini(mini.hits,mini.target),int(mini.victory)])
			go("standings")
		else: go("score")

func release_hands():
	super.release_hands()
	if rail_motion: rail_motion.reset()
	if city: city.stride=Vector3.ZERO
	if crew: crew.hide_body()
	if is_instance_valid(world): world.motion.reset()
	if hunt and city and is_instance_valid(hunt.shell): hunt.shell.motion.reset()

func show_contacts(m,tracked:Array):
	if not xr: return
	for i in 2:
		if not tracked[i] or not m.ready[i]: continue
		if m.normals[i]!=Vector3.ZERO:
			hands[i].global_position=m.display[i]
		else:
			var raw:Vector3=input_hand(i).position+Vector3.UP*offset
			hands[i].position=m.reach(raw,head_point())-Vector3.UP*offset
		if m.impact[i]>0. and not gentle_haptics:
			input_hand(i).trigger_haptic_pulse("haptic",0.,m.impact[i],.035,0.)

func head_point()->Vector3:
	return cam.position+Vector3.UP*offset if xr else Vector3(0,1.58,0)

func ground_axis(dt:float,axis:Vector2,palms:Array,tracked:Array)->Vector2:
	var m=(hunt.shell if city else world).motion
	if axis.length()>.2 or (zone<=45 and not city and hunt.frozen) or (zone==49 and hunt.climb>=0):
		m.reset()
		return axis
	var d:Vector3=rig.basis.inverse()*m.sample(palms,tracked,dt,head_point(),rig.basis,hunt.pos,0.)
	return (Vector2(d.x,-d.z)/maxf(.001,dt*3.)).limit_length()

func go(menu: String, at := 0):
	if instrument and menu!="": instrument.hunter.update(0,0,false)
	guide65.reset()
	if is_instance_valid(cabinet64):
		cabinet64.free()
		cabinet64=null
	if panel=="voyage52" and menu!="voyage52": deep52.close(self)
	if panel=="relay52": relay52.close_map()
	if panel=="choice52": deep52.locker.close()
	if menu!="":
		wrist.suspend()
		shade_motion(false)
	if menu in ["dummy29","exhibit29"]: lab29.start(self,menu=="exhibit29")
	else: lab29.close()
	if menu=="manual": lessons=coach.cards(self)
	if menu in ["court","round","key"]: coach.reset()
	if zone==-1 and world: world.visible=menu not in ["dummy29","exhibit29","shop","try_on","checkout","sets","replace"]
	if menu not in ["shop","try_on","checkout","sets","replace"]: shop.close()
	if menu not in ["caps","dye","mirror","gloves"]: shop.return_shop=false
	flash_time = 0.0
	if panel=="mirror" and gallery: gallery.close()
	if zone==-1 and world and world.friend: world.friend.visible=menu not in ["court","mirror"]
	if court and menu!="court":
		court.root.free()
		court=null
	if hunt: hunt.palms=[null,null]
	if hunt and zone in range(54,57): hunt.running=false
	pad_pressed=[true,true]
	panel = menu
	if street:
		street.night.screen.hide()
		if menu!="": street.board.gear.hide_gear()
		if menu=="phone": street.night.page=-1
	hud.show()
	if is_instance_valid(preview): preview.free()
	preview=null
	for p in circles: p.visible = menu=="round"
	cursor = at
	release_hands()
	if walk:
		walk.release()
		if walk.replay: walk.replay.clear_history()
	if xr and menu=="break":
		left_safe=false
		right_safe=false
	if city and menu!="":
		if phone:
			phone.hold=0.
			phone.lens.hide()
		world.strand.hold=0.
		world.tour.hold=0.
		city.speed=0
		sound.motor.stop()
	if zone==-1 and world: world.motion.reset()
	redraw()

func notice(pl: String, en: String):
	flash = (Lang.word(en) if Lang.words.has(en.strip_edges()) else en) if english else pl
	flash_time = 2.8

var signal_memory:={"seen":{},"wait":0.}
var phone

var device=preload("res://scripts/handset_input.gd").new()

func toggle_handset():
	if street and not hunt and panel in ["","handset","phone"]:
		go("phone" if panel=="" else "")
const Grip136=preload("res://scripts/grip136.gd")
var instrument
func grip_context():
	if instrument: return instrument.tool_index()
	if waves.v.train: return 4 if waves.v.train.phase==2 else 3
	if zone==0: return 1
	if panel in ["phone","handset"]: return 11
	if city and not hunt:
		if not city.foot: return 8
		if street and street.near: return 9
	if walk: return 10 if walk.cargo_hand>=0 else 0
	return -1
var route120=0
func start_signal(k):
	var rules=preload("res://scripts/signal120.gd")
	if zone!=-1 or room.active or room.guest or waves.net.online or not rules.available(journal,k): return
	enter(k)
	if k==0 or zone!=k or not walk: return
	instrument=rules.new()
	instrument.mount(self,k)
	redraw()

var overture
func open_echo(k,n=-1,index=0):
	var rules=preload("res://scripts/encounters107.gd")
	if k not in range(6) or room.active or waves.net.online or room.guest: return
	enter(rules.ROUTES[k])
	if not walk or zone!=rules.ROUTES[k]: return
	overture=rules.new()
	overture.mount(self,k,n,index)

var skies145={}
func cover145(city_view:bool):
	if not skies145.has(city_view):
		skies145[city_view]=load("res://assets/harbor65.png" if city_view else "res://assets/dusk65.png")
	return skies145[city_view]

func enter(id: int, custom := "", resume_run:=false):
	# A postcard uses channel 37 on the wire, but enters via level 1.
	if id< -1 or id>56 or id in [37,46,47,48]: return
	if room.access.category=="CHILD": return
	if xr and hud: hud.edge_shade(false)
	blink_ready=false
	if id>=49 and (room.active or (id==49 and not journal.has("lock6"))): return
	if id>=30 and id<=36 and not journal.has("lock"+str(id-30)): return
	instrument=null
	route120=0
	overture=null
	waves.reset(self)
	deep52.close(self)
	relay52.reset()
	wrist.reset()
	if street:
		if street.harbor.dirty and not journal.failed: journal.save()
		street.night.screen.free()
	if phone:
		phone.lens.free()
		phone=null
	if gallery:
		gallery.close()
		gallery=null
	if city and hunt: hunt.shell.free()
	street=null
	ritual=null
	if world: world.free()
	world = null
	if dash: dash.free()
	dash = null
	city = null
	hunt=null
	walk = null
	coach.reset()
	guide65.reset()
	zone = id
	cinema_hold=0
	sound.ambience(-1 if id<=0 or id>=38 else (6 if id==36 else Atlas.world(id)))
	contract_pending=0
	island.visible = id==0
	hint.visible = id==0
	status.visible = id==0
	rig.position = Vector3.UP*offset
	rig.rotation.y = 0
	paused = false
	env.fog_enabled = id!=0
	var region:=Atlas.world(id) if id>0 and id<36 else -1
	env.fog_light_color = Color(Lanterns.MIST[region] if region>=0 else "383451")
	var dusk:=Color(Lanterns.MIST[region]).lightened(.085) if region>=0 else Color("385070" if id==36 else "784555")
	env.sky.sky_material.sky_horizon_color=dusk
	env.sky.sky_material.ground_horizon_color=dusk
	env.fog_density = .022
	env.ambient_light_color=Color(["a5cfef","99c9dc","edb8d7","c7c1ff","ddafda","ffcfb0"][region] if region>=0 else "c3d6fd")
	env.ambient_light_energy = .51 if id==0 else (.39 if id==-1 else .36)
	env.sky.sky_material.sky_curve=.29
	env.sky.sky_material.ground_curve=.35
	env.sky.sky_material.sun_angle_max=8.0
	env.sky.sky_material.sky_top_color=Color(Lanterns.HIGH[region] if region>=0 else "070d22")
	env.fog_sky_affect=.19 if id==36 else .36
	env.sky.sky_material.sky_cover=cover145(id==36)
	env.sky.sky_material.sky_cover_modulate=Color.WHITE
	island.get_child(1).light_color=Color("fbd7ae" if id in [0,-1] else "b9dafe")
	island.get_child(1).light_energy = .97 if id==0 else .65
	if id==0:
		restart()
		go("")
		return
	world = Works.new()
	world.ink = island
	world.cast_shadows=setting("dynamic_shadows")
	add_child(world)
	if id==-1:
		# Furnish flushes the hall, cabinets and trophies in one static batch per finish.
		world.hub(journal.data.home,int(english),journal,true)
		gallery=preload("res://scripts/gallery.gd").new()
		gallery.build(world,journal,true)
		deep52.locker.refresh(self)
		gloves(clampi(int(journal.data.get("gloves",0)),0,7))
		world.furnish(int(journal.data.get("shelter",0)),journal.total("vault"))
		if journal.data.has("last_train") or journal.total("relay111_"):
			var memorial=Label3D.new()
			world.add_child(memorial)
			memorial.position=Vector3(1.7,2.4,-3.6)
			memorial.rotation.y=-.36
			memorial.pixel_size=.0038
			memorial.modulate=Color("ffe2af")
			memorial.text="59   /   "+("MIRA" if int(journal.data.get("last_train",0)) else "—")+"   ◆  "+str(journal.total("relay111_"))+"/12"
		if journal.data.has("signal120"):
			var rx=Label3D.new()
			world.add_child(rx)
			rx.position=Vector3(-1.62,2.1,-3.6)
			rx.rotation.y=.3
			rx.pixel_size=.003
			var dial=int(journal.data.signal120)
			rx.text="59  •  %02d    "%(dial/2)+("←  ◈" if dial%2==0 else "◈  →")
		if journal.has("bike"): add_bike()
		go("top")
		return
	if id==53:
		hunt=Undertow.new()
		hunt.training=training22
		training22=false
		hunt.begin(self,undertow_site,randi())
		go("")
		return
	if id in range(54,57):
		hunt=preload("res://scripts/throws.gd").new()
		hunt.setup(world,self)
		go("")
		return
	if id in range(49,53):
		hunt=preload("res://scripts/quay.gd").new() if id==49 else preload("res://scripts/episodes.gd").new()
		hunt.setup(world,self)
		env.fog_density=.014
		rig.position=hunt.pos+Vector3.UP*offset
		go("")
		return
	if id in range(39,46):
		room.arena=[]
		hunt=preload("res://scripts/playground.gd").new()
		hunt.setup(world,id,room.guest!=0,journal)
		go("")
		return
	if id==38:
		hunt=preload("res://scripts/blackout.gd").new()
		room.blackout=[]
		hunt.build(world,room.guest!=0)
		env.fog_light_color=Color("192936")
		env.fog_density=.039
		go("")
		return
	if id==36:
		city = Tide.new()
		city.kit=kit.duplicate()
		city.online = room.guest!=0
		city.mode = 0 if city.online else 2
		world.city(not city.online)
		world.water.material_override.set_shader_parameter("drift",0. if setting("quiet_effects") else 1.)
		world.horizon=preload("res://scripts/horizon.gd").new()
		world.horizon.build(world,null,sound)
		world.cruiser=crew.vehicle(world,false,1)
		world.siren=island.shape(world.cruiser,Vector3(0,1.34,0),Vector3(1.2,.26,.4),Island.CORAL)
		world.cruiser.hide()
		if not city.online:
			city.restore(journal.data.get("garage",[]))
			city.response92=clampi(int(journal.data.get("preset92",0)),0,2)
			street=preload("res://scripts/street.gd").new()
			street.build(world,self)
		dash = Node3D.new()
		rig.add_child(dash)
		world.port_view.dashboard(dash)
		world.strand=preload("res://scripts/strand.gd").new()
		world.strand.build(world,journal)
		world.tour=preload("res://scripts/frequency.gd").new()
		world.tour.build(world,journal)
		phone=preload("res://scripts/pocket.gd").new()
		phone.build(world,journal,cam)
		if journal.has("lighthouse"): world.port_view.radio_step=4
		cabin35=Node3D.new()
		dash.add_child(cabin35)
		console65.build(cabin35,island)
		go("contract" if city.online else "")
		return
	current_id = "level"+str(id) if custom.is_empty() else "card"+post
	walk = Walk.new(Atlas.PATHS[id][2] if custom.is_empty() else custom,Atlas.PATHS[id][3],id,not custom.is_empty())
	walk.kit=kit.duplicate()
	walk.scene_lock.boosted=6 in kit
	if custom.is_empty(): walk.basin=preload("res://scripts/basin.gd").new(walk)
	world.trail(walk,Atlas.world(id))
	world.horizon=preload("res://scripts/horizon.gd").new()
	world.horizon.build(world,walk,sound)
	if custom.is_empty():
		var b=journal.data.get("checkpoint")
		var resuming:bool=resume_run and not room.guest and Bookmark.valid(b,id)
		init_trail(id,resuming)
		if not room.active:
			ritual=preload("res://scripts/ritual.gd").new()
			ritual.build(world,walk,journal)
		world.compass=Lanterns.new()
		world.compass.build(world,walk,journal.data.seed,setting("quiet_effects"),journal.has("light"+str(id)))
		if resuming and Bookmark.restore(b,walk,world.compass):
			rig.position=walk.pos+Vector3.UP*offset
			var heading:Vector3=walk.target()-walk.pos
			rig.rotation.y=atan2(-heading.x,-heading.z)-cam.rotation.y
			if walk.mode==3: case_model.position=walk.last_safe+Vector3.UP*1.1
	if 4 in kit: world.lantern.omni_range=9
	if 18 in kit: world.token.scale*=1.34
	if 11 in kit: world.egg.get_child(0).material_override=island.paint(Island.MINT)
	go("")
	if walk.resumed: notice("Punkt zapisu • bez rekordu","Checkpoint • unranked")

func discover(i:int):
	if journal.mark(Reels.key(i)):
		sound.ring(i%6,rig.position)
		notice(Reels.LINES[i][0],Reels.LINES[i][1])

func begin_gate(id: int):
	next_door = id
	if room.guest and room.ticket.has(id):
		journal.mark("lock"+str(id))
		enter(30+id)
	elif room.guest:
		go("wait")
		room.send(["ask",id])
	elif journal.has("lock"+str(id)):
		enter(30+id)
	else:
		puzzle.setup(id,journal.data.seed)
		go("key")

func opened():
	if room.guest: room.ticket[puzzle.index]=true
	journal.mark("lock"+str(puzzle.index))
	sound.ring(3,rig.position)
	enter(30+puzzle.index)

var invite_people:=[]
var chord_held:=false
var invite_guard:=false

func invite_keys(x:bool,a:bool,b:bool)->bool:
	if invite_guard:
		invite_guard=x or a or b
		return true
	if not room.can_answer() or not x:
		chord_held=false
		return false
	if chord_held and a!=b:
		room.answer_level(a)
		invite_guard=true
		chord_held=false
		hud_delay=0
	elif not a and not b: chord_held=true
	return true

func network_event(p: Array):
	match p[0]:
		"ring_level":
			chord_held=false
			if not blocked and not (xr and checkin.locked): sound.ring(2,rig.position)
		"offer_sent":
			notice("Zaproszono #%d • %d/3"%[p[1],p[2]],Lang.word("Invited #%d • %d/3")%[p[1],p[2]])
		"offer_error":
			room.awaiting=0
			var why:Array={
				"limit":["Limit 3 prób dla tej osoby","Limit of 3 attempts for this player"],
				"busy":["Zaproszenie już czeka","Invitation pending"],
				"locked":["Najpierw osobista zagadka","Personal puzzle required first"],
				"expired":["Zaproszenie wygasło","Invitation expired"]}.get(p[1],["Osoba niedostępna","Player unavailable"])
			notice(why[0],why[1])
		"offer_result":
			var state:Array={"accepted":["Dołącza","Joining"],"declined":["Odmowa","Declined"],"timeout":["Minęło 10 s","Timed out"]}.get(p[2],["Anulowano","Cancelled"])
			var info:=" #%d • %d/3"%[p[3],p[4]]
			notice(state[0]+info,Lang.word(state[1])+info)
		"join_level":
			if room.quiet or not room.awaiting or int(p[1])!=room.awaiting: return
			room.awaiting=0
			var where:=int(p[2])
			if where< -1 or where>43: return
			if 30<=where and where<=36 and not room.ticket.has(where-30): return
			if where==37 and (not p[3] is String or Atlas.from_card(p[3])==""): return
			if tournament:
				room.send(["cup",-1])
				tournament=0
			input=""
			if where==37:
				post=p[3]
				enter(1,Atlas.from_card(post))
			elif zone!=where or (walk and current_id.begins_with("card")) or panel=="win": enter(where)
			elif city and not city.mode: go("contract")
			else: go("")
			notice("Dołączono do wspólnej gry","Joined the level")
		"registered":
			cup_seen=false
			tournament=int(p[1])
			go("lobby")
		"running": notice("Runda już trwa","Round in progress")
		"puzzle":
			if panel!="wait" or int(p[1])!=next_door: return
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
		"port":
			if not city or not room.guest: return
			var cargo_before: int = city.load_mask
			var prev_loss:int=city.loss
			var prev_job:int=city.job
			city.account(p)
			if prev_loss<city.loss and prev_job: city_message("lost")
			city.mode=int(p[1])
			city.load_mask=int(p[2])
			city.unavailable=int(p[3])
			city.banked=int(p[4])
			city.coins=int(p[5])
			if panel=="contract" and contract_pending==city.mode:
				contract_pending=0
				go("")
			if city.contracts>=0 and int(p[6])>city.contracts:
				reward_port(int(p[7]))
				journal.mark("port%d-%d"%[city.mode,int(p[7])])
				sound.ring(3,rig.position)
				notice("Zlecenie ukończone!","Contract complete!")
			elif city.load_mask>cargo_before: sound.ring(1,rig.position)
			elif city.load_mask<cargo_before and city.mode==1: notice("Ładunek w garażu","Crate banked")
			city.contracts=int(p[6])
		"home":
			if city:
				city.home()
				rig.position=Vector3.UP*offset
				go("")
		"funds","brake","walk": city_message(p[0])
		"busy":
			contract_pending=0
			notice("Wróć pustym autem do garażu","Return to the garage empty")
		"seat":
			match int(p[1]):
				-1: notice("Podejdźcie bliżej • do 4 m","Move closer • within 4 m")
				-2: notice("Zaproszenie wysłane","Passenger invited")
				_: go("")
		"safety_error":
			receipt_due=0
			notice(Txt.t(17),Txt.t(17))
		"blocked":
			receipt_due=0
			notice(Txt.t(18),Txt.t(18))
		"reported":
			receipt_due=0
			notice("Zgłoszono i wyciszono","Reported and muted")
		"moderated": notice("Blokada głosu #"+str(p[1])+" "+on_off(p[2]),Lang.word("Voice restriction #")+str(p[1])+" "+on_off(p[2]))
		"reports":
			var info:=""
			for item in p[1].slice(0,5): info+=" #%d ×%d%s"%[int(item[0]),int(item[1])," M" if item[2] else ""]
			notice("Zgłoszenia"+info,Lang.word("Reports")+info)
		"lit": notice("Latarnia chroni ekipę","Beacon shields the team")
		"welcome":
			room.send(["look",shop.saved])
			if room.quiet: room.send(["quiet",true])
			for id in room.ticket: journal.mark("lock"+str(id))
			if zone>=30: enter(-1)
			go("network")
			if room.saved: notice("Połączono • profil "+str(room.profile),Lang.word("Connected • profile ")+str(room.profile))
			else: notice("Nie zapisano profilu urządzenia","Unable to save device profile")
		"offline":
			if tournament:
				tournament=0
				go("top")
			if city or hunt: enter(-1)
			voice.listen(false)
			voice.muted.clear()
			if panel in ["key","wait","admin","mute","kick","gag","report","ride","follow","contract","invite"]: go("network")
			notice("Rozłączono • "+str(p[1]),Lang.word("Disconnected • ")+str(p[1]))
		"role":
			go("admin" if room.admin else "network")
			if not room.admin: notice("Brak uprawnień","No access")
		"concert":
			if zone==-1: journal.mark("choir")
			notice("Wspólny koncert!","Group concert!")
			sound.ring(3,rig.position)
		"wrong": notice("Inna nuta","Another note")

const COMFORT_KEYS:=["wide_turn","gentle_drive","quiet_effects","dynamic_shadows","slow_walk","blink_step","low_sound","short_reach","shade_edges","wrist_map"]
func setting(key:String)->bool:
	if key=="quiet_effects" and room.access.gentle(): return true
	var v=journal.data.get(key,null)
	if v is bool: return v
	return key=="wrist_map" or (key=="dynamic_shadows" and not xr)

func snap_angle()->float:
	return PI/4 if setting("wide_turn") else PI/6

func world_title138(i):
	var names=Atlas.WORLD[i]
	if Lang.index>=2: return waves.Cues.TEXT[names[1]][Lang.index-2]
	return names[int(english)]

func apply_language(idx:int):
	cached_labels.clear()
	Lang.select(Lang.CODES[idx])
	english=Lang.index!=1
	journal.data.language=Lang.CODES[Lang.index]
	journal.save()
	flash_time=0.
	if world and zone==-1: world.station.localize(int(english))
	update_text()
	hud_delay=0.

func switch_language():
	apply_language((Lang.index+1)%Lang.CODES.size())

func network_choices()->Array:
	if not room.access.social(): return [line("Brak dostępu do ekipy • graj solo","Crew unavailable • play solo")]
	var choices:=[line("Dołącz do pokoju","Join room"),line("Wróć","Back")]
	if room.endpoint!="": choices.append(line("Połącz ponownie","Reconnect"))
	if room.status=="4004": choices.append(line("Nowy profil urządzenia","New device profile"))
	choices.append(line("Pokój przez USB","Room over USB"))
	return choices

const Undertow=preload("res://scripts/undertow.gd")
var lab29=preload("res://scripts/menagerie.gd").new()
const Designs=preload("res://scripts/monster_lab.gd")
var training22:=false
var undertow_site:=0
const Run22=preload("res://scripts/last_run.gd")
const Copy22=preload("res://scripts/wire_text.gd")
const GROUPS:=[[20,0,1,5,8,36,37,38,39,43,44,45,50,51],[9,14,3,23,24,25,26,27,28,29,30,31,40,41,42,46],[2],[4,11,21,22,10,15,47],[12,19,13],[16,6,7,17,18,48,49]]
const GROUP_TITLES:=[0,9,2,4,12,16]
var group:=0
var gallery
const Arena=preload("res://scripts/arena.gd")
var court
var sport:=0
func court_tick(dt:float,palms:Array,grips:Array,tracked:Array):
	court.root.position.y=-offset
	var change:int=court.step(dt,palms,grips,tracked)
	if change!=0:
		sound.ring(3 if change>0 else 4,rig.position)
		for i in 2:
			if xr and tracked[i] and not setting("quiet_effects"): input_hand(i).trigger_haptic_pulse("haptic",0,.17,.05,0)
	if court.finished:
		var won:bool=court.hits==5
		if won: last_result=journal.complete(1,"motion"+str(sport),court.age,court.misses==0,false)
		go("motion",sport)
		if won: notice("Wygrana","Success")
		else: notice("Spróbuj ponownie","Try again")
var glove_id:=0
var cached_labels:=[]
func destination(id:int)->String:
	if cached_labels.is_empty(): cached_labels=[line("Wyprawy","Expeditions"),line("Tropy • 7","Rumours • 7"),line("Ekipa i głos","Crew & voice"),line("Orkiestra chmur","Cloud orchestra"),line("Mój schron","My shelter"),line("Pocztówki z jutra","Tomorrow's postcards"),line("Kalibracja","Calibrate"),line("Język","Language")+" • "+Lang.NAMES[Lang.index],line("Rozejrzyj się","Look around"),line("Salon • 16 prób","Arcade • 16 trials"),line("Pamiątki na dłoń","Wrist collection"),line("Garderoba","Wardrobe"),line("Dziennik","Journal"),line("Finał","Finale"),line("Puchar stacji","Station cup"),line("Ekwipunek","Equipment"),line("Komfort","Comfort"),line("Jak grać","How to play"),line("Stan gry","Game status"),line("Fonoteka • 40","Tape library • 40")]
	if id<20: return cached_labels[id]
	match id:
		51: return "Nightwire   •   80"
		50: return "Deep Signal   •   52"
		49: return line("Zapisy gry","Game saves")
		48: return coach.t(1)
		47: return shop.t(8)
		20: return line("Wznów trasę","Resume trail")
		21: return line("Lustro","Mirror")
		22: return line("Rękawice","Gloves")
		24: return line("Podstacja 13","Substation 13")
		25: return line("Chowany","Hide and seek")
		26: return line("Infekcja","Infection")
		27: return line("Kontrola stref","Zone control")
		28: return line("Wspólna budowa","Build together")
		30,31: return Txt.t(56+id-30)
		35: return Txt.t(32)
		36,37,38: return Txt.t(41+id-36)
		39: return lab29.t(8)
		43: return "Undertow   /   10"
		44: return Run22.chapter(journal)
		45: return Copy22.t("clue")
		46: return Copy22.t("guardian")
		40,41,42: return Txt.t(109+id-40)
		29: return line("Piłka portowa","Harbour ball")
	return line("Arena ruchu","Motion arena")

func glove_unlocked(i:int)->bool:
	if i==0: return true
	if i==7: return journal.total("aurora")>0
	return journal.has("boss"+str(i*5-1))

func gloves(i:int):
	glove_id=i if glove_unlocked(i) else 0
	for palm in hands:
		for j in 5: palm.get_child(j).material_override=island.paint(preload("res://scripts/gallery.gd").DYES[glove_id] if glove_id else Island.DARK)
		palm.get_child(6).material_override=island.paint(preload("res://scripts/gallery.gd").DYES[glove_id] if glove_id else Island.TEAL)

func menu_list() -> Array:
	match panel:
		"deep52","choice52": return deep52.rows(self)
		"relay52": return relay52.rows(self)
		"voyage52": return []
		"saves30": return vault30.options(self).values()
		"practice","drill": return [coach.t(0)]
		"academy": return coach.rows(self)
		"manual": return lessons.map(func(row): return row[0])
		"shop","try_on","checkout","sets","replace": return shop.choices(panel)
		"run22": return ["♫   1","♫   2","♫   3"] if Run22.progress(journal)==0 else [Run22.chapter(journal)]
		"board22": return ["Undertow   %d / 10"%journal.total("dive"),Run22.chapter(journal)]+(["Nightwire   %d / 45"%wire_count()] if journal.has("lock6") else [])
		"undertow":
			var sites:=[]
			for i in 10: sites.append(("✓  " if journal.has("dive"+str(i)) else "")+Undertow.SITES[i])
			return sites
		"life34","house34","bay34","atlas34","choice34": return street.life.rows(self,panel)
		"routes35": return street.drive.rows(journal)
		"cases33": return street.board.options(self)
		"district": return street.watch.options(self)
		"languages": return Lang.NAMES
		"top": return GROUP_TITLES.map(destination)
		"course": return hunt.course.rows(journal)
		"creature": return Designs.rows(journal,false)+[lab29.t(0)+"   %d/3"%(lab29.crest(journal)+1),lab29.t(1),lab29.t(2),lab29.t(3)]
		"dummy29": return [lab29.t(4),lab29.t(5)]
		"exhibit29": return [lab29.t(5)]
		"section": return GROUPS[group].map(destination)
		"motion": return Arena.NAMES.map(func(row): return Lang.word(row[int(english)]))
		"mirror": return [line("Garderoba","Wardrobe")]
		"gloves":
			var names:=[line("Zdejmij","Remove")]
			for i in 6: names.append(world_title138(i))
			names.append("Aurora")
			return names
		"tapes":
			var names:=[]
			for i in Reels.LINES.size():
				var title:String=Lang.word(Reels.title(i,int(english)))
				if i>=30 and i<=35 and not journal.has("lock"+str(i-30)): title=Lang.word(Locks.RUMORS[i-30][int(english)])
				names.append(("★ " if journal.has(Reels.key(i)) else "")+title)
			return names
		"guide": return checkin.GUIDE.map(func(row): return Lang.word(row[int(english)]))+[coach.t(1)]+([coach.t(28)] if coach.current_trial(self) else [])
		"stats": return [line("Wydajność","Performance"),line("Śledzenie","Tracking"),line("Połączenie","Connection"),line("Wyzeruj pomiar","Reset counters"),line("Wróć","Back"),"P95 / P99","72 Hz / 90 Hz","JSON  ↓",tracking66.text(tracking66.CAPTION)+"  "+on_off(tracking66.body_enabled and tracking66.allowed),tracking66.text(tracking66.HANDS)+"  "+on_off(tracking66.hands_enabled)]
		"comfort": return [line("Obrót","Turn")+(" 45°" if setting("wide_turn") else " 30°"),line("Spokojna jazda","Gentle driving")+" "+on_off(setting("gentle_drive")),line("Łagodne efekty","Gentle effects")+" "+on_off(setting("quiet_effects")),line("Cienie lampy","Lamp shadows")+" "+on_off(setting("dynamic_shadows"))]+[20,21,22,24,25].map(func(i): return Txt.t(i)+" "+on_off(setting(COMFORT_KEYS[[20,21,22,24,25].find(i)+4])))+[wrist.NAME.split("|")[Lang.index]+" "+on_off(setting("wrist_map")),line("Wróć","Back")]
		"caps": return [line("Zdejmij","Remove")]+Wardrobe.MODELS.map(func(row): return Lang.word(row[int(english)]))
		"dye":
			var choices:=[]
			for i in 20: choices.append(Lang.word(Wardrobe.MODELS[cap_type][int(english)])+"  %02d"%(i+1))
			return choices
		"log": return [line("Poziom","Level"),line("Dzisiaj","Daily"),line("Ten tydzień","Weekly"),line("Osiągnięcia","Achievements"),line("Rzadkie znaleziska","Rare finds"),line("Kolekcja wypraw","Expedition collection"),line("Wróć","Back")]
		"finale": return [line("Cisza","Silence"),line("Drugi głos","Second voice"),line("Ostatni prom","The last ferry")]
		"broadcast": return [line("Powrót na stację","Back to station")]
		"relics": return Relics.COLLECTION.map(func(row): return Lang.word(row[int(english)]))
		"handset": return street.night.rows(self)
		"phone": return [line("Aparat widm","Ghost camera")+"  %d/9"%phone.album,line("Patrol SOS","SOS patrol")+"  %d"%phone.clears,line("Znajdź pojazd","Find vehicle") if city.foot else line("Garaż","Garage"),line("Zakończ próbę","Stop activity")]+(street.night.rows(self) if street else [])
		"tour":
			var rows:=[line("Sieć latarni","Beacon network")+"  %d/9"%world.tour.count]
			for entry in world.tour.CUPS: rows.append(Lang.word(entry[int(english)]))
			rows.append(line("Zakończ próbę","Stop activity"))
			rows.append(Copy22.t("series")+"   "+journal.best("series22"))
			return rows
		"garage": return Tide.FLEET.slice(0,8 if city and city.online else Tide.FLEET.size()).map(func(row): return Lang.word(row[int(english)]))
		"tune": return Tide.MODS.map(func(row): return Lang.word(row[int(english)]))
		"mission": return Tide.JOBS.map(func(row): return Lang.word(row[int(english)]))
		"contract": return [line("Kooperacja","Co-op"),line("Swobodna gra","Free roam")]
		"arcade","cup":
			return Arcade.CARDS.map(func(row): return Lang.word(row[int(english)]))
		"lobby","standings": return [line("Opuść turniej","Leave cup")]
		"score": return [line("Rewanż","Rematch"),line("Inna gra","Change game"),line("Baza","Base")]
		"world":
			var all := []
			for item in Atlas.WORLD: all.append(Lang.word(item[int(english)]))
			return all
		"level":
			var levels := []
			for k in 5: levels.append(Lang.word(Atlas.PATHS[next_door*5+k][int(english)]))
			return levels
		"rumors":
			var result := []
			for i in 7:
				result.append(Lang.word(Atlas.PATHS[30+i][int(english)]) if journal.has("lock"+str(i)) else (line("Odbitka z budki","Photo strip") if i==6 else world_title138(i)))
			return result
		"key": return ["1","2","3","4","5","6","7","8"]
		"home": return [line("Zmień światło","Change lighting"),line("Nakarm stworka","Feed companion"),line("Motocykl Zbynia","Zbyniu's bike"),line("Rozbuduj schron","Upgrade shelter")]
		"music": return ["DO","RE","MI","FA","SOL","LA"]
		"network":
			if not room.guest: return network_choices()
			return [line("Słuchaj","Listen")+"  "+on_off(voice.hear),line("Mikrofon","Microphone")+"  "+on_off(voice.live),line("Wycisz osobę","Mute player"),"BoyIsGamer",line("Rozłącz","Disconnect"),line("Dołącz do osoby","Follow a player"),line("Zgłoś i wycisz","Report and mute"),line("Zaproś na ten poziom","Invite to this level"),line("Bez głosu i zaproszeń","No voice or invites")+" "+on_off(room.quiet),Txt.t(10),Txt.t(11),Txt.t(12),Txt.t(13)+" "+on_off(room.personal)]
		"signals": return range(10).map(Txt.t)
		"reason": return [Txt.t(14),Txt.t(15),Txt.t(16)]
		"invite": return invite_people
		"reset_profile": return [line("Anuluj","Cancel"),line("Usuń dostęp do konta","Forget account access")]
		"admin": return [line("Olbrzym","Giant"),line("Niewidzialność","Invisible"),line("Szybkość ×2","Speed ×2"),line("Młotek • usuń","Hammer • kick"),line("Blokada głosu","Restrict voice"),line("Zgłoszenia","Reports")]
		"kick","mute","ride","follow","gag","report","hide","ban":
			var people := []
			for player in room.team:
				var pid := int(player[0])
				if pid!=room.guest and (panel!="ride" or int(player[1])==36): people.append(str(pid))
			return people
		"type":
			var items := []
			var chars := HOST_CHARS if prompt=="host" else DIGITS
			for c in chars: items.append(c)
			return items+["⌫","OK"]
		"kit": return Kit.GEAR.map(func(item): return Lang.word(item[int(english)]))
		"post": return [line("Nowa trasa","New trail"),line("Wpisz kod","Enter code"),line("Montażownia","Route editor")]
		"edit": return ["↑","→","←","↓",line("Cofnij","Undo"),line("Przejdź trasę","Playtest"),line("Pokaż kod","Share code"),line("Zacznij od nowa","Start over")]
		"win": return [line("Dalej","Next"),line("Powtórka","Retry"),line("Baza","Base")]
		"break": return [Copy22.t("retry") if journal.failed else line("Wznów","Resume"),line("Ekipa i głos","Crew & voice"),line("Kalibracja","Calibrate"),line("Baza","Base")]+([line("Pomoc w duecie","Duet assist")+"   "+on_off(guided_pad)] if zone==0 and xr else [])+([line("Zaproś / wsiądź","Invite / ride"),line("Opuść wspólne auto","End shared ride"),line("Zmień kontrakt","Change contract")] if city and room.guest else [])+([line("Garaż","Garage"),line("Warsztat","Upgrades"),line("Misje","Missions"),line("Wsiądź","Get in") if city.foot else line("Wysiądź","Get out"),line("Powrót bez ładunku","Recover at garage"),line("Rozbitkowie","Castaways")+"   %d/3   "%world.strand.step+on_off(world.strand.enabled),line("Radio i wyścigi","Radio and racing"),line("Telefon","Phone"),Txt.t(32)] if city and not hunt else [])+([Txt.t(82)] if street and not hunt else [])+([line("Fabuła • zlecenia • broń","Story • contracts • weapons"),street.life.Words.t("city"),street.drive.t(street.drive.TITLE)] if street and not hunt and not street.night.paired else [])+([Txt.t(74)] if city and hunt else [])+([Txt.t(60),Txt.t(61),Txt.t(62),Copy22.t("track")]+([] if hunt.trial else [hunt.course.t(0)]) if zone==42 and not room.guest else [])+([Txt.t(64)] if zone==49 else [])+([Txt.t(93)+"   "+on_off(ritual.enabled)+"   %d/35"%journal.total("rite")] if ritual and not ritual.done else [])+[line("Stan gry","Game status"),line("Jak grać","How to play"),line("Komfort","Comfort")]
	return []

func on_off(value: bool) -> String:
	return line("TAK","ON") if value else line("NIE","OFF")

func typing(kind: String):
	input = ""
	prompt = kind
	go("type")

func entry_limit()->int:
	return {"host":64,"card":19,"room":6,"pair":10}.get(prompt,64)

func submit_text():
	match prompt:
		"host":
			if input.length()<1: return
			host = input
			typing("room")
		"room":
			if input.length()!=6:
				notice("Wpisz 6 cyfr pokoju","Enter a six-digit room code")
				return
			var prefix := "ws://" if host=="127.0.0.1" else "wss://"
			room.join_room(prefix+host+":18559",input)
			input = ""
			go("network")
		"pair":
			if input.length()!=10:
				notice("Kod właściciela ma 10 cyfr","Enter a ten-digit owner code")
				return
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

func wire_count()->int:
	var count:=0
	for k in 45: count+=int(journal.has("wire"+str(k)))
	return count

func parent_menu():
	if panel in ["deep52","choice52","voyage52"]:
		deep52.back(self)
		return
	if panel=="relay52":
		go("")
		return
	if tournament:
		room.send(["cup",-1])
		tournament=0
		go("top")
		return
	input = ""
	match panel:
		"saves30":
			vault30.confirm=""
			group=5
			go("section",GROUPS[group].find(49))
		"run22": go("section",10)
		"board22": go("section",11)
		"undertow": go("section",9)
		"course": go("break",8)
		"dummy29","exhibit29": go("creature",11)
		"creature": go("section",8)
		"top","break": go("")
		"section": go("top",group)
		"drill":
			coach.exercise=null
			if coach.instant:
				coach.instant=false
				go("guide",11)
			else: go("manual",coach.page)
		"practice": coach.leave(self)
		"academy":
			if coach.from_guide: go("guide",10)
			else:
				group=5
				go("section",GROUPS[group].find(48))
		"manual": go("academy",coach.chapter)
		"shop":
			group=3
			go("section",GROUPS[group].find(47))
		"replace": go("sets",shop.save_index)
		"sets": go("shop",9)
		"try_on": go("shop",shop.ORDER.find(shop.slot))
		"checkout": go("try_on",shop.candidate)
		"caps","mirror","gloves":
			if shop.return_shop: go("shop",{"caps":6,"mirror":8,"gloves":7}[panel])
			else: go("top",3)
		"court": go("motion",sport)
		"motion": go("top",1)
		"languages": go("top",5)
		"edit": go("post",2)
		"dye": go("caps",cap_type+1)
		"level": go("world",next_door)
		"key","wait": go("rumors",next_door)
		"admin","mute","kick","follow","gag","report","invite","signals","hide","ban","reason": go("network")
		"handset": go("phone",street.night.page+4)
		"bay34","atlas34","house34": go("life34")
		"life34","choice34": go("")
		"routes35","cases33","district","phone","tour","ride","garage","tune","mission": go("break")
		"type": go("post" if prompt=="card" else "network")
		"contract":
			contract_pending=0
			if city.mode: go("break")
			else: enter(-1)
		"win": enter(-1)
		"round","score": go("arcade",game_id)
		"": go("top" if zone==-1 else "break")
		_: go("top" if zone==-1 else "break")

func select():
	var items := menu_list()
	if items.is_empty(): return
	cursor = posmod(cursor,items.size())
	var choice: String = items[cursor]
	match panel:
		"deep52","choice52": deep52.choose(self)
		"relay52": relay52.choose(self)
		"saves30": vault30.select(self)
		"run22":
			if Run22.progress(journal)==0: Run22.intro(self)
			elif journal.has("lock6") and not room.active and not room.guest:
				enter(36)
				street.night.page=13
				go("handset")
		"board22":
			if cursor==1: go("run22")
			elif cursor==0: go("undertow")
			elif journal.has("lock6") and not room.active and not room.guest:
				enter(36)
				street.night.page=12
				go("handset")
		"languages":
			apply_language(cursor)
			go("top",5)
		"top":
			group=cursor
			if group==2: go("network")
			else: go("section")
		"motion":
			sport=cursor
			court=Arena.new()
			court.build(rig,island,sport,offset)
			go("court")
		"practice":
			if coach.lesson==7: coach.leave(self)
		"academy":
			coach.chapter=cursor
			coach.choose(self)
		"manual":
			if coach.chapter in [4,5]:
				coach.instant=false
				coach.drill(self,cursor+(1 if coach.chapter==4 else 36))
			else: cursor=(cursor+1)%items.size()
		"drill":
			if coach.exercise.solved:
				if coach.exercise.leg<2: coach.drill(self,coach.exercise.id,coach.exercise.leg+1)
				else: parent_menu()
		"shop","try_on","checkout","sets","replace": shop.select(self)
		"mirror": go("shop") if shop.return_shop else go("caps")
		"gloves":
			if glove_unlocked(cursor):
				var before=journal.snapshot()
				journal.data.gloves=cursor
				if not journal.commit(before): return
				gloves(cursor)
				sync_outfit()
				sound.ring(3,rig.position)
		"course": hunt.course.select(self,cursor)
		"dummy29": go("dummy29") if cursor==0 else parent_menu()
		"exhibit29": parent_menu()
		"creature":
			if cursor==9:
				var before=journal.snapshot()
				journal.data["crest29_"+str(Designs.slot(journal))]=(lab29.crest(journal)+1)%3
				journal.commit(before)
			elif cursor==10:
				var a:=[randi()%3,randi()%3,randi()%3,randi()%3,randi()%3]
				if not Designs.legal(a): a[3]=0
				Designs.store(journal,a)
			elif cursor>=11: go("dummy29" if cursor==11 else "exhibit29")
			else: Designs.choose(self,cursor,false)
		"undertow":
			if room.active or room.guest:
				notice("Rozłącz","Disconnect")
				return
			undertow_site=cursor
			enter(53)
		"section":
			match GROUPS[group][cursor]:
				51: waves.open(self,"root")
				50:
					if room.active or room.guest: notice("Rozłącz","Disconnect")
					else: go("deep52")
				49:
					if room.active or room.guest or zone!=-1:
						notice("Rozłącz","Disconnect")
						return
					vault30.capture(journal)
					go("saves30")
				48:
					coach.from_guide=false
					go("academy")
				47: go("shop")
				43: go("undertow",undertow_site)
				44: go("run22")
				45: go("board22")
				20:
					var last:=clampi(int(journal.data.get("last_trail",1)),1,35)
					if last>=30 and (room.guest or not journal.has("lock"+str(last-30))): begin_gate(last-30)
					else: enter(last,"",true)
				21:
					gallery.open(world,crew,rig,room.guest,room.admin)
					deep52.locker.mirror(self)
					go("mirror")
				22: go("gloves",glove_id)
				23: go("motion")
				24: enter(38)
				46:
					enter(38)
					hunt.keeper=true
					if not hunt.online:
						hunt.pursuit=true
						hunt.pos=Vector3(-3,0,-17)
						hunt.enemy=Vector3.ZERO
				36,37,38,40,41,42:
					if room.active: notice("Rozłącz","Disconnect")
					else: enter(GROUPS[group][cursor]+14)
				39: go("creature")
				25,26,27,28,29,30,31:
					var z:int=GROUPS[group][cursor]+14
					enter(z)
				0: go("world")
				1: go("rumors")
				2: go("network")
				3: go("music")
				4: go("home")
				5: go("post")
				6: calibrate()
				7: go("languages",Lang.index)
				8: go("")
				9: go("arcade")
				10: go("relics",int(journal.data.get("equipped",0)))
				11: go("caps")
				12: go("log")
				13: go("finale",maxi(0,journal.ending()-1))
				15: go("kit")
				16: go("comfort")
				17: go("guide")
				19: go("tapes")
				18: go("stats")
				14:
					if room.guest: go("cup",int(room.cup[1]) if room.cup else 0)
					else: go("network")
		"kit":
			if cursor in kit: kit.erase(cursor)
			elif journal.progress()>=cursor*2:
				if kit.size()==2: kit.pop_front()
				kit.append(cursor)
				sound.ring(3,rig.position)
			journal.data.kit=kit.duplicate()
			journal.save()
		"cup": room.send(["cup",cursor])
		"lobby","standings": parent_menu()
		"caps":
			if cursor==0: wear(0)
			else:
				cap_type=cursor-1
				go("dye")
		"dye": wear(1+cap_type*20+cursor)
		"log":
			if cursor==items.size()-1: go("top")
			else: cursor+=1
		"finale":
			if cursor<journal.ending():
				journal.data.story=cursor+1
				journal.mark("ending"+str(cursor+1))
				journal.save()
				sound.ring([4,1,5][cursor],rig.position)
				go("broadcast")
		"broadcast": go("top")
		"relics":
			if journal.stars()>=Relics.COLLECTION[cursor][2]:
				equip(cursor)
				journal.data.equipped=cursor
				journal.save()
				sound.ring(3,rig.position)
				notice("Założono!","Equipped!")
		"life34","house34","bay34","atlas34","choice34": street.life.choose(self,panel,cursor)
		"routes35": street.drive.choose(self,cursor)
		"cases33": street.board.choose(self,cursor)
		"district": street.watch.choose(self,cursor)
		"handset","phone": device.select(self)
		"tour":
			if (cursor==4 or not room.seat) and world.tour.start(cursor,city):
				world.strand.enabled=false
				world.strand.reset()
				go("")
			elif cursor==0 and world.tour.count==9: notice("Wszystkie latarnie świecą","All beacons restored")
			else: notice("Wróć pustym autem do garażu","Return to the garage empty")
		"garage","tune","mission":
			city_action("vehicle" if panel=="garage" else panel,cursor)
		"contract":
			contract_pending=cursor+1
			room.send(["drive",contract_pending])
		"arcade": arcade(cursor)
		"score":
			if cursor==0: arcade(game_id)
			elif cursor==1: go("arcade",game_id)
			else: go("top")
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
		"tapes":
			if journal.has(Reels.key(cursor)):
				playhead=cursor
				last_chord=stamp
				sound.ring(cursor%6,rig.position)
			elif cursor==0: enter(0)
			elif cursor<=29: enter(cursor)
			elif cursor<=35: begin_gate(cursor-30)
			elif cursor==36: go("")
			elif cursor==37: go("home",1)
			elif cursor==38: go("music")
			else: begin_gate(6)
		"music":
			sound.ring(cursor,Vector3((cursor-2.5)*.65,.8,-1.7))
			if room.guest: room.send(["note",room.cycle,cursor])
			else:
				rewind_count=rewind_count+1 if cursor==music[5-rewind_count] else int(cursor==music[-1])
				if rewind_count==6:
					discover(38)
					rewind_count=0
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
				if journal.data.pet==3: discover(37)
			elif cursor==3:
				var tier:=int(journal.data.get("shelter",0))
				if tier<5 and journal.progress()>=(tier+1)*6:
					journal.data.shelter=tier+1
					journal.save()
					enter(-1)
					go("home",3)
			else:
				journal.mark("bike")
				add_bike()
		"network":
			if not room.access.social():
				parent_menu()
				return
			if room.guest and room.quiet and cursor in [0,1,7]:
				notice("Bez głosu i zaproszeń","No voice or invites")
				return
			if not room.guest:
				if cursor==items.size()-1:
					host="127.0.0.1"
					typing("room")
				elif cursor==0: typing("host")
				elif cursor==2: room.reconnect()
				elif cursor==3: go("reset_profile")
				else: parent_menu()
			else:
				match cursor:
					9:
						if not room.quiet: go("signals")
					10: go("hide")
					11: go("ban")
					12: room.personal=not room.personal
					8:
						room.quiet=not room.quiet
						if room.quiet:
							voice.listen(false)
							room.offer=[]
							room.awaiting=0
							room.invites.clear()
						journal.data.private_play=room.quiet
						journal.save()
						room.send(["quiet",room.quiet])
					0: voice.listen(not voice.hear)
					1:
						if not room.quiet: voice.toggle_mic()
					2: go("mute")
					3:
						if room.admin: go("admin")
						else: typing("pair")
					5: go("follow")
					6: go("report")
					7:
						invite_people=[]
						for pid in room.roster:
							if int(pid)!=room.guest: invite_people.append(str(int(pid)))
						go("invite")
					4:
						if city or hunt: enter(-1)
						voice.listen(false)
						voice.muted.clear()
						room.leave()
						parent_menu()
		"reset_profile":
			if cursor==1:
				room.forget()
				room.reconnect()
			go("network")
		"signals":
			room.send(["sign",cursor])
			go("")
		"hide","ban","report":
			subject=int(choice)
			if panel=="report":
				go("reason")
				return
			room.hidden[subject]=true
			if crew.actors.has(subject): crew.drop(subject)
			if panel=="ban":
				room.send(["block",subject])
				receipt_due=Time.get_ticks_msec()+6000
			go("network")
		"reason":
			room.send(["report",subject,cursor])
			receipt_due=Time.get_ticks_msec()+6000
			if not voice.muted.get(subject,false): voice.mute(subject)
			go("network")
		"gag": room.send(["gag",int(choice)])
		"admin":
			if not room.admin: return
			if cursor==3: go("kick")
			elif cursor==4: go("gag")
			elif cursor==5: room.send(["review"])
			else: room.send([["giant","hidden","sprint"][cursor]])
		"invite": room.send(["invite_level",int(choice),37 if walk and current_id.begins_with("card") else zone])
		"ride": room.send(["ride",int(choice)])
		"follow":
			for row in room.team:
				if int(row[0])==int(choice):
					if int(row[1]) in range(38,44): enter(int(row[1]))
					elif int(row[1])==37: go("")
					elif int(row[1])>=30: begin_gate(int(row[1])-30)
					else: enter(int(row[1]))
					break
		"mute": voice.mute(int(choice))
		"kick":
			if room.admin: room.send(["kick",int(choice)])
			go("admin")
		"type":
			if choice!="OK": flash_time=0.
			if choice=="OK": submit_text()
			elif choice=="⌫": input = input.left(-1)
			elif input.length()<entry_limit():
				input += choice
				if input.length()==entry_limit(): cursor=items.size()-1
		"post":
			if cursor==0:
				post = Atlas.postcard(randi_range(0,9999))
				enter(1,Atlas.from_card(post))
			elif cursor==1: typing("card")
			else: go("edit")
		"edit":
			if cursor<4:
				if Atlas.valid_edit(draft+"NEWS"[cursor]): draft+="NEWS"[cursor]
				else: notice("Zajęte pole lub granica","Occupied tile or boundary")
			elif cursor==4 and draft.length()>1: draft=draft.left(-1)
			elif cursor==5:
				if draft.length()<5:
					notice("Zbuduj co najmniej 5 odcinków","Build at least 5 sections")
					return
				post=Atlas.encode_edit(draft)
				enter(1,draft)
				return
			elif cursor==7: draft="N"
			journal.data.draft=draft
			journal.save()
		"win":
			if cursor==2 or (cursor==0 and (zone>=29 or current_id.begins_with("card"))): enter(-1)
			elif cursor==1 and current_id.begins_with("card"): enter(1,Atlas.from_card(post))
			else: enter(zone+(1 if cursor==0 else 0))
		"comfort":
			if cursor==COMFORT_KEYS.size():
				parent_menu()
				return
			var key:String=COMFORT_KEYS[cursor]
			if key=="quiet_effects" and room.access.gentle(): return
			journal.data[key]=not setting(key)
			if key=="low_sound": apply_volume()
			if key=="wrist_map": wrist.reset()
			if world: world.lantern.shadow_enabled=setting("dynamic_shadows")
			if not journal.save(): notice("Błąd zapisu","Save failed")
		"guide":
			if cursor==11 and coach.current_trial(self):
				coach.instant=true
				coach.drill(self,coach.current_trial(self))
			elif cursor==10:
				coach.from_guide=true
				go("academy")
			elif cursor==9: parent_menu()
			else: cursor+=1
		"stats":
			if cursor in [8,9]:
				tracking66.toggle(self,cursor==8)
			elif cursor==3:
				checkin.reset_stats()
				cursor=0
			elif cursor==4: parent_menu()
			elif cursor==7:
				if checkin.export_local(): notice("Zapisano na urządzeniu","Saved on device")
				else: notice("Błąd zapisu","Save error")
			else: cursor+=1
		"break":
			if cursor==0 and journal.failed:
				if journal.save(): go("")
				else: notice(Copy22.t("again"),Copy22.t("again"))
				return
			if cursor>=items.size()-3:
				go(["stats","guide","comfort"][cursor-items.size()+3])
				return
			if zone==0 and xr and cursor==4:
				guided_pad=not guided_pad
				journal.data.guided_pad=guided_pad
				if not journal.save(): notice("Błąd zapisu","Save failed")
				return
			if cursor==4 and ritual and not ritual.done:
				ritual.toggle(self)
				go("")
				return
			if cursor>=4 and city and hunt:
				hunt.leave(self)
				return
			if cursor>=4 and zone==49:
				enter(36)
				return
			if cursor>=4 and zone==42 and not room.guest:
				if cursor==8 and not hunt.trial:
					hunt.course.pending=""
					go("course")
				elif cursor==7:
					if hunt.test_track(): go("")
					else: notice(Copy22.t("blocked"),Copy22.t("blocked"))
				elif not hunt.transform_board(self,cursor-4): notice(Txt.t(63),Txt.t(63))
				else: go("")
				return
			var first:=7 if room.guest else 4
			if city and cursor>=first:
				if street and cursor==first+12 and not street.night.paired:
					go("routes35",0 if city.road35 else 1+Tide.Coast.district(city.pos))
					return
				if street and city.road35:
					go("routes35",0)
					return
				if street and cursor==first+11 and not street.night.paired:
					go("life34")
					return
				if street and cursor==first+10 and not street.night.paired:
					go("cases33",1)
					return
				if street and (city.reserved33 or city.busy34 or city.pair35) and cursor-first not in [3,7]:
					notice("Najpierw zakończ zlecenie","Finish your contract first")
					return
				if street and cursor==first+9:
					go("district")
					return
				if street and street.watch.mode>=0 and cursor!=first+7:
					notice(Txt.t(91),Txt.t(91))
					return
				match cursor-first:
					0: go("garage",city.vehicle)
					1: go("tune")
					2: go("mission",city.job)
					3: city_action("park")
					4:
						world.tour.end()
						city_action("rescue")
					6: go("tour")
					7: go("phone")
					8:
						if not room.active and not city.job and not city.load_mask and not world.strand.enabled: enter(49)
						else: notice("Zakończ kurs i wysiądź jako pasażer","Finish deliveries and leave passenger seats")
					5:
						var search=world.strand
						if search.step==3: notice("Załoga uratowana","Crew rescued")
						elif search.enabled or (not city.job and not city.load_mask and not room.seat):
							world.tour.end()
							search.enabled=not search.enabled
							search.reset()
							go("")
						else: notice("Zakończ kurs i wysiądź jako pasażer","Finish deliveries and leave passenger seats")
				return
			match cursor:
				0: go("")
				1: go("network")
				2: calibrate()
				3: enter(-1)
				4: go("ride")
				5: room.send(["ride",0])
				6: go("contract")

func calibrate():
	if xr:
		# The default stage origin can be far from the user's standing point.
		# Align once on confirmation, never force the gaze during movement.
		if cam is XRCamera3D:
			XRServer.center_on_hmd(XRServer.RESET_BUT_KEEP_TILT,true)
		calibrated=true
		offset = clampf(1.58-cam.position.y,-.5,1.65)
		rig.position.y = offset+(walk.lift if walk else 0.)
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

var road_caption_mode:=0
var original_road_style:=[]

func road_captions(mode:int):
	if mode==road_caption_mode: return
	if original_road_style.is_empty():
		for i in [3,4]:
			var label=hud.labels[i]
			original_road_style.append([label.font_size,label.outline_size,label.outline_modulate,hud.strips[i].material_override.albedo_color])
	road_caption_mode=mode
	for i in [3,4]:
		var label=hud.labels[i]
		var prev=original_road_style[i-3]
		label.font_size=prev[0] if not mode else ((54 if mode==2 else 47) if i==3 else (48 if mode==2 else 42))
		label.outline_size=14 if mode else prev[1]
		label.outline_modulate=Color("050c16") if mode else prev[2]
		hud.strips[i].material_override.albedo_color=Color("061221ed") if mode else prev[3]
		if label.has_meta("original"): label.remove_meta("original")

func redraw():
	var active_road:bool=city!=null and city.road35 and panel=="" and not hunt and not paused
	road_captions((2 if setting("large_captions101") else 1) if active_road else 0)
	var optional65:=false
	var tip_id65:=""
	hud.gentle=setting("quiet_effects")
	if panel=="voyage52":
		hud.categories([],0)
		var deep_lines=deep52.hud(self)
		guide65.show(self,deep_lines,false)
		hud.show_text(deep_lines,false)
		return
	var hints := line("Gałka  ‹ ›     A  wybierz     B  wstecz","Stick  ‹ ›     A  select     B  back") if xr else line("← →   wybór      Enter   OK      Esc   wstecz","← →   select      Enter   OK      Esc   back")
	var top := line("Stacja 59","Station 59").to_upper()+"    /    23  59  59"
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
			if street and panel in ["phone","handset"]:
				hud.hide()
				street.night.screen.display(self,street.night,items)
				return
			title = "‹   "+str(items[cursor])+"   ›"
			sub = "%02d    /    %02d"%[cursor+1,items.size()]
		match panel:
			"deep52","choice52":
				top="DEEP SIGNAL   /   "+("STATION 59" if panel=="deep52" else "52")
				extra=deep52.detail(self)
			"relay52":
				top="NIGHTWIRE   /   LINK"
				extra=relay52.describe(self)
				if relay52.page!=cursor:
					relay52.page=cursor
					relay52.draw(self)
			"saves30":
				top=destination(49)+"   /   UTC"
				extra=vault30.hint(self)
			"practice","drill":
				var lesson=coach.practice_text(self) if panel=="practice" else coach.drill_text(self)
				top=lesson[0]
				title=lesson[1]
				sub=lesson[2]
				extra=lesson[3]
				hints=lesson[4]
			"academy":
				top=coach.t(1)
				if cursor==0: extra=coach.t(0)+"    %d / 7"%coach.progress(self)
				elif cursor==1: extra=coach.t(18)+"   •   8 / 18 s"
				elif cursor==12: extra=guide65.HELP.split("|")[Lang.index]
				elif cursor!=13: extra=coach.t(1)+"    →    "+title
			"manual":
				top=coach.rows(self)[coach.chapter]
				extra=lessons[cursor][1]
				if coach.chapter in [4,5]:
					hints=("‹ ›    A   " if xr else "← →     ENTER   ")+coach.t(13)+("     B" if xr else "     ESC")
			"shop","try_on","checkout","sets","replace":
				var detail=shop.render(self)
				top=detail[0]
				title=detail[1]
				sub=detail[2]
				extra=detail[3]
				hints="‹  ›     A   /   B" if xr else "←  →     ENTER   /   ESC"
			"dummy29":
				top=lab29.t(2)
				sub="%s  %d/3    %.2f s"%[lab29.t(7),lab29.caught,lab29.seconds]
				extra="★  "+str(journal.data.get("dummy29_"+str(lab29.sample_id),"—")).left(5)
			"exhibit29":
				top=lab29.t(3)
				extra=lab29.t(6)
			"creature": extra=Copy22.t(["stop","look","move"][Designs.design(journal,false)[4]])
			"run22":
				extra="59   •   "+"♫ ".repeat(1+int(journal.data.seed)%3) if not Run22.progress(journal) else ("A   /   Nightwire" if journal.has("lock6") else "◈   6   /   ?")
			"board22": extra=["← →   /   A","59   •   ♫","Nightwire   /   GPS"][cursor]
			"undertow":
				extra=Copy22.t("task23_"+str(cursor))+"   •   "+journal.best("dive"+str(cursor))
				sub+="   /   "+Txt.t(52)
			"kit":
				var wearing:=[]
				for id in kit: wearing.append(Lang.word(Kit.GEAR[id][en]))
				sub=(" + ".join(wearing) if wearing else "0 / 2")
				extra=Lang.word(Kit.GEAR[cursor][2+en])+"   •   "+(line("Zdejmij","Remove") if cursor in kit else (line("Załóż","Equip") if journal.progress()>=cursor*2 else "%d / %d"%[journal.progress(),cursor*2]))
			"life34","house34","bay34","atlas34","choice34":
				var life=street.life
				top=life.Words.t(panel)+"   /   $%d"%city.coins
				sub=street.night.district(life.blocks.district if panel in ["bay34","house34"] else cursor if panel=="atlas34" else Tide.Coast.district(city.pos))
				extra=life.describe(self,panel,cursor)
			"routes35":
				top=street.drive.t(street.drive.TITLE)+"    %d/9"%journal.total("road35_")
				sub=street.night.district(cursor-1) if cursor else ""
				extra=street.drive.detail(journal,cursor-1)
			"cases33":
				top=line("Nocna zmiana","Night Shift")+"   /   $%d"%city.coins
				sub="◆  %d/3    •    %d"%[street.board.chapter(journal),street.board.completed_runs(journal)]
				extra=street.board.describe(self,cursor)
			"district":
				var jobs=street.watch
				sub="$%d    ◆ %d / %d"%[city.coins,jobs.number(self,"rep2"),jobs.number(self,"rep3")]
				extra=Txt.t(88) if not street.available(self) else (Txt.t(92) if cursor>=2 else Txt.t(89))
			"edit":
				var arrows:=""
				for ch in draft: arrows+=["↑","→","←","↓"]["NEWS".find(ch)]
				sub=arrows
				var code:=Atlas.encode_edit(draft)
				extra=code if code!="" and journal.has("card"+code) else line("5–16 pól • kod po ukończeniu","5–16 tiles • clear to share")
			"log":
				match cursor:
					0: extra="LV %d     •     %d XP    •    +%d XP"%[journal.rank(),journal.xp(),120-journal.xp()%120]
					1: extra=([line("Ukończ trasy","Clear routes"),line("Wygraj w salonie","Win arcade rounds"),line("Zakończ kursy","Finish drives")][journal.daily()])+"   %d/3   +100 XP"%journal.data.cycles.daily
					2: extra=line("Różne zadania","Different activities")+"   %d/7   +280 XP"%journal.data.cycles.played.size()
					3: extra=line("Trasy %d/36   •   Gry %d/16   •   Medale %d","Trails %d/36   •   Games %d/16   •   Medals %d")%[journal.total("level"),journal.total("arcade"),journal.data.get("badges",0)]
					4: sub=line("Ocalone światła","Rescued lights")+"  %d/35"%journal.total("light"); extra=line("Taśmy %d   •   Soczewki %d   •   Komnaty %d","Tapes %d   •   Lenses %d   •   Vaults %d")%[journal.total("trace"),journal.total("lens"),journal.total("vault")]
					5:
						var score:=journal.collection()
						var n:Array=score[2]
						sub="%d / %d    •    %d%%"%[score[0],score[1],floori(score[0]*100./score[1])]
						extra=line("Trasy %d/36   •   Bossowie %d/6   •   Gry %d/21","Trails %d/36   •   Bosses %d/6   •   Games %d/21")%[n[0],n[1],n[2]+n[3]]
						extra+="\n"+line("Sekrety %d/175   •   Przejścia %d/35","Secrets %d/175   •   Passages %d/35")%[score[0]-n[0]-n[1]-n[2]-n[3],n[8]]
			"finale":
				extra=line("Odtwórz audycję","Play broadcast") if cursor<journal.ending() else [line("Ukończ finał","Finish the last chapter"),line("Finał i 3 taśmy lub 3 soczewki","Final chapter and 3 tapes or 3 lenses"),line("36 tras, 6 komnat i napad","36 trails, 6 vaults and the heist")][cursor]
			"broadcast":
				var story:Array=STORIES[clampi(int(journal.data.get("story",0)),0,3)]
				title=Lang.word(story[en])
				extra=Lang.word(story[2+en])
			"caps","dye":
				var item:int=(1+cap_type*20+cursor) if panel=="dye" else (0 if cursor==0 else 1+(cursor-1)*20)
				if item>0:
					extra=line("Postęp","Progress")+"   %d / %d"%[journal.progress(),Wardrobe.required(item)]
					if panel=="dye" and journal.progress()>=Wardrobe.required(item): extra=line("Załóż","Wear")
					if not is_instance_valid(preview) or preview.get_meta("slot")!=item:
						if is_instance_valid(preview): preview.free()
						preview=Wardrobe.make(island,cam,item)
						preview.set_meta("slot",item)
						preview.position=Vector3(.82,-.37,-1.62)
						preview.scale=Vector3.ONE*.66
						for part in preview.get_children():
							var mat=part.material_override.duplicate()
							mat.no_depth_test=true
							mat.render_priority=10
							part.material_override=mat
					preview.rotation.y=stamp
				elif is_instance_valid(preview):
					preview.free()
					preview=null
			"relics":
				if not is_instance_valid(preview) or preview.get_meta("slot")!=cursor:
					if is_instance_valid(preview): preview.free()
					preview=Relics.make(island,cam,cursor)
					preview.set_meta("slot",cursor)
					preview.position=Vector3(.92,-.185,-1.76)
					preview.scale=Vector3.ONE*.31
					for part in preview.get_children():
						var mat = part.material_override.duplicate()
						mat.no_depth_test=true
						mat.render_priority=10
						part.material_override=mat
				sub = line("Ślady  ","Traces  ") + "%d / %d"%[journal.stars(),Relics.COLLECTION[cursor][2]]
				extra = line("Załóż","Wear") if journal.stars()>=Relics.COLLECTION[cursor][2] else line("Szukaj śladów na trasach","Find traces on trails")
			"garage","tune","mission":
				sub="◈ %d    •    %d/%d"%[city.coins,cursor+1,items.size()]
				if panel=="garage":
					if not is_instance_valid(preview) or preview.get_meta("slot",-1)!=cursor:
						if is_instance_valid(preview): preview.free()
						preview=crew.vehicle(cam,false,cursor)
						preview.set_meta("slot",cursor)
						preview.position=Vector3(.43,-.094,-1.19)
						preview.scale=Vector3.ONE*.218
						preview.rotation=Vector3(.21,-1.,0)
					extra=(line("Wybierz","Select") if city.owned&(1<<cursor) else line("Kup","Buy")+" %d"%Tide.FLEET[cursor][2])+"   •   %d km/h"%roundi(Tide.FLEET[cursor][3]*3.6)
				elif panel=="tune":
					extra=line("Zamontowano","Installed") if city.tuning&(1<<cursor) else line("Kup","Buy")+" %d"%Tide.MODS[cursor][2]
				else:
					extra=Lang.word(Tide.DETAILS[cursor][en])
					if cursor: extra+="\n%d s   •   %d"%[Tide.duration(cursor),Tide.JOBS[cursor][2]]
					if cursor==6: extra+=line("   •   2–30 graczy","   •   2–30 players") if room.guest else line("   •   Rywal na czas","   •   Timed rival")
			"contract":
				extra = line("3 wspólne skrzynie. 900 monet do podziału.","3 shared crates. Split a 900 coin pot.") if cursor==0 else line("Własne skrzynie i zarobki. Wspólne miasto.","Personal cargo and pay. Same city.")
			"cup":
				extra=line("Zapisz się • minimum 2 osoby","Join • minimum 2 players")
				if room.cup: extra=line("Otwarta gra • ","Current game • ")+Lang.word(Arcade.CARDS[int(room.cup[1])][en])
			"lobby","standings":
				if room.cup:
					title=Lang.word(Arcade.CARDS[int(room.cup[1])][en])
					sub=line("Gracze  ","Players  ")+str(room.cup[4].size())
					if panel=="lobby":
						extra=line("Czekasz na graczy","Waiting for players") if room.cup[3]>8 else "START  %d"%ceili(room.cup[3])
					else:
						extra=""
						for result in room.cup[5].slice(0,3): extra+="#%d   %d  •  %.2f s     "%[result[0],result[2],result[3]]
						if extra.is_empty(): extra=line("Wyniki w drodze","Waiting for scores")
				hints=line("B • wyjdź","B • leave")
			"arcade":
				extra = Lang.word(Arcade.CARDS[cursor][2+en])+"\n"+line("Rekord   ","Best   ")+journal.best("arcade"+str(cursor))
			"round":
				title = mini.cue
				sub = "%d / %d      •      %d s      •      %d / 3"%[mini.hits,mini.target,mini.age,mini.missed]
				extra = Lang.word(Arcade.CARDS[game_id][2+en])
				if mini.kind==13: extra+="  •  ← +$1   → −$"
				if mini.kind==0 and mini.phase==1: extra = line("Czekaj na echo. Uderz po drugiej stronie.","Wait for the echo. Hit the other side.")
				hints = line("Dotknij krążków     •     B  wyjście","Tap the disks     •     B  exit") if xr else "Q    /    E        •       ESC"
			"score":
				sub = line("Wygrana","Success") if mini.victory else line("Spróbuj ponownie","Try again")
				extra = "%d / %d    •    %.2f s"%[mini.hits,mini.target,mini.age]
				if mini.victory and last_result: extra+="    +%d XP"%last_result[0]
			"tapes":
				sub="%02d / 40   •   %d ★"%[cursor+1,Reels.count(journal)]
				if journal.has(Reels.key(cursor)):
					extra=Lang.word(Reels.LINES[cursor][en])
				else:
					extra=Lang.word(Reels.clue(cursor,en))+"\n"+line("A • Idź do tropu","A • Follow clue")
			"guide":
				top="←   "+coach.t(1)+"    •    "+coach.t(0) if cursor==0 else coach.t(1)
				if cursor==11: extra=coach.detail(coach.current_trial(self))
				elif cursor==10: extra=coach.t(0)+"    •    "+coach.t(2)
				else: extra=line("Brak dostępu do ekipy • graj solo","Crew unavailable • play solo") if cursor==6 and not room.access.social() else Lang.word(checkin.GUIDE[cursor][2+en])
			"stats":
				match cursor:
					0:
						sub="%.1f FPS    •    %.1f s"%[checkin.frames/maxf(.001,checkin.elapsed),checkin.elapsed]
						extra=line("Najdłuższa klatka %.1f ms • ponad 20 ms × %d","Longest frame %.1f ms • over 20 ms × %d")%[checkin.peak*1000,checkin.slow]
					8: extra=tracking66.status(self) if tracking66.allowed and tracking66.body_enabled else tracking66.text(tracking66.PERMIT)
					9: extra=tracking66.text(tracking66.HELP)
					1: extra="OpenXR %s   •   L %s   R %s   •   %d"%[on_off(xr),on_off(checkin.left),on_off(checkin.right),checkin.losses]
					5: extra="%d ms   /   %d ms    •    n = %d"%[checkin.percentile(95),checkin.percentile(99),checkin.frames]
					6: extra=">13.89 ms × %d   /   >11.11 ms × %d"%[checkin.over72,checkin.over90]
					7: extra="user://frame-times.json"
					2: extra="%s   •   %d/30   •   MIC %s"%[room.status if room.guest else line("BRAK SIECI","OFFLINE"),room.count,on_off(voice.live)]
			"comfort":
				extra=wrist.HELP.split("|")[Lang.index] if cursor==9 else "%d FPS  •  %d Hz  •  MIC %s"%[int(Engine.get_frames_per_second()),Engine.physics_ticks_per_second,on_off(voice.live)]
			"phone":
				extra=[line("Wejdź od południa i wyceluj wzrokiem","Enter from the south and aim with your gaze"),line("Zatrzymaj się przy sygnale","Stop at the signal"),line("Pokaż kierunek","Show direction"),""][cursor]
			"tour":
				if cursor==0: extra=line("Wejdź od południa i dotknij lampy","Enter from the south and touch the lamp")
				elif cursor<4: extra=line("Start w garażu • przejedź przez obręcze","Start at the garage • drive through the rings")+"\n"+line("Rekord   ","Best   ")+journal.best("circuit"+str(cursor))
			"break":
				extra = line("Odpychaj się dłońmi. Prawa gałka obraca.","Push with palms. Right stick turns.")
				if zone==0 and xr and cursor==4: extra=line("Zatrzymaj przy stroiku i pozwól grać chwytem","Stop by each pad and allow a grip to play")
				elif city and cursor==(13 if room.guest else 10): extra=line("9 latarni i 3 trasy na czas","9 beacons and 3 time trials")
				elif city and cursor==(12 if room.guest else 9):
					extra=line("Idź pieszo do różowego znaku. Powtórz gesty.","Walk to the pink marker. Mirror the signals.")
				elif city: extra=line("Lewa gałka • jazda   A • hamulec   B • pauza","Left stick • drive   A • brake   B • pause")
			"top":
				extra = line("Ślady","Traces")+"   %d    •    "%journal.stars()+line("Mikrofon domyślnie wyłączony","Microphone off by default")
				extra=Copy22.t(["story","quick","team"][cursor]) if cursor<3 else (shop.t(8)+"    •    "+shop.t(20) if cursor==3 else "")
				sub="%02d / 06     •     LV %d    •    %d XP"%[cursor+1,journal.rank(),journal.xp()]
				if not extra.is_empty(): sub+="    •    "+extra
				extra=""
			"section":
				var chosen:int=GROUPS[group][cursor]
				sub=destination(GROUP_TITLES[group])+"   •   "+sub
				if chosen==50: extra=line("Archipelag • 56 prób • Sny","Archipelago • 56 trials • Dreams")
				elif chosen==49: extra=vault30.hint(self)
				elif chosen==48: extra=coach.t(0)+"   •   "+coach.t(2)
				elif chosen==47: extra=shop.t(14)+"    •    %d ◆"%shop.balance(journal)
				elif chosen==43: extra="Solo   /   "+Txt.t(52)
				elif chosen in [25,26,27]: extra=line("Pokój • 2–30 osób","Room • 2–30 players")
				elif chosen==28: extra=line("A • buduj lub usuń czwartym kliknięciem","A • build or remove on fourth press")
				elif chosen in [40,41,42]: extra=Txt.t(112)
				elif chosen==29: extra=line("A lub ruch dłoni do przodu • strzał","A or forward hand motion • shoot")
				elif chosen==24: extra=line("Rozświetl trzy pola • solo lub 2–30 osób","Light three pads • solo or 2–30 players")
				elif chosen==20:
					var last:=clampi(int(journal.data.get("last_trail",1)),1,35)
					extra=Lang.word(Atlas.PATHS[last][en])
					var b=journal.data.get("checkpoint")
					if not room.guest and Bookmark.valid(b,last):
						extra+="   •   "+line("Punkt zapisu","Checkpoint")+"  "+str(int(b.count))
				elif chosen==1: extra=Lang.word(Locks.RUMORS[6][en])
				elif chosen==14: extra=line("Turniej na żywo • 2–30 osób","Live cup • 2–30 people")
				elif chosen==19: extra=line("Odkrycia","Discoveries")+"   %d / 40"%Reels.count(journal)
				elif chosen==17: extra=line("Ruch, zagadki, głos i sterowanie • 9 porad","Movement, puzzles, voice and controls • 9 tips")
				elif chosen==18: extra=line("Klatki w trakcie gry • kontrolery • pokój","Gameplay frame times • controllers • room")
				else: extra="  •  ".join(items.slice(maxi(0,cursor-1),cursor+2))
			"gloves":
				sub=("✓  " if glove_unlocked(cursor) else "×  ")+sub
				if cursor in range(1,7): extra=Lang.word(Atlas.PATHS[cursor*5-1][en])
				if cursor==7: extra=line("Ślad z rzadkiego przejścia","Rare passage trace")
			"motion":
				extra=Lang.word(Arena.RULES[cursor][en])+"\n"+line("Rekord   ","Best   ")+journal.best("motion"+str(cursor))
			"court":
				title=Lang.word(Arena.NAMES[sport][en])
				sub="%d / 5    •    %d / 3    •    %.1f s"%[court.hits,court.misses,60.-court.age]
				extra=Lang.word(Arena.RULES[sport][en]) if court.ready else Lang.word(["Puść drążki, chwyty i przyciski","Release sticks, grips and buttons"][en])
				hints=line("B • wyjdź","B • leave")
			"mirror":
				title=""
				sub=""
				extra=""
				hints="A  •  "+destination(11)+"     B  •  "+line("Wróć","Back")
			"world":
				var n := 0
				for i in 5:
					if journal.has("level"+str(5*cursor+i)) or (cursor==0 and i==0 and has_badge): n+=1
				extra = "%d / 5     •     "%n+Lang.word(Locks.RUMORS[cursor][en])
			"level":
				var id := next_door*5+cursor
				extra = (line("Duet z echem","Echo duet") if id==0 else Lang.word(Atlas.GOAL[Atlas.PATHS[id][3]][en]))+"\n"+line("Rekord   ","Best   ")+journal.best("level"+str(id))
			"rumors":
				extra = Lang.word(Locks.RUMORS[cursor][en])+"\n"+line("Każdy rozwiązuje swoją zagadkę","Each player solves their own puzzle")
			"key":
				sub = "1    2    3    4    5    6    7    8"
				extra = puzzle.help(en)
			"wait": title = "..."
			"home":
				var tier:=int(journal.data.get("shelter",0))
				extra=line("Poziom stworka   ","Companion level   ")+str(journal.data.pet)+" / 3"
				if cursor==3: extra=("LV %d/5"%tier)+("    •    %d / %d"%[journal.progress(),(tier+1)*6] if tier<5 else "   MAX")
			"music":
				var seq: Array = room.score if room.guest else music
				var now: int = room.notes if room.guest else song
				extra = ""
				for i in seq.size():
					extra += ("[ "+items[int(seq[i])]+" ]" if i==now else items[int(seq[i])])+"   "
				sub = line("Zagraj zaznaczoną nutę","Play the bracketed note")
			"network":
				extra = line("Prywatny serwer   •   2–30 osób","Private server   •   2–30 players")+"   "+room.status
				if not room.guest:
					if cursor==items.size()-1: extra=line("Wymaga połączenia USB z komputerem gospodarza","Requires a USB link to the host computer")
					elif room.status in ["4001","4002","4003","4004","TIMEOUT","OFFLINE","TLS","-1"]:
						extra={
							"4001":line("Sprawdź kod i wersję serwera","Check room code and server version"),
							"4002":line("Pokój jest pełny","Room is full"),
							"4003":line("Usunięto z pokoju","Removed from room"),
							"4004":line("Profil jest zajęty lub niedostępny","Profile in use or unavailable")}.get(room.status,line("Sprawdź adres, serwer i połączenie","Check host address, server and connection"))
				if room.guest and cursor==1: extra = line("Włączenie wysyła głos do osób w pobliżu","Turning on shares your voice with nearby players")
			"type":
				sub = {"host":line("Adres serwera","Server address"),"room":line("Numer pokoju","Room number"),"card":line("Kod trasy","Trail code"),"pair":"BoyIsGamer"}[prompt]
				extra = ("●".repeat(input.length()) if prompt=="pair" else input)+"_"
			"invite":
				title=line("Brak innych graczy","No other players") if items.is_empty() else line("Zaproś #","Invite #")+items[cursor]
				sub=destination(zone-14) if hunt else line("Stacja 59","Station 59") if zone==-1 else (line("Pocztówka","Postcard") if walk and current_id.begins_with("card") else Lang.word(Atlas.PATHS[zone][en]))
				if not items.is_empty() and int(items[cursor]) not in room.roster: extra=line("Gracz opuścił pokój","Player left")
				else: extra=line("10 s na odpowiedź • 3 próby na osobę","10 s to reply • 3 attempts per player")
			"mute","kick","ride","follow":
				if items.is_empty(): title = line("Nikogo obok","Nobody else here")
				elif panel=="ride": extra = line("Wsiądź","Accept ride") if int(items[cursor]) in room.invites else line("Zaproś jako pasażera","Invite passenger")
				elif panel=="follow":
					for row in room.team:
						if int(row[0])==int(items[cursor]):
							var where := int(row[1])
							extra = destination(where-14) if where>=38 else line("Stacja 59","Station 59") if where==-1 else (Lang.word(Atlas.PATHS[where][en]) if where<30 else line("Tajna trasa","Hidden trail"))
				elif panel=="mute": extra = line("WYCISZ","MUTE")+"   "+on_off(voice.muted.get(int(items[cursor]),false))
			"admin":
				if cursor<3: extra = on_off(room.powers[cursor])
			"win":
				sub = prize
				extra = line("Rekord   ","Best   ")+journal.best(current_id)
				if zone==29: extra = line("00:00:00    •    Słuchacz dokończył gest za ciebie.","00:00:00    •    The Listener finished your gesture.")
	elif zone==0:
		top = ("Y" if xr else "TAB")+"   •   "+line("Menu i baza","Menu & base")
		hints = ""
		if guided_pad:
			title=hint.text
			if paused: extra=("X" if xr else "P")+"   •   "+line("Wznów","Resume")
			else:
				top+="   •   %d / 3"%mini(3,game.phase+1)
				sub=guide65.duet_cue(self)
				if game.phase==Rules.Phase.REPLAY: hints="● ".repeat(1+game.beat()%4)+"○ ".repeat(3-game.beat()%4)
				if not xr: extra=status.text
				elif game.phase<Rules.Phase.BRIDGE:
					var first:=game.phase==Rules.Phase.RECORD
					var d:float=game.z-(Rules.LEFT.z if first else Rules.RIGHT.z)-.48
					if absf(d)>.29: extra=line("Odepchnij się lub użyj lewej gałki","Push off or use the left stick")
					elif pad_pressed[0 if first else 1]: extra=coach.t(12)
					elif first: extra=line("Dotknij stroika albo ściśnij lewy chwyt","Touch the pad or squeeze the left grip")
					elif game.in_sync(): extra=line("Teraz ściśnij prawy chwyt","Squeeze the right grip now")
					else: extra=line("Puść prawy chwyt i poczekaj na sygnał","Release the right grip and wait for the cue")
				else: extra=line("Odepchnij się lub użyj lewej gałki","Push off or use the left stick")
	elif zone==-1:
		var stop: int = world.station.near
		if stop>=0:
			title=shop.t(8) if stop==2 else Lang.word(world.station.STOPS[stop][en])
			extra=line("A • otwórz","A • open") if xr else "ENTER"
		else:
			extra=line("Podejdź do stanowiska","Walk to a booth")
			optional65=true
		hints = "B" if xr else "ESC"
	elif hunt and (city or zone>=49):
		var info:Array=hunt.info(self)
		top=info[0]
		title=info[1]
		sub=info[2]
		extra=info[3]
		hints=info[4]
	elif hunt and zone>=39:
		top=destination(zone-14)+"   •   "+("SOLO" if not hunt.online else "#%d"%room.guest)
		var gold:=line("Bursztyn","Amber")
		var mint:=line("Turkus","Teal")
		title=(gold if hunt.team==0 else mint) if hunt.team>=0 else "—"
		sub="%ds     •     %.1f  :  %.1f"%[hunt.seconds,hunt.points[0],hunt.points[1]]
		extra=line("Zatrzymaj się na złotym polu","Stay on the gold pad")
		hints=line("Dłonie • ruch   Prawa • obrót   B • menu","Palms • move   Right • turn   B • menu") if xr else "WASD    •    ← →    •    ESC"
		if zone in [44,45]:
			extra=Txt.t(58+zone-44)
			if not hunt.online:
				title=line("Trening","Practice")
				sub="%.1f"%hunt.points[0]
		elif zone in [39,40]:
			title=line("Łowca","Hunter") if hunt.team==0 else line("Ekipa","Crew")
			sub="%ds"%hunt.seconds
			extra=line("Podejdź do gracza, aby go złapać","Get close to catch a player") if hunt.team==0 else line("Ukryj się do końca rundy","Hide until time runs out")
			if hunt.grace>0: extra=line("Czas na ukrycie","Hide now")+"   %ds"%hunt.grace
			if hunt.caught.has(float(room.guest)): extra=line("Złapano • czekaj na nową rundę","Caught • wait for next round")
		elif zone==42:
			title="%d / 80    •    20 × 20"%hunt.tiles.size()
			sub=line("A • buduj lub usuń czwartym kliknięciem","A • build or remove on fourth press") if xr else "SPACE    •    +1 / +2 / +3 / ×"
			extra=line("Wyceluj wzrokiem w pole","Look towards a tile")
			if not hunt.online:
				var dims:Vector2i=hunt.course.DIMS[hunt.course.brush]
				extra=hunt.course.t(16)+"   •   %d × %d"%[dims.x,dims.y]
			if hunt.lap>0:
				title=Copy22.t("track")+"   %.2f s"%hunt.lap
				if hunt.trial:
					sub="◈    %dm    /    %d / 2"%[ceili(hunt.pos.distance_to(hunt.finish22)),1+int(hunt.split)]
					var delta:Vector3=rig.basis.inverse()*(hunt.finish22-hunt.pos)
					extra=("→" if delta.x>0 else "←") if absf(delta.x)>absf(delta.z) else ("↑" if delta.z<0 else "↓")
		elif zone==43:
			if not hunt.online:
				title=line("Trening","Practice")
				sub="%d : %d"%[hunt.points[0],hunt.points[1]]
			extra=line("A lub ruch dłoni do przodu • strzał","A or forward hand motion • shoot") if xr else "SPACE    •    ◈"
		if zone<42 and not hunt.online:
			if zone==40: sub+="   ◆ %d/3"%hunt.step
			if zone==41: extra+="  •  12 s"
			if hunt.phase==3:
				title=line("Wygrana","Victory") if hunt.winner==hunt.team else line("Koniec rundy","Round over")
				extra=line("Kolejna runda za chwilę","Next round shortly")
		if zone!=42 and hunt.online:
			if hunt.phase==0: extra=line("Czekam na drugiego gracza","Waiting for a second player")
			elif hunt.phase==1: extra=line("Za chwilę przydział ról","Roles assigned shortly")
			elif hunt.phase==3:
				title=line("Remis","Draw") if hunt.winner==2 else (line("Wygrana","Victory") if hunt.winner==hunt.team else line("Koniec rundy","Round over"))
				extra=line("Kolejna runda za chwilę","Next round shortly")
			elif hunt.team<0: extra=line("Obserwujesz do następnej rundy","Spectating until the next round")
	elif hunt:
		top=destination(46 if hunt.keeper else 24)+"   •   "+("SOLO" if not hunt.online else "#%d"%room.guest)
		title=line("Łowca","Hunter") if hunt.pursuit else line("Ekipa","Crew")
		sub="%ds    •    %d/3    •    %d%%"%[hunt.seconds,hunt.step,hunt.charge]
		extra=line("Zatrzymaj się na złotym polu","Stay on the gold pad")
		if hunt.phase==0: extra=line("Czekam na drugiego gracza","Waiting for a second player")
		elif hunt.phase==1: extra=line("Za chwilę przydział ról","Roles assigned shortly")
		elif hunt.phase==3:
			title=line("Łowca wygrywa","Hunter wins") if hunt.winner==1 else line("Ekipa wygrywa","Crew wins")
			extra=line("Kolejna runda za chwilę","Next round shortly")
		elif hunt.online and not hunt.players.has(float(room.guest)): extra=line("Obserwujesz do następnej rundy","Spectating until the next round")
		elif hunt.frozen: extra=line("Złapano! Sojusznik może cię uwolnić","Caught! A teammate can free you")
		elif hunt.pursuit: extra=line("Podejdź do gracza, aby go złapać","Get close to catch a player")
		elif hunt.step<3:
			var delta:Vector3=rig.basis.inverse()*(hunt.PADS[hunt.step]-hunt.pos)
			sub+="    %s %.1f m"%[("→" if delta.x>0 else "←") if absf(delta.x)>absf(delta.z) else ("↑" if delta.z<0 else "↓"),delta.length()]
			if hunt.caught: extra=line("Podejdź do niebieskiego gracza, gdy łowca odejdzie","Reach the blue player when the hunter moves away")
		if hunt.phase==2 and hunt.grace>0: sub+="   ◈ %d"%hunt.grace
		hints=line("Dłonie • ruch   Prawa • obrót   B • menu","Palms • move   Right • turn   B • menu") if xr else "WASD   •   ← →   •   ESC"
	elif city:
		title = Lang.word(Tide.AREAS[city.district()][en])
		if absf(city.pos.x)>30 or city.pos.z< -65 or city.pos.z>6:
			title=Lang.word(world.coast.NAMES[world.coast.area][en])
		var search=world.strand
		var searching:bool=search.active(city,room.seat!=0)
		var destination_point:Vector3=search.target() if searching else city.target()
		var tour=world.tour
		if tour.mode>=0: destination_point=tour.guide
		if phone.mode>=0: destination_point=phone.target
		if street and street.night.active(self): destination_point=street.night.navigation.next(city,street.night.destination())
		var returning:bool=tour.mode==0 and city.foot and city.pos.distance_to(destination_point)>30.
		if returning: destination_point=city.parking
		if street and city.pair35 and street.heist.step<3:
			destination_point=street.heist.target()
			title=street.heist.NAMES[street.heist.id].split("|")[Lang.index]
		if street and city.road35:
			var trip=street.drive
			destination_point=trip.goal if trip.running or trip.goal.distance_to(city.pos)<14. else trip.nav.next(city,trip.goal)
			title=trip.t(trip.NAMES[trip.id])
		if street and street.life.enabled and (street.life.event.active or street.life.route>=0):
			var goal:Vector3=street.life.destination(city)
			destination_point=street.life.nav.next(city,goal) if city.pos.distance_to(goal)>13. else goal
			title=street.life.title()
		if street and street.life.law.level>0:
			title=street.life.Words.t("law")
			destination_point=street.life.law.cars[0].body.position
		if street and street.board.job>=0:
			destination_point=street.board.target
			title=street.board.options(self)[1 if street.board.job<3 else street.board.job-1]
		var drift: Vector3 = rig.basis.inverse()*(destination_point-city.pos)
		var heading := ("→" if drift.x>0 else "←") if absf(drift.x)>absf(drift.z) else ("↑" if drift.z<0 else "↓")
		title += "   •   "+heading+" %dm"%drift.length()
		sub = "%02d km/h    •    %ds    •    "%[roundi(absf(city.speed)*3.6),ceili(city.remaining())]+(line("Przypływ","High tide") if city.flooded else line("Odpływ","Low tide"))
		extra = line("Wróć pod turkusowy dach","Return to the teal roof") if city.load_mask else line("Zabierz złotą skrzynię","Recover a gold crate")
		if city.mode==1:
			var delivered := int(city.banked&1)+int((city.banked>>1)&1)+int((city.banked>>2)&1)
			sub += "    •    "+line("Wspólnie","Co-op")+" %d/3"%delivered
		else: sub+="    •    "+line("Swobodnie","Free roam")
		sub += "    •    $%d"%city.coins
		if not city.foot and city.mode!=1 and not city.job and not city.load_mask and not room.guest:
			var tide_label=line("Przypływ","High tide") if city.flooded else line("Odpływ","Low tide")
			sub="%d km/h    •    %s  %ds"%[roundi(absf(city.speed)*3.6),tide_label,ceili(city.remaining())]
		if city.job:
			extra=Lang.word(Tide.JOBS[city.job][en])+"  %ds"%ceili(city.deadline)
			if not city.online:
				if city.job==1: extra+="  ≤ 2 km/h"
				if city.job==2 and city.chasing: extra+="  >24 m × 4s"
				if city.job==3: extra+="  III → I → II"
			if city.job>=4:
				sub+="    %ds"%ceili(city.deadline)
				extra=city.hint(en) if city.hint(en)!="" else line("Wróć do garażu","Return to garage")
			if city.chasing:
				extra+=line("   •   Patrol %d m","   •   Patrol %d m")%roundi(city.police.distance_to(city.pos))
				if city.escape>0: extra+="  ↗ %.1f s"%maxf(0.,4.-city.escape)
				elif city.caught>0: extra+="  ! %.1f s"%maxf(0.,(2.8 if city.tuning&4 else 1.65)-city.caught)
		if not city.job and 22 in city.kit and city.remaining()<35 and not city.flooded: extra=line("Sonar • przypływ za %d s","Sonar • flood in %d s")%ceili(city.remaining()-24)
		if not city.job and city.last_score.size()==3 and not city.load_mask:
			var side:=int(city.last_score[0])
			extra=line("Konwoje • wynik  ","Convoys • result  ")+"%d : %d"%[city.last_score[1+side],city.last_score[2-side]]
		if not city.job and not city.load_mask and world.port_view.radio_step<4 and not room.seat:
			var port=world.port_view
			if not city.foot: tip_id65="radio"+str(port.radio_step)
			var distance:float=city.pos.distance_to(port.STATIONS[port.radio_step])
			extra="◈  %d/4   •   %dm    "%[port.radio_step,roundi(distance)]+line("Fioletowy punkt • postój 1,2 s","Violet dot • stop for 1.2 s")
		if city.foot:
			extra=line("Pieszo • wróć do auta","On foot • return to the car")
			if city.parking.distance_to(city.pos)<=2.6: extra="B   •   "+line("Wsiądź","Get in")
		if searching:
			sub=line("Rozbitkowie","Castaways")+"  %d/3    •    %ds"%[search.step,ceili(city.remaining())]
			if search.close:
				extra=Lang.word(preload("res://scripts/transmission.gd").PROMPT[search.request()][en])+"    "+"▰".repeat(int(search.hold*10))
			elif city.foot and drift.length()<1.15: extra=line("Cofnij się o dwa metry","Back up two metres")
			else: extra=line("Idź pieszo do różowego znaku. Powtórz gesty.","Walk to the pink marker. Mirror the signals.")
			if search.step==2 and city.remaining()<30: extra=line("Przypływ • zaczekaj na odpływ","High tide • wait for low tide")
		if tour.mode==0:
			sub=line("Sieć latarni","Beacon network")+"  %d/9   •   "%tour.count+Lang.word(world.coast.NAMES[tour.ORDER[tour.count]][en])
			extra=line("Wejdź od południa i dotknij lampy","Enter from the south and touch the lamp")
			if tour.in_range: extra+="   "+"▰".repeat(int(tour.hold*20))
			elif not city.foot and drift.length()<5: extra="B   •   "+line("Wysiądź","Get out")
			elif returning and drift.length()<=2.6: extra="B   •   "+line("Wsiądź","Get in")
			elif returning: extra=line("Pieszo • wróć do auta","On foot • return to the car")+"  %.0f m"%city.pos.distance_to(city.parking)
		if tour.mode>0:
			sub=Lang.word(tour.CUPS[tour.mode-1][en])+"   %d/%d   •   %.1f s"%[tour.next,tour.LAPS[tour.mode-1].size(),tour.time]
			extra=line("Przejedź przez złote obręcze","Drive through the gold rings")
			if tour.mode==2: extra+="  ≥ 8 km/h"
			if tour.mode==3 and tour.next%2==0: extra="■  0 km/h   %.1f / 0.6 s"%tour.hold
		if room.seat or riding_direct(): extra = line("Pasażer • A wysiądź","Passenger • A exit")
		if phone.mode>=0:
			title=line("Telefon","Phone")+"   "+("☂" if phone.storm else "◷")+"   "+str(roundi(drift.length()))+" m"
			sub=("→" if drift.x>0 else "←") if absf(drift.x)>absf(drift.z) else ("↑" if drift.z<0 else "↓")
			extra=line("Znajdź pojazd","Find vehicle") if city.foot else line("Garaż","Garage")
			if phone.mode==0:
				sub+="    %d/9   "%phone.album+Lang.word(world.coast.NAMES[phone.ORDER[phone.album]][en])
				extra=line("Wejdź od południa i wyceluj wzrokiem","Enter from the south and aim with your gaze")
			elif phone.mode==1:
				sub+="   SOS %d   %ds"%[phone.clears,ceili(phone.next_event-phone.clock)]
				extra=line("Zatrzymaj się przy sygnale","Stop at the signal")
			if phone.hold>0: extra="▰".repeat(1+mini(12,int(phone.hold*12)))
		optional65=not city.job and not city.load_mask and not searching and tour.mode<0 and phone.mode<0 and not room.seat and not (22 in city.kit and city.remaining()<35 and not city.flooded) and city.last_score.size()!=3 and (not city.foot or city.parking.distance_to(city.pos)>2.6)
		if street:
			var prompt_street:String=street.label(self)
			if not prompt_street.is_empty():
				extra=prompt_street
				optional65=false
			if street.night.paired: top=street.night.team_status
			if waves.v.in_city() and waves.v.active:
				var op81=waves.v.operation
				if op81:
					title=waves.localize(op81.NAMES[op81.id])
					sub=waves.v.desc
					extra="%02d km/h    •    %ds    •    "%[roundi(absf(city.speed)*3.6),ceili(city.remaining())]+(line("Przypływ","High tide") if city.flooded else line("Odpływ","Low tide"))
					if city.foot: extra+="    •    "+line("Pieszo","On foot")
					optional65=false
				else:
					title=line("Zadanie ekipy","Crew job")
					if not city.load_mask and not searching and city.parking.distance_to(city.pos)>2.6:
						extra=""
		hints = line("Lewa gałka • jazda   A • hamulec   B • pauza","Left stick • drive   A • brake   B • pause") if xr else "WASD    •    SPACE    •    ESC"
		if street and city.foot: hints=line("A • interakcja   B • menu","A • interact   B • menu") if xr else "WASD    •    SPACE    •    ESC"
		if street and street.ferry.crossing: extra="≈ 59   ⇄   %ds"%ceili(street.ferry.duration-street.ferry.age)
		elif street and street.ferry.near(city)>=0 and street.ferry.available(self):
			extra="≈ 59  ⇄   "+("A" if xr else "SPACE")+"  1.2 s"
		if street: hints+=("    X" if xr else "    P")+"  "+line("Telefon","Phone")
	elif walk:
		title = Lang.word(Atlas.PATHS[zone][en]) if not current_id.begins_with("card") else post
		var d: Vector3 = rig.basis.inverse()*(walk.target()-walk.pos)
		var arrow := ("→" if d.x>0 else "←") if absf(d.x)>absf(d.z) else ("↑" if d.z<0 else "↓")
		sub = "%s   %.1f m    •    %d / %d    •    %ds"%[arrow,d.length(),walk.goal,walk.points.size()-1,int(walk.time)]
		extra = Lang.word(Atlas.GOAL[walk.mode][en])
		if walk.mode==5: extra = line("Lewa dłoń","Left hand") if walk.goal%2 else line("Prawa dłoń","Right hand")
		if walk.mode==6 and walk.goal<walk.points.size()-1: extra=Lang.word(Atlas.GOAL[0][en])
		if walk.count==0 and walk.basin and walk.basin.act and walk.pos.length()<1.25:
			extra=walk.basin.act.title[en]
		if walk.pos.distance_to(walk.gear.ROPE)<1.86 and not walk.gear.installed:
			extra = line("Lina • wspinaj się po soczewkę","Rope • climb for the lens")
		if walk.gear.carrying>=0: extra=line("Puść nad złotym gniazdem","Release above the gold socket")
		if walk.hunter.hunting and walk.decoy<=0: extra=Lang.word(walk.hunter.skin[en])+" • "+Lang.word(walk.hunter.skin[2+en])
		if walk.pos.z>1.2: extra=line("Dotknij trzech złotych pieczęci","Touch three gold seals")+"  %d/3"%walk.pieces
		if walk.trap: extra = line("Słuchacz! A • zwab go echem","Listener! A • send a decoy")
		if not walk.hunter.hunting and walk.callout()>=0 and not walk.trap and not walk.warning() and walk.mode not in [4,5]:
			extra = line("A odwraca uwagę   •   ładunek co 4 s","A distracts   •   recharge 4 s")
		if world.compass and not walk.trap and world.compass.prompt(walk,en)!="": extra=world.compass.prompt(walk,en)
		if walk.hunter.cover: extra=line("Kryjówka • zaczekaj","Hideout • wait")
		if walk.hunter.heard: extra=line("Łowca słyszy głos","Hunter hears voices")
		if walk.passage and walk.passage.gate and not walk.passage.opened and walk.passage.origin.distance_to(walk.pos)<1.9: extra=line("Przytrzymaj fioletowy znak","Hold the violet glyph")
		if walk.hunter.alarm>0: extra=line("Zwiadowca • odciągnij go echem","Scout • distract with echo")
		if walk.warning(): extra = line("STÓJ • nasłuchuje","STOP • listening")
		hints = line("Odepchnij się • A echo • B pauza","Push off • A echo • B pause") if xr else "WASD   •   ← →   •   Q / E   •   SPACE   •   ESC"
		if walk.mode==6 and walk.goal==walk.points.size()-1:
			extra=line("Zatrzymaj się na 3 sekundy","Stop moving for 3 seconds")
			sub="▰".repeat(int(walk.quiet*4))
		if walk.replay and walk.replay.opened and not walk.branch_taken and walk.pos.distance_to(Vector3(0,0,-4))<2.: extra=("←" if walk.replay.side<0 else "→")+"   "+line("Przejście otwarte","Passage open")
		if walk.replay and not walk.replay.opened and walk.pos.distance_to(Vector3(0,0,-2))<1.38:
			extra=line("Lewa na niebieski. Gdy wróci echo, prawa na złoty","Left on blue. At the echo, right on gold")
		if walk.mode==3:
			if walk.cargo_hand<0:
				d=rig.basis.inverse()*(walk.last_safe-walk.pos)
				sub="◈  %.1f m"%d.length()
				extra=line("Dotknij skrzyni przy punkcie zapisu","Touch the case at the checkpoint")
			else: sub+=("    ◈ L" if walk.cargo_hand==0 else "    ◈ R")
		if walk.exploring() and (walk.mode!=3 or walk.cargo_hand>=0):
			var b=walk.basin
			extra=b.hint(not english)
			title=b.RULES[b.region][en]+("  !" if b.alert>0 else ("  ◇" if b.hiding else ""))
			sub="%s  %.1f m"%[arrow,d.length()]
			if b.gallery.taken and walk.ground_height()>1. and (not b.act or not b.act.top or b.done): title=line("Tarcza zdobyta • zejdź rampą","Shield found • take the ramp down")
			elif not b.gallery.taken:
				var ramp_dir:Vector3=rig.basis.inverse()*(b.gallery.foot(b.gallery.run+b.gallery.depth*.5,0)-walk.pos)
				var bearing:=("→" if ramp_dir.x>0 else "←") if absf(ramp_dir.x)>absf(ramp_dir.z) else ("↑" if ramp_dir.z<0 else "↓")
				title+="   ◆ +12 s "+bearing
			if walk.warning(): title=line("STÓJ • nasłuchuje","STOP • listening")
		if walk.trial and not walk.trial.solved:
			var task=walk.trial
			extra=task.hint()
			if task.active:
				top=Lang.word(Atlas.PATHS[zone][en])
				title="×" if task.penalty>0 else task.cue
				sub="◆ %d/3    × %d/3"%[task.leg+1,task.errors]
				hints="L / R  "+task.Words.t(0)+"  •  B" if xr else "Q / E   •   WASD   •   ESC"
		if walk.boss and walk.boss.active:
			top=walk.boss.prompt(en)
			title=""
			sub="▰".repeat(int(walk.boss.strength*8))
			extra=line("Zatrzymaj gest • obie dłonie widoczne","Hold the pose • both hands tracked")
			hints=line("Podnoś dłonie na wysokość klatki","Raise hands to chest height") if xr else line("Q/E • trzymaj, aby opuścić lewą/prawą","Hold Q/E to lower left/right")
		if walk.scene_lock.active:
			title=walk.scene_lock.prompt(en)
			sub="▰".repeat(walk.scene_lock.index)+"▱".repeat(3-walk.scene_lock.index)
			extra=line("Zatrzymaj gest • obie dłonie widoczne","Hold the pose • both hands tracked")
			hints=line("Podnoś dłonie na wysokość klatki","Raise hands to chest height") if xr else line("Q/E • trzymaj, aby opuścić lewą/prawą","Hold Q/E to lower left/right")
		optional65=extra==Lang.word(Atlas.GOAL[walk.mode][en]) and walk.mode not in [4,5,6]
	if ritual and ritual.enabled and panel=="" and ritual.eye.visible:
		hints=ritual.hint(self)
	if room.invites and city and panel=="": extra = line("B • wsiądź do auta #","B • ride with #")+str(room.invites[0])
	if flash_time>0 and panel not in ["key","practice","drill"] and not (walk and (walk.scene_lock.active or (walk.boss and walk.boss.active))): extra = flash
	if panel=="network" and room.profile: sub+="    •    ID %d"%room.profile
	if panel=="reset_profile": extra=line("Utracisz dostęp do tego portfela i roli","You lose access to this wallet and role")
	if room.can_answer():
		var level:=int(room.offer[2])
		var name_level:String= destination(level-14) if level>=38 else line("Stacja 59","Station 59") if level==-1 else (Lang.word(Atlas.PATHS[level][en]) if level>=0 and level<37 else line("Pocztówka","Postcard"))
		top="#%d  •  %s  •  %d s  •  %d/3"%[room.offer[1],name_level,room.seconds_left(),room.offer[4]]
		hints=line("Przytrzymaj X  •  A dołącz   B odrzuć","Hold X  •  A join   B decline") if xr else line("J dołącz • N odrzuć","J join • N decline")
	if coach.message and panel in ["","court","round","key"] and not paused and flash_time<=0 and not room.can_answer() and not room.invites and not journal.failed:
		if zone==0 and panel=="" and guided_pad:
			# Keep the countdown and action live instead of repeating an older cue.
			top="◇   "+coach.t(18)+"   •   %d / 3"%mini(3,game.phase+1)
			sub=guide65.duet_cue(self)
		elif panel=="key": sub=coach.t(18)+"   •   "+coach.message
		elif walk and (walk.scene_lock.active or (walk.boss and walk.boss.active)):
			extra="◇   "+coach.message
		elif not (walk and walk.warning()):
			top="◇   "+coach.message
			if walk and not walk.trap and not walk.gear.hanging and walk.gear.carrying<0 and not walk.hunter.hunting and not (walk.trial and walk.trial.active):
				extra=coach.t(18)+"   •   "+(coach.t(19) if xr else "WASD")
	if journal.failed: extra = Copy22.t("again")
	hud.categories(menu_list() if panel=="top" else [],cursor)
	hud.gentle=setting("quiet_effects")
	if panel=="type":
		if not room.can_answer():
			top=sub
			hints="← ↑ ↓ →    A  •  B" if xr else "← ↑ ↓ →    Space  •  Enter  •  Esc"
		title=""
		sub=""
	if xr and tracking66.ports[1].control and not room.can_answer() and panel in ["top","break","world","level","guide","stats","academy","comfort"]:
		hints=tracking66.text(tracking66.HELP)
	# Retire only the generic station banner. Never hide a guest, coach or invitation.
	if panel=="" and (city or (walk and zone>0)) and not room.guest and not room.can_answer() and top==line("Stacja 59","Station 59").to_upper()+"    /    23  59  59":
		top=""
	var lines65:=[top,title,sub,extra,hints]
	guide65.show(self,lines65,optional65,tip_id65)
	if instrument and panel=="" and not room.can_answer(): lines65=instrument.lines(self)
	if overture and panel=="":
		var stage=overture.tag(overture.code)+"  "+str(overture.leg+1)+"/3" if overture.code>=0 else "59   /   ECHO"
		lines65=[stage,world_title138(overture.world),overture.cue(self),"◇ ".repeat(mini(6,overture.faults)),"L / R" if xr else "Q / E"]
	if road_caption_mode:
		lines65[3]=waves.readable_lines(lines65[3],hud.labels[3].font_size,hud.SAFE_WIDTH/.00158)
	hud.show_text(lines65,panel not in ["","round","mirror","court"],panel in ["garage","shop","try_on","checkout","sets","replace","dummy29","exhibit29"],panel=="type")
	if road_caption_mode:
		for i in [3,4]:
			var y:float=-.615 if i==3 else -.9
			hud.labels[i].position.y=y
			hud.strips[i].position.y=y
			if hud.strips[i].visible:
				var label=hud.labels[i]
				var size=ThemeDB.fallback_font.get_multiline_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.font_size)
				hud.strips[i].scale.y=(size.y*label.pixel_size+.042)/.115
	if panel=="type": hud.show_keys(menu_list(),cursor,key_columns())

func key_columns()->int:
	if panel=="type": return 8 if prompt=="host" else 4
	if panel=="phone": return 4
	if panel=="handset" and street and street.night.page==9: return 3
	return 1

func _unhandled_key_input(e: InputEvent):
	if room.access.category=="CHILD" or not sim or not e is InputEventKey or not e.pressed or e.echo: return
	if waves.keypress(self,e.keycode): return
	if panel in ["practice","drill"] and e.keycode not in [KEY_TAB,KEY_ESCAPE,KEY_ENTER]: return
	if panel=="voyage52":
		if e.keycode in [KEY_ESCAPE,KEY_TAB]: parent_menu()
		elif e.keycode in [KEY_LEFT,KEY_RIGHT]: rig.rotate_y(snap_angle()*(1 if e.keycode==KEY_LEFT else -1))
		return
	if e.keycode==KEY_F and panel in ["","relay52"]:
		relay52.open(self)
		return
	if e.keycode==KEY_P and street and not hunt and panel!="type":
		toggle_handset()
		return
	if e.keycode==KEY_L and panel!="type":
		switch_language()
		return
	if room.can_answer() and e.keycode in [KEY_J,KEY_N]:
		room.answer_level(e.keycode==KEY_J)
		return
	if e.keycode==KEY_TAB or e.keycode==KEY_ESCAPE:
		parent_menu()
	elif panel=="round":
		if e.keycode in [KEY_Q,KEY_E]: strike(int(e.keycode==KEY_E))
	elif panel!="":
		if e.keycode in [KEY_UP,KEY_DOWN]:
			cursor+=key_columns()*(1 if e.keycode==KEY_DOWN else -1)
		elif panel=="type" and e.keycode==KEY_SPACE: select()
		elif e.keycode in [KEY_LEFT,KEY_UP]: cursor -= 1
		elif e.keycode in [KEY_RIGHT,KEY_DOWN]: cursor+=1
		elif e.keycode==KEY_ENTER:
			if panel=="type" and input!="": submit_text()
			else: select()
		elif panel=="type" and e.keycode==KEY_BACKSPACE:
			flash_time=0.
			input=input.left(-1)
		elif panel=="type" and e.unicode>0 and input.length()<entry_limit():
			var c := String.chr(e.unicode).to_lower()
			if c in (HOST_CHARS if prompt=="host" else DIGITS):
				flash_time=0.
				input+=c
		elif panel=="key" and e.keycode>=KEY_1 and e.keycode<=KEY_8:
			cursor=e.keycode-KEY_1
			select()
	elif zone==-1:
		if e.keycode==KEY_ENTER: visit()
		if e.keycode==KEY_LEFT: rig.rotate_y(snap_angle())
		if e.keycode==KEY_RIGHT: rig.rotate_y(-snap_angle())
	elif zone==0: super._unhandled_key_input(e)
	elif street and e.keycode==KEY_SPACE:
		if hunt: hunt.action(self)
		else: street.use(self)
	elif zone in [42,43,49,50,51,52,53,54,55,56] and e.keycode==KEY_SPACE: hunt.action(self)
	elif hunt and e.keycode in [KEY_LEFT,KEY_RIGHT]: hunt.turn(rig,cam,snap_angle()*(1 if e.keycode==KEY_LEFT else -1))
	elif walk:
		if e.keycode==KEY_LEFT: turn(1)
		elif e.keycode==KEY_RIGHT: turn(-1)
		elif e.keycode==KEY_SPACE and not instrument: decoy()
	redraw()

func visit():
	var idx: int=world.station.near
	if idx>=0: go(world.station.STOPS[idx][2])

func turn(signum: int):
	var before := cam.global_position
	rig.rotate_y(signum*snap_angle())
	var after := cam.global_position
	var next: Vector3 = walk.pos+before-after
	if walk.turn_allowed(next): walk.pos = next
	else: rig.rotate_y(-signum*snap_angle())
	walk.release()

func turn_station(signum:int):
	var at:=cam.global_position
	var angle:=signum*snap_angle()
	rig.rotate_y(angle)
	var next:Vector3=world.station.pos+at-cam.global_position
	next.y=0
	if next.length()<=3.43 and next.z<=2.4:
		world.station.pos=next
		rig.position=next+Vector3.UP*offset
	else:
		rig.rotate_y(-angle)
	world.motion.reset()

func decoy():
	if walk and walk.decoy<=0 and stamp-last_echo>=(3 if 15 in walk.kit and not room.guest else 4):
		last_echo = stamp
		if walk.replay: walk.replay.cast()
		if room.guest and not current_id.begins_with("card"): room.send(["echo"])
		walk.trap = false
		walk.decoy = 2.8 if 12 in walk.kit else 2.0
		sound.ring(4,walk.target())

func _process(dt:float):
	if journal: vault30.tick(journal,zone==-1)
	if panel=="dummy29" and lab29.active and not blocked and (not xr or (xr_focused and not checkin.locked)):
		lab29.tick(self,minf(.05,dt))
	if not blocked and (not xr or not checkin.locked) and panel in ["","round","court"]:
		checkin.sample(dt)
		if xr and xr_focused and city and world and world.coast and panel=="": world.coast.terraces.frame(dt,world.coast)

func assisted_step(dt:float,palms:Array,grips:Array,tracked:Array,distance:float):
	var phase:int=game.phase
	var side:=0 if phase==Rules.Phase.RECORD else 1
	var near_pad:=false
	var previous_z:float=game.z
	var previous_misses:int=game.misses
	if guided_pad and phase<Rules.Phase.BRIDGE:
		var approach:float=(Rules.LEFT.z if side==0 else Rules.RIGHT.z)+.48
		var gap:=approach-game.z
		# Ease the stick into the target. Pulling on a rail stays manual.
		if distance<0. and gap<=0. and gap>-.53: distance=maxf(gap,distance*.62)
		near_pad=absf(gap)<=.29
	step(dt,palms,grips,tracked,distance)
	for i in 2:
		if not tracked[i]: pad_pressed[i]=true
		elif grips[i]<.32: pad_pressed[i]=false
		elif grips[i]>.66:
			if not pad_pressed[i] and guided_pad and near_pad and side==i and phase==game.phase and previous_misses==game.misses and absf(game.z-previous_z)<.1:
				if game.strike(side):
					sound.ring(0 if side==0 else 3,Rules.LEFT if side==0 else Rules.RIGHT)
					if side==1: reply=.74
					if not setting("quiet_effects"): input_hand(i).trigger_haptic_pulse("haptic",0,.32,.065,0)
				else: sound.ring(4,Rules.RIGHT)
			pad_pressed[i]=true

func halt_motion():
	road_captions(0)
	if hud: shade_motion(false)
	tracking66.reset()
	if panel=="voyage52": deep52.interrupt()
	wrist.suspend()
	crew.hide_body()
	pad_pressed=[true,true]
	if court: court.interrupt()
	if walk and walk.replay: walk.replay.clear_history()
	if walk and walk.trial and not walk.trial.solved: walk.trial.restart()
	if hunt is Undertow and hunt.trial27 and not hunt.trial27.solved: hunt.trial27.restart()
	if hunt: hunt.palms=[null,null]
	if hunt and zone in range(54,57): hunt.running=false
	if walk:
		walk.scene_lock.hold=0.
		walk.quiet=0.
		if walk.boss:
			walk.boss.hold=0.
			walk.boss.strength=0.
		if world.compass: world.compass.reach=0.
	release_hands()
	if voice: voice.stop()
	if city:
		if phone:
			phone.hold=0.
			phone.lens.hide()
		world.strand.hold=0.
		world.tour.hold=0.
		city.speed=0
		sound.motor.stop()
	if walk: walk.release()
	if world and zone==-1: world.motion.reset()
	down=true
	reset_down=true
	stick=true
	left_safe=false
	right_safe=false

func end_session():
	if journal: vault30.capture(journal)
	room.access.suspended=true
	var denied:bool=room.access.category=="CHILD"
	var online_city:bool=city!=null and room.guest!=0
	room.revoke()
	if denied: room.access.category="CHILD"
	if voice and voice.room:
		voice.listen(false)
		voice.muted.clear()
	if crew:
		for id in crew.actors.keys(): crew.drop(id)
	tournament=0
	invite_people=[]
	input=""
	if online_city or (hunt and hunt.online): enter(-1)
	elif panel in ["type","wait","key","admin","kick","mute","report","gag","ride","invite","follow","lobby","network","signals","hide","ban","reason"]: go("break")

func xr_suspend():
	end_session()
	xr_focused=false
	checkin.interrupt()
	halt_motion()

func xr_resume():
	room.access.suspended=false
	xr_focused=true

var tracking66=preload("res://scripts/tracking66.gd").new()
func input_hand(i:int):
	return tracking66.current(self,i)

func neutral_motion(c)->bool:
	return c.get_vector2("primary").length()<.15 and c.get_float("grip")<.32 and c.get_float("trigger")<.32 and not c.is_button_pressed("primary_click")

func neutral_hand(c)->bool:
	return neutral_motion(c) and not c.is_button_pressed("ax_button") and not c.is_button_pressed("by_button")

func sample_touch(controller)->bool:
	if not controller.get_is_active() or not controller.get_has_tracking_data(): return false
	if not controller.transform.is_finite() or not cam.transform.is_finite(): return false
	# Physical reach is measured from the head, not the initial stage origin.
	if controller.position.distance_to(cam.position)>2.35: return false
	return controller.get_vector2("primary").is_finite() and is_finite(controller.get_float("grip")) and is_finite(controller.get_float("trigger"))

func check_controllers(dt:float,tracked:Array)->bool:
	var was_locked:=checkin.locked
	var centered:=true
	for side in 2:
		var c=input_hand(side)
		# Optical confirmation maps thumb + index to both A and trigger.
		if tracking66.ports[side].control:
			if c.get_vector2("primary").length()>=.15 or c.get_float("grip")>=.32 or c.is_button_pressed("primary_click"): centered=false
		elif not neutral_motion(c): centered=false
	var a:bool=input_hand(1).is_button_pressed("ax_button")
	var b:bool=input_hand(1).is_button_pressed("by_button")
	var x:bool=input_hand(0).is_button_pressed("ax_button")
	var y:bool=input_hand(0).is_button_pressed("by_button")
	if not xr_focused: return false
	if not cam.transform.is_finite():
		if not checkin.locked: halt_motion()
		checkin.interrupt()
		return false
	if checkin.locked:
		if street: street.night.screen.hide()
		hud.show()
		hud.categories([],0)
	if checkin.poll(dt,tracked,centered and not (b or x or y),a):
		if not was_locked:
			# Pause gameplay during the short grace period before the resume gate.
			return tracked[0] or tracked[1]
		halt_motion()
		left_safe=true
		right_safe=true
		calibrate()
		flash_time=0
		hud_delay=0
		redraw()
		print("STATION59 controls ready")
		if OS.has_feature("android"): print("BBU111_READY")
		return false
	if not was_locked: halt_motion()
	for hand in hands: hand.hide()
	hint.hide()
	status.hide()
	if not gate_buttons and checkin.first:
		if x and not (b or a or y) and tracked[0]:
			switch_language()
		if b and not (x or a or y) and tracked[1] and not room.access.gentle():
			var gentle:=not setting("quiet_effects")
			journal.data.quiet_effects=gentle
			journal.data.gentle_drive=gentle
			journal.save()
	gate_buttons=x or b
	var tagline:=line("STACJA 59   /   ZAGINIONA SEKUNDA","STATION 59   /   THE LOST SECOND")
	var info:=line("Zostaw wokół siebie wolne miejsce.
Odpychaj się w grze. Nie uderzaj w podłogę.","Clear the space around you.
Push in VR. Do not hit the real floor.")
	var controls:String="X   "+Lang.NAMES[Lang.index]+"  ‹ ›     B   "+line("Łagodne efekty","Gentle effects")+"  "+on_off(setting("quiet_effects"))
	var left_state:="✓" if tracked[0] else "–"
	var right_state:="✓" if tracked[1] else "–"
	tagline="L  "+left_state+"     •     "+tagline+"     •     R  "+right_state
	if not checkin.first:
		info=line("Sprawdź otoczenie. Mikrofon jest wyłączony.","Check your surroundings. Microphone is off.")
		controls=line("Brak dostępu do ekipy • graj solo","Crew unavailable • play solo")
	hud.gentle=setting("quiet_effects")
	if tracking66.ports[1].control: controls=tracking66.text(tracking66.START)
	hud.show_text([tagline,line("13+ • A potwierdza wiek • strach","13+ • A confirms age • scares"),Lang.word(checkin.reason(int(english))),info,controls],true)
	return false

func _notification(what: int):
	match what:
		NOTIFICATION_APPLICATION_PAUSED: app_active=false
		NOTIFICATION_APPLICATION_RESUMED: app_active=true
		NOTIFICATION_APPLICATION_FOCUS_OUT: app_focused=false
		NOTIFICATION_APPLICATION_FOCUS_IN: app_focused=true
	if what in [NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN] and room:
		room.access.suspended=not (app_active and app_focused and xr_focused)
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if room and is_node_ready(): end_session()
		if xr:
			checkin.interrupt()
			halt_motion()
		else:
			if voice: voice.stop()
			if city: city.speed=0
			if walk: walk.release()

func _physics_process(dt: float):
	if not (sim or xr) or not app_active or not app_focused or (xr and not xr_focused): return
	ride_moving=false
	if xr and (checkin.locked or blocked or not xr_focused or (panel!="" and not spatial_active()) or room.access.category=="CHILD"):
		crew.hide_body()
	room.access.tick(dt)
	gentle_haptics=setting("quiet_effects")
	if room.access.category=="CHILD":
		waves.reset(self)
		deep52.close(self)
		relay52.reset()
		wrist.suspend()
		if street: street.night.screen.hide()
		hud.show()
		if city and hunt: hunt.shell.hide()
		island.hide()
		if world: world.hide()
		if room.active or voice.hear or voice.live or voice.pending: end_session()
		hud.show_text(["",Txt.t(23),"","",""],true)
		return
	if receipt_due>0 and Time.get_ticks_msec()>=receipt_due:
		receipt_due=0
		notice(Txt.t(17),Txt.t(17))
	if not blocked:
		rest_clock+=dt
		if rest_clock>=1200.:
			rest_clock=0.
			notice(Txt.t(19),Txt.t(19))
	room.poll()
	if tournament and zone==-1:
		if room.cup and int(room.cup[0])==tournament:
			if panel=="lobby" and room.cup[3]<=0 and room.cup[4].has(float(room.guest)):
				arcade(int(room.cup[1]),int(room.cup[2]))
		elif (room.cup.is_empty() or int(room.cup[0])!=tournament) and panel in ["lobby","standings","round"] and cup_seen:
			tournament=0
			cup_seen=false
			go("top")
		if room.cup and int(room.cup[0])==tournament: cup_seen=true
	if room.guest and room.tide>=0: room.tide=fmod(room.tide+dt,90)
	if blocked: return
	stamp+=dt
	if playhead>=0 and stamp-last_chord>.34:
		if panel=="tapes" and cursor==playhead:
			sound.ring((playhead+3)%6,rig.position+Vector3.RIGHT)
		playhead=-1
	if stamp-last_rotation>=60:
		journal.rotate()
		last_rotation=stamp
	flash_time-=dt
	if is_instance_valid(preview):
		if panel=="garage": preview.rotation.y=-.72 if setting("quiet_effects") else -.79+.41*sin(stamp*.82)
		else: preview.rotation.y=.55*sin(stamp*1.6)
	hud_delay-=dt
	var axis := Vector2.ZERO
	var move_axis := Vector2.ZERO
	var answering:=false
	var accept := false
	var back:=false
	var menu:=false
	var grips := [0.0,0.0]
	var tracked := [true,true]
	var palms := [Vector3(-.25,1.1,-.28),Vector3(.25,1.1,-.28)]
	if xr:
		if not calibrated and cam.position.y>.65 and not checkin.locked:
			goal_timer+=dt
			if goal_timer>.55:
				calibrated = true
				offset = clampf(1.58-cam.position.y,-.5,.75)
				rig.position.y=offset
				release_hands()
		tracking66.sample(self,dt,tracked)
		if not check_controllers(dt,tracked): return
		if not tracked[0]: left_safe=false
		if not tracked[1]: right_safe=false
		if tracked[0] and not left_safe: left_safe=neutral_hand(input_hand(0))
		if tracked[1] and not right_safe: right_safe=neutral_hand(input_hand(1))
		tracked[0]=tracked[0] and left_safe
		tracked[1]=tracked[1] and right_safe
		axis = input_hand(1).get_vector2("primary") if tracked[1] else Vector2.ZERO
		move_axis = input_hand(0).get_vector2("primary") if tracked[0] else Vector2.ZERO
		if move_axis.length()<.15: move_axis=Vector2.ZERO
		if city and not tracked[0]: city.speed=0
		accept = tracked[1] and input_hand(1).is_button_pressed("ax_button")
		back = tracked[1] and input_hand(1).is_button_pressed("by_button")
		menu = tracked[0] and input_hand(0).is_button_pressed("by_button")
		answering=invite_keys(tracked[0] and input_hand(0).is_button_pressed("ax_button"),accept,back)
		if answering:
			accept=false
			back=false
			menu=false
		for wi in 2:
			if tracked[wi]: grips[wi]=input_hand(wi).get_float("grip")
		if waves.control(self,dt,axis,move_axis,accept,back or menu,grips,tracked): return
		var shortcut:bool=street!=null and not hunt and not answering and not room.can_answer() and tracked[0] and input_hand(0).is_button_pressed("ax_button")
		if street and not hunt and not answering and not room.can_answer() and panel in ["","phone","handset"] and tracked[1]:
			shortcut=shortcut or input_hand(1).is_button_pressed("primary_click")
		var pocket52:bool=tracked[1] and input_hand(1).is_button_pressed("primary_click") and panel in ["","relay52"] and not answering and not room.can_answer() and zone!=0
		if pocket52 and street and not hunt:
			# Keep X for Nightwire, hold left grip + stick click for the field map.
			pocket52=tracked[0] and input_hand(0).get_float("grip")>.55 or panel=="relay52"
		var current := accept or back or menu or shortcut or pocket52
		var closing := panel!=""
		var reading:bool=panel in ["phone","handset"]
		if not down and not spatial_active():
			if menu or (back and (panel!="" or zone!=0)): parent_menu()
			elif pocket52: relay52.open(self)
			elif shortcut: toggle_handset()
			elif accept and panel!="": select()
			elif accept and street and not (room.seat or riding_direct()):
				if hunt: hunt.action(self)
				else: street.use(self)
			elif accept and zone in [42,43,49,50,51,52,53,54,55,56]: hunt.action(self)
			elif accept and walk and not instrument: decoy()
			elif accept and zone==-1: visit()
		down = current
		if closing and panel=="": reset_down=current
		if reading and panel=="":
			# Consume the closing gesture. A held drive stick must return
			# to neutral before it can move the car or the walking rig.
			move_axis=Vector2.ZERO
			left_safe=false
			axis=Vector2.ZERO
			accept=false
			world.motion.reset()
		if axis.length()<.32:
			stick=false
			last_steer=-1.
		if panel=="type" and stick and stamp>=last_steer: stick=false
		if not stick and axis.length()>.72:
			last_steer=stamp+(.48 if stamp-last_steer>.18 else .17)
			stick=true
			var shift := 1 if (axis.x if absf(axis.x)>absf(axis.y) else -axis.y)>0 else -1
			if spatial_active(): pass
			elif panel=="voyage52":
				if absf(axis.x)>.65 and (deep52.valley or deep52.trial.id==52): rig.rotate_y(-shift*snap_angle())
			elif panel in ["practice","drill"]: pass
			elif panel!="" and absf(axis.y)>=absf(axis.x): cursor+=key_columns()*shift
			elif panel!="": cursor+=shift
			elif hunt and absf(axis.x)>.65:
				release_hands()
				hunt.turn(rig,cam,-shift*snap_angle())
			elif city and (room.seat or riding_direct()) and absf(axis.x)>.65:
				city.yaw=wrapf(city.yaw-shift*snap_angle(),-PI,PI)
			elif walk and absf(axis.x)>.65: turn(-shift)
			elif zone==-1 and absf(axis.x)>.65: turn_station(-shift)
		for i in 2:
			if tracked[i]: palms[i] = input_hand(i).position+Vector3.UP*offset
			grips[i] = input_hand(i).get_float("grip") if tracked[i] else 0.
			if tracked[i]: hands[i].basis = input_hand(i).basis
	else:
		move_axis = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_W))-int(Input.is_key_pressed(KEY_S))).limit_length()
		accept = Input.is_key_pressed(KEY_SPACE)
		if waves.control(self,dt,axis,move_axis,accept,false,grips,tracked): return
		if panel=="voyage52":
			grips=[float(Input.is_key_pressed(KEY_Q)),float(Input.is_key_pressed(KEY_E))]
		for i in 2:
			if not Input.is_key_pressed(KEY_Q if i==0 else KEY_E): palms[i].y = 1.94
	for i in 2:
		if xr: tracking66.ports[i].draw(hands[i],tracked[i])
		var trigger136=input_hand(i).get_float("trigger") if xr and tracked[i] else -1.
		if xr and tracked[i] and not tracking66.ports[i].control:
			var item=grip_context()
			var curl=Grip136.fingers(item,grips[i],trigger136)
			island.flex(hands[i],curl.x,curl.y)
			if item>=0 and grips[i]>.35: hands[i].set_meta("contact136",true)
			elif hands[i].has_meta("contact136"): hands[i].remove_meta("contact136")
		else: island.flex(hands[i],grips[i],trigger136)
		if street and not hunt and panel=="" and city.foot and tracked[i]:
			var available22:bool=street.night.focus>=0 or street.night.venue>=0 or street.near
			hands[i].get_child(6).material_override=island.paint(Island.MINT if available22 else (preload("res://scripts/gallery.gd").DYES[glove_id] if glove_id else Island.TEAL))
		if glove_id and not setting("quiet_effects"):
			for j in 3: hands[i].get_child(7+j).scale.z=.038+.012*sin(stamp*4.+j)
	if zone==0 and panel=="":
		if xr:
			rig.position.y = offset
			if not paused and not menu:
				# Grab operates in calibrated space, render the palms in tracking space.
				var distance:float=-move_axis.y*dt*1.65
				if absf(move_axis.y)<.15 and maxf(grips[0],grips[1])<.35:
					distance=rail_motion.sample(palms,tracked,dt,head_point(),Basis.IDENTITY,Vector3.BACK*game.z,0.).z
				else: rail_motion.reset()
				assisted_step(dt,palms,grips,tracked,distance)
				for k in 2:
					if tracked[k]: hands[k].position = input_hand(k).position
				show_contacts(rail_motion,tracked)
			if not reset_down:
				if back:
					restart()
				elif accept: game.cancel()
				elif not answering and tracked[0] and input_hand(0).is_button_pressed("ax_button"): toggle_pause()
			reset_down = down or input_hand(0).is_button_pressed("ax_button")
		else: super._physics_process(dt)
		if game.phase==Rules.Phase.WON:
			if not game.misses and game.loops<=1: journal.mark(Reels.key(0))
			journal.data.marks["signal_end_0_"+str(1 if game.misses==0 else 2)]=true
			if journal.has("level0"): journal.save()
			if journal.mark("level0"):
				equip(1)
				journal.data.equipped=1
				journal.save()
			enter(-1)
			if not journal.data.has("training28") and not room.guest:
				coach.open(self,true)
			else: notice("Odznaka Dzwonnicy!","Bell Tower badge!")
	else:
		for i in 2:
			hands[i].visible = tracked[i] and (spatial_active() or panel in ["","round","court","practice","voyage52"])
			hands[i].position = palms[i]-Vector3.UP*offset
		if panel=="drill":
			var hit:=-1
			for i in 2:
				if xr:
					if tracked[i] and input_hand(i).get_float("trigger")>.65: hit=i
				elif Input.is_key_pressed(KEY_Q if i==0 else KEY_E): hit=i
			coach.sample_drill(dt,move_axis,hit,tracked[0] and tracked[1])
		if panel=="practice":
			var trigger:float=input_hand(1).get_float("trigger") if xr and tracked[1] else 0.
			if not xr:
				axis.x=float(Input.is_key_pressed(KEY_RIGHT))
				grips=[float(Input.is_key_pressed(KEY_Q)),float(Input.is_key_pressed(KEY_E))]
				trigger=grips[1]
			coach.practice(self,dt,move_axis,axis,grips,tracked,palms,accept,trigger)
		if zone==0:
			hint.hide()
			status.hide()
		elif spatial_active():
			spatial_step(dt,palms,tracked,move_axis,axis,accept,back or menu)
		elif panel=="voyage52":
			deep52.step(self,dt,palms,grips,tracked,move_axis,accept)
		elif zone==-1:
			gallery.animate(stamp,setting("quiet_effects"))
			if panel=="mirror": gallery.reflect(crew,cam,[palms[0]-Vector3.UP*offset,palms[1]-Vector3.UP*offset],tracked,shop.saved,offset,dt,tracking66)
			if panel=="round": round_tick(dt,palms,tracked)
			if panel=="court": court_tick(dt,palms,grips,tracked)
			if panel=="":
				world.station.step(rig,palms,grips,tracked,move_axis,dt,offset,head_point())
				show_contacts(world.motion,tracked)
			world.shadow.visible = not setting("quiet_effects") and fmod(stamp,17)>14.2
			world.quiet_clue.visible=setting("quiet_effects") and not journal.has(Reels.key(36))
			var clue:Node3D=world.quiet_clue if world.quiet_clue.visible else world.shadow
			if clue.visible and panel=="" and cam.global_basis.z.dot((cam.global_position-clue.global_position).normalized())>.89:
				journal.mark("watch")
				discover(36)
			world.friend.position.y = .87+.06*sin(stamp*3)
			world.friend.scale = Vector3(.42,.31,.27)*(1+.12*journal.data.pet)
			if journal.has("bike"): add_bike()
			for i in 6:
				world.dials[i].visible=panel=="music"
				world.dials[i].position.y = .8+(.13 if panel=="music" and cursor==i else 0.)
		elif panel=="":
			if hunt:
				var active_hunt=hunt
				if zone<54: move_axis=ground_axis(dt,move_axis,palms,tracked)
				hunt.tick(self,dt,move_axis,palms,grips,tracked)
				if zone<54 and hunt==active_hunt and panel=="": show_contacts((hunt.shell if city else world).motion,tracked)
			elif instrument: instrument.play(self,dt,move_axis,palms,grips,tracked,accept)
			elif overture: overture.play(self,dt,move_axis,grips,tracked)
			elif walk: trail_tick(dt,move_axis,palms,grips,tracked)
			elif city: city_tick(dt,move_axis,accept,palms,tracked)
	if zone==0 and panel=="":
		bell_demo(dt)
		hint.visible=not guided_pad
		status.visible=hint.visible
	relay52.tick(self,dt)
	if hunt and city:
		hunt.safe=setting("quiet_effects")
		hunt.shell.animate(stamp,rig.position,hunt.safe)
	elif world and not spatial_active(): world.animate(stamp,rig.position,setting("quiet_effects"))
	if world and world.horizon and panel=="" and not hunt:
		var danger:bool=walk.hunter.hunting if walk else city.chasing
		world.horizon.tick(stamp,rig.position,env,danger,setting("quiet_effects"))
	if xr and (panel=="" or spatial_active()) and not paused and cam.transform.is_finite():
		var air:bool=spatial_air() or (walk!=null and walk.lift>.08) or (zone==-1 and world.motion.height>.08)
		crew.local_pose(rig,cam,hands,tracked,offset,dt,city!=null and not hunt and not city.foot,air,tracking66.body_enabled and tracking66.allowed,tracking66)
		tracking66.body_status=crew.local_body.pose_solver.quality
	elif xr: crew.hide_body()
	var channel:=37 if walk and current_id.begins_with("card") else zone
	room.pose(dt,channel,rig.position,rig.basis*cam.position,rig.basis*hands[0].position,rig.basis*hands[1].position,cam.global_rotation.y,rig.rotation.y,post)
	crew.update(room,channel,rig.position,dt)
	if xr:
		var moving:bool=move_axis.length()>.2 or (city and absf(city.speed)>1.)
		if world and world.motion.drift.length()>.3: moving=true
		if spatial_active(): moving=moving or spatial_moving()
		if walk: moving=moving or absf(walk.gear.last_velocity)>.12 and walk.gear.hanging or absf(walk.flight)>.2
		shade_motion(ride_moving or (setting("shade_edges") and (panel in ["","voyage52"] or spatial_active()) and moving))
	coach.tick(self,dt)
	if waves.mode==1 or (waves.mode==2 and (hunt or spatial_active())): wrist.follow(self,dt,tracked[0],waves.mode==2)
	else: wrist.suspend()
	if hud_delay<=0:
		hud_delay=.07
		redraw()

func shade_motion(enabled:bool):
	hud.edge_shade(enabled)
	# The arena and the city hide their HUD. Comfort must remain visible.
	if hud.shade and hud.shade.get_parent()==hud: hud.shade.reparent(cam,false)

func riding_direct()->bool: return false

func map_crew()->Array: return []
func map_destination(p:Vector3)->Vector3: return p
func spatial_active()->bool: return false
func spatial_moving()->bool: return false
func spatial_air()->bool: return false
func spatial_step(_dt,_palms,_tracked,_move,_axis,_action,_back): pass

func trail_tick(dt: float, axis: Vector2, hands_in: Array, grips: Array, tracked: Array):
	walk.gear.assist112=setting("short_reach")
	var delta: Vector3 = walk.pull(hands_in,grips,tracked,dt,rig.basis,head_point(),axis.length()>.2)
	if axis.length()<.15: blink_ready=true
	if axis.length()>.2 and not walk.gear.hanging:
		axis=axis.limit_length()
		walk.pace=Vector3.ZERO
		delta = Vector3(axis.x,0,-axis.y)*dt*(1.72 if setting("slow_walk") else 2.7)
		if setting("blink_step") and not room.guest:
			delta=Vector3(axis.x,0,-axis.y).normalized()*.74 if blink_ready and axis.length()>.55 else Vector3.ZERO
			if delta.length()>.2: blink_ready=false
	if room.guest: offline_run=false
	walk.shared_clock = room.guest!=0 and not current_id.begins_with("card")
	if walk.shared_clock:
		walk.hunter.shared=room.hunts.get(str(zone),[])
		if room.relays.has(float(zone)): walk.shield=maxf(walk.shield,.25)
		if walk.hunter.signal_noise>0 and stamp-room.last_alert>.27:
			room.send(["sound"])
			room.last_alert=stamp
	if walk.shared_clock: walk.beat_clock=room.tide
	var speed := 2.0 if room.admin and room.powers[2] else 1.0
	var contact := [null,null]
	for i in 2:
		if tracked[i]:
			var hand:Vector3=hands_in[i]
			if setting("short_reach"): hand+=(hand-Vector3(0,1.22,0)).limit_length(.5)*.42
			contact[i]=rig.basis*hand+Vector3.UP*walk.lift
	for row in room.team:
		if walk.shared_clock and int(row[0])!=room.guest and int(row[1])==zone and row[8].size()==3:
			var p = row[8]
			if walk.pos.distance_to(Vector3(p[0],p[1],p[2]))<=6:
				walk.decoy = maxf(.16,walk.decoy)
				walk.trap = false
	if walk.passage: walk.passage.tick(self,dt,contact)
	walk.hunter.heard=voice.live and not room.quiet and voice.loud()
	var episodes:int=walk.hunter.total
	walk.hunter.crowd=0
	for other in crew.actors.values():
		if other.root.position.distance_to(walk.pos)<2.8: walk.hunter.crowd+=1
	walk.link_trial()
	walk.trial_grips=grips
	if walk.trial: walk.trial.controls(self,tracked)
	var previous:Vector3=walk.pos
	var result: String = walk.move(dt,rig.basis*delta*speed,contact,speed,setting("blink_step") and not room.guest and delta.length()>.7)
	rig.position = walk.pos+Vector3.UP*(offset+walk.lift+walk.ground_height())
	show_contacts(walk.motion,tracked)
	sound.footsteps(walk,previous.distance_to(walk.pos),setting("quiet_effects"))
	if ritual and result not in ["caught","win"]: ritual.tick(self,dt,contact,previous.distance_to(walk.pos))
	world.tune(walk.scene_lock,contact)
	if result=="caught" and walk.replay: walk.replay.clear_history()
	else: loop_tick(dt,contact)
	if world.compass and result!="caught":
		var compass=world.compass
		compass.quiet=setting("quiet_effects")
		if compass.step(walk,dt,contact):
			sound.ring(compass.lit+1,compass.mark.position)
			if compass.finished:
				journal.mark("light"+str(zone))
				notice("Ocalone światło • "+str(journal.total("light"))+"/35",Lang.word("Light rescued • ")+str(journal.total("light"))+"/35")
			else: notice("Światła %d/3"%compass.lit,Lang.word("Lights %d/3")%compass.lit)
	for i in 3:
		world.seals[i].material_override=island.paint(Island.MINT if walk.chamber else (Island.BRASS if i==(walk.pieces+zone)%3 else Island.DARK))
	if episodes!=walk.hunter.total and not setting("quiet_effects"):
		sound.ring([4,1,0,2][walk.hunter.last_scare],walk.pos+Vector3(1,1,2))
		world.shade.position=walk.pos+rig.basis*Vector3(1.7,0,-3.3)
		world.shade.rotation.y=rig.rotation.y
	world.shade.visible=not setting("quiet_effects") and walk.hunter.sudden>0 and walk.hunter.last_scare in [0,1]
	if not setting("quiet_effects") and walk.hunter.sudden>0 and walk.hunter.last_scare==2: world.lantern.light_color=Color("f64553")
	else: world.lantern.light_color=world.glow
	var gear = walk.gear
	if gear.tapped and xr and not setting("quiet_effects"):
		for i in 2:
			if tracked[i]: input_hand(i).trigger_haptic_pulse("haptic",0,.14,.035,0)
	if gear.installed:
		if walk.shared_clock and not world.lens.has_meta("fired"):
			world.lens.set_meta("fired",true)
			room.send(["relay"])
		world.lens.position=gear.SOCKET+Vector3.UP*.14
		if journal.mark(trail_mark("lens")):
			sound.ring(5,world.lens.position)
			notice("Odzyskano soczewkę","Lens restored")
	elif gear.carrying>=0: world.lens.position=walk.pos+contact[gear.carrying]
	else: world.lens.position=gear.LENS
	walk.link_trial()
	world.token.visible=not walk.trial or walk.trial.solved
	world.token.position = walk.target()+Vector3.UP*((walk.basin.gallery.elevation(walk.target()) if walk.exploring() else 0.)+1.1+.05*sin(stamp*3))
	world.token.rotation.y = stamp*1.4
	world.token.material_override = island.paint(Island.BRASS if walk.lit() else Island.DARK)
	world.monster.position = walk.target() if walk.trap else walk.sentry()
	if walk.exploring(): world.monster.position.y+=walk.basin.gallery.elevation(world.monster.position)
	world.monster.visible = walk.decoy<=0 and not (walk.boss and walk.boss.active)
	if world.monster.visible: world.apparition.animate(stamp,walk.hunter.hunting,setting("quiet_effects"))
	world.monster.rotation.y = atan2(walk.pos.x-world.monster.position.x,walk.pos.z-world.monster.position.z)
	world.gem.visible = not walk.found
	world.egg.visible = not walk.hidden
	var close: bool = walk.sentry().distance_to(walk.pos)<(4.5 if 17 in walk.kit else 2.8)
	if close and not was_close: sound.ring(4,walk.sentry())
	was_close = close
	match result:
		"fault": sound.ring(0,walk.pos)
		"tick27": sound.ring(2,walk.pos)
		"tune","note","duel","pickup": sound.ring(1+walk.scene_lock.index,walk.target())
		"vanquished":
			journal.mark(trail_mark("boss"))
			sound.ring(5,walk.pos)
			var ending=walk.boss.messages()[walk.sector]
			notice(ending[0],ending[1])
		"decoded":
			journal.mark(trail_mark("radio"))
			sound.ring(5,walk.pos)
			notice(walk.scene_lock.LINES[walk.sector][1][0],walk.scene_lock.LINES[walk.sector][1][1])
		"seal": sound.ring(1+walk.pieces,walk.seal())
		"chamber":
			journal.mark(trail_mark("vault"))
			sound.ring(5,walk.pos)
			notice("Odkryto tajną audycję","Secret broadcast discovered")
		"core":
			if walk.replay and offline_run and not room.guest and walk.count==walk.checkpoint[2]:
				journal.data.checkpoint=Bookmark.snapshot(walk,world.compass.lit)
				journal.save()
			if walk.count==1 or (not walk.returning and walk.goal==walk.points.size()-2):
				var story=walk.scene_lock.LINES[walk.sector][0 if walk.count==1 else 2]
				notice(story[0],story[1])
			sound.ring(walk.count%4,rig.position)
			if xr and not setting("quiet_effects"): input_hand(walk.last_hand).trigger_haptic_pulse("haptic",0,.28,.05,0)
		"egg":
			if current_id.begins_with("card"):
				journal.mark("postcard/"+post)
				notice("Ślad na pocztówce","Postcard trace")
			else: discover(zone)
		"find":
			sound.ring(5,rig.position)
			notice("Sekretny odłamek!","Secret shard!")
		"caught":
			sound.ring(4,rig.position)
			notice("Złapany • A odciąga Słuchacza","Caught • A sends a decoy")
		"win":
			sound.ambience(-1)
			if walk.replay and offline_run and not room.guest: journal.data.erase("checkpoint")
			if route120: journal.data.marks["signal_end_%d_%d"%[zone,route120]]=true
			last_result=journal.complete(0,current_id,walk.time,walk.falls==0,walk.found,not walk.resumed)
			prize = "%.2f s    +%d XP   +%d ★"%[walk.time,last_result[0],last_result[1]]+("   ◆" if walk.found else "")+("   ↑" if last_result[2] else "")
			sound.ring(3,rig.position)
			go("win")

func city_tick(dt: float, axis: Vector2, brake: bool, palms:=[Vector3.ZERO,Vector3.ZERO], tracked:=[false,false]):
	if room.guest and room.tide>=0:
		city.time = room.tide
	var result := ""
	var was_riding:=riding_direct() or room.seat!=0
	var before_ride:Vector3=city.pos
	var riding92:bool=has_method("passenger92") and call("passenger92",dt,brake)
	if was_riding:
		axis=Vector2.ZERO
		city.speed=0.
		city.stride=Vector3.ZERO
		world.motion.reset()
		if room.seat:
			if brake: room.send(["ride",0])
			else:
				for row in room.team:
					if int(row[0])==room.seat and row[3].size()==10:
						var p=row[2]
						if not city.follow_seat(Vector3(p[0],p[1],p[2]),float(row[9]),dt,.82,xr): room.send(["ride",0])
						city.flooded=city.remaining()<24
						break
		ride_moving=not city.pos.is_equal_approx(before_ride)
	else:
		if not city.foot and setting("gentle_drive"): axis*=.65
		if city.foot and not brake and axis.length()<.2:
			var stride:Vector3=world.motion.sample(palms,tracked,dt,head_point(),rig.basis,city.pos,0.)
			city.stride=stride.limit_length(2.8*dt)
			show_contacts(world.motion,tracked)
		else: world.motion.reset()
		if street and street.ferry.tick(self,dt,brake):
			city.impact=0.
		elif street and street.drive.running:
			city.impact=0.
			street.drive.drive(self,dt,axis,brake)
		else:
			result = city.tick(dt,axis.y,axis.x,brake)
			if street and city.road35 and absf(city.speed)<.48 and city.pos.distance_to(street.drive.goal)<2.55:
				street.drive.launch(city,setting("gentle_drive"))
		if city.impact>1.8:
			sound.ring(0,city.pos+Vector3.UP)
			if xr and not setting("quiet_effects"):
				for side in 2:
					var control=input_hand(side)
					if control.get_has_tracking_data(): control.trigger_haptic_pulse("haptic",0.,minf(.42,.055*city.impact),.07,0.)
	var search=world.strand
	var passenger:=riding92 or room.seat!=0
	if search.tick(city,world.port_view,passenger,palms,tracked,dt,stamp,setting("quiet_effects")):
		journal.mark("castaway"+str(search.step-1))
		sound.ring(search.step+2,city.pos)
		if search.step==3: notice("Załoga uratowana","Crew rescued")
		else: notice("Rozbitkowie","Castaways")
	if world.tour.mode<0 and not search.active(city,passenger) and world.port_view.radio(city,dt,passenger):
		sound.ring(world.port_view.radio_step,city.pos)
		if world.port_view.radio_step==4:
			journal.mark("lighthouse")
			notice("Ostatni prom","The last ferry")
		else: notice("Nadajnik","Transmitter")
	rig.position = city.pos+Vector3.UP*(offset+(street.drive.height if street else 0.))
	rig.rotation.y = city.yaw
	var unavailable: int = city.unavailable if city.online or city.shared81 else city.load_mask
	world.coast.update(city.pos)
	if street:
		street.update(self,dt)
		street.board.tick(self,dt,tracked[1])
	var city_hands:=[rig.basis*palms[0],rig.basis*palms[1]]
	var event:String=world.tour.tick(world,journal,city,passenger,dt,city_hands,tracked)
	if event!="": sound.ring(4 if event=="cancel" else 3,city.pos)
	match event:
		"cancel": notice("Misja przerwana • spróbuj ponownie","Mission failed • try again")
		"wave": notice("Ocalone światła","Rescued lights")
		"restored": notice("Wszystkie latarnie świecą","All beacons restored")
		"finish":
			prize="%.2f s"%world.tour.time
			flash=prize
			flash_time=4.
	phone.tick(self,dt)
	if not city.flooded and city.pos.z< -56 and city.pos.z> -64 and absf(city.pos.x)<3 and absf(city.speed)<.35:
		cinema_hold+=dt
		if cinema_hold>=2 and not journal.has(Reels.key(39)): discover(39)
	else: cinema_hold=0.
	world.port_view.update(city,stamp)
	if street and street.life.law.level:
		world.port_view.cop.show()
		world.port_view.cop.position=world.port_view.chart(street.life.law.cars[0].body.position)
	if street and (city.road35 or street.life.event.active or street.life.route>=0):
		var gps=world.port_view.dots[0]
		gps.show()
		gps.position=world.port_view.chart(street.drive.goal if city.road35 else street.life.destination(city))
	world.port_view.vault_update(world,city,stamp,setting("quiet_effects"))
	dash.visible=not city.foot or riding92
	dash.position.x=-.58 if riding92 else 0.
	cabin35.visible=true
	if street:
		var drive=street.drive
		if not drive.running: drive.free_view(city)
		cabin35.visible=not drive.cockpit.visible
		if not cabin35.visible: world.port_view.mirror.hide()
	if dash.visible and cabin35.visible:
		console65.sample(city.speed,0. if room.seat else axis.x,dt)
	if city.foot: sound.motor.stop()
	else: sound.engine(city.pos,city.speed)
	if city.foot and not world.parked:
		world.parked=crew.vehicle(world,city.mode==1,city.vehicle,street.life.blocks.PAINT[city.paint34] if street else "")
		world.parked.position=city.parking
		world.parked.rotation.y=city.parked_yaw
	elif not city.foot and world.parked:
		world.parked.queue_free()
		world.parked=null
	if world.parked:
		world.parked.position=city.parking
		world.parked.rotation.y=city.parked_yaw
		# Do not put the driver's head inside the parked roof after exiting.
		world.parked.visible=city.parking.distance_to(city.pos)>1.95
	world.cruiser.visible=city.chasing
	if city.chasing:
		world.cruiser.position=city.police
		world.cruiser.rotation.y=atan2(city.police.x-city.pos.x,city.police.z-city.pos.z)
		world.siren.material_override=island.paint(Island.CORAL if setting("quiet_effects") or sin(stamp*5)>0 else "72bdff")
	for i in 3:
		var marker=world.jobs[i]
		marker.visible=city.job!=7 and i<Tide.SITES[city.job].size() and city.active_site(i)
		if marker.visible:
			var color:String=Island.MINT
			if city.job==5 and city.deciphered: color=Island.MINT if city.actual==i else Island.CORAL
			if city.job==6: color=["37eed1","ffbf57","fb90c4"][i]
			marker.material_override=island.paint(color)
			for k in 3: marker.get_child(k).visible=city.job not in [5,6] or k<=i
			marker.position=Tide.SITES[city.job][i]+Vector3.UP*(1+.1*sin(stamp*3))
			marker.rotation.y=stamp
	for i in 3: world.cargo[i].visible = not city.job and not (unavailable & (1<<i)) and (i!=2 or not city.flooded or city.vehicle in [5,7,11])
	world.water.position.y = .18 if city.flooded else -1
	match result:
		"lost": city_message("lost")
		"deliver":
			reward_port(city.paid)
			journal.data.garage=city.config()
			journal.data.marks["cargo"+str(city.paid)]=true
			if not journal.save(): return
			sound.ring(3,rig.position)
			notice("Ładunek dostarczony!","Delivered!")
		"alarm","water":
			sound.ring(4,rig.position)
			notice("Woda zalewa Dno!","Low town flooded!")
		"cargo": sound.ring(1,rig.position)
		"decoy": notice("Fałszywy adres • zgub patrol","False address • escape the patrol")
		"banked": sound.ring(3,rig.position)

func city_message(message: String):
	match message:
		"lost": notice("Misja przerwana • spróbuj ponownie","Mission failed • try again")
		"submerged": notice("Podjedź do suchego brzegu","Reach dry ground before exiting")
		"brake": notice("Najpierw zahamuj","Brake before exiting")
		"busy": notice("Wróć do garażu bez ładunku i misji","Return empty without a mission")
		"funds": notice("Za mało monet","Not enough coins")
		"walk": notice("Podejdź bliżej auta","Approach the car")
		"ok": sound.ring(3,rig.position)

func city_action(op:String,idx:=-1):
	if street and street.ferry.crossing: return
	if not city: return
	if city.online:
		room.send([op] if idx<0 else [op,idx])
		go("")
	else:
		var before=journal.snapshot(city)
		var msg:String=city.action(op,idx)
		if msg=="ok":
			if not journal.commit(before,city): return
			if street: street.life.blocks.refresh(self)
			go("")
		city_message(msg)

func wear(id:int):
	if id and journal.progress()<Wardrobe.required(id):
		notice("Odkrywaj kolejne ślady","Find more traces")
		return
	var before=journal.snapshot()
	journal.data.hat=id
	if not journal.commit(before): return
	worn=id
	sync_outfit()
	sound.ring(3,rig.position)
	notice("Zapisano strój","Outfit saved")

func reward_port(id:int):
	journal.award(2,"port"+str(id))
	if id==10: journal.mark("heist")
	if id==14: journal.mark("fog_vault")
	if id in [11,12,13]: journal.mark("midnight"+str(id))

var demo_idle=0.
var demo_stage=-1
var demo_hand
var ticket120
func bell_demo(dt):
	if demo_hand==null:
		demo_hand=island.shape(island,Vector3.ZERO,Vector3(.13,.08,.18),"37eed1","gem")
		ticket120=Label3D.new()
		island.add_child(ticket120)
		ticket120.pixel_size=.0025
		ticket120.position=Vector3(0,1.91,-4.6)
		ticket120.text="59   ◇   M _ R A"
	if demo_stage!=game.phase:
		demo_idle=0.
		demo_stage=game.phase
	demo_idle+=dt
	ticket120.visible=game.phase==Rules.Phase.BRIDGE
	demo_hand.visible=not paused and game.phase<Rules.Phase.BRIDGE and (demo_idle>5 or game.misses>0) and not journal.data.get("no_tips28",false)
	if demo_hand.visible:
		var rise=.28
		if demo_idle>12 or game.misses>=2: rise=.15+.15*cos(demo_idle*TAU/Rules.BEAT)
		demo_hand.position=(Rules.LEFT if game.phase==Rules.Phase.RECORD else Rules.RIGHT)+Vector3.UP*rise
