extends RefCounted
# Small, fixed binary messages. No Variant deserialization from peers.
const Packet=preload("packet.gd")
const Session=preload("session.gd")
var session:=Session.new()
var poses:=Packet.new()
var peer:=0
var seq:=0
var control:=0
var seen:=0
var pending:=false
var ready:=false
var partner_ready:=false
var trip:=preload("convoy.gd").new()

func embark(unlocked:bool)->bool:
	if not unlocked or not ready or not partner_ready or session.zone!=-1 or not session.allows(peer,session.generation): return false
	session.zone=36
	poses.peers.clear()
	pending=false
	return true

var sign_id:=-1
var next_sync:=0
var last_ping:=-1

func pair(local:int,gen:int,t:int)->bool:
	if session.phase not in [Session.Phase.READY,Session.Phase.LOBBY] or gen<=0 or local not in [1,2]: return false
	if session.phase==Session.Phase.READY and not session.lobby(session.epoch,1,Session.PROTOCOL,-1,2,true): return false
	session.self_id=local
	session.members[2]=true
	session.generation=gen
	peer=3-local
	seen=t
	return session.begin_world(1)

func event(kind:int,value:int)->PackedByteArray:
	var b:=PackedByteArray()
	b.resize(9)
	b[0]=kind
	b.encode_u32(1,session.generation)
	b.encode_u32(5,value)
	return b

func press()->PackedByteArray:
	if not session.allows(peer,session.generation) or session.ledger.has("door0"): return PackedByteArray()
	control+=1
	if session.self_id==1:
		session.interact(session.generation,1,control,"switch",0,1)
		return status()
	pending=true
	return event(1,control)

func status()->PackedByteArray:
	return event(2,3 if session.ledger.has("door0") else int(session.switches.has(2)))

func receive(sender:int,channel:int,b:PackedByteArray,t:int)->PackedByteArray:
	var none:=PackedByteArray()
	if sender!=peer or not session.allows(sender,session.generation): return none
	if channel==0:
		if poses.receive(session,sender,b,t): seen=t
		return none
	if channel!=1 or b.size()!=9 or b.decode_u32(1)!=session.generation: return none
	var v:=b.decode_u32(5)
	if b[0]==5 and v==36: partner_ready=true
	if b[0]==1 and sender==2 and session.zone==-1:
		session.interact(session.generation,sender,v,"switch",0,1)
		return status()
	if b[0]==2 and session.zone==-1 and sender==1 and v in [1,3]:
		pending=false
		if v==3: session.restore(1,{"gen":session.generation,"zone":session.zone,"rev":1,"values":{"door0":1}})
	if b[0]==3: return event(4,v)
	if b[0]==4 and v==last_ping:
		var rtt:=t-v
		if poses.peers.has(peer): poses.sample(t,poses.peers[peer].sent,rtt)
		last_ping=-1
	return none

func tick(t:int)->Array:
	session.advance(t)
	if session.phase!=Session.Phase.PLAY: return []
	if t-seen>5000:
		session.close("timeout")
		return []
	if t<next_sync: return []
	next_sync=t+750
	last_ping=t
	var out:=[event(3,t)]
	if ready: out.append(event(5,36))
	if session.zone==36: return out
	if session.self_id==1: out.append(status())
	elif pending: out.append(event(1,control))
	return out
