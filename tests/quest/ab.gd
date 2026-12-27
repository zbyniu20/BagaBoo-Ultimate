extends SceneTree
const Session=preload("res://quest/session.gd")
const Link=preload("res://quest/link.gd")
const Packet=preload("res://quest/packet.gd")
const Labels=preload("res://quest/labels.gd")
var passed:=0
var failed:=0
func check(ok,label):
	if ok: passed+=1
	else:
		failed+=1
		printerr("FAIL ",label)
func _initialize(): call_deferred("run")
func auth(s,id,new_user:=false):
	var k=s.start(0,true,true)
	check(s.result(k,"entitlement",true) and s.result(k,"proof",true),"proof")
	if new_user: check(s.result(k,"invalid_user",true,1),"continuance")
	check(s.result(k,"created" if new_user else "login",true,id),"connect")
	return k
func run():
	policy()
	for n in [2,4,8,16,30]: scale(n)
	scale(30,true)
	var fn:="user://private-%d-%d"%[OS.get_process_id(),randi()]
	var app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	app.go("network")
	check(app.network_choices().size()==1 and app.ticket_ab<0,"closed by default")
	app.select()
	check(app.panel=="top" and not app.room.guest and not app.voice.live,"solo")
	for line in Labels.LINES: check(line.split("|").size()==8,"languages")
	var a=Link.new()
	var b=Link.new()
	auth(a.session,1)
	auth(b.session,2,true)
	check(a.pair(1,100,0) and b.pair(2,100,0),"pair")
	var pos:=[Vector3(1.,0.,-2.),Vector3.UP*1.6,Vector3(-.2,.7,0),Vector3(.3,1.,0)]
	var axes:=[Basis.from_euler(Vector3(.23,.4,-.17)),Basis(Vector3.RIGHT,1.3),Basis(Vector3.FORWARD,-.74)]
	var pkt=Packet.encode(100,1,100,-1,pos,axes,2)
	check(pkt.size()==69 and b.poses.receive(b.session,1,pkt,123),"pose")
	app.party_ab.guest=2
	app.party_ab.team=b.poses.rows(b.session,127)
	app.actors_ab.update(app.party_ab,-1,Vector3.ZERO,.05)
	check(app.actors_ab.actors.has(1) and not app.actors_ab.actors[1].boss,"visible")
	check(not b.poses.receive(b.session,1,pkt,128) and not b.poses.receive(b.session,3,pkt,129),"replay")
	b.poses.orient(1,app.actors_ab.actors[1],.05)
	var avatar=app.actors_ab.actors[1]
	var parts:=[avatar.head,avatar.palms[0],avatar.palms[1]]
	for i in 3:
		var target:Quaternion=Packet.OPPOSITE*axes[i].get_rotation_quaternion()
		check(absf(parts[i].quaternion.dot(target))>.99999,"tracked rotation")
	var next=Packet.encode(100,2,110,-1,[Vector3.ZERO,pos[1],pos[2],pos[3]],axes,2)
	var bad=next.duplicate()
	for i in range(53,61): bad[i]=0
	check(not b.poses.receive(b.session,1,bad,130),"invalid hand rotation")
	bad=next.duplicate()
	bad[0]=1
	check(not b.poses.receive(b.session,1,bad,130) and not b.poses.receive(b.session,1,next.slice(0,47),130),"old protocol")
	check(b.poses.receive(b.session,1,next,130),"same sequence after invalid packet")
	app.party_ab.team=b.poses.station_rows(b.session,132)
	app.actors_ab.update(app.party_ab,-1,Vector3.ZERO,.05)
	check(not avatar.in_bubble and avatar.root.visible and app.party_ab.team[0][2][2]==-2.2,"initial separation")
	check(app.party_ab.team==b.poses.station_rows(b.session,133),"stable facing transform")
	var press=b.press()
	check(a.receive(3,1,press,300).is_empty() and a.session.switches.is_empty(),"intruder")
	b.receive(1,1,a.receive(2,1,press,300),350)
	b.receive(1,1,a.press(),400)
	check(a.session.ledger=={"door0":1} and b.session.ledger==a.session.ledger,"door")
	a.receive(2,1,press,430)
	check(a.session.revision==1,"one award")
	b.tick(6000)
	check(b.session.phase==Session.Phase.SOLO and b.poses.rows(b.session,6001).is_empty(),"disconnect")
	interface_ab(app)
	app.enter(-1)
	app.set_process(false)
	app.set_physics_process(false)
	for node in app.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D: node.stop()
	await create_timer(.2).timeout
	app.queue_free()
	await create_timer(.3).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("PASS A/B " if not failed else "FAIL A/B ",passed,"/",passed+failed)
	quit(int(failed>0))

func policy():
	var s=Session.new()
	check(s.start(0,false,true)<0 and s.start(0,true,false)<0,"private grant")
	var k=s.start(0,true,true)
	check(not s.result(k,"entitlement",false) and s.phase==Session.Phase.SOLO,"entitlement")
	k=s.start(0,true,true)
	s.advance(12000)
	check(not s.result(k,"entitlement",true),"late success")
	k=s.start(12001,true,true)
	s.result(k,"entitlement",true)
	s.result(k,"proof",true)
	check(not s.result(k,"invalid_user",true,0) and s.attempts==0,"no token")
	k=auth(s,1,true)
	check(s.attempts==1 and not s.result(k,"created",true,1),"create once")
	var old=k
	k=s.renew(13000)
	check(not s.result(old,"login",true,1),"stale")
	s.result(k,"entitlement",true)
	s.result(k,"proof",true)
	check(s.result(k,"login",true,1) and s.attempts==1,"stable identity")
	k=s.renew(14000)
	s.result(k,"entitlement",true)
	s.result(k,"proof",true)
	check(not s.result(k,"login",true,2) and s.phase==Session.Phase.SOLO,"account switched")
	k=auth(s,1)
	check(not s.lobby(k,1,99,-1,30,true) and not s.lobby(k,1,Session.PROTOCOL,-1,31,true) and not s.lobby(k,1,Session.PROTOCOL,-1,2,false),"bucket")
	check(s.lobby(k,1,Session.PROTOCOL,-1,4,true),"lobby")
	var token=s.invite(1,2)
	check(s.invite(1,2)<0 and s.invite(1,3)>0 and s.invite(1,4)>0 and s.invite(1,5)<0,"invite budget")
	s.advance(s.now+10000)
	check(not s.answer(k,2,token,true,true) and s.invite(1,2)<0,"timeout")
	s.advance(s.now+500)
	token=s.invite(1,2)
	check(not s.answer(k,2,token,true,false) and not s.members.has(2),"missing membership")
	s.advance(s.now+500)
	for i in range(2,5):
		token=s.invite(1,i)
		check(s.answer(k,i,token,true,true) and not s.answer(k,i,token,true,true),"race")
	check(s.invite(1,5)<0 and s.begin_world(1),"cap")
	var g=s.generation
	for kind in ["item","car","mission","game","enemy","puzzle","secret"]:
		check(s.interact(g,2,s.revision+1,kind,0,1) and not s.interact(g,3,s.revision,kind,0,1),kind)
	var other=Session.new()
	var r=auth(other,4)
	other.lobby(r,1,Session.PROTOCOL,-1,4,true)
	other.members=s.members.duplicate()
	other.generation=g
	other.begin_world(1)
	var snap=s.snapshot(4)
	check(not other.restore(2,snap) and other.restore(1,snap) and not other.restore(1,snap),"late snapshot")
	check(not s.interact(g,3,200,"admin",0,1) and s.snapshot(9).is_empty(),"no authority")
	s.audio(true,true,true,false)
	s.ptt(true,false)
	check(not s.transmitting and s.phase==Session.Phase.PLAY,"denied mic")
	s.audio(true,true,true,true)
	check(not s.transmitting,"mic defaults off")
	s.ptt(true,true)
	check(s.transmitting,"push")
	var l=s.mix(g,2,Vector3.LEFT,Transform3D.IDENTITY,.1,true)
	var rr=s.mix(g,3,Vector3.RIGHT,Transform3D.IDENTITY,.1,true)
	check(l.x>l.y and rr.y>rr.x,"left and right")
	var far=s.mix(g,2,Vector3.LEFT*13.,Transform3D.IDENTITY,.1,true)
	check(far.length()<l.length() and s.mix(g,2,Vector3.LEFT,Transform3D.IDENTITY,.1,false)==Vector2.ZERO,"distance and mixed")
	s.mute(2,true)
	check(s.mix(g,2,Vector3.LEFT,Transform3D.IDENTITY,.1,true)==Vector2.ZERO and not s.streams.has(2),"mute")
	s.advance(s.now+250)
	check(s.speaking.is_empty() and s.streams.is_empty(),"silence")
	s.ptt(true,false)
	check(not s.transmitting and not s.rtc and s.phase==Session.Phase.PLAY,"revoked")
	check(not s.can_report(3) and s.muted.has(3),"no false receipt")
	check(s.transfer(k,2) and s.coordinator==1,"owner distinct")
	s.remove(1)
	check(s.phase==Session.Phase.SOLO,"owner exit")
	other.remove(1)
	check(other.phase==Session.Phase.LOBBY and other.generation>g and not other.restore(1,snap),"safe migration")
	check(other.transfer(r,4) and other.begin_world(4) and not other.interact(g,3,7,"item",0,1),"successor")
	other.block(2)
	check(other.phase==Session.Phase.SOLO and other.streams.is_empty(),"block")
	var q=Packet.new()
	check(q.allow(2,100,30,Packet.SIZE) and not q.allow(2,400,30,Packet.SIZE) and q.allow(2,600,30,Packet.SIZE),"distance budget")
	q.sample(300,290,80)
	check(q.clock_offset>0 and q.jitter>0,"clock")
	check(Packet.encode(g,1,0,1,[Vector3.ZERO,Vector3.ZERO,Vector3.UP*5,Vector3.ZERO],[Basis.IDENTITY,Basis.IDENTITY,Basis.IDENTITY],0).is_empty(),"bad rig")

func scale(n:int,port:=false):
	var zone:=36 if port else -1
	var bytes:=Packet.CITY_SIZE if port else Packet.SIZE
	var start:=Time.get_ticks_usec()
	var rng:=RandomNumberGenerator.new()
	rng.seed=1804+n
	var players:=[]
	var senders:=[]
	var rx:=[]
	var tx:=[]
	for i in n:
		var s=Session.new()
		var k=auth(s,i+1)
		s.lobby(k,1,Session.PROTOCOL,zone,n,true)
		for j in range(2,n+1):
			var offer=s.invite(1,j)
			if not s.answer(k,j,offer,true,true): check(false,"setup")
		check(s.begin_world(1) and s.invite(1,n+1)<0,"capacity")
		players.append(s)
		senders.append(Packet.new())
		tx.append(0)
		rx.append(0)
	var queue:=[]
	var ms:=[]
	var lost:=0
	var discarded:=0
	var sent:=0
	# Each spoke sends to the coordinator. Forward by distance with 1 byte source handle.
	var relay:=Packet.new()
	for tick in 150:
		var t:=roundi(tick*1000./15.)
		for i in n:
			var p:=Vector3(2.*i,0,sin(.1*tick))
			var b=Packet.encode(players[i].generation,tick+1,t,zone,[p,Vector3.UP*1.6,Vector3(-.2,.7,0),Vector3(.3,1.,0)],[Basis(Vector3.UP,.05*tick),Basis.IDENTITY,Basis.IDENTITY],2,[.13*i,i%8,8+int(i%3==0),int(tick/40),t*.001,3.,1,0,0] if port else [])
			if i:
				queue.append([t+rng.randi_range(35,160),i,0,b,t,false])
			else:
				for j in range(1,n):
					if relay.allow(j,t,2.*j,bytes+1): queue.append([t+rng.randi_range(35,160),0,j,b,t,true])
	queue.sort_custom(func(x,y):return x[0]<y[0])
	var down:=[]
	for event in queue:
		var src:int=event[1]
		var dest:int=event[2]
		var size:=bytes+1 if event[5] else bytes
		sent+=1
		tx[src]+=size
		if rng.randf()<.04:
			lost+=1
			continue
		rx[dest]+=size
		if not senders[dest].receive(players[dest],src+1,event[3],event[0]):
			discarded+=1
			continue
		ms.append(event[0]-event[4])
		if dest: continue
		for j in range(1,n):
			if j!=src and relay.allow(64*src+j,event[0],absf(src-j)*2.,bytes+1):
				down.append([event[0]+rng.randi_range(35,160),src,j,event[3],event[4]])
	down.sort_custom(func(x,y):return x[0]<y[0])
	for event in down:
		var dest:int=event[2]
		tx[0]+=bytes+1
		sent+=1
		if rng.randf()<.04:
			lost+=1
			continue
		rx[dest]+=bytes+1
		if senders[dest].receive(players[dest],event[1]+1,event[3],event[0]): ms.append(event[0]-event[4])
		else: discarded+=1
	ms.sort()
	var total:=0
	for i in n:
		total+=rx[i]+tx[i]
		check(rx[i]>0 and tx[i]>0 and senders[i].peers.size()==n-1,"reachable")
	check(lost>0 and discarded>0 and ms.size()>100,"loss and stale")
	print("Port " if port else "Station ","N=",n," avg_Bps=",roundi(total/(n*10.))," host_Bps=",roundi((rx[0]+tx[0])/10.)," p50/p95=",ms[ms.size()/2],"/",ms[int(ms.size()*.95)]," loss=",lost,"/",sent," stale=",discarded," wall_us=",Time.get_ticks_usec()-start," mem_B=",OS.get_static_memory_usage())

class FakeBridge:
	var generation:=-1
	var allowed_group:=false
	var commands:=[]
	var stopped:=false
	var events:=["entitlement","proof","login"]
	func begin(t):
		generation=t
		return true
	func step(t):
		if generation!=t: return "denied"
		return events.pop_front() if events.size() else ""
	func private_session(t): return allowed_group and generation==t
	func stop_session():
		generation=-1
		stopped=true
	func command(t,op,peer,b):
		if generation!=t: return false
		commands.append([op,peer,b.size()])
		return true
	var grant:=false
	func voice_available(_t): return true
	func allowed(): return grant
	func talking(): return false
	func request_mic(_t): return grant
	func pull(_t,_a): return PackedByteArray()

func interface_ab(app):
	var bridge=FakeBridge.new()
	app.bridge_ab=bridge
	app.room.quiet=false
	app.go("network")
	app.select()
	for i in 3: app._physics_process(.01)
	check(app.link_ab.session.phase==Session.Phase.READY and app.network_choices().size()==2,"no group")
	bridge.events.append("invite")
	app._physics_process(.01)
	check(not app.incoming_ab and bridge.commands.back()[0]==3,"reject outside group")
	bridge.allowed_group=true
	check(app.network_choices().size()==3,"private menu")
	app.cursor=0
	app.select()
	check(bridge.commands.back()[0]==1 and not app.room.guest,"create without lab")
	bridge.events.append_array(["lobby","pair:1:19"])
	for i in 2: app._physics_process(.01)
	check(app.link_ab.session.phase==Session.Phase.PLAY and app.network_choices().size()==10,"pair menu")
	app.cursor=1
	app.select()
	var link_b=Link.new()
	auth(link_b.session,2)
	link_b.pair(2,19,0)
	app.link_ab.receive(2,1,link_b.press(),Time.get_ticks_msec())
	app._physics_process(.01)
	check(is_instance_valid(app.lamp_ab) and not app.room.admin,"shared gate")
	app.cursor=2
	app.select()
	check(not app.joining_audio_ab and not app.link_ab.session.listening,"no automatic RTC")
	bridge.grant=true
	app.select()
	check(app.joining_audio_ab and not app.link_ab.session.listening and bridge.commands.back()[0]==11,"await RTC")
	app.select()
	bridge.events.append("voice_ready")
	app._physics_process(.01)
	check(not app.link_ab.session.listening and not app.joining_audio_ab,"cancel late RTC")
	app.cursor=2
	app.select()
	bridge.events.append("voice_ready")
	app._physics_process(.01)
	check(app.link_ab.session.listening and not app.link_ab.session.armed,"listen without capture")
	app.cursor=3
	app.select()
	check(app.link_ab.session.armed and not app.link_ab.session.transmitting,"wait for grip")
	bridge.grant=false
	app._physics_process(.01)
	check(not app.link_ab.session.listening and not app.link_ab.session.armed and app.ticket_ab>0,"revocation preserves gameplay")
	bridge.events.append("voice_error")
	app._physics_process(.01)
	check(app.link_ab.session.phase==Session.Phase.PLAY,"RTC failure preserves world")
	for i in [2,3,4,5,6,7,8]:
		app.cursor=i
		app.select()
	check(not app.link_ab.session.transmitting and app.link_ab.session.muted.has(2),"audio permission denial and report")
	# Hidden until both people choose to travel and the local unlock exists.
	var wire=app.link_ab
	wire.receive(2,1,link_b.event(5,36),Time.get_ticks_msec())
	app._physics_process(.01)
	check(app.zone==-1 and app.network_choices().size()==10,"no remote unlock")
	app.journal.mark("lock6")
	app._physics_process(.01)
	check(app.zone==-1 and app.network_choices().size()==11,"no forced entry")
	app.cursor=10
	app.select()
	app._physics_process(.01)
	check(app.port_ab() and app.zone==36 and not app.room.guest and not app.lamp_ab,"private port")
	app.go("break",1)
	app.select()
	check(app.panel=="network" and app.network_choices().size()==15 and app.network_choices()[12]==app.street.heist.option(0),"port voice and duo contracts")
	app.cursor=11
	app.select()
	check(wire.trip.relay and app.panel=="","relay opt in")
	port_packets(app,wire,link_b)
	app.go("phone")
	app._physics_process(.01)
	check(app.port_ab() and app.street.night.screen.visible,"menu preserves port")
	bridge.allowed_group=false
	app._physics_process(.01)
	check(app.zone==36 and not app.street.night.paired and app.panel=="break" and not app.street.night.screen.visible,"local fallback")
	check(bridge.stopped and app.ticket_ab<0 and not app.lamp_ab and app.link_ab.session.streams.is_empty(),"access lost")
	app.bridge_ab=null

func port_packets(app,a,b):
	var t:=Time.get_ticks_msec()
	var car=app.city
	var pos:=[Vector3.ZERO,Vector3.UP*1.6,Vector3(-.2,.7,0),Vector3(.3,1.,0)]
	var axes:=[Basis.IDENTITY,Basis.IDENTITY,Basis.IDENTITY]
	check(not b.embark(true),"remote gate")
	b.ready=true
	b.receive(1,1,a.event(5,36),t)
	check(not b.embark(false) and b.embark(true),"mutual unlock")
	var frame:=Packet.encode(19,1,t,36,pos,axes,-1,[.7,5,8,0,44.,0.,1,0,0])
	check(frame.size()==82 and a.poses.receive(a.session,2,frame,t),"vehicle packet")
	check(a.poses.rows(a.session,t).is_empty(),"hide persists in port")
	app.go("network",6)
	app.select()
	app.go("")
	var rows=a.poses.rows(a.session,t)
	check(rows.size()==1 and absf(rows[0][9]-.7)<.001 and rows[0][12]==5 and not rows[0][13],"vehicle pose")
	check(not a.poses.receive(a.session,2,frame,t),"drop duplicate")
	var bad=Packet.encode(19,2,t,36,pos,axes,-1,[.7,5,8,0,44.,0.,1,0,0])
	for k in [71,72,73,75,77,80,81]:
		var broken=bad.duplicate()
		broken[k]=255
		check(not a.poses.receive(a.session,2,broken,t),"bad car field")
	check(not a.poses.receive(a.session,2,bad.slice(0,69),t),"truncated")
	bad.encode_s32(15,37000)
	check(not a.poses.receive(a.session,2,bad,t),"off map")
	var peer=a.poses.peers[2]
	var trip=a.trip
	trip.open(t)
	check(not trip.follow(car,peer,.05,t,false) and not trip.rider,"ride requires two")
	peer.car[2]=10
	check(trip.follow(car,peer,.05,t,false) and trip.rider and car.pos.length()<.8,"passenger")
	peer.at=Vector3.RIGHT*15.
	check(not trip.follow(car,peer,.05,t,false) and not trip.offered,"drop discontinuity")
	peer.at=Vector3.ZERO
	trip.open(t)
	check(not trip.follow(car,peer,.05,t+10001,false) and not trip.offered,"expire")
	var guest=b.trip
	guest.relay=true
	peer.car[2]=8
	for i in 4:
		car.pos=trip.ROUTE[i]
		peer.at=Vector3.ZERO
		peer.car[3]=i
		for j in 17:
			t+=75
			peer.sent=t
			peer.until=t+1250
			trip.checkpoint(car,peer,.075,t,true)
		check(trip.step==i,"both must arrive")
		peer.at=car.pos
		for j in 17:
			t+=75
			peer.sent=t
			peer.until=t+1250
			trip.checkpoint(car,peer,.075,t,true)
		check(trip.step==i+1,"driver checkpoint")
		peer.car[3]=trip.step
		check(guest.checkpoint(car,peer,.05,t,false) and guest.step==trip.step,"scout ack")
	check(trip.hud(car,true,t).contains("4/4"),"finish")
