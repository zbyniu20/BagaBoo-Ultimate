extends "train106.gd"
# Run-length encoded, 50 Hz input events. A fresh replay does not query any
# target positions, hints, rewards or AI. All three endings and a repeat.
var actions=[]
func tick(p=0,axis=Vector2.ZERO):
	axis=axis.snapped(Vector2(.0001,.0001))
	if not actions.is_empty() and actions[-1][1]==p and actions[-1][2]==axis.x and actions[-1][3]==axis.y:
		actions[-1][0]+=1
	else: actions.append([1,p,axis.x,axis.y])
	super(p,axis)
func leave():
	print("INPUT115 ",JSON.stringify([v.train.ending,actions],"",true,true))
	actions=[]
	super()
func run():
	seed(115)
	if "capture" in OS.get_cmdline_user_args():
		await super()
		return
	a=preload("res://scenes/station.tscn").instantiate()
	var path="user://replay-"+str(OS.get_process_id())
	a.journal=preload("res://scripts/journal.gd").new(path)
	a.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	w=a.waves
	w.mount(a)
	v=w.v
	var file=get_script().resource_path.get_base_dir().path_join("train115.json")
	var records=JSON.parse_string(FileAccess.get_file_as_string(file))
	ck(records!=null and records.size()==4,"recordings")
	if not records:
		quit(1)
		return
	for record in records:
		ck(v.start(a,11,0),"start")
		w.hud.hide()
		for event in record[1]:
			for i in int(event[0]):
				tick(int(event[1]),Vector2(event[2],event[3]))
		ck(not v.active and v.train.ending==int(record[0]),["final",record[0],v.train.ending])
		v.leave(a)
		actions.clear()
	for voice in a.sound.voices: voice.stop()
	await create_timer(.4).timeout
	a.free()
	await process_frame
	print("REPLAY115 ",checks-bad,"/",checks)
	quit(int(bad>0))
