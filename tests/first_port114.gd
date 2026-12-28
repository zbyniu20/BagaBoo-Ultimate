extends "heist101.gd"
# Read the shuffled key from the rendered text controls, never the puzzle seed.
func row(i:int)->String:
	var label=a.hud.labels[i]
	return label.text.strip_edges() if label.is_visible_in_tree() and label.modulate.a>.1 else ""

func press(code:int):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	a._unhandled_key_input(e)

func menu(number:int):
	var count:=0
	while a.cursor!=number and count<16:
		press(KEY_RIGHT)
		count+=1
	if a.cursor!=number:
		ck(false,"menu "+a.panel)
		return
	press(KEY_ENTER)


func board():
	var hz:=72
	var dt := 1./hz
	var ok := [true,true]
	var hands := [Vector3(-.49,1.04,-.5),Vector3(.49,1.34,-.53)]
	for cycle in 20:
		for i in 20:
			hands[0].z=-.025*(i+1)
			a.step(dt,hands,[0.,0.],ok)
		a.step(dt,hands,[1.,0.],ok)
		for i in 20:
			hands[0].z+=.025
			a.step(dt,hands,[1.,0.],ok)
		if cycle==6:
			for i in 4*hz:
				a.redraw()
				if row(2).begins_with("E") and row(2).contains("×"): break
				a.step(dt,hands,[0.,0.],ok)
			ck(row(2).begins_with("E") and row(2).contains("×"),"bell cue "+row(2))
			hands[1].y=1.12
			a.step(dt,hands,[0.,0.],ok)
			hands[1].y=1.34
			for i in hz: a.step(dt,hands,[0.,0.],ok)
	a._physics_process(dt)
	ck(a.has_badge and a.zone==-1,"bell to station")
	if a.panel=="practice": press(KEY_ESCAPE)

	menu(0)
	menu(2)
	menu(6)
	for i in 6:
		a.redraw()
		var clue=row(3).split("\n",false)
		if a.panel!="key" or clue.size()!=3: return false
		var grid=clue[2].split(" ",false)
		var where=grid.find(clue[1].strip_edges())
		if grid.size()!=16 or where<1 or where%2==0: return false
		press(KEY_1+int(grid[where-1])-1)
	return a.zone==36 and a.journal.has("lock6")

func run():
	a=preload("res://scenes/station.tscn").instantiate()
	fn_record="user://entrance-"+str(randi())+".json"
	a.journal=J.new(fn_record)
	a.medal=preload("res://scripts/medal.gd").new(fn_record+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	w=a.waves
	v=w.v
	var ok=board()
	ck(ok,["door",a.panel,a.zone,row(3)])
	if ok:
		w.open(a,"city")
		choose(2)
		choose(0)
		var job=v.heist101
		ck(a.city.action("park",0)=="ok" and a.city.foot,"park")
		ck(walk(v.goal),"first")
		tap(2)
		for index in range(1,5):
			ck(walk(v.goal),"walk")
			ck(solve(job,index),"lock")
		ck(not v.active and a.journal.has("voy80_7_0"),"heist")
		var coins=a.city.coins
		a.enter(-1)
		a.go("kit",0)
		menu(0)
		ck(a.kit.has(0),"equip")
		var saved=J.new(fn_record)
		ck(a.Kit.loadout(saved.data).has(0),"kit after reload")
		ck(a.zone==-1 and saved.has("level0") and saved.has("lock6") and saved.has("voy80_7_0"),"hub and reload")
		ck(saved.data.garage[3]==coins and saved.data.time_foot101_0>0,"wallet and clock")
	for node in a.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.4).timeout
	a.free()
	await process_frame
	print("PORT114 ",checks-bad,"/",checks," metres ",metres)
	quit(int(bad>0))
