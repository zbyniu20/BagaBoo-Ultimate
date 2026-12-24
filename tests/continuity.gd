extends SceneTree
var passed:=0
var failed:=0
var app
const Nav=preload("station_nav.gd")
const OK_HANDS:=[true,true]
const OPEN:=[0.,0.]
func check(ok,label):
	if ok: passed+=1
	else:
		failed+=1
		printerr("FAIL ",label)
func _initialize(): call_deferred("run")
func choose(id):
	app.cursor=id
	Nav.choose(app)
func shoot(name):
	var args=OS.get_cmdline_user_args()
	if args.is_empty(): return
	app.redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(args[0]+name+".png")==OK,"frame "+name)

const Book=preload("res://scripts/bookmark.gd")
const Atlas=preload("res://scripts/atlas.gd")
const Journal=preload("res://scripts/journal.gd")
var fn:="user://resume-%d-%d"%[OS.get_process_id(),randi()]

func boot():
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=Journal.new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)

func touch():
	var w=app.walk
	w.shield=10.
	if w.exploring():
		for j in 1600:
			if not w.exploring(): return
			var dir:Vector3=w.target()-w.pos
			if dir.length()>.24 and not w.warning(): dir=dir.normalized()
			else: dir=Vector3.ZERO
			w.shield=5.
			app.trail_tick(.04,Vector2(dir.x,-dir.z),preload("act_driver32.gd").palms(w),OPEN,OK_HANDS)
		check(false,"basin timeout")
		return
	w.pos=w.points[w.goal+(1 if w.returning else -1)].lerp(w.target(),.5)
	app.trail_tick(.01,Vector2.ZERO,[Vector3.UP*1.1,Vector3.UP*1.1],OPEN,OK_HANDS)
	w.pos=w.target()
	w.time=snappedf(w.time,2.4)+2.4
	if w.goal==3: w.scene_lock.done=true
	if w.boss and w.goal==w.points.size()-2: w.boss.done=true
	var palms:=[Vector3.UP*1.1,Vector3.UP*1.1]
	if w.mode==3: w.cargo_hand=0
	if w.mode==5: palms[w.goal%2]=Vector3.UP*2.1
	w.link_trial()
	var c=w.trial
	var driver=preload("crossing_driver.gd")
	if c:
		var before=w.count
		for i in 400:
			if w.count!=before or w.completed: return
			if c.solved: break
			w.pos=driver.position(c)
			app.trail_tick(.04,Vector2.ZERO,driver.hands(c,w.pos),OPEN,OK_HANDS)
		w.pos=w.target()
		w.time=snappedf(w.time,2.4)+2.4
	app.trail_tick(.01,Vector2.ZERO,palms,OPEN,OK_HANDS)

func run():
	boot()
	app.journal.mark("level0")
	for i in 7: app.journal.mark("lock"+str(i))
	app.enter(1,Atlas.PATHS[1][2])
	check(app.walk.points.size()==6 and not app.walk.replay,"exact custom layout")
	app.enter(1)
	touch()
	touch()
	check(app.journal.data.has("checkpoint"),"automatic save")
	var b=app.journal.data.checkpoint
	for x in [null,[],{},false,"foo"]:
		check(not Book.valid(x,1),"bad record rejected")
	for key in b:
		var bad=b.duplicate()
		bad[key]=null
		check(not Book.valid(bad,1),"bad field "+key)
	for n in [-1,0,1.3,1e16,6,11]:
		var bad=b.duplicate()
		bad.count=n
		check(not Book.valid(bad,1),"unsafe count "+str(n))
	app.queue_free()
	await process_frame
	boot()
	choose(20)
	check(app.walk.resumed and app.walk.pos==app.walk.points[2] and app.walk.goal==3,"cold resume")
	check(app.visits==1 and not app.walk.scene_lock.done,"no reroll or skip")
	await shoot("resume")
	for i in 18:
		if app.panel=="win": break
		touch()
	check(app.panel=="win" and app.journal.has("level1") and not app.journal.data.has("checkpoint"),"completed once")
	check(not app.last_result[2] and app.journal.best("level1")=="—" and not app.journal.has("level1/clean"),"no ranked reward")
	for id in range(1,36):
		app.enter(id)
		var w=app.walk
		w.kit=[8]
		var end:int=w.points.size()-1
		var n:=end-1 if w.boss else (end+2 if w.mode==1 else 4)
		w.falls=2
		w.pieces=2
		w.found=true
		w.gear.installed=true
		app.world.compass.lit=1
		for i in n:
			if w.count>=n: break
			touch()
		var saved=Journal.new(fn)
		check(Book.valid(saved.data.get("checkpoint"),id),"checkpoint "+str(id))
		var goal:int=w.goal
		var before:Vector3=w.last_safe
		app.enter(-1)
		app.journal=saved
		choose(20)
		w=app.walk
		check(w.stage_id==id and w.resumed and w.pos==before and w.goal==goal and w.count==n,"correct spawn "+str(id))
		check(w.allowed(w.pos) and w.falls==2 and w.pieces==2 and w.found and w.gear.installed and app.world.compass.lit==1,"inventory")
		check(w.scene_lock.done and (not w.boss or w.boss.done) and w.returning==(n>=end),"gates and direction "+str(id))
		check((-app.rig.basis.z).dot((w.target()-w.pos).normalized())>.999,"forward")
		if w.mode==3:
			check(w.cargo_hand<0 and app.case_model.position==before+Vector3.UP*1.1,"cargo at checkpoint")
			app.trail_tick(.01,Vector2.ZERO,[Vector3.UP*1.1,Vector3.UP*1.1],OPEN,OK_HANDS)
			check(w.cargo_hand>=0,"pickup after restart")
		w.fail()
		check(w.pos==before and w.goal==goal and w.count==n,"safe retry")
		if id%4==0: await process_frame
	app.enter(2)
	app.room.guest=1
	touch()
	touch()
	app.room.guest=0
	touch()
	touch()
	check(not app.journal.data.has("checkpoint"),"online run stays separate after disconnect")
	var j=app.journal
	j.data.marks={"lock6":true,"level99":true,"level0":false,"card22/bridge":true}
	check(j.collection()[0]==0 and j.collection()[1]==238,"fixed goals")
	for row in j.GOALS:
		for i in range(row[1],row[2],row[3]): j.data.marks[row[0]+str(i)]=true
	check(j.collection()[0]==238,"possible 100 percent")
	app.enter(-1)
	app.go("log",5)
	await shoot("collection")
	app.enter(36)
	app.go("break",9)
	app.select()
	var c=app.city
	var search=app.world.strand
	check(search.enabled and app.panel=="","switch")
	for i in 3:
		c.pos=search.target()+Vector3.BACK*3.
		c.time=0.
		var palms:=[Vector3.UP*1.53,Vector3.UP*.83]
		app.city_tick(.01,Vector2.ZERO,true,palms,OK_HANDS)
		check(not search.close and search.dot.visible,"drive")
		c.action("park",-1)
		app.city_tick(.01,Vector2.ZERO,true,palms,OK_HANDS)
		check(search.close and not search.dot.visible,"walk")
		if i==0: await shoot("castaway")
		app.city_tick(.1,Vector2.ZERO,true,palms,[false,true])
		check(search.hold==0.,"tracking required")
		for pose in search.CALLS[i]:
			for hand in 2: palms[hand].y=1.53 if pose in [hand,2] else .95
			for tick in 54: app.city_tick(1./90,Vector2.ZERO,true,palms,OK_HANDS)
		check(search.step==i+1 and j.has("castaway"+str(i)),"rescue "+str(i))
		c.action("park",-1)
	app.enter(36)
	check(app.world.strand.step==3 and not app.world.strand.enabled,"completed quest")
	app.queue_free()
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Continuity ",passed,"/",passed+failed)
	quit(int(failed>0))
