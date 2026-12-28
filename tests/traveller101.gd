extends "journey.gd"
# Compare genuine label contents in English and Polish, not the generator.
var doors:=0
var digits:=0
var poses:=0

func row(i:int)->String:
	var label=app.hud.labels[i]
	return label.text.strip_edges() if label.is_visible_in_tree() and label.modulate.a>.1 else ""

func press(code:int):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	app._unhandled_key_input(e)

func menu(number:int):
	var count:=0
	while app.cursor!=number and count<16:
		press(KEY_RIGHT)
		count+=1
	if app.cursor!=number:
		check(false,"menu "+app.panel)
		return
	press(KEY_ENTER)

func decode(text:String,n:int)->int:
	var rows:=text.split("\n",false)
	if rows.size()!=2 or not rows[0].ends_with("%d/6"%n): return -1
	var rule:=rows[0].left(-3).strip_edges()
	var line:=rows[1].strip_edges()
	var parts:=line.split(" ",false)
	if rule in ["Count the drops","Policz krople"]:
		for item in parts:
			if item!="●": return -1
		return parts.size()
	if parts.size()!=3 or not parts[0].is_valid_int() or not parts[2].is_valid_int(): return -1
	var a:=int(parts[0])
	var b:=int(parts[2])
	match rule:
		"Which digit is missing?","Której cyfry brakuje?":
			if parts[1]=="?" and b-a==2: return a+1
		"Add the tickets","Dodaj bilety":
			if parts[1]=="+": return a+b
		"Pages left?","Ile kartek zostanie?":
			if parts[1]=="−": return a-b
		"Read from the right. Pick the second sign","Czytaj od prawej. Wybierz drugi znak":
			if parts[1].is_valid_int(): return int(parts[-2])
		"Pick the larger number","Wybierz większą liczbę":
			if parts[1]=="|": return maxi(a,b)
	return -1

func gate()->bool:
	for n in range(1,7):
		var cue:=row(3)
		var digit:=decode(cue,n)
		if app.panel!="key" or digit<1 or digit>8 or not row(2).split(" ",false).has(str(digit)):
			check(false,"unreadable step %d [%s / %s / %s]"%[n,app.panel,row(2),cue])
			return false
		press(KEY_1+digit-1)
		digits+=1
		if (app.panel=="key")!=(n<6):
			check(false,"unexpected door state after "+cue)
			return false
	doors+=1
	print("Door ",doors," six clues first try")
	return true

func gesture()->int:
	app.redraw()
	for i in [0,1]:
		var cue:=row(i).split("•")[-1].strip_edges()
		match cue:
			"Raise left hand","Podnieś lewą dłoń": return 0
			"Raise right hand","Podnieś prawą dłoń": return 1
			"Raise both hands","Obie dłonie w górę": return 2
			"Lower both hands","Opuść obie dłonie": return 3
			"Ⅱ","Spark! Wait","Iskra! Czekaj": return 4
	return -1

func run():
	check(decode("Count the drops    1/6\n● ●\nTry 2",1)<0,"reject revealed digit")
	check(decode("Dodaj bilety    3/6\n2 + 3",4)<0,"reject stale clue")
	check(decode("Pages left?    1/6\n6 + 2",1)<0,"reject wrong operation")
	check(decode("    2/6\n2 + 3",2)<0,"reject missing rule")
	for rate in [72,90]:
		await voyage(rate)
		if faults: break
	print("Traveller101 ",passed,"/",passed+faults)
	quit(int(faults>0))

func voyage(hz: int):
	var path := "user://traveller101-%d-%d-%d"%[OS.get_process_id(),hz,randi()]
	doors=0
	digits=0
	poses=0
	check(not FileAccess.file_exists(path),"fresh profile")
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
				app.redraw()
				if row(2).begins_with("E") and row(2).contains("×"): break
				app.step(dt,hands,[0.,0.],ok)
			check(row(2).begins_with("E") and row(2).contains("×"),"bell cue "+row(2))
			hands[1].y=1.12
			app.step(dt,hands,[0.,0.],ok)
			hands[1].y=1.34
			for i in hz: app.step(dt,hands,[0.,0.],ok)
	app._physics_process(dt)
	check(app.has_badge and app.zone==-1,"bell to station")
	if app.panel=="practice": press(KEY_ESCAPE)
	if hz==90: press(KEY_L)
	app.redraw()
	print("Traveller101 ",hz," ",app.panel," ",app.Lang.index)
	check(app.Lang.index==(0 if hz==72 else 1),"language")
	for id in range(1,36):
		print("Traveller route ",id," @ ",hz)
		if id<30:
			menu(0)
			menu(1)
			menu(id/5)
			menu(id%5)
		else:
			menu(0)
			menu(2)
			menu(id-30)
			if not gate(): break
		if app.zone!=id:
			check(false,"entry "+str(id))
			break
		if not play_route(id,hz,dt,ok): break
		menu(2)
		await process_frame
	var reloaded = preload("res://scripts/journal.gd").new(path)
	var count := 0
	for i in 36: count+=int(reloaded.has("level"+str(i)))
	check(count==36,"all clears persist %d / %dHz"%[count,hz])
	var locks:=0
	for i in 6: locks+=int(reloaded.has("lock"+str(i)))
	check(locks==6 and doors==6 and digits==36,"six doors from HUD")
	check(poses>=105,"gestures from HUD")
	print("Reload ",hz," clears=",count," locks=",locks," digits=",digits," pose changes=",poses)
	app.queue_free()
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(path+ext): DirAccess.remove_absolute(path+ext)

func play_route(id:int,hz:int,dt:float,ok:Array)->bool:
	var palms := [Vector3.UP*1.1,Vector3.UP*1.1]
	var grip := [0.0,0.0]
	var last:=-1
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
		if app.walk.scene_lock.active or (app.walk.boss and app.walk.boss.active):
			var requested:=gesture()
			if requested<0:
				check(false,"missing gesture ["+row(0)+" / "+row(1)+"]")
				return false
			if requested==4: requested=last
			if requested!=last: poses+=1
			last=requested
			for i in 2: palms[i]=Vector3.UP*(1.55 if requested in [i,2] else .95)
		else: last=-1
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
		printerr("failure context ",[id,app.walk.goal,app.walk.count,app.walk.pos,app.walk.falls,[c.id,c.phase,c.value,c.errors,c.cue] if c else null])
		return false
	return true
