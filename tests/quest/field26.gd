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
		for k in 8: play(layout,k)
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
				check(not f.marked,"rescue")
			for i in 3:
				f.crew_at[1]=f.spot(i)
				f.step(g,.4,y)
			check(f.switches==7,"lever drawer")
			f.crew_at[1]=f.spot(3)
			for j in 42: f.step(g,.05,y)
			check(not f.switches&8,"one player cannot open")
			f.crew_at[2]=f.spot(3)+Vector3.RIGHT
			f.using=3
			for j in 42: f.step(g,.05,y)
			y.sync26(.01,false)
			check(y.open26 and not y.gate.visible,"two player gate")
			f.crew_at={1:f.escape,2:f.escape+Vector3.RIGHT}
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
		Field.HUNT:
			f.noise=1
			f.crew_at[1]=Vector3(-9,0,-1)
			f.step(g,.01,y)
			check(f.memory>0.,"noise")
			f.using=1
			f.switches=3
			for j in 6:
				f.hunters[0]=f.crew_at[1]+Vector3.RIGHT
				f.step(g,.4,y)
			check(f.result==1,"hunt")
		Field.PORT:
			f.driving=1
			f.using=1
			for j in 6:
				f.crew_at[1]=f.spot(j%2)
				f.step(g,.4,y)
			check(f.result==1,"convoy")
		Field.ROAM:
			f.elapsed=1000.
			f.step(g,.05,y)
			check(not f.result,"no roam timer")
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
