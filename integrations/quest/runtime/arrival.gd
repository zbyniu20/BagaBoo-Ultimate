extends RefCounted
# After a roster changes, an old group of the same size can return with the
# same members. Require a fresh owner epoch. Transport already authenticates
# sender and lobby membership. The challenge only filters delayed replies.
const HELLO:=73
const WELCOME:=74
var roster:=0
var challenge:=0
var world:=0
var next:=0
var owner:=false

func reset(tag:int,host:bool):
	owner=host
	roster=tag
	challenge=randi_range(1,2147483647)
	world=randi_range(1,2147483647) if owner else 0
	next=0

func message(kind:int,echo_value:int,session_id:int)->PackedByteArray:
	var b:=PackedByteArray()
	b.resize(14)
	b[0]=kind
	b[1]=5
	b.encode_u32(2,roster)
	b.encode_u32(6,echo_value)
	b.encode_u32(10,session_id)
	return b

func tick(t:int)->PackedByteArray:
	if not roster or world or t<next: return PackedByteArray()
	next=t+400
	return message(HELLO,challenge,0)

func answer(id:int,b:PackedByteArray)->PackedByteArray:
	var empty:=PackedByteArray()
	if b.size()!=14 or not roster or b[1]!=5 or b.decode_u32(2)!=roster: return empty
	var nonce:=b.decode_u32(6)
	var epoch:=b.decode_u32(10)
	if owner and id in range(2,31) and b[0]==HELLO and nonce>0 and not epoch:
		return message(WELCOME,nonce,world)
	if not owner and not world and id==1 and b[0]==WELCOME and nonce==challenge and epoch>0 and epoch<=2147483647:
		world=epoch
	return empty
