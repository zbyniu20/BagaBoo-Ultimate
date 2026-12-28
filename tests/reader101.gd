extends SceneTree
# Read Nightwire's visible instructions only. No target coordinates or encounter state.
var a
var w
var failed=0
var previous=0
const STICK={"↑":Vector2.UP*-1,"↓":Vector2.DOWN*-1,"←":Vector2.LEFT,"→":Vector2.RIGHT}
const GRIP={"L":1,"R":2,"A":4,"L+R":3}
func _initialize(): call_deferred("run")
func press(value):
	for i in 3:
		if ((previous^value)&(1<<i))!=0:
			var key=InputEventKey.new()
			key.keycode=[KEY_Q,KEY_E,KEY_SPACE][i]
			key.pressed=bool(value&(1<<i))
			Input.parse_input_event(key)
	Input.flush_buffered_events()
	previous=value
func choose(text):
	for i in w.rows.size():
		if text in w.rows[w.cur]:
			w.keypress(a,KEY_ENTER)
			return true
		w.keypress(a,KEY_RIGHT)
	printerr("FAIL missing label ",text," ",w.rows)
	return false
func play(title):
	w.keypress(a,KEY_V)
	if not choose("Missions") or not choose("Midnight") or not choose(title): return false
	var last=""
	var axis=Vector2.ZERO
	var keys=0
	var saw_final=false
	var submitted=false
	for i in 4100:
		press(keys)
		w.control(a,.02,Vector2.ZERO,axis,false,false,[0.,0.],[true,true])
		if not w.hud.is_visible_in_tree(): continue
		var text=w.hud.text.get_slice("\n",0)
		if last==text: continue
		last=text
		keys=0
		axis=Vector2.ZERO
		var words=text.split(" ",false)
		if not words.size(): continue
		if not STICK.has(words[0]):
			if "Gold relic" in text: keys=4
			if saw_final and submitted:
				print(title," ",i*.02,"s ",text)
				return true
			continue
		if words.size()<5: continue
		if int(words[1].trim_suffix("m"))>=1:
			axis=STICK[words[0]]*.86
			continue
		if words.size()>=10 and words[5]=="→":
			var index=int(words[9].get_slice("/",0))
			keys=GRIP.get(words[4+2*index],0)
		elif "/ 1.8s" in text:
			keys=GRIP.get(words[4],0)
		elif "A ●" in text:
			if not previous: keys=4
		elif words[4]=="L" and " R " in text:
			saw_final=true
			keys=1
			submitted=true
	printerr("FAIL timeout ",title," ",last)
	return false

func run():
	a=preload("res://scenes/station.tscn").instantiate()
	var path="user://reader101-"+str(OS.get_process_id())+".json"
	a.journal=preload("res://scripts/journal.gd").new(path)
	a.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	w=a.waves
	for k in 3:
		var ok=play(["The drowned nave","Orchard of eyes","Platform Zero"][k])
		press(0)
		var saved=preload("res://scripts/journal.gd").new(path)
		if not ok or not saved.has("end97_%d_0"%k):
			failed+=1
			printerr("FAIL ending ",k)
		w.keypress(a,KEY_ESCAPE)
		if not choose("Exit to station"): failed+=1
		await process_frame
	if a.sound.player: a.sound.player.stop()
	for voice in a.sound.voices: voice.stop()
	await create_timer(.3).timeout
	a.free()
	await process_frame
	print("READER101 failures ",failed)
	quit(int(failed>0))
