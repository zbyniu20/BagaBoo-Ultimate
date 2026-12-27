extends SceneTree
# Wire the test tree using prepare.wire first. No accounts or transport required.
const Session=preload("res://quest/session.gd")
const Packet=preload("res://quest/packet.gd")
const Trip=preload("res://quest/convoy.gd")
const Tide=preload("res://scripts/tide.gd")
const N=preload("res://scripts/mesh80.gd")
const V=preload("res://scripts/voyage80.gd")
const G=preload("res://scripts/arena80.gd")
var passed=0
var failed=0
func check(ok,label):
	if ok: passed+=1
	else:
		failed+=1
		if failed<8: printerr("FAIL ",label)
func _initialize():
	var nodes={}
	var crew={}
	var v=V.new()
	v.kind=9
	v.id=1
	v.active=true
	v.land=RefCounted.new()
	v.game=G.new()
	v.game.mode=9
	for i in range(1,31):
		var s=Session.new()
		s.phase=Session.Phase.LOBBY
		s.generation=33
		s.self_id=i
		s.owner=1
		for j in range(1,31): s.members[j]=true
		check(s.begin_world(1),"start")
		var n=N.new()
		n.bind_session(s,1)
		n.local=Vector3(i%5,0,i/5)
		n.vote=7 if i<25 else 1
		nodes[i]=n
		crew[i]=s
	for i in nodes:
		var b=nodes[i].pack(v,false)
		for j in nodes:
			check(nodes[j].read(crew[j],i,b,125)==(j!=i),"mesh")
	var master=nodes[1]
	check(master.winner(1)==7,"vote")
	v.game.apply_peers(v,master)
	v.game.init_round(v,master)
	check(v.game.players.size()==30 and not v.game.solo,"roster")
	var frame=master.pack(v,false)
	check(frame.size()==304,"frame size")
	for i in range(2,31):
		check(nodes[i].read(crew[i],1,frame,250),"host snapshot")
		var g=G.new()
		g.players[i]=g.person(i,nodes[i].local)
		g.apply_peers(v,nodes[i])
		g.apply_board(nodes[i].peers[1].board)
		check(g.players.size()==30 and g.players[i].beast==v.game.players[i].beast,"replica")
		check(not nodes[i].read(crew[i],1,frame,260),"duplicate")
	frame=master.pack(v,false)
	frame[64]=31
	check(not nodes[2].read(crew[2],1,frame,270),"foreign seat")
	for i in [1,2]:
		crew[i].zone=36
		nodes[i].bind_session(crew[i],300)
		check(nodes[i].peers.is_empty(),"zone switch")
	v.game=null
	v.land=null
	v.kind=0
	v.active=false
	var c=Tide.new()
	var trip=Trip.new()
	var points=[Vector3.ZERO,Vector3.UP*1.6,Vector3.UP,Vector3.UP]
	for i in 30:
		c.vehicle=i
		var b=Packet.encode(33,1+i,500,36,points,[Basis.IDENTITY,Basis.IDENTITY,Basis.IDENTITY],-1,trip.state(c))
		check(b.size()==Packet.CITY_SIZE,["legacy",i])
		master.vehicle=i
		check(nodes[2].read(crew[2],1,master.pack(v,true),500+i) and nodes[2].peers[1].vehicle==i,["edition",i])
	print("WAVES QUEST ",passed,"/",passed+failed)
	quit(int(failed>0))
