extends SceneTree
const Atlas=preload("res://scripts/atlas.gd")
var failures:=0
var app
func verify(ok,label):
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func _initialize():
	call_deferred("run")
func choose(n):
	app.cursor=n
	preload("station_nav.gd").choose(app)
func run():
	var filename:="user://editor-test-%d"%OS.get_process_id()
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(filename)
	app.medal=preload("res://scripts/medal.gd").new(filename+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	choose(15)
	choose(22)
	verify(app.kit.is_empty(),"locked")
	app.journal.data.xp=20000
	for i in 24:
		choose(i)
		verify(app.kit.size()<=2 and app.kit.back()==i,"slot")
	app.parent_menu()
	choose(5)
	choose(2)
	for step in [0,1,0,2,0,0,4]: choose(step)
	verify(app.draft=="NNENWN","undo")
	choose(3)
	verify(app.draft=="NNENWN","cannot revisit")
	var code:=Atlas.encode_edit(app.draft)
	verify(not app.journal.has("card"+code) and not code in app.hud.labels[3].text,"hidden before clear")
	choose(5)
	verify(app.zone==1 and app.current_id=="card"+code,"playtest")
	var hand:=[Vector3.UP*1.1,Vector3.UP*1.1]
	for frame in range(90*90):
		var direction:Vector3=app.walk.target()-app.walk.pos
		if app.walk.scene_lock.active:
			var lock=app.walk.scene_lock
			for i in 2:
				hand[i]=Vector3.UP*(1.55 if lock.pattern[lock.index] in [2,i] else .95)
		else: hand=[Vector3.UP*1.1,Vector3.UP*1.1]
		app.stamp+=1./90.
		if app.walk.trap or app.walk.sentry().distance_to(app.walk.pos)<1.9: app.decoy()
		app.trail_tick(1./90.,Vector2(direction.x,-direction.z).limit_length(),hand,[0.,0.],[true,true])
		if app.panel=="win": break
	verify(app.panel=="win" and app.journal.has("card"+code),"complete")
	if app.panel=="win":
		choose(2)
		choose(5)
		choose(2)
		app.redraw()
		verify(app.hud.labels[3].text==code,"code visible after completion")
		app.parent_menu()
		choose(1)
		app.input=code
		app.submit_text()
		verify(app.zone==1 and app.walk.points.size()==7,"replay")
	var next=preload("res://scripts/journal.gd").new(filename)
	verify(next.data.draft=="NNENWN" and next.data.kit==[22.,23.],"save")
	for path in ["N","NNWXX","NNWES","NNNSS","NNNNNNNNNNNNNNNNN","NSNNN"]:
		verify(Atlas.encode_edit(path)=="","invalid")
	for path in ["NNENWN","NNNWNNWEES","NEEEEEENWWN","NNENEENWNWWNNNNW"]:
		if Atlas.valid_edit(path):
			var text:=Atlas.encode_edit(path)
			verify(Atlas.decode_edit(text)==path and Atlas.decode_edit(text.left(-1)+"x")=="","roundtrip")
	app.queue_free()
	await create_timer(.35).timeout
	await process_frame
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(filename+ext): DirAccess.remove_absolute(filename+ext)
	print("Editor and 24 devices checked, failures ",failures)
	quit(int(failures>0))
