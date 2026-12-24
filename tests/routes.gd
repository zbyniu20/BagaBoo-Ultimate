extends SceneTree
const Atlas = preload("res://scripts/atlas.gd")
const Walk = preload("res://scripts/walk.gd")
const Locks = preload("res://scripts/locks.gd")
const Journal = preload("res://scripts/journal.gd")
const Tide = preload("res://scripts/tide.gd")
var checks := 0
var faults := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		printerr("FAIL "+label)
		faults += 1

func travel(id: int, hz: int):
	var level = Walk.new(Atlas.PATHS[id][2],Atlas.PATHS[id][3],id)
	var dt := 1.0/hz
	var hands := [Vector3.LEFT*.18+Vector3.UP*1.1,Vector3.RIGHT*.18+Vector3.UP*1.1]
	var grasp := [0.0,0.0]
	var last_decoy := -5.0
	var valid := [true,true]
	# Simulated alternating arm pulls. Read only visible objectives and danger.
	for frame in range(120*hz):
		var direction: Vector3 = level.target()-level.pos
		var d := direction.normalized() if direction.length()>.24 else Vector3.ZERO
		if level.warning(): d = Vector3.ZERO
		if level.time-last_decoy>=4 and (level.trap or level.sentry().distance_to(level.pos)<1.6):
			level.decoy = 2.0
			level.trap = false
			last_decoy = level.time
		var hand := (frame/14)%2
		grasp[hand] = 0.0
		grasp[1-hand] = 0.0
		hands[1-hand] = Vector3.UP*1.1
		hands[hand]=Vector3.UP*.55-d*dt*.94*(frame%14)
		if level.mode==6 and d.is_zero_approx(): hands[hand]=Vector3.UP*1.1
		var lock=level.scene_lock
		if lock.active:
			var requested:int=lock.pattern[lock.index]
			for i in 2: hands[i]=Vector3.UP*(1.55 if requested in [i,2] else .95)
		var delta: Vector3 = level.pull(hands,grasp,valid,dt)
		level.move(dt,delta,hands)
		if level.completed: break
	check(level.completed,"%d at %dHz. target %s pos %s"%( [id,hz,level.target(),level.pos] ))

func _initialize():
	for hz in [72,90]:
		for i in range(1,36): travel(i,hz)
		var city := Tide.new()
		var dt: float = 1.0/hz
		for i in range(hz*12):
			city.tick(dt,1,0,city.load_mask!=0)
			if city.load_mask and is_zero_approx(city.speed): break
		check(city.load_mask==4,"pickup")
		for i in range(hz*13):
			if city.tick(dt,-1,0,false)=="deliver": break
		check(city.paid==4 and not city.load_mask,"bank cargo")
		var flood := Tide.new()
		for i in range(hz*70): flood.tick(dt,1,0,flood.time>4.5)
		check(flood.pos==Vector3.ZERO and not flood.load_mask,"flood")
	var reserved := {}
	for door in 7:
		for id in 30:
			var gate := Locks.new()
			gate.setup(door,id+1,reserved)
			var other := Locks.new()
			other.setup(door,id+1)
			check(other.answer==gate.answer and other.clues==gate.clues,"profile repeat")
			check(not gate.press(0) and not gate.press(9),"invalid")
			for c in gate.answer: check(gate.press(int(c)),"valid")
			check(not gate.press(1) and gate.step==6,"done")
	check(reserved.size()==210,"distinct")
	for n in 10000:
		var s := Atlas.postcard(n)
		check(Atlas.from_card(s)!="" and Atlas.from_card(s.left(6)+"X")=="","postcard")
	var path := "user://test-journal-%d.json"%OS.get_process_id()
	var logbook := Journal.new(path)
	logbook.mark("lock6")
	logbook.finish("1",4,true,true)
	logbook.finish("1",7,false,false)
	check(logbook.stars()==4 and logbook.best("1")=="4.00 s","progress")
	var corrupt := FileAccess.open(path,FileAccess.WRITE)
	corrupt.store_string("{")
	corrupt.close()
	var restored := Journal.new(path)
	check(restored.has("lock6") and restored.has("1"),"recover")
	restored.data.marks.recent=true
	var pending:=FileAccess.open(path+".new",FileAccess.WRITE)
	pending.store_string(JSON.stringify(restored.data))
	pending.close()
	var resumed:=Journal.new(path)
	check(resumed.has("recent") and not FileAccess.file_exists(path+".new"),"valid interrupted save before stale backup")
	check(resumed.save() and Journal.new(path).has("recent"),"second save after recovery")
	for suffix in ["",".bak"]: DirAccess.remove_absolute(path+suffix)
	print("Routes & profile ",checks-faults,"/",checks)
	quit(1 if faults else 0)
