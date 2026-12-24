extends RefCounted
# Channel 0 is lossy. Channel 1 carries reliable commands and coordinator snapshots.
const SIZE:=69
const VERSION:=5
const CITY_SIZE:=SIZE+13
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

static func encode(gen:int,seq:int,stamp:int,zone:int,points:Array,axes:Array,sign_id:int,car:=[])->PackedByteArray:
	var b:=PackedByteArray()
	if zone not in range(-1,57) or gen<1 or seq<1 or points.size()!=4 or sign_id not in range(-1,10) or axes.size()!=3: return b
	for v in points:
		if not v is Vector3 or not v.is_finite() or v.length()>600: return b
	b.resize(CITY_SIZE if zone==36 else SIZE)
	if zone==36:
		if car.size()!=9 or not is_finite(car[0]) or car[1] not in range(8) or car[2] not in range(16) or car[3] not in range(5) or not is_finite(car[4]): return PackedByteArray()
		if not is_finite(car[5]) or car[5]<0 or car[5]>32 or car[6]<1 or car[6]>65535 or car[7] not in range(10) or car[8] not in range(16): return PackedByteArray()
		b.encode_u16(SIZE+7,roundi(car[5]*100.))
		b.encode_u16(SIZE+9,car[6])
		b[SIZE+11]=car[7]
		b[SIZE+12]=car[8]
		b.encode_s16(SIZE,roundi(wrapf(car[0],-PI,PI)*10000.))
		b[SIZE+2]=car[1]
		b[SIZE+3]=car[2]
		b[SIZE+4]=car[3]
		b.encode_u16(SIZE+5,floori(fposmod(car[4],90.)*100.))
	b[0]=VERSION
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
	for i in 3:
		var basis=axes[i]
		if not basis is Basis or not basis.is_finite() or basis.determinant()<.001: return PackedByteArray()
		var rotation:Quaternion=basis.orthonormalized().get_rotation_quaternion()
		var values:=[rotation.x,rotation.y,rotation.z,rotation.w]
		for j in 4: b.encode_s16(45+8*i+2*j,roundi(values[j]*32767.))
	return b

func receive(s,peer:int,b:PackedByteArray,now:int)->bool:
	if b.size()!=(CITY_SIZE if s.zone==36 else SIZE) or b[0]!=VERSION or b[1]!=s.zone+1 or b[2]>10 or peer==s.self_id or not s.allows(peer,b.decode_u32(3)): return false
	var seq:=b.decode_u32(7)
	if not seq or seq<=last.get(Vector2i(peer,s.generation),0): return false
	var p:=Vector3(b.decode_s32(15),b.decode_s32(19),b.decode_s32(23))*.01
	if p.length()>600: return false
	var car:=[]
	if s.zone==36:
		var yaw:=b.decode_s16(SIZE)
		if absf(p.x)>360. or p.z < -432. or p.z>48. or absf(p.y)>4. or absi(yaw)>31416 or b[SIZE+2]>7 or b[SIZE+3]>15 or b[SIZE+4]>4 or b.decode_u16(SIZE+5)>=9000: return false
		if b.decode_u16(SIZE+7)>3200 or b.decode_u16(SIZE+9)==0 or b[SIZE+11]>=10 or b[SIZE+12]>=16: return false
		car=[yaw*.0001,b[SIZE+2],b[SIZE+3],b[SIZE+4],b.decode_u16(SIZE+5)*.01,b.decode_u16(SIZE+7)*.01,b.decode_u16(SIZE+9),b[SIZE+11],b[SIZE+12]]
	var hands:=[]
	for i in 9:
		var number:=b.decode_s16(27+i*2)
		if absi(number)>400: return false
		hands.append(number*.01)
	var rotations:=[]
	for i in 3:
		var pos:=45+8*i
		var rotation:=Quaternion(b.decode_s16(pos)/32767.,b.decode_s16(pos+2)/32767.,
				b.decode_s16(pos+4)/32767.,b.decode_s16(pos+6)/32767.)
		if absf(rotation.length_squared()-1.)>.0002: return false
		rotations.append(rotation.normalized())
	hands.append(rotations[0].get_euler().y)
	last[Vector2i(peer,s.generation)]=seq
	peers[peer]={"car":car,"gen":s.generation,"at":p,"q":hands,"rotations":rotations,"sign":b[2]-1,"until":now+1250,"sent":b.decode_u32(11)}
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
		var outfit:Array=looks.get(id,[])
		var code:int=outfit[3] if outfit and outfit[0]==s.generation and outfit[2]>now else 0
		output.append([id,s.zone,[p.x,p.y,p.z],item.q,false,false,0,0,[],0.,0,code,0,false,0,-1,-1,item.sign])
		if s.zone==36:
			var row:Array=output.back()
			row[9]=item.car[0]
			row[12]=item.car[1]
			row[13]=bool(item.car[2]&1)
			row[10]=int(bool(item.car[2]&8))
	return output

# In the A/B station each device starts at the origin looking towards -Z.
# This self-inverse transform puts the other player across the table.
const OPPOSITE:=Quaternion(0.,1.,0.,0.)
func station_rows(s,now:int)->Array:
	var team:=rows(s,now)
	for row in team:
		var p:Array=row[2]
		p[0]=-p[0]
		p[2]=-2.2-p[2]
		var q:Array=row[3].duplicate()
		for i in [0,2,3,5,6,8]: q[i]=-q[i]
		q[9]=wrapf(q[9]+PI,-PI,PI)
		row[3]=q
	return team

func orient(peer:int,actor:Dictionary,dt:float,station:=true):
	var rotations:Array=peers[peer].rotations
	var parts:=[actor.head,actor.palms[0],actor.palms[1]]
	var smooth:Array=actor.get("smoothed_rotations",[])
	var blend:=1.-exp(-18.*clampf(dt,0.,.1))
	for i in 3:
		var target:Quaternion=OPPOSITE*rotations[i] if station else rotations[i]
		if i>=smooth.size(): smooth.append(target)
		else: smooth[i]=smooth[i].slerp(target,blend).normalized()
		parts[i].quaternion=smooth[i]
	actor.smoothed_rotations=smooth

# Optional datagram on the pose channel. Older clients ignore its distinct size.
# No inventory, currency or account information leaves the profile.
const Style=preload("res://scripts/atelier.gd")
var looks:={}
var next_style:=0
var sent_style:=0
func cosmetic(gen:int,seq:int,code:int,now:int)->PackedByteArray:
	var b:=PackedByteArray()
	if gen<=0 or seq<=0 or code<0 or code>=Style.LIMIT: return b
	if code==sent_style and (not code or now<next_style): return b
	sent_style=code
	next_style=now+2500
	b.resize(13)
	b[0]=28
	b.encode_u32(1,gen)
	b.encode_u32(5,seq)
	b.encode_u32(9,code)
	return b

func read_cosmetic(s,peer:int,b:PackedByteArray,now:int)->bool:
	if b.size()!=13 or b[0]!=28 or peer==s.self_id or s.hidden.has(peer): return false
	var gen:=b.decode_u32(1)
	var seq:=b.decode_u32(5)
	var code:=b.decode_u32(9)
	if not gen or not seq or not s.allows(peer,gen) or code>=Style.LIMIT: return false
	var previous:Array=looks.get(peer,[])
	if previous and gen==previous[0] and (seq<=previous[1] or now<previous[2]-7350): return false
	looks[peer]=[gen,seq,now+7500,code]
	return true
