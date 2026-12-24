extends SceneTree
const Field=preload("res://quest/field26.gd")
const Yard=preload("res://quest/yard26.gd")
const Party=preload("res://quest/signal_party.gd")
const Motion=preload("res://scripts/palm_motion.gd")
const Pose=preload("res://scripts/body_pose.gd")
var checks:=0
var failed:=0
var ink=preload("res://scripts/archipelago.gd").new()
var crew=preload("res://scripts/crew.gd").new()
func check(ok,msg):
	checks+=1
	if not ok:
		failed+=1
		if failed<30: printerr("FAIL ",msg)
func _initialize(): call_deferred("run")
func run():
	root.add_child(crew)
	crew.ink=ink
	for rate in [72,90,120]:
		motion(rate)
	for n in range(2,7):
		for k in 8: network(n,k)
	for layout in 3:
		for k in 8:
			play(layout,k)
			for n in range(2,7): groups(n,k,layout)
	for layout27 in 3:
		var route=Field.new()
		route.kind=Field.ESCAPE
		route.layout=layout27
		for bits in range(1,65536):
			route.variant=bits
			route.task=0
			var first_lever=route.station()
			route.task=1
			check(first_lever!=route.station(),"no skipped lever")
	map_visibility()
	soak()
	ink.free()
	crew.free()
	print("FIELD26 ",checks-failed,"/",checks," scenarios 24 virtual_seconds 7200")
	quit(int(failed>0))

func motion(hz):
	var dt=1./hz
	var head=Vector3.UP*1.58
	var speed=[]
	var pose=Pose.new()
	for mat in 4:
		var m=Motion.new()
		m.floor_kind=mat
		for i in 12:
			m.sample([Vector3(-.2,.54,-.22+i*dt),Vector3.ZERO],[true,false],dt,head,Basis.IDENTITY,Vector3.ZERO,0.)
		speed.append(m.drift.length())
	check(speed[0]>speed[1] and speed[1]>speed[3] and speed[3]>speed[2],"material order")
	var w=Motion.new()
	w.add_box(Vector3(.5,1.3,0),Vector3(.06,3,6))
	for i in 7:
		w.sample([Vector3(.42,1.24,-i*dt*3),Vector3.ZERO],[true,false],dt,head,Basis.IDENTITY,Vector3.ZERO,.21)
	check(w.rail_time>0 and w.display[0].x<.4,"wall run")
	w.reset()
	check(w.rail_time==0. and w.drift==Vector3.ZERO,"release")
	for i in hz*2:
		pose.update(head,0.,[Vector3(-1.25,1.16,0),Vector3(.48,1.2,0)],[true,true],Vector3.ZERO,dt)
	check(pose.arm[0]>pose.arm[1] and pose.arm[0]<=.55,"separate arm fits")
	pose.update(head,0.,[Vector3.ZERO,Vector3.ZERO],[false,false],Vector3.ZERO,dt)
	check(pose.recovery[0]<.16 and pose.feet[1].y>=.045,"tracking recovery")

func team(id,n):
	var g=Party.new()
	g.configure(id,n,121,0)
	return g

func network(n,k):
	var g=team(1,n)
	var host=Field.new()
	host.kind=k
	host.consent(g,true)
	check(not host.start(g,true),"no forced play")
	var peer
	for i in range(2,n+1):
		peer=Field.new()
		peer.kind=k
		if k==Field.PORT:
			peer.consent(team(i,n),false)
			check(not peer.vote,"no port before lock")
		peer.consent(team(i,n),true)
		var ballot=peer.packet(team(i,n),10)
		check(host.receive(g,i,ballot,true),"vote")
		check(not host.receive(g,i,ballot,true),"duplicate")
	check(host.start(g,true),"unanimous start")
	var other=team(n,n)
	var board=host.packet(g,100)
	check(not peer.receive(other,1,board.slice(1),true),"truncation")
	var bad=board.duplicate()
	bad[14]=42
	check(not peer.receive(other,1,bad,true),"mode")
	bad=board.duplicate()
	bad.encode_u32(2,7)
	check(not peer.receive(other,1,bad,true),"roster")
	if k==Field.PORT: check(not peer.receive(other,1,board,false),"locked snapshot")
	check(peer.receive(other,1,board,true) and peer.live and peer.variant==host.variant,"consistent seed")
	peer.inputs=8
	check(host.receive(g,n,peer.packet(other,950),true) and not host.live,"guest return")
	check(peer.receive(other,1,host.packet(g,1060),true) and not peer.live and not peer.vote,"clear consent")
	check(not peer.receive(other,1,board,true),"old board")

func play(layout,k):
	var f=Field.new()
	var g=team(1,2)
	f.live=true
	f.layout=layout
	f.variant=3+layout
	f.difficulty=layout
	f.kind=k
	f.first=1
	f.crew_at={1:Vector3(-1,0,13),2:Vector3(1,0,13)}
	var y=Yard.new()
	root.add_child(y)
	y.build26(ink,f,g,crew)
	check(y.clip_hand(Vector3(12,1,0),Vector3(14,1,0)).x<12.4,"palm cannot pass vent")
	check(y.hidden_at(Vector3(14,0,0)) and not y.hidden_at(Vector3.ZERO),"duct")
	check(y.slide26(Vector3(12,0,0),Vector3(2,0,0),.2).x<12.3,"head sweep")
	check(not y.clear(Vector3(12,0,0),Vector3(14,0,0)),"wall obstruction")
	for j in 160: y.quality(.024,90)
	check(y.tier==2 and not y.detail.visible,"adaptive low")
	for j in 1200: y.quality(.011,90)
	check(y.tier==0 and y.detail.visible,"adaptive high")
	if k!=Field.PORT:
		var p=Vector3(10,0,0)
		for j in range(94):
			p.z=-j*.1
			p.y=y.floor26(p)
		check(is_equal_approx(p.y,2.4),"stairs")
	match k:
		Field.SEEK,Field.INFECTION:
			f.marked=1
			f.crew_at[2]=f.crew_at[1]+Vector3.RIGHT
			if k==Field.SEEK:
				f.step(g,.02,y)
				check(not f.result,"head start")
				f.elapsed=16.
			f.step(g,.02,y)
			check(f.result==1,"tag")
		Field.ESCAPE,Field.RESCUE:
			f.using=1
			if k==Field.RESCUE:
				f.marked=2
				f.crew_at[2]=f.crew_at[1]+Vector3.RIGHT
				f.step(g,.05,y)
				check(not f.marked and f.saved==2,"rescue")
				f.crew_at[1]=f.spot(f.station())
			else:
				for i in 3:
					f.crew_at[1]=f.spot(i)
					f.step(g,.4,y)
				check(not f.task,"no solo levers")
				relay(f,g,y)
				f.crew_at[1]=f.spot(2)
				f.step(g,.4,y)
				check(f.switches==7,"lever drawer")
				f.crew_at[1]=f.spot(3)
			f.using=1
			for j in 42: f.step(g,.05,y)
			check(not f.switches&8,"one player cannot open")
			f.crew_at[2]=f.crew_at[1]+Vector3.RIGHT
			f.using=3
			for j in 42: f.step(g,.05,y)
			y.sync26(.01,false)
			check(y.open26 and not y.gate.visible,"two player gate")
			f.crew_at={1:f.escape,2:f.escape+Vector3.RIGHT}
			# A hunter can reach the gate on precisely the extraction frame.
			f.elapsed+=10.
			f.using=0
			f.hunters[0]=f.escape
			f.step(g,.05,y)
			check(f.marked==1 and not f.result,"last-frame capture blocks extraction")
			y.sync26(.01,false)
			check(not y.marker26.visible and f.guidance(2)=="","rescue takes priority over exit directions")
			f.using=2
			f.step(g,.05,y)
			check(not f.marked,"partner frees the last captive")
			f.step(g,.05,y)
			check(f.result==1,"extraction")
		Field.LAVA:
			f.elapsed=23.
			f.crew_at[2].y=.44
			f.step(g,.02,y)
			check(f.marked==1,"lava")
			f.elapsed=120.
			f.step(g,.02,y)
			check(f.result==1,"survive")
		Field.HUNT,Field.PORT:
			if k==Field.HUNT:
				f.noise=1
				f.crew_at[1]=Vector3(-9,0,-1)
				f.step(g,.01,y)
				check(f.memory>0.,"noise")
			f.driving=1
			f.using=1
			for j in 6:
				f.crew_at[1]=f.spot(j%2)
				f.hunters[0]=f.crew_at[1]+Vector3.RIGHT
				f.step(g,.4,y)
			check(not f.result,"old solo strategy rejected")
			relay(f,g,y)
			check(f.result==1,"hunt or convoy")
		Field.ROAM:
			f.elapsed=1000.
			f.using=1
			for j in 3:
				f.crew_at[1]=f.spot(f.station())
				f.step(g,.4,y)
			check(not f.result and f.task==3,"no roam timer, optional secret")
	y.free()

func relay(f,g,y):
	f.seats=g.count
	for j in range(f.task,g.count if f.kind==Field.ESCAPE else 6):
		var before_levers=f.switches
		var expected=f.station()
		var player=f.runner()
		var guide=f.scout()
		f.using=g.full()
		f.noise=g.full()
		f.driving=g.full() if f.kind==Field.PORT else 0
		f.crew_at[guide]=f.spot(3 if f.kind==Field.ESCAPE else 1 if f.kind==Field.PORT and f.layout==2 else f.station())
		f.crew_at[player]=f.spot(f.station())
		f.hunters[0]=f.crew_at[player]+Vector3.BACK*1.4
		for i in 15:
			f.step(g,.05,y)
			if f.task==j+1: break
		check(f.task==j+1,["role step",f.kind,f.layout,g.count,j,f.task,f.marked])
		if f.kind==Field.ESCAPE: check(f.switches==(before_levers|(1<<expected)),"only physical lever")
		f.step(g,.01,y)
		check(f.task==j+1,"no duplicate")
	check(f.helped==g.full(),"all players")

func groups(n,k,layout):
	var g=team(1,n)
	var f=Field.new()
	f.kind=k
	f.layout=layout
	f.first=n
	f.live=true
	f.variant=167
	f.votes=g.full()
	var y=Yard.new()
	root.add_child(y)
	y.build26(ink,f,g,crew)
	for i in range(1,n+1): f.crew_at[i]=Vector3(0,0,13)
	if k in [Field.PORT,Field.HUNT,Field.ESCAPE]: relay(f,g,y)
	if k==Field.RESCUE:
		f.marked=1
		f.using=g.full()
		f.step(g,.04,y)
		for i in f.crew_at: f.crew_at[i]=f.spot(f.station())
		for j in 32: f.step(g,.05,y)
		check(f.switches&8 and f.helped==g.full(),"patient escort")
	var client=Field.new()
	client.kind=k
	client.layout=layout
	client.vote=true
	var other=team(n,n)
	var a=f.packet(g,1000)
	var b=f.packet(g,1200)
	check(client.receive(other,1,b,true) and not client.receive(other,1,a,true),"out of order")
	check([client.task,client.helped,client.beacon,client.saved,client.result]==[f.task,f.helped,f.beacon,f.saved,f.result],"sync")
	check(not f.guidance(n).contains("null"),"valid hint")
	if not f.result:
		f.crew_at.erase(n)
		for j in 90: f.step(g,.05,y)
		check(not f.live and not f.using and not f.helped,"lost player")
	y.free()

func soak():
	var host=Field.new()
	var g=team(1,6)
	var clients=[]
	var members=[]
	host.live=true
	host.votes=63
	host.first=1
	host.variant=2
	for id in range(2,7):
		var client=Field.new()
		client.vote=true
		clients.append(client)
		members.append(team(id,6))
	for i in 57600:
		host.elapsed=i*.125
		var b=host.packet(g,i*125)
		for j in 5:
			check(clients[j].receive(members[j],1,b,true),"soak state")
			clients[j].inputs=i%4*16
			check(host.receive(g,j+2,clients[j].packet(members[j],i*125),true),"soak input")
	check(host.seen.size()==5 and host.signals.size()==5 and clients[4].elapsed==host.elapsed,"bounded state")

func map_visibility():
	var app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new("user://field27-"+str(OS.get_process_id()))
	root.add_child(app)
	app.set_physics_process(false)
	app.party23.configure(1,3,121,0)
	var f=app.field26
	var y=Yard.new()
	app.yard26=y
	app.add_child(y)
	f.seats=3
	f.first=1
	f.live=true
	f.kind=Field.ESCAPE
	f.crew_at={1:Vector3.ZERO,2:Vector3.RIGHT,3:Vector3.LEFT}
	y.build26(ink,f,app.party23,crew)
	app.link_ab.session.hidden[2]=true
	var m=app.wrist
	m.sample(app,.25,true)
	check(m.visible and m.friends==1 and not m.goal_visible,"map hides ignored and scout route")
	f.beacon=1+f.station()
	m.sample(app,.25,true)
	check(m.goal_visible,"shared pin")
	f.beacon=0
	f.task=1
	m.sample(app,.01,true)
	check(not m.goal_visible,"drop old pin immediately after role change")
	f.beacon=1+f.station()
	m.sample(app,.25,true)
	app.link_ab.session.hidden[3]=true
	m.sample(app,.01,true)
	check(m.friends==0,"ignore takes effect before next scheduled refresh")
	app.link_ab.session.hidden.erase(3)
	f.marked=1
	m.sample(app,.01,true)
	check(not m.goal_visible,"no lever while partner needs rescue")
	f.kind=Field.RESCUE
	y.sync26(.01,false)
	check(not y.marker26.visible,"rescue before shelter marker")
	f.marked=0
	y.sync26(.01,false)
	check(y.marker26.visible,"shelter marker returns after release")
	for k in [Field.SEEK,Field.INFECTION,Field.ROAM]:
		f.kind=k
		m.sample(app,.25,true)
		check(not m.visible,"no competitive map")
	for k in [Field.RESCUE,Field.LAVA,Field.PORT,Field.HUNT]:
		f.kind=k
		m.sample(app,.25,true)
		check(m.visible and m.friends==1,"team map")
	app.yard26=null
	app.free()
