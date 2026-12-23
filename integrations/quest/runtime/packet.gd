extends RefCounted
# Channel 0 is lossy. Channel 1 carries reliable commands and coordinator snapshots.
const SIZE:=47
const HZ:=15
const MAX_BYTES:=24000
var peers:={}
var last:={}
var next:={}
var credit:={}
var clock_offset:=0.
var jitter:=0.

func sample(local_ms:int,remote_ms:int,rtt:int):
	if rtt<0 or rtt>2000: return
	var diff:=clampf(remote_ms+.5*rtt-local_ms,-60000.,60000.)
	jitter=lerpf(jitter,absf(diff-clock_offset),.12)
	clock_offset=lerpf(clock_offset,diff,.15)

func allow(peer:int,now:int,distance:float,size:int)->bool:
	if size<=0 or size>1100 or now<next.get(peer,0): return false
	var b:Vector2=credit.get(peer,Vector2(MAX_BYTES,now))
	var available:=minf(MAX_BYTES,b.x+maxf(0.,now-b.y)*MAX_BYTES/1000.)
	if available<size: return false
	next[peer]=now+(66 if distance<8 else 150 if distance<25 else 500)
	credit[peer]=Vector2(available-size,now)
	return true

static func encode(gen:int,seq:int,stamp:int,zone:int,points:Array,yaw:float,sign_id:int)->PackedByteArray:
	var b:=PackedByteArray()
	if zone not in range(-1,57) or gen<1 or seq<1 or points.size()!=4 or sign_id not in range(-1,10) or not is_finite(yaw): return b
	for v in points:
		if not v is Vector3 or not v.is_finite() or v.length()>600: return b
	b.resize(SIZE)
	b[0]=1
	b[1]=zone+1
	b[2]=sign_id+1
	b.encode_u32(3,gen)
	b.encode_u32(7,seq)
	b.encode_u32(11,stamp)
	for i in 4:
		for a in 3:
			var number:=roundi(points[i][a]*100.)
			if i==0: b.encode_s32(15+a*4,number)
			elif absi(number)<=400: b.encode_s16(27+6*(i-1)+a*2,number)
			else: return PackedByteArray()
	b.encode_s16(45,roundi(wrapf(yaw,-PI,PI)*10000.))
	return b

func receive(s,peer:int,b:PackedByteArray,now:int)->bool:
	if b.size()!=SIZE or b[0]!=1 or b[1]!=s.zone+1 or b[2]>10 or peer==s.self_id or not s.allows(peer,b.decode_u32(3)): return false
	var seq:=b.decode_u32(7)
	if not seq or seq<=last.get(Vector2i(peer,s.generation),0): return false
	var p:=Vector3(b.decode_s32(15),b.decode_s32(19),b.decode_s32(23))*.01
	if p.length()>600: return false
	var hands:=[]
	for i in 9:
		var number:=b.decode_s16(27+i*2)
		if absi(number)>400: return false
		hands.append(number*.01)
	var angle:=b.decode_s16(45)*.0001
	if absf(angle)>3.142: return false
	hands.append(angle)
	last[Vector2i(peer,s.generation)]=seq
	peers[peer]={"gen":s.generation,"at":p,"q":hands,"sign":b[2]-1,"until":now+1250,"sent":b.decode_u32(11)}
	return true

func rows(s,now:int)->Array:
	var output:=[]
	for id in peers.keys():
		var item:Dictionary=peers[id]
		if item.until<=now or not s.allows(id,item.gen):
			peers.erase(id)
			continue
		if s.hidden.has(id): continue
		var p:Vector3=item.at
		output.append([id,s.zone,[p.x,p.y,p.z],item.q,false,false,0,0,[],0.,0,0,0,false,0,-1,-1,item.sign])
	return output
