extends RefCounted
# Small unreliable side channel on the existing authenticated Quest lobby.
# Peers report input, never a balance, a reward, or an identity.
const TAG=180
const SIZE=64
var generation=0
var me=1
var host=1
var look=0
var lag89={}
var serial=0
var received={}
var peers={}
var next=0
var press=0
var train_edge=0
var taps=0
var last_p=0
var hands=[Vector3.ZERO,Vector3.ZERO]
var curls=0
var pin=Vector3.ZERO
var pinned=false
var vote=-1
var travel=-1
var online=false
var hint=""
var age=0
var local=Vector3.ZERO
var roster=[]
var vehicle=0
var state81={}
var ticket=0
var expiry=0
var zone=-1
var last_ticket=0
var snap={}
func reset():
	train_edge=0
	press=0
	last_p=0
	taps=0
	curls=0
	hands=[Vector3.ZERO,Vector3.ZERO]
	peers.clear()
	lag89.clear()
	received.clear()
	state81={}
	roster.clear()
	next=0
	expiry=0
	ticket=0
	serial=0
	online=false
	generation=0
	me=1
	host=1
	snap={}
	travel=-1
	pinned=false
	vote=-1
func bind_session(s,t):
	var owner=s.coordinator if "coordinator" in s and s.coordinator else s.owner
	if s.generation!=generation or s.self_id!=me or host!=owner or zone!=s.zone:
		reset()
		me=s.self_id
		generation=s.generation
		host=owner
		zone=s.zone
	online=true
	if t>=expiry: travel=-1
	roster.clear()
	if "members" in s:
		for i in s.members:
			if i!=me and not s.hidden.has(i) and s.allows(i,generation): roster.append(i)
	for i in peers.keys():
		if not s.allows(i,generation) or s.hidden.has(i) or t-peers[i].t>1250:
			peers.erase(i)
			lag89.erase(i)
func train_input(p,active):
	# A gesture can last a single physics frame between two pose packets.
	if not active: train_edge=0
	elif p and not press: train_edge=p
	press=p

func input(a,p,h,base,g,valid,in_train=false):
	train_input(p,in_train and me!=host)
	if p&4 and not last_p&4: taps=(taps+1)%256
	last_p=p
	local=base
	curls=0
	for i in 2:
		hands[i]=(h[i]-base).limit_length(2.8) if valid[i] else Vector3.ZERO
		for j in 5:
			var port=a.tracking66.ports[i]
			var flex=port.curl(j) if port.control and valid[i] else (g[i] if valid[i] else 0.)
			curls|=clampi(roundi(flex*3),0,3)<<(2*(j+5*i))
func pack(v,city):
	serial+=1
	var b=PackedByteArray()
	b.resize(SIZE)
	b[0]=TAG
	b.encode_u32(1,generation)
	b.encode_u32(5,serial)
	b[9]=v.kind
	b[10]=v.id if v.kind else 0
	b[11]=train_edge if v.kind==11 and train_edge else press
	train_edge=0
	b[12]=taps
	b[13]=int(city)
	b[14]=vote+1
	b[15]=travel+1
	b.encode_u32(58,ticket)
	b[16]=int(pinned)
	b.encode_u32(17,curls)
	for i in 2:
		b.encode_s16(21+i*2,roundi(clampf(local[i*2],-500,500)*50))
		b.encode_s16(25+i*2,roundi(clampf(pin[i*2],-500,500)*50))
		for j in 3: b.encode_s16(29+i*6+2*j,roundi(hands[i][j]*100))
	b[62]=vehicle if city else 0
	b[41]=clampi(v.step,0,255)
	b[42]=int(v.active)
	b[43]=int(v.land!=null)
	b[44]=int(v.ping)
	b[45]=v.shared
	b.encode_u32(48,look)
	if v.kind==11 and v.train and me==host: v.train.encode(b)
	if v.game:
		b[63]=v.game.lab
		b[46]=v.game.style
		b[47]=v.game.form
		if me==host: v.game.write_board(b)
	if city and state81 and not v.game:
		b.resize(79)
		var q=state81
		b[64]=81
		b[65]=int(q.foot)+2*int(q.busy)+4*int(q.ready)
		b[66]=q.paint
		b.encode_s16(67,roundi(q.speed*100.))
		b.encode_s16(69,roundi(q.park.x*50.))
		b.encode_s16(71,roundi(q.park.z*50.))
		b.encode_s16(73,roundi(wrapf(q.heading,-PI,PI)*10000.))
		b.encode_s16(76,roundi(wrapf(q.yaw,-PI,PI)*10000.))
		b[75]=clampi(roundi(q.impact*10),0,255)
		b[78]=q.recovery
	return b
func read(s,id,b,t):
	if b.size()<SIZE or b[0]!=TAG or b.decode_u32(1)!=generation or not s.allows(id,generation) or id==me or s.hidden.has(id): return false
	var seq=b.decode_u32(5)
	if seq<=received.get(id,0) or b[9]>11 or b[10]>=[1,36,60,100,50,20,52,12,25,12,3,1][b[9]]: return false
	if b[62]>=30 or b[16]>1 or b[42]>1 or b[43]>1 or b[44]>1 or b.decode_u32(17)>=1048576: return false
	if b[9] in [5,6,7] and (b[13]!=1 or b[43]): return false
	if b[9] in [1,2,3,4,8,9,10,11] and (b[13] or b[43]!=1): return false
	if b[11]>7 or b[13]!=int(s.zone==36) or b[14]>12 or b[15]>32 or b[46]>3 or b[47]>=10: return false
	var p=Vector3(b.decode_s16(21),0,b.decode_s16(23))*.02
	var pt=Vector3(b.decode_s16(25),0,b.decode_s16(27))*.02
	if p.length()>600 or pt.length()>600 or b[41]>6: return false
	var h=[]
	for i in 2:
		var hand=Vector3(b.decode_s16(29+i*6),b.decode_s16(31+i*6),b.decode_s16(33+i*6))*.01
		if hand.length()>2.82: return false
		h.append(p+hand)
	var old=peers.get(id,{})
	var extra=null
	var car={}
	if b.size()==79 and b[13] and b[64]==81:
		var park=Vector3(b.decode_s16(69),0,b.decode_s16(71))*.02
		if b[65]>7 or b[66]>=5 or absi(b.decode_s16(67))>3200 or park.length()>600: return false
		car={"recovery":b[78],"yaw":b.decode_s16(76)*.0001,"foot":bool(b[65]&1),"busy":bool(b[65]&2),"ready":bool(b[65]&4),"paint":b[66],"speed":b.decode_s16(67)*.01,"park":park,"heading":b.decode_s16(73)*.0001,"impact":b[75]*.1}
	elif b[9]==11 and id==host:
		if not preload("res://scripts/last_train.gd").valid_frame(b): return false
	elif b.size()>SIZE:
		if id!=host or b[9] not in [8,9]: return false
		extra=preload("res://scripts/arena80.gd").read_board(b)
		if extra==null: return false
		for member in extra.states:
			if member>30 or not s.allows(member,generation): return false
	if old and old.kind==b[9] and old.id==b[10] and t>old.t:
		var dt=t-old.t
		var velocity=(p-old.get("raw89",old.pos))*1000./dt
		if b[13]:
			# Foot speed and displacement must agree. A fresh stop, vehicle,
			# jump or delayed sample invalidates the previous velocity at once.
			var speed=absf(car.get("speed",0.))
			var measured=velocity.length()
			var walking=car.get("foot",false) and old.get("foot",false) and speed>.05 and speed<=2.81
			var sane_step=dt>=35 and dt<=240 and measured>.05 and measured<=4.2 and p.distance_squared_to(old.pos)<.49
			if walking and sane_step:
				lag89[id]=velocity.normalized()*speed
			else: lag89.erase(id)
		elif dt<=325 and velocity.length_squared()<1600:
			lag89[id]=lag89.get(id,velocity).lerp(velocity,.55)
		else: lag89.erase(id)
	else: lag89.erase(id)
	received[id]=seq
	var look_code=0 if extra else b.decode_u32(48)
	if look_code>=preload("res://scripts/atelier.gd").LIMIT: look_code=0
	if extra: look_code=old.get("look",0)
	peers[id]={"raw89":p,"look":look_code,"lab":b[63],"vehicle":b[62],"ticket":b.decode_u32(58),"pos":p,"kind":b[9],"id":b[10],"press":b[11],"taps":b[12],"vote":b[14]-1,"travel":b[15]-1,"pin":pt,"pinned":b[16]==1,"curls":b.decode_u32(17),"hands":h,"step":b[41],"active":b[42]==1,"land":b[43]==1,"ping":b[44]==1,"shared":b[45],"style":b[46],"form":b[47],"t":t,"board":extra,"trigger":old.get("trigger",false) or (not old.is_empty() and old.taps!=b[12])}
	if b[9]==11 and id==host: peers[id].train=b.duplicate()
	if car: peers[id].merge(car)
	return true
func predicted89(id,t):
	var q=peers[id]
	var base=q.get("raw89",q.pos)
	if not lag89.has(id) or local.distance_squared_to(base)<64: return base
	if zone==36:
		# Offset the avatar's 16/s smoothing lag for distant walkers only.
		var age=t-q.t
		if not q.get("foot",false) or age<0 or age>180: return base
		return base+(lag89[id]*(minf(age*.001+.045,.10))).limit_length(.28)
	return base+(lag89[id]*clampf((t-q.t)*.001,0.,.12)).limit_length(1.25)
func same(v,q):
	return q.kind==v.kind and (v.kind==0 or q.id==v.id) and q.land==(v.land!=null)
func send(a,s,t):
	bind_session(s,t)
	if next>t: return
	if s.has_method("transmit"):
		next=t+(50 if s.members.size()<=6 else 80 if s.members.size()<=12 else 125)
	else: next=t+(125 if s.members.size()<10 else 250)
	vehicle=a.city.vehicle if s.zone==36 and a.city else 0
	if s.zone==36 and a.city and a.street:
		state81=a.street.shared.local(a)
		local=a.city.pos
	else: state81={}
	look=a.crew.local_style
	var buf=pack(a.waves.v,s.zone==36)
	for id in s.members:
		if id!=me and not s.hidden.has(id) and s.allows(id,generation):
			if s.has_method("transmit"): s.transmit(id,buf)
			else: a.bridge_ab.command(a.ticket_ab,5,id,buf)


func winner(fallback):
	var totals={}
	var best=fallback
	totals[best]=1
	for q in peers.values():
		if q.vote>=0 and q.vote<12: totals[q.vote]=int(totals.get(q.vote,0))+1
	for i in 12:
		if int(totals.get(i,0))>totals[best]: best=i
	return best
# Every participant presses travel on their own headset. No move on packet receipt.
func consent(n,t):
	if roster.is_empty(): return false
	if me==host:
		if travel!=n or t>=expiry:
			last_ticket+=1
			ticket=last_ticket
			travel=n
			expiry=t+15000
	else:
		if not peers.has(host) or peers[host].travel!=n or not peers[host].ticket: return false
		if ticket!=peers[host].ticket or travel!=n:
			ticket=peers[host].ticket
			travel=n
			expiry=t+15000
	for id in roster:
		if not peers.has(id) or peers[id].travel!=n or peers[id].ticket!=ticket or peers[id].active: return false
	return t<expiry
