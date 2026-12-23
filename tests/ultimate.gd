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
func play_sport(id:int,hz:int):
	app.go("motion",id)
	app.select()
	var m=app.court
	var dt:=1./hz
	var p:=[Vector3(-.25,1.1,-.38),Vector3(.25,1.1,-.38)]
	m.step(dt,p,OPEN,OK_HANDS)
	m.step(dt,p,[1.,1.],[false,true])
	check(not m.ready and not m.flying and m.held==-1,"untracked resets "+str(id))
	for round_id in 5:
		if app.panel!="court": break
		app.court_tick(dt,p,OPEN,OK_HANDS)
		var i:=round_id%2
		for j in 4*hz:
			var grip:=[0.,0.]
			match id:
				0:
					p[i]=Vector3(m.side*.22,1.08,-.32)
					if j<4: grip[i]=1.
				1:
					p[i]=Vector3(m.side*.22,1.12,-.32)
					grip[i]=1.
				2: p=[m.rings[0].position+Vector3.LEFT*.07,m.rings[0].position+Vector3.RIGHT*.07]
				3:
					p[i]=Vector3(m.side*.23,1.31-j*dt*.61,-.34)
					grip[i]=1.
				4:
					grip=[1.,1.]
					for hand in 2:
						p[hand]=Vector3((2*hand-1)*.23,1.05,-.36).lerp(m.rings[hand].position,minf(1.,j*dt*2.))
			app.court_tick(dt,p,grip,OK_HANDS)
			if app.panel!="court" or m.hits>round_id: break
	check(app.panel=="motion" and app.journal.has("motion"+str(id)),"sport %d @ %d"%[id,hz])
func run():
	var fn:="user://ultimate-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	check(app.menu_list().size()==6,"six sections")
	await shoot("hub2")
	for i in 6:
		app.go("top",i)
		app.select()
		check(app.panel==("network" if i==2 else "section"),"section "+str(i))
	app.go("top")
	choose(21)
	app._physics_process(.02)
	check(app.panel=="mirror" and app.gallery.avatar.head.position.is_finite(),"mirror")
	await shoot("mirror")
	app.parent_menu()
	check(app.gallery.avatar.is_empty(),"mirror removed")
	choose(23)
	check(app.menu_list().size()==5,"arena open")
	for hz in [72,90]:
		for i in 5: play_sport(i,hz)
	app.go("motion",2)
	app.select()
	app._physics_process(.02)
	await shoot("arena")
	app.parent_menu()
	check(not app.court,"arena removed")
	for id in [6,12,18,23,26,33]:
		if id>=30: app.journal.mark("lock"+str(id-30))
		app.enter(id)
		var w=app.walk
		w.shield=50
		check(w.move(.02,Vector3.FORWARD,[null,null])=="" and w.pos.is_zero_approx(),"no cargo no movement")
		check(w.move(.02,Vector3.ZERO,[null,Vector3.UP*1.1])=="pickup" and w.cargo_hand==1,"case")
		w.fail()
		check(w.cargo_hand==-1,"drop on catch")
		w.move(.02,Vector3.ZERO,[Vector3.UP*1.1,null])
		w.goal=w.points.size()-1
		w.pos=w.target()
		check(w.move(.02,Vector3.ZERO,[Vector3.UP*1.1,null])=="win" and w.delivered,"delivery")
	app.enter(1)
	app.enter(1)
	var w=app.walk
	var echo=w.replay
	w.pos=Vector3(0,0,-1.62)
	var left:=Vector3(-.34,1.12,-.38)
	var right:=Vector3(.34,1.12,-.38)
	for i in 60:
		echo.step(w,.04,[left,Vector3.ZERO],false)
	check(not echo.opened,"cannot open early")
	echo.step(w,.04,[left,right],false)
	check(not echo.opened,"two stationary hands rejected")
	check(echo.step(w,.04,[Vector3.ZERO,right],false)=="bridge","delayed concert")
	check(w.allowed(echo.alternate),"optional path")
	echo.cast()
	w.hunter.position=echo.trap_at
	check(echo.step(w,.04,[null,null],true)=="trap" and w.shield>=4.,"echo lure")
	w.goal=2
	w.pos=echo.alternate
	app.loop_tick(.02,[Vector3.UP*1.1,null])
	check(w.goal==3 and app.journal.has("bridge1") and app.journal.has("aurora1"),"shortcut and rare")
	check(app.glove_unlocked(7),"earned gloves")
	app.enter(1,"NWWNN")
	for kind in ["vault","radio","lens"]:
		app.journal.mark(app.trail_mark(kind))
		check(not app.journal.has(kind+"1"),"custom isolated "+kind)
	for i in 6:
		app.enter(4+5*i)
		w=app.walk
		w.goal=w.points.size()-2
		w.pos=w.target()
		w.shield=20.
		check(w.move(.01,Vector3.ZERO,[null,null])=="duel","boss "+str(i))
		w.boss.step(2.,[null,null])
		check(w.boss.index==0,"missing hand")
		if i==0:
			app.rig.position=w.pos
			var d:Vector3=w.boss.root.position-w.pos
			app.rig.rotation.y=atan2(-d.x,-d.z)
			app.loop_tick(.02,[null,null])
			await shoot("boss")
	var j=app.journal
	var result=j.complete(0,"level17",5,true,true)
	check(result[1]==3 and result[2],"first reward")
	result=j.complete(0,"level17",6,true,true)
	check(result[1]==0 and not result[2],"no duplicate marks")
	j.mark("lock6")
	app.enter(36)
	var port=app.world.port_view
	for target in port.STATIONS:
		app.city.pos=target
		app.city.speed=0
		check(not port.radio(app.city,1.5,true),"passenger excluded")
		for i in 92: app.city_tick(1./72,Vector2.ZERO,true)
	check(j.has("lighthouse") and port.radio_step==4,"harbour")
	app.enter(-1)
	app.go("top")
	choose(20)
	check(app.zone==29,"resume")
	app.checkin.reset_stats()
	for i in 100: app.checkin.sample(.01 if i<95 else .021)
	var stats=app.checkin.snapshot()
	check(stats.p95_ms==10 and stats.p99_ms==21 and stats.over_72_hz==5 and stats.over_90_hz==5,"frame budget")
	app.checkin.reset_stats()
	check(app.checkin.percentile(95)==0,"stats cleared")
	app.room.guest=1
	app.go("network",8)
	app.select()
	app.go("network",1)
	app.select()
	check(app.room.quiet and not app.voice.live and not app.voice.hear,"quiet mic")
	app.room.leave()
	app.queue_free()
	await create_timer(.4).timeout
	for ext in ["",".cfg",".bak"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Ultimate ",passed,"/",passed+failed)
	quit(int(failed>0))
