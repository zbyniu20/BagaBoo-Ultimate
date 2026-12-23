extends RefCounted
# Opaque per-session peer handles. Only a platform adapter may assert membership.
enum Phase { SOLO, META, PROOF, LOGIN, CREATE, READY, LOBBY, PLAY }
const PROTOCOL:=5
const MAX_USERS:=30
const TTL:=10000
const RULES:={"switch":1,"door":1,"item":16,"puzzle":35,"enemy":64,"mission":8,"game":64,"car":8,"secret":7}
var phase:=Phase.SOLO
var epoch:=0
var generation:=0
var serial:=0
var now:=0
var deadline:=0
var reason:="solo"
var self_id:=0
var owner:=0
var coordinator:=0
var zone:=-1
var cap:=0
var members:={}
var offers:={}
var cooldown:={}
var accepted:={}
var ledger:={}
var revision:=0
var applied:={}
var switches:={}
var blocked:={}
var muted:={}
var hidden:={}
var personal:=true
var previous:=0
var renewal:=false
var issuing:=false
var attempts:=0
var rtc:=false
var permission:=false
var listening:=false
var armed:=false
var transmitting:=false
var speaking:={}
var streams:={}
var levels:={}
var report_status:="unavailable"

func silence():
	permission=false
	listening=false
	transmitting=false
	armed=false
	speaking.clear()
	streams.clear()
	rtc=false

func reset_world():
	generation+=1
	ledger.clear()
	applied.clear()
	switches.clear()
	revision=0
	offers.clear()
	accepted.clear()
	coordinator=0
	silence()

func close(why:="solo"):
	epoch+=1
	reset_world()
	phase=Phase.SOLO
	self_id=0
	owner=0
	previous=0
	members.clear()
	cooldown.clear()
	blocked.clear()
	muted.clear()
	hidden.clear()
	levels.clear()
	renewal=false
	issuing=false
	deadline=0
	reason=why

func advance(t:int):
	now=maxi(now,t)
	if deadline and now>=deadline:
		close("timeout")
		return
	for token in offers.keys():
		var offer:Dictionary=offers[token]
		if now>=offer.until:
			offers.erase(token)
			cooldown[offer.pair]=offer.until+500
	for key in cooldown.keys():
		if cooldown[key]<=now: cooldown.erase(key)
	for id in speaking.keys():
		if speaking[id]<=now: speaking.erase(id)
	for id in streams.keys():
		if streams[id].until<=now: streams.erase(id)

func start(t:int,adult_test:bool,private_access:bool)->int:
	close()
	advance(t)
	if not adult_test or not private_access:
		reason="denied"
		return -1
	phase=Phase.META
	deadline=now+12000
	reason="pending"
	return epoch

func result(ticket:int,event:String,ok:bool,identity:=0)->bool:
	if ticket!=epoch or deadline==0: return false
	var allowed:Dictionary={Phase.META:["entitlement"],Phase.PROOF:["proof"],Phase.LOGIN:["login","invalid_user"],Phase.CREATE:["created"]}
	if event not in allowed.get(phase,[]): return false
	if not ok:
		close("denied")
		return false
	match event:
		"entitlement": phase=Phase.PROOF
		"proof": phase=Phase.LOGIN
		"invalid_user":
			# Native holds the continuance token. Never expose it to scripts.
			if renewal or issuing or identity!=1:
				close("denied")
				return false
			issuing=true
			attempts+=1
			phase=Phase.CREATE
		"created","login":
			if identity<=0 or (renewal and identity!=previous):
				close("profile")
				return false
			self_id=identity
			previous=identity
			phase=Phase.READY
			renewal=false
			issuing=false
			reason="ready"
			deadline=0
	return true

func renew(t:int)->int:
	if phase<Phase.READY: return -1
	reset_world()
	members.clear()
	owner=0
	epoch+=1
	renewal=true
	phase=Phase.META
	now=maxi(now,t)
	deadline=now+12000
	return epoch

func lobby(ticket:int,host:int,version:int,scene:int,capacity:int,private_lobby:bool)->bool:
	if ticket!=epoch or phase!=Phase.READY or host<=0 or version!=PROTOCOL or not private_lobby: return false
	if capacity<2 or capacity>MAX_USERS or scene not in range(-1,57): return false
	reset_world()
	owner=host
	zone=scene
	cap=capacity
	members.clear()
	members[host]=true
	phase=Phase.LOBBY
	return true

func invite(sender:int,peer:int)->int:
	if phase<Phase.LOBBY or not members.has(sender) or peer<=0 or members.has(peer) or blocked.has(peer): return -1
	var pair:=Vector2i(sender,peer)
	if cooldown.has(pair) or members.size()>=cap: return -1
	var sent:=0
	for offer in offers.values():
		if offer.peer==peer: return -1
		if offer.pair.x==sender: sent+=1
	if sent>=3: return -1
	serial+=1
	offers[serial]={"peer":peer,"pair":pair,"until":now+TTL,"epoch":epoch,"gen":generation}
	return serial

func answer(ticket:int,peer:int,token:int,yes:bool,verified_member:bool)->bool:
	if ticket!=epoch or not offers.has(token): return false
	var offer:Dictionary=offers[token]
	if peer!=offer.peer or offer.gen!=generation or not members.has(offer.pair.x): return false
	offers.erase(token)
	cooldown[offer.pair]=now+500
	if not yes or not verified_member or now>=offer.until or blocked.has(peer) or members.size()>=cap: return false
	members[peer]=true
	accepted[peer]=generation
	return true

func begin_world(candidate:int)->bool:
	if phase!=Phase.LOBBY or not members.has(self_id) or not members.has(candidate) or members.size()<2: return false
	coordinator=candidate
	phase=Phase.PLAY
	return true

func allows(id:int,gen:int)->bool:
	return phase==Phase.PLAY and gen==generation and members.has(id) and not blocked.has(id)

func remove(id:int):
	if id==self_id:
		close()
		return
	members.erase(id)
	accepted.erase(id)
	mute(id,true)
	switches.erase(id)
	for token in offers.keys():
		if offers[token].peer==id or offers[token].pair.x==id: offers.erase(token)
	if owner==id: owner=0
	if phase>=Phase.LOBBY and (coordinator==id or members.size()<2):
		# No trusted majority checkpoint. Stop instead of replaying rewards.
		reset_world()
		phase=Phase.LOBBY

func transfer(ticket:int,new_owner:int)->bool:
	if ticket!=epoch or not members.has(new_owner): return false
	owner=new_owner
	return true

func interact(gen:int,sender:int,seq:int,kind:String,index:int,value:int)->bool:
	if coordinator!=self_id or not allows(sender,gen) or not RULES.has(kind): return false
	if seq<=applied.get(sender,0) or seq>2147483647 or index<0 or index>=RULES[kind] or value not in [0,1]: return false
	var key:=kind+str(index)
	applied[sender]=seq
	if kind=="switch":
		if not value or switches.has(sender): return false
		switches[sender]=true
		if switches.size()<2: return true
		key="door0"
		value=1
	elif kind=="door": return false
	if ledger.has(key): return false
	ledger[key]=value
	revision+=1
	return true

func snapshot(peer:int)->Dictionary:
	if not allows(peer,generation) or self_id!=coordinator: return {}
	return {"gen":generation,"rev":revision,"zone":zone,"values":ledger.duplicate()}

func restore(sender:int,state:Dictionary)->bool:
	if sender!=coordinator or not allows(sender,generation) or state.get("gen")!=generation or state.get("zone")!=zone: return false
	var rev=state.get("rev")
	var values=state.get("values")
	if typeof(rev)!=TYPE_INT or rev<=revision or not values is Dictionary or values.size()!=rev or rev>196: return false
	var allowed:={}
	for name in RULES:
		for i in RULES[name]: allowed[name+str(i)]=true
	for k in values:
		if k=="switch0" or not allowed.has(k) or typeof(values[k])!=TYPE_INT or values[k] not in [0,1]: return false
	for k in ledger:
		if values.get(k)!=ledger[k]: return false
	ledger=values.duplicate()
	revision=rev
	return true

func mute(peer:int,value:bool):
	if value:
		muted[peer]=true
		speaking.erase(peer)
		streams.erase(peer)
	elif not blocked.has(peer): muted.erase(peer)

func block(peer:int):
	blocked[peer]=true
	hidden[peer]=true
	mute(peer,true)
	# A local block cannot force a remote party to stop receiving voice.
	if members.has(peer): close("blocked")

func can_report(peer:int)->bool:
	if peer==self_id or not members.has(peer): return false
	mute(peer,true)
	report_status="unavailable"
	return false

func audio(joined:bool,receive:bool,send:bool,granted:bool):
	if not joined or phase!=Phase.PLAY:
		silence()
		return
	rtc=true
	listening=receive
	permission=granted
	armed=send and granted
	transmitting=false
	if not receive:
		streams.clear()
		speaking.clear()

func ptt(held:bool,granted:bool):
	if not granted:
		silence()
		return
	transmitting=phase==Phase.PLAY and rtc and armed and permission and held

func volume(peer:int,value:float):
	if is_finite(value): levels[peer]=clampf(value,0.,1.)

func mix(gen:int,peer:int,head:Vector3,listener:Transform3D,dt:float,unmixed:bool)->Vector2:
	if not unmixed or not rtc or not listening or not allows(peer,gen) or peer==self_id or muted.has(peer) or not head.is_finite(): return Vector2.ZERO
	var delta:=listener.affine_inverse()*head
	var pan:=clampf(delta.normalized().x,-1.,1.)
	var target:float=levels.get(peer,1.)*clampf(1.-delta.length()/14.,0.,1.)
	var prior:float=streams.get(peer,{}).get("gain",0.)
	var gain:=lerpf(prior,target,1.-exp(-12.*clampf(dt,0.,.1)))
	streams[peer]={"gain":gain,"until":now+240}
	if target>.001: speaking[peer]=now+220
	return Vector2(sqrt(.5-.5*pan),sqrt(.5+.5*pan))*gain
