extends SceneTree
# Three separate scenes and saves. Exchange real serialized inputs and snapshots.
class Lobby:
	var generation=27
	var coordinator=1
	var owner=1
	var zone=36
	var self_id=1
	var hidden={}
	var members={1:true,2:true,3:true}
	func allows(id,g): return members.has(id) and g==generation
var a={}
var s={}
var city={}
var time=0
var checks=0
var failed=0
func ck(value,what):
	checks+=1
	if not value:
		if failed<10: printerr("FAIL ",what)
		failed+=1
func _initialize(): call_deferred("run")
func seat(i):
	var u=preload("res://scenes/station.tscn").instantiate()
	var fn="user://town-"+str(i)+"-"+str(randi())+".json"
	u.journal=preload("res://scripts/journal.gd").new(fn)
	u.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(u)
	u.set_physics_process(false)
	u.set_process(false)
	u.journal.mark("lock6")
	u.enter(36)
	u.street.night.paired=true
	u.go("")
	s[i]=Lobby.new()
	s[i].self_id=i
	a[i]=u
	city[i]=u.street.shared
	city[i].bind(u,s[i])
	u.waves.net.bind_session(s[i],0)
func pose(i):
	var n=a[i].waves.net
	n.bind_session(s[i],time)
	n.state81=city[i].local(a[i])
	n.vehicle=a[i].city.vehicle
	n.local=a[i].city.pos
	return n.pack(a[i].waves.v,true)
func tick(loss=false):
	time+=100
	for i in a:
		var b=pose(i)
		for j in a:
			if i!=j: ck(a[j].waves.net.read(s[j],i,b,time),"car input")
	a[1].city.time+=.1
	a[1].phone.clock+=.1
	city[1].advance(a[1],s[1],.1,time)
	var b=city[1].packet(a[1])
	for i in [2,3]:
		if loss and i==2: continue
		var frame=city[1].personal(b,i)
		ck(city[i].read_frame(a[i],s[i],1,frame,time),"snapshot")
		ck(not city[i].read_frame(a[i],s[i],1,frame,time),"replay")
		city[i].advance(a[i],s[i],.1,time)
	return b
func run():
	for i in range(1,4): seat(i)
	var h=city[1]
	var host=a[1]
	var guest=a[2]
	var c=guest.city
	guest.go("garage",17)
	ck(guest.menu_list().size()==30,"entire garage in the Quest port")
	guest.journal.data["paint34_17"]=3
	guest.journal.data["setup34_17"]=2
	c.owned|=1<<17
	guest.city_action("vehicle",17)
	ck(c.vehicle==17,"select a purchased model online")
	guest.go("")
	ck(c.paint34==3 and c.setup34==0,"saved paint without private upgrade")
	c.foot=true
	c.parking=Vector3(12,0,0)
	c.parked_yaw=1.1
	host.city.time=68
	host.city.flooded=true
	host.phone.clock=117
	host.phone.storm=true
	ck(city[2].stale,"waiting for first snapshot")
	var frame=tick()
	ck(h.parking.has(2) and h.parking[2].model==17,"other driver's parked car")
	ck(c.flooded and guest.phone.storm and absf(guest.phone.clock-host.phone.clock)<.01,"weather")
	ck(not city[2].read_frame(guest,s[2],3,h.packet(host),time),"forgery")
	var corrupt=h.packet(host)
	corrupt[30]=200
	ck(not city[2].read_frame(guest,s[2],1,corrupt,time),"malformed")
	ck(not city[2].read_frame(guest,s[2],1,corrupt.slice(0,200),time),"short")
	for j in 17: tick(true)
	city[2].advance(guest,s[2],.01,time)
	ck(city[2].stale and c.unavailable==7 and not city[2].nodes[2].visible,"timeout")
	tick()
	ck(not city[2].stale,"recover")
	ck(not city[2].read_frame(guest,s[2],1,frame,time),"out of order")
	for j in 20:
		var n=h.nodes[j]
		ck(n.position.distance_to(city[2].nodes[j].position)<.025,"catch up "+str(j))
	ck(guest.street.traffic.green==host.street.traffic.green,"lights")
	c.foot=false
	host.city.flooded=false
	c.pos=c.CARGO[0]
	a[3].city.pos=c.pos
	tick()
	ck(c.load_mask==1 and not a[3].city.load_mask and host.city.unavailable==1,"one winner")
	ck(not h.parking.has(2),"remove parked car")
	a[3].city.pos=Vector3.ZERO
	var wallet=c.coins
	c.pos=Vector3.ZERO
	tick(true)
	tick()
	tick()
	ck(c.coins==wallet+90 and not c.load_mask and not host.city.unavailable,"receipt after loss once")
	var e=host.street.life.event
	e.offer(host)
	e.models[e.kind].hide()
	e.kind=e.POWER
	e.active=true
	e.points.assign([Vector3(-36,0,-12),Vector3(-48,0,-12)])
	e.locate()
	c.foot=true
	c.pos=e.target
	guest.waves.net.press=3
	tick()
	ck(e.phase==1 and guest.street.life.event.phase==1 and guest.street.life.event.target.distance_to(e.target)<.02,"power switches")
	a[3].city.foot=true
	a[3].city.pos=e.target
	a[3].waves.net.press=3
	tick()
	ck(e.kind<0 and c.coins==wallet+175 and a[3].street.life.event.kind<0,"shared event")
	guest.waves.net.press=0
	a[3].waves.net.press=0
	c.foot=false
	c.speed=9.
	c.pos=Vector3(12,0,-12)
	host.street.life.law.report(host,3,c.pos)
	h.wanted=2
	tick()
	ck(city[3].wanted==2 and guest.street.life.law.level==3 and guest.street.life.law.drone.visible,"patrol")
	ck(not guest.waves.v.safe(guest),"chase travel")
	h.wanted=0
	host.street.life.law.clear()
	c.speed=0
	c.pos=c.CARGO[1]
	tick()
	ck(h.owners[1]==2,"pickup")
	s[1].members.erase(2)
	h.advance(host,s[1],.08,time+1400)
	ck(not h.owners[1],"dropped seat")
	s[1].members[2]=true
	var old=h.packet(host)
	for i in a:
		s[i].generation+=1
		city[i].bind(a[i],s[i])
		a[i].waves.net.bind_session(s[i],time)
	ck(not city[2].read_frame(guest,s[2],1,old,time),"stale epoch")
	c.pos=Vector3.ZERO
	tick()
	ck(city[2].received==1 and c.coins==wallet+175,"fresh join")
	c.pos=c.CARGO[0]
	tick()
	ck(c.load_mask==1,"before recovery")
	c.home()
	tick(true)
	tick()
	ck(c.coins==wallet+175 and h.owners[0]==0,"no payout for recovery")
	# Authoritative incident features, including taps shorter than the send interval.
	c.foot=true
	for k in [e.MEDIC,e.RADAR,e.STASH,e.ECHO]:
		e.next_kind=k
		e.offer(host)
		e.active=true
		var before=c.coins
		var count=e.points.size()
		for j in count:
			c.pos=e.target
			c.foot=k!=e.RADAR
			c.speed=4. if k==e.RADAR else 0.
			guest.waves.net.press=0
			if k==e.MEDIC:
				for x in 27: tick()
				ck(e.kind==k,"medic cannot finish early")
				for x in 4: tick()
			elif k==e.STASH:
				tick()
				guest.waves.net.taps+=1
				tick()
			else:
				if k==e.ECHO: guest.waves.net.press=1<<(j%2)
				tick()
		ck(e.kind==-1 and c.coins==before+h.PAY[k+3],"complete "+str(k))
	guest.waves.net.press=0
	# Players 2 and 3 operate the vault while the host stays in free roam.
	for id in [2,3]:
		var app=a[id]
		app.city.foot=false
		ck(app.waves.v.start(app,6,51),"co-op start")
		app.city.pos=app.waves.v.goal
	tick()
	for j in 23:
		for id in [2,3]:
			var app=a[id]
			var v=app.waves.v
			v.tick(app,.1,Vector2.ZERO,1 if id==2 else (2 if j>=4 else 0),[Vector3.ZERO,Vector3.ZERO],[0.,0.],[true,true],app.waves.net)
		if j==15: ck(a[2].waves.v.ping and not a[3].waves.v.ping and a[2].waves.v.step==0,"wait for second hand")
		tick()
	for id in [2,3]:
		ck(a[id].waves.v.step==1,"shared unlock")
		a[id].waves.v.leave(a[id])
		a[id].city.foot=true
	# Stress the exact coordinator loop with 30 slots, not 30 hardware clients.
	for id in range(4,31):
		for lobby in s.values(): lobby.members[id]=true
		var data=h.local(host)
		data.t=time
		data.foot=true
		data.park=Vector3((id%8)*6-24,0,-12*int(id/8))
		data.pos=data.park
		data.vehicle=id-1
		data.paint=id%5
		host.waves.net.peers[id]=data
	h.advance(host,s[1],.07,time)
	var full=h.packet(host)
	ck(h.players.size()==30 and h.parking.size()>=27 and full.size()==260,"30 seats in one city")
	h.earn(30,0)
	ck(h.personal(full,30).decode_u16(h.LEDGER)==1 and h.personal(full,29).decode_u16(h.LEDGER)==0,"credit is per seat")
	s[1].hidden[30]=true
	h.advance(host,s[1],.07,time+100)
	ck(not h.players.has(30) and not h.parking.has(30),"hide parked car")
	# Let deferred 3D playback reach the mixer before shutting down the scene.
	await physics_frame
	await process_frame
	for i in a:
		city[i].stop(a[i])
		ck(not a[i].city.shared81 and not a[i].city.unavailable,"return to solo")
		for node in a[i].find_children("*","",true,false):
			if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
				node.stop()
				node.stream=null
	await create_timer(.2).timeout
	for i in a: a[i].free()
	await create_timer(.28).timeout
	print("CITY81 ",checks-failed,"/",checks)
	quit(int(failed>0))
