extends RefCounted
# Reliable packets only. A host announcement never overrides local consent or a lock.
const VOTE:=81
const BOARD:=82
const SIZE:=18
var city:=false
var willing:=false
var flags:=0
var trip:=1
var next:=0
var revision:=0
var sent:=0
var received:={}
var round_id:=-1

func active(p)->bool:
	return p.count>=3 and p.mode!=p.Mode.LIVE

func reset_for(p):
	if round_id==p.round_id: return
	round_id=p.round_id
	flags=0
	willing=false
	received.clear()
	next=0

func toggle(p,unlocked:bool):
	if not active(p) or not unlocked: return
	reset_for(p)
	if city:
		if p.me==1:
			trip+=1
			city=false
			willing=false
			flags=0
			next=0
		return
	willing=not willing
	if p.me==1: flags=(flags|1) if willing else (flags&~1)
	next=0

func packet(p,t:int)->PackedByteArray:
	var b=PackedByteArray()
	if not active(p) or not p.world: return b
	reset_for(p)
	if t<next: return b
	next=t+500
	if p.me==1 and flags==p.full() and willing: city=true
	sent+=1
	b.resize(SIZE+4 if p.count>6 else SIZE)
	b[0]=BOARD if p.me==1 else VOTE
	b[1]=p.count
	b.encode_u32(2,p.world)
	b.encode_u32(6,p.round_id)
	b.encode_u32(10,sent)
	b.encode_u16(14,trip)
	if p.count>6: b.encode_u32(SIZE,flags if p.me==1 else int(willing))
	else: b[16]=flags if p.me==1 else int(willing)
	b[17]=int(city)
	return b

func receive(p,id:int,b:PackedByteArray,allowed:bool)->bool:
	if not active(p) or id==p.me or id<1 or id>p.count or b.size()!=(SIZE+4 if p.count>6 else SIZE): return false
	if b[1]!=p.count or b.decode_u32(2)!=p.world or b.decode_u32(6)!=p.round_id: return false
	reset_for(p)
	var value:int=b.decode_u32(SIZE) if p.count>6 else b[16]
	if p.count>6 and b[16]!=0: return false
	var seq=b.decode_u32(10)
	var epoch=b.decode_u16(14)
	if seq<=received.get(id,0) or epoch<trip or b[17]>1: return false
	if p.me==1:
		if b[0]!=VOTE or epoch!=trip or value>1 or city: return false
		var bit=1<<(id-1)
		var prev=flags
		flags=(flags|bit) if value else (flags&~bit)
		if prev!=flags: next=0
	else:
		if id!=1 or b[0]!=BOARD or value>p.full(): return false
		if b[17] and (not willing or not allowed or epoch!=trip or value!=p.full()): return false
		if epoch>trip:
			willing=false
			trip=epoch
		city=bool(b[17])
		flags=value
	received[id]=seq
	return true

func votes()->int:
	var total=0
	for i in 30: total+=(flags>>i)&1
	return total
