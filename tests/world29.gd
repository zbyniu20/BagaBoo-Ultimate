extends "continuity.gd"
const Course=preload("res://scripts/course.gd")
const Lab=preload("res://scripts/menagerie.gd")

func run():
	boot()
	app.journal.mark("level0")
	for i in 7: app.journal.mark("lock"+str(i))
	var kinds:={}
	var environments:={}
	for id in range(1,36):
		app.enter(id)
		var w=app.walk
		var b=w.basin
		kinds[b.kind]=1
		environments[b.region]=1
		check(b.last>b.first and b.inside(b.finish) and b.inside(w.points[b.first]),"room endpoints")
		w.goal=b.first+1
		w.count=b.first
		w.trials_done=3
		w.scene_lock.done=true
		w.shield=40.
		w.cargo_hand=0
		w.pos=b.finish
		w.crossed=true
		w.move(.01,Vector3.ZERO,[Vector3.UP,Vector3.UP])
		check(w.exploring() and not w.completed and not b.done,"no bypass")
		for p in b.pads: check(w.can_step(p),"open objective")
		w.pos=b.centre
		b.timer=.01
		b.previous_height=.21
		b.sense(w,.01,2.)
		check(b.alert>0,"environment "+str(id))
		w.hunter.tick(w,.01,2.)
		check(w.hunter.signal_noise==1.,"alert shared")
		w.pos=b.centre+Vector3.BACK*2
		b.sense(w,1.,0.)
		w.hunter.tick(w,.01,0.)
		check(w.hunter.cover and not w.hunter.signal_noise,"shelter")
		if b.kind==b.TIDE:
			b.phase=15.
			w.pos=b.centre
			check(w.move(.03,Vector3.ZERO,[Vector3.UP,Vector3.UP])=="caught","missed tide")
		else: w.fail()
		check(b.step==0 and not b.active and not b.alert and not w.exploring(),"reset")
		if id%4==0: await process_frame
	check(kinds.size()==7 and environments.size()==6,"coverage")
	app.enter(1,Atlas.PATHS[1][2])
	check(not app.walk.basin,"custom routes preserved")
	editor()
	exhibition()
	app.free()
	for ext in ["",".cfg",".bak",".new",".reserve"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("World29 ",passed,"/",passed+failed)
	quit(int(failed>0))

func pick(i):
	app.cursor=i
	app.select()

func editor():
	app.enter(42)
	var h=app.hunt
	h.tick(app,.03,Vector2.ZERO,[],OPEN,[false,false])
	app.go("break",8)
	pick(8)
	check(app.panel=="course","editor reachable")
	pick(0)
	h.action(app)
	check(h.tiles.size()==2,"brush")
	for i in 3:
		h.focus=[330,190,110][i]
		app.go("course")
		pick(i+1)
	check(h.course.marks==[330,190,110],"custom gates")
	for i in 3:
		app.go("course")
		pick(5)
		var raw=Course.read_slot(app.journal,i)
		check(raw.size()==106 and Course.decode(raw).tiles==h.tiles,"save "+str(i))
		pick(5)
		check(h.course.pending=="save" and app.cursor==0,"confirm overwrite")
		pick(0)
		pick(4)
	var j=Journal.new(fn)
	check(Course.read_slot(j,0).size()==106,"cold restart")
	var wall:={}
	for i in 20: wall[200+i]=1
	check(Course.encode(wall,[330,190,110]).is_empty(),"unreachable")
	check(Course.encode({},[1,2,1]).is_empty(),"duplicate marker")
	check(Course.encode({350:1},[2,3,4]).is_empty(),"spawn")
	check(Course.encode({101:4},[2,3,4]).is_empty(),"height")
	for bad in [null,"FFFF","00".repeat(106),"gh".repeat(106)]:
		j.data.course29_2=bad
		check(Course.read_slot(j,2).is_empty(),"reject broken save")
	h.apply_blocks(app.world,{},h.revision+1)
	app.go("course")
	pick(6)
	pick(1)
	check(h.tiles.size()==2 and app.panel=="","restore")
	app.go("course")
	pick(7)
	check(h.trial and h.pos==Course.cell(330),"start")
	h.pos=Course.cell(110)
	h.test_tick(.05)
	check(not h.split and h.trial,"no early finish")
	h.pos=Course.cell(190)
	h.test_tick(.05)
	h.pos=Course.cell(110)
	h.test_tick(.05)
	check(not h.trial and h.split,"finish")

func exhibition():
	app.enter(-1)
	app.go("creature")
	pick(9)
	check(Lab.crest(app.journal)==1,"crest")
	for i in 32:
		pick(10)
		check(Lab.unpack(Lab.current(app.journal)).size()==6,"valid generation")
	pick(11)
	check(app.panel=="dummy29" and app.lab29.active,"chase")
	for i in 1100:
		if not app.lab29.active: break
		app._process(1./72.)
	check(app.lab29.caught==3 and app.journal.data.has("dummy29_"+str(app.lab29.sample_id)),"timed score")
	pick(1)
	pick(12)
	check(app.panel=="exhibit29" and app.lab29.stage!=null,"gallery")
	app.parent_menu()
	check(app.lab29.stage==null,"close gallery")
	for code in range(-1,730):
		var a=Lab.unpack(code)
		if a.size(): check(Lab.pack(a.slice(0,5),a[5])==code,"codec")
