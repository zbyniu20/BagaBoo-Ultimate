extends SceneTree
# Deterministic VR input. Use public controls, read the current target, and send
# only palm positions, grip, and the same lure action as a controller.
var app
var passed := 0
var faults := 0

func _initialize():
	call_deferred("run")

func check(ok: bool, label: String):
	if ok: passed+=1
	else:
		printerr("FAIL "+label)
		faults+=1

func choose(i):
	app.cursor = i
	preload("station_nav.gd").choose(app)

func run():
	for hz in [72,90]:
		await voyage(hz)
	print("Journey ",passed,"/",passed+faults)
	quit(1 if faults else 0)

func voyage(hz: int):
	var path := "user://journey-%d-%d"%[OS.get_process_id(),hz]
	app = preload("res://scenes/station.tscn").instantiate()
	app.journal = preload("res://scripts/journal.gd").new(path)
	app.medal = preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	var dt := 1./hz
	var ok := [true,true]
	var hands := [Vector3(-.49,1.04,-.5),Vector3(.49,1.34,-.53)]
	for cycle in 20:
		for i in 20:
			hands[0].z=-.025*(i+1)
			app.step(dt,hands,[0.,0.],ok)
		app.step(dt,hands,[1.,0.],ok)
		for i in 20:
			hands[0].z+=.025
			app.step(dt,hands,[1.,0.],ok)
		if cycle==6:
			for i in 4*hz:
				if app.game.in_sync(): break
				app.step(dt,hands,[0.,0.],ok)
			hands[1].y=1.12
			app.step(dt,hands,[0.,0.],ok)
			hands[1].y=1.34
			for i in hz: app.step(dt,hands,[0.,0.],ok)
	app._physics_process(dt)
	check(app.has_badge and app.zone==-1,"bell to station")
	if app.panel=="practice": app.parent_menu()
	for id in range(1,36):
		print("Journey route ",id," @ ",hz)
		if id<30:
			choose(0)
			choose(id/5)
			choose(id%5)
		else:
			choose(1)
			choose(id-30)
			var sequence: String = app.puzzle.answer
			for c in sequence: choose(int(c)-1)
		if app.zone!=id:
			check(false,"entry "+str(id))
			break
		if not play_route(id,hz,dt,ok): break
		choose(2)
		await process_frame
	var reloaded = preload("res://scripts/journal.gd").new(path)
	var count := 0
	for i in 36: count+=int(reloaded.has("level"+str(i)))
	check(count==36,"all clears persist %d / %dHz"%[count,hz])
	await after_tour()
	app.queue_free()
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(path+ext): DirAccess.remove_absolute(path+ext)

func after_tour():
	pass

func play_route(id:int,hz:int,dt:float,ok:Array)->bool:
	var palms := [Vector3.UP*1.1,Vector3.UP*1.1]
	var grip := [0.0,0.0]
	for frame in range(hz*120):
		app.stamp+=dt
		var delta: Vector3 = app.walk.target()-app.walk.pos
		var d := delta.normalized() if delta.length()>.24 else Vector3.ZERO
		if app.walk.warning(): d=Vector3.ZERO
		if app.walk.trap or app.walk.sentry().distance_to(app.walk.pos)<1.6:
			app.decoy()
		var hand := (frame/14)%2
		grip[hand]=0.0
		grip[1-hand]=0.0
		palms[1-hand]=Vector3.UP*1.1
		palms[hand]=Vector3.UP*.55-d*dt*.94*(frame%14)
		if app.walk.mode==6 and d.is_zero_approx(): palms[hand]=Vector3.UP*1.1
		var lock=app.walk.scene_lock
		if app.walk.boss and app.walk.boss.active: lock=app.walk.boss
		if lock.active:
			var requested:int=lock.pattern[lock.index]
			if lock==app.walk.boss and lock.release: requested=3
			for i in 2: palms[i]=Vector3.UP*(1.55 if requested in [i,2] else .95)
		var axis:=Vector2.ZERO
		var c=app.walk.trial
		if c and not c.solved and delta.length()<1.39:
			var driver=preload("crossing_driver.gd")
			var gap:Vector3=driver.position(c)-app.walk.pos
			if gap.length()>.048: axis=Vector2(gap.x,-gap.z).normalized()
			palms=driver.hands(c,app.walk.pos) if gap.length()<.10 else [Vector3.UP*1.35,Vector3.UP*1.35]
			if c.id==17 and c.phase<c.leg+2: palms=[Vector3.UP*1.35,Vector3.UP*1.35]
		if app.walk.exploring() and not app.walk.warning():
			axis=Vector2(d.x,-d.z)
			palms=preload("act_driver32.gd").palms(app.walk)
		app.trail_tick(dt,axis,palms,grip,ok)
		if app.panel=="win": break
	check(app.panel=="win" and app.journal.has("level"+str(id)),"route %d at %d"%( [id,hz] ))
	if app.walk.boss: check(app.walk.boss.done and app.journal.has("boss"+str(id)),"duel cleared")
	if app.walk.mode==3: check(app.walk.delivered,"delivered in campaign")
	if app.panel!="win":
		var c=app.walk.trial
		printerr("failure context ",[app.journal.data.seed,id,app.walk.goal,app.walk.count,app.walk.pos,app.walk.falls,[c.id,c.phase,c.value,c.errors,c.cue] if c else null])
		return false
	return true
