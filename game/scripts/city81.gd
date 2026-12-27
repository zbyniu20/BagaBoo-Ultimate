extends RefCounted
# One city simulation per Quest port. Every frame is independently decodable.
# Client input rides on the existing hand/pose message. Only the coordinator
# can advance traffic, dispatch, incidents, passengers or crate ownership.
const Coast=preload("res://scripts/coast.gd")
const Tide=preload("res://scripts/tide.gd")
const Event=preload("res://scripts/streets34.gd")
const TAG=181
const BASE=56
const LEDGER=BASE+23*8
const SIZE=LEDGER+20
const PAY=[90,160,240,85,65,95,55,80,30,-20]
var live=false
var me=0
var host=0
var gen=0
var seq=0
var received=0
var last_frame=-1
var next_frame=0
var next_tick=0.
var players={}
var parking={}
var goals=[]
var nodes=[]
var owners=[0,0,0]
var claimed_at=[0,0,0]
var accounts={}
var paid=[]
var wanted=0
var sprint={}
var accomplices={}
var escort=0
var guest=-1
var endpoint=Vector3.ZERO
var sky=0.
var tide=0.
var lit=true
var stale=false
var street_time=0.
var action_hold={}
var last_tap={}
var last_beat=0
func bind(a,s):
	if live and gen==s.generation and me==s.self_id and host==s.coordinator: return
	if live: stop(a)
	if s.zone!=36 or not s.generation or not s.allows(s.coordinator,s.generation): return
	gen=s.generation
	me=s.self_id
	host=s.coordinator
	stale=me!=host
	live=true
	var st=a.street
	var t=st.traffic
	var law=st.life.law
	st.life.paired=true
	st.life.enabled=false
	st.life.route=-1
	st.life.blocks.refresh(a)
	st.life.event.reset(a.city)
	st.life.event.delay=12.
	law.clear()
	t.guest=-1
	t.candidate=-1
	t.signpost.hide()
	for u in t.fleet+t.crowd+law.cars: nodes.append(u.body)
	nodes.append(law.drone)
	for node in nodes: node.hide()
	tide=a.city.time
	sky=a.phone.clock
	a.city.shared81=true
	a.city.load_mask=0
	a.city.unavailable=7
	paid=zeroes()
func zeroes():
	var values=[]
	values.resize(PAY.size())
	values.fill(0)
	return values
func stop(a):
	gather_until84=0
	for obj in parking.values():
		if is_instance_valid(obj.body): obj.body.free()
	if live and a.city:
		a.city.shared81=false
		a.city.load_mask=0
		a.city.unavailable=0
		a.street.life.law.clear()
		a.street.life.event.reset(a.city)
		var t=a.street.traffic
		t.signpost.hide()
		for q in t.crowd+t.fleet:
			q.path=[]
			q.body.hide()
			q.retry=0.
	live=false
	parking.clear()
	players.clear()
	nodes.clear()
	goals.clear()
	accounts.clear()
	sprint.clear()
	last_tap.clear()
	action_hold.clear()
	accomplices.clear()
	owners=[0,0,0]
	wanted=0
	escort=0
	guest=-1
	last_frame=-1
	seq=0
	received=0
	next_frame=0
	next_tick=0.
	last_beat=0
	stale=false
func local(a):
	var c=a.city
	return {"recovery":c.recovery81,"pos":c.pos,"yaw":c.yaw,"speed":c.speed,"foot":c.foot,"park":c.parking,"heading":c.parked_yaw,"paint":c.paint34,"vehicle":c.vehicle,"press":a.waves.net.press,"taps":a.waves.net.taps,"busy":busy(a),"impact":c.impact,"ready":a.waves.page=="" and a.panel==""}
static func busy(a):
	var c=a.city
	return bool(c.job or c.pair35 or c.road35 or c.reserved33 or a.waves.v.active or a.world.tour.mode>=0 or a.world.strand.enabled or a.phone.mode>=0 or a.street.watch.mode>=0)
func collect(a,s,t):
	players.clear()
	players[me]=local(a)
	for i in a.waves.net.peers:
		var q=a.waves.net.peers[i]
		if s.allows(i,gen) and not s.hidden.has(i) and t-q.t<1250 and q.has("park"): players[i]=q
	for i in parking.keys():
		if not players.has(i) or not players[i].foot or parking[i].model!=players[i].vehicle or parking[i].paint!=players[i].paint:
			parking[i].body.free()
			parking.erase(i)
	for i in players:
		var q=players[i]
		if i==me or not q.foot: continue
		var distance=q.park.distance_squared_to(a.city.pos)
		if distance>64*64:
			if parking.has(i): parking[i].body.hide()
			continue
		if not parking.has(i):
			var car=a.crew.vehicle(a.world,false,q.vehicle,a.street.life.blocks.PAINT[q.paint])
			parking[i]={"body":car,"model":q.vehicle,"paint":q.paint}
		var model=parking[i].body
		model.position=q.park
		model.rotation.y=q.heading
		model.visible=distance>3.9
func earn(id,k,count=1):
	if not accounts.has(id): accounts[id]=zeroes()
	accounts[id][k]=mini(65535,accounts[id][k]+count)
func settle(a,receipt):
	if receipt==paid or paid.size()!=PAY.size(): return
	var money=0
	for k in PAY.size():
		if receipt[k]<paid[k]: return
		money+=(receipt[k]-paid[k])*PAY[k]
	var snap=a.journal.snapshot(a.city)
	a.city.coins=clampi(a.city.coins+money,0,100000000)
	if a.journal.commit(snap,a.city):
		paid=receipt.duplicate()
		a.notice("Port  %+d $"%money,"Port  %+d $"%money)
func cargo(a):
	var ids=players.keys()
	ids.sort()
	for k in 3:
		var i=owners[k]
		if i:
			if not players.has(i) or players[i].recovery!=claimed_at[k] or (a.city.flooded and Coast.basin(players[i].pos) and (players[i].foot or players[i].vehicle not in [5,7,11])):
				owners[k]=0
				continue
			var q=players[i]
			if q.pos.length()<2 and not q.foot and q.ready:
				earn(i,k)
				owners[k]=0
			continue
		var best=4.
		for id in ids:
			var q=players[id]
			if q.foot or q.busy or not q.ready or (k==2 and a.city.flooded and q.vehicle not in [5,7,11]): continue
			var d=q.pos.distance_squared_to(Tide.CARGO[k])
			if d<best:
				best=d
				owners[k]=id
				claimed_at[k]=q.recovery
func masks(c):
	c.load_mask=0
	c.unavailable=0
	for k in 3:
		if owners[k]: c.unavailable|=1<<k
		if owners[k]==me: c.load_mask|=1<<k
func traffic(a,dt):
	var t=a.street.traffic
	var ids=players.keys()
	ids.sort()
	t.time+=dt
	street_time=t.time
	t.green=fmod(t.time,9.)<4.5
	lit=t.green
	var e=a.street.life.event
	for x in 20:
		var pedestrian=x>=8
		var u=t.crowd[x-8] if pedestrian else t.fleet[x]
		var n=u.body
		var leader=ids[x%ids.size()]
		var goal=players[leader].pos
		var rider=pedestrian and u.i==guest and escort!=0
		if rider:
			if not players.has(escort) or n.position.distance_to(players[escort].pos)>18.:
				escort=0
				guest=-1
				rider=false
			else: goal=players[escort].pos
		if not rider and (u.path.is_empty() or n.position.distance_squared_to(goal)>(49.*49. if pedestrian else 68.*68.)):
			u.retry-=dt
			if u.retry<=0.: t.route(u,goal,pedestrian)
		if u.path.is_empty(): continue
		var closest=leader
		var distance=n.position.distance_squared_to(goal)
		for id in players:
			var d=n.position.distance_squared_to(players[id].pos)
			if d<distance:
				distance=d
				closest=id
		var q=players[closest]
		var speed=3.65+u.i*.24
		if pedestrian:
			speed=1.05+u.i%4*.17
			u.mood="walk"
			if rider:
				speed=1.9 if n.position.distance_to(goal)<4.5 else 0.
				u.mood="escort"
				if n.position.distance_to(endpoint)<.32:
					earn(escort,8)
					escort=0
					guest=-1
			elif not escort and q.ready and q.foot and not q.busy and distance<4. and q.press&3==3:
				guest=u.i
				escort=closest
				t.candidate=u.i
				t.hire()
				t.guest=-1
				t.candidate=-1
				endpoint=u.path[3]
			elif distance<64. and (absf(q.speed)>7 or wanted==closest):
				u.mood="flee"
				if (t.target(u)-n.position).dot(q.pos-n.position)>0: u.step=[5,0,5,4,3,2][u.step]
				u.wait=0.
				speed=2.8
			elif e.kind==e.POWER and n.position.distance_to(e.target)<7:
				u.mood="detour"
				if (t.target(u)-n.position).dot(e.target-n.position)>0: u.step=[5,0,5,4,3,2][u.step]
				speed=2.1
			elif e.kind==e.MEDIC and n.position.distance_to(e.target)<5:
				u.mood="assist"
				speed=0.
		elif t.yield_at(u,q.pos,true): speed=0.
		elif e.kind in [e.POWER,e.MEDIC,e.STASH] and n.position.distance_squared_to(e.target)<16.: speed=0.
		t.advance(u,dt,speed,pedestrian)
func incident(a,dt):
	var e=a.street.life.event
	if e.kind<0:
		e.delay-=dt
		if e.delay<=0:
			e.offer(a)
			e.active=true
			e.left=115.
			accomplices.clear()
			action_hold.clear()
			last_tap.clear()
		return
	e.left-=dt
	if e.left<=0:
		e.reset(a.city)
		return
	var nearby=[]
	if e.kind in [e.POWER,e.MEDIC]:
		for id in players:
			var actor=players[id]
			if actor.ready and not actor.busy and actor.foot and actor.pos.distance_to(e.target)<2.35:
				if e.kind==e.MEDIC and absf(actor.speed)<.25: nearby.append(id)
				if e.kind==e.POWER and actor.press&3: nearby.append(id)
	for i in players:
		var q=players[i]
		var d=q.pos.distance_to(e.target)
		var on=q.ready and not q.busy and d<2.35
		# A short A press can start and finish between two network ticks.
		var taps=q.get("taps",0)
		var pulse=taps!=last_tap.get(i,taps)
		last_tap[i]=taps
		var ok=false
		match e.kind:
			e.POWER:
				ok=on and q.foot and q.press&3==3
				if not ok and i in nearby:
					for partner in nearby:
						if partner!=i and (q.press|players[partner].press)&3==3:
							accomplices[partner]=true
							ok=true
							break
			e.MEDIC:
				action_hold[i]=float(action_hold.get(i,0.))+dt if on and q.foot and absf(q.speed)<.25 else 0.
				ok=action_hold[i]>=3.
				if i in nearby and action_hold[i]>=1.6:
					for partner in nearby:
						if partner!=i and action_hold.get(partner,0.)>=1.6:
							accomplices[partner]=true
							ok=true
							break
			e.RADAR: ok=on and not q.foot and absf(q.speed)>=2.5 and absf(q.speed)<=5.85
			e.STASH: ok=on and q.foot and (q.press&4 or pulse)
			e.ECHO: ok=on and q.foot and q.press&(1<<(e.phase%2))
		if not ok: continue
		accomplices[i]=true
		if e.phase+1<e.points.size():
			e.phase+=1
			e.locate()
		else:
			for id in accomplices:
				if players.has(id): earn(id,e.kind+3)
			e.reset(a.city)
		return
func police(a,dt):
	var law=a.street.life.law
	if wanted and not players.has(wanted):
		wanted=0
		law.clear()
	law.cooldown=maxf(0.,law.cooldown-dt)
	for i in players:
		var q=players[i]
		if not q.ready or q.busy or q.foot or (wanted and wanted!=i):
			sprint[i]=0.
			continue
		sprint[i]=float(sprint.get(i,0.))+dt if absf(q.speed)>8.35 else 0.
		if law.cooldown>0. or (sprint[i]<1.8 and q.impact<4.5): continue
		for u in a.street.traffic.crowd:
			if not u.path.is_empty() and u.body.position.distance_squared_to(q.pos)<100. and Coast.sight(u.body.position,q.pos):
				wanted=i
				law.report(a,1,q.pos)
				law.witness=u.i
				sprint[i]=0.
				break
		if wanted: break
	if wanted:
		var result=law.pursue81(a,players[wanted],dt)
		if result:
			if result==1: earn(wanted,9,law.level)
			wanted=0
			law.clear()
			law.cooldown=8.
func hint(a):
	if stale: return a.line("Port • oczekiwanie na dane","Port • waiting for sync")
	var e=a.street.life.event
	if wanted==me: return a.street.life.law.hint()
	if escort==me: return a.line("Eskorta","Escort")+"  %dm"%a.city.pos.distance_to(endpoint)
	if e.kind<0:
		if not escort and a.city.foot:
			for u in a.street.traffic.crowd:
				if u.body.visible and u.body.position.distance_to(a.city.pos)<2.1: return a.line("Oba chwyty • eskorta","Both grips • escort")
		return ""
	var task=[a.line("Oba chwyty","Both grips"),a.line("Stój 3 s","Wait 3 s"),"9–21 km/h","A",("L" if e.phase%2==0 else "R")][e.kind]
	if players.size()>1 and e.kind==e.MEDIC: task=a.line("Razem 1,6 s • solo 3 s","Pair 1.6s • solo 3s")
	if players.size()>1 and e.kind==e.POWER: task=a.line("L + R • razem lub solo","L + R • pair or solo")
	return "%s   %s   %dm   %ds"%[e.name34(),task,a.city.pos.distance_to(e.target),e.left]

static func point(b,offset,p):
	b.encode_s16(offset,roundi(p.x*50.))
	b.encode_s16(offset+2,roundi(p.z*50.))
static func read_point(b,offset):
	return Vector3(b.decode_s16(offset),0,b.decode_s16(offset+2))*.02
static func inside(p):
	return absf(p.x)<=420 and p.z>=-490 and p.z<=110
func packet(a):
	seq+=1
	var b=PackedByteArray()
	b.resize(SIZE)
	b[0]=TAG
	b[1]=1
	b.encode_u32(2,gen)
	b.encode_u32(6,seq)
	b.encode_u32(10,roundi(a.city.time*1000))
	b.encode_u32(14,roundi(a.phone.clock*1000))
	b.encode_u32(18,roundi(street_time*1000))
	for k in 3: b[22+k]=owners[k]
	b[25]=wanted
	var law=a.street.life.law
	b[26]=law.level
	b[27]=int(law.seen)
	b[28]=clampi(roundi(law.contact*50.),0,255)
	b[29]=clampi(roundi(law.search*20.),0,255)
	var e=a.street.life.event
	b[30]=e.kind+1
	b[31]=e.phase if e.kind>=0 else 0
	point(b,32,e.target)
	b.encode_u16(36,clampi(ceili(e.left*10),0,1200))
	b[38]=escort
	b[39]=guest+1
	point(b,40,endpoint)
	b[44]=int(lit)
	b[45]=int(a.city.flooded)
	b[46]=int(a.phone.storm)
	b[47]=law.witness+1
	b.encode_u16(48,e.serial%65536)
	point(b,50,law.last)
	for k in 23:
		var n=nodes[k]
		var offset=BASE+8*k
		point(b,offset,n.position)
		b[offset+4]=roundi(fposmod(n.rotation.y,TAU)*255/TAU)
		b[offset+5]=clampi(roundi(n.position.y*20)+100,0,255)
		if k<20:
			var u=a.street.traffic.fleet[k] if k<8 else a.street.traffic.crowd[k-8]
			b[offset+6]=int(not u.path.is_empty())
			b[offset+7]=clampi(roundi(20*u.speed),0,255)
		else: b[offset+6]=int(n.visible)
	return b
func personal(b,id):
	var out=b.duplicate()
	if accounts.has(id):
		for k in 10: out.encode_u16(LEDGER+2*k,accounts[id][k])
	return out
func read_frame(a,s,id,b,t):
	if not live or s.zone!=36 or id!=host or me==host or id!=s.coordinator or not s.allows(id,gen) or s.generation!=gen: return false
	if b.size()!=SIZE or b[0]!=TAG or b[1]!=1 or b.decode_u32(2)!=gen or b.decode_u32(6)<=received: return false
	for k in [22,23,24,25,38]:
		if b[k]>30 or (b[k]!=0 and not s.members.has(b[k])): return false
	if b[26]>3 or bool(b[26])!=bool(b[25]) or b[27]>1 or b[30]>5 or b[31]>2 or b[39]>12 or bool(b[39])!=bool(b[38]) or b[47]>12: return false
	if b[44]>1 or b[45]>1 or b[46]>1 or not inside(read_point(b,32)) or not inside(read_point(b,40)) or not inside(read_point(b,50)): return false
	var next=[]
	for k in 23:
		var offset=BASE+8*k
		var p=read_point(b,offset)
		if not inside(p) or b[offset+6]>1: return false
		p.y=(int(b[offset+5])-100)*.05
		next.append([p,b[offset+4]*TAU/255.,bool(b[offset+6]),b[offset+7]*.05])
	var money=[]
	for k in 10:
		var n=b.decode_u16(LEDGER+k*2)
		if n<paid[k] or n-paid[k]>maxi(3,3+int(maxi(0,t-last_frame)/1000.)*3): return false
		money.append(n)
	var snap=last_frame<0 or t-last_frame>850
	received=b.decode_u32(6)
	last_frame=t
	stale=false
	goals=next
	tide=b.decode_u32(10)*.001
	sky=b.decode_u32(14)*.001
	street_time=b.decode_u32(18)*.001
	a.city.time=tide
	a.city.flooded=bool(b[45])
	a.phone.clock=sky
	a.phone.next_sky=minf(a.phone.next_sky,sky)
	a.phone.storm=bool(b[46])
	for k in 3: owners[k]=b[22+k]
	masks(a.city)
	wanted=b[25]
	var law=a.street.life.law
	law.level=b[26]
	law.seen=bool(b[27])
	law.contact=b[28]*.02
	law.search=b[29]*.05
	law.last=read_point(b,50)
	law.witness=b[47]-1
	var e=a.street.life.event
	if e.kind!=b[30]-1: e.reset(a.city)
	e.kind=b[30]-1
	e.active=e.kind>=0
	e.serial=b.decode_u16(48)
	e.phase=b[31]
	e.left=b.decode_u16(36)*.1
	if e.active:
		e.points.assign([read_point(b,32),read_point(b,32),read_point(b,32)])
		e.locate()
	escort=b[38]
	guest=b[39]-1
	endpoint=read_point(b,40)
	lit=bool(b[44])
	settle(a,money)
	if snap: draw(a,1.)
	return true
func draw(a,dt):
	var traffic80=a.street.traffic
	var pos=a.city.pos
	if me!=host:
		if goals.is_empty(): return
		for i in nodes.size():
			var n=nodes[i]
			var row=goals[i]
			var f=1. if dt>=1. or n.position.distance_squared_to(row[0])>49. else 1.-exp(-22*dt)
			n.position=n.position.lerp(row[0],f)
			n.rotation.y=lerp_angle(n.rotation.y,row[1],f)
			n.visible=row[2]
			if i in range(8,20) and n.visible:
				for k in 4: n.get_child(k+1).rotation.x=.29*sin(street_time*6+i-8+PI*(k/2+k%2))*row[3]
		traffic80.time=street_time
		traffic80.green=lit
	for k in 20:
		var n=nodes[k]
		var active=goals[k][2] if me!=host else not (traffic80.fleet[k] if k<8 else traffic80.crowd[k-8]).path.is_empty()
		var d=n.position.distance_squared_to(pos)
		n.visible=active and d> (5.5 if k<8 else 1.) and d<5625 and not (a.city.flooded and Coast.basin(n.position))
	traffic80.crossing=pos.snapped(Vector3(12,1,12))
	traffic80.lamp.position=traffic80.crossing+Vector3(3.43,0,3.43)
	traffic80.lamp.get_child(2).visible=lit
	traffic80.lamp.get_child(3).visible=not lit
	traffic80.signpost.visible=escort!=0
	if escort: traffic80.signpost.position=endpoint+Vector3.UP*1.65
	var e=a.street.life.event
	if e.kind>=0:
		e.models[e.kind].visible=e.target.distance_squared_to(pos)<85.*85.
		e.marker.visible=e.models[e.kind].visible
	for unit in a.street.life.law.cars:
		if unit.body.visible:
			for k in 2: unit.bar[k].scale.y=.21 if a.setting("quiet_effects") else .21+.05*sin(street_time*5+k*PI)
var gather_until84=0
# Keep the last complete snapshot and local wallet. New receipts start at zero.
func handover84(s,t):
	host=s.coordinator
	gen=s.generation
	seq=0
	received=0
	last_frame=-1
	next_frame=0
	next_tick=0.
	last_beat=0
	stale=host!=me
	paid=zeroes()
	for table in [accounts,sprint,action_hold,last_tap,accomplices]: table.clear()
	gather_until84=t+1400 if host==me else 0
func advance(a,s,dt,t):
	if not live: return
	if me==host:
		if gather_until84:
			collect(a,s,t)
			if t<gather_until84 and players.size()<s.members.size(): return
			for k in 3:
				if players.has(owners[k]): claimed_at[k]=players[owners[k]].recovery
			gather_until84=0
		next_tick=minf(next_tick+dt,.1)
		if next_tick>=1./30.:
			collect(a,s,t)
			while next_tick>=1./30.:
				next_tick-=1./30.
				traffic(a,1./30.)
				incident(a,1./30.)
				police(a,1./30.)
				cargo(a)
			masks(a.city)
			if accounts.has(me): settle(a,accounts[me])
	else:
		if last_frame<0: return
		if t>=last_beat:
			collect(a,s,t)
			last_beat=t+100
		if t-last_frame>1500:
			if not stale:
				stale=true
				for node in nodes: node.hide()
				a.street.traffic.signpost.hide()
				for model in a.street.life.event.models: model.hide()
				a.street.life.event.marker.hide()
				a.city.unavailable=7
			return
		street_time+=dt
	draw(a,dt)
func broadcast(a,s,t):
	if gather_until84 or not live or me!=host or t<next_frame: return
	next_frame=t+(125 if s.members.size()<=6 else 250)
	var buf=packet(a)
	for i in s.members:
		if i!=me and not s.hidden.has(i) and s.allows(i,gen):
			if s.has_method("transmit"): s.transmit(i,personal(buf,i))
			else: a.bridge_ab.command(a.ticket_ab,5,i,personal(buf,i))
