extends SceneTree
const Room=preload("res://itch/room.gd")
class Fake extends "res://itch/room.gd":
	var sent=[]
	func send_wire(id,b,reliable=true):
		sent.append([id,b,reliable])
		return true
var n=0
var bad=0
func check(ok,msg):
	n+=1
	if not ok:
		bad+=1
		printerr("FAIL ",msg)
func _initialize():
	var server=Fake.new()
	server.open=true
	server.ready=true
	server.server=true
	server.self_id=1
	server.generation=55
	server.code="11111111"
	server.fallback="22222222"
	server.members={1:true,2:true,3:true,4:true}
	server.seats={1:1,12:2,13:3,14:4}
	server.successor=2
	server.next_ip="127.0.0.1"
	server.broadcast()
	var leader=Fake.new()
	var guest=Fake.new()
	for c in [leader,guest]:
		c.code=server.code
		c.open=true
		c.handle(1,server.sent[0 if c==leader else 1][1],100)
	check(leader.ready and leader.passes.size()==3,"nominated successor gets all seats")
	check(guest.ready and guest.passes.keys()==[3],"private seat")
	var old=server.sent[1][1]
	for i in old.size():
		guest.handle(1,old.slice(0,i),110)
	check(guest.generation==55 and guest.deadline==100+Room.SILENCE84,"reject short plans")
	var token=guest.passes[3]
	guest.returning={3:token}
	guest.ready=false
	guest.recovering=true
	guest.generation=56
	guest.coordinator=2
	guest.code="22222222"
	guest.connected(1)
	var msg=guest.sent[0][1]
	check(msg.size()==23 and msg.slice(7)==token.slice(0,16),"no host secret in request")
	leader.server=true
	leader.ready=false
	leader.recovering=true
	leader.threshold=2
	leader.generation=56
	leader.coordinator=2
	leader.members={2:true}
	leader.seats={1:2}
	leader.pending={13:5100,14:5100}
	leader.until84=22000
	leader.returning=leader.passes.duplicate()
	leader.returning.erase(2)
	leader.passes.clear()
	leader.successor=3
	leader.code="22222222"
	leader.next_ip="127.0.0.1"
	leader.fallback="33333333"
	var wrong=msg.duplicate()
	wrong[2]=4
	leader.handle(13,wrong,150)
	wrong=msg.duplicate()
	wrong.encode_u32(3,55)
	leader.handle(13,wrong,151)
	check(leader.members.size()==1,"stale generation and wrong seat")
	leader.handle(13,msg,160)
	leader.handle(14,msg,170)
	check(leader.members.size()==2 and leader.seats.has(13) and not leader.seats.has(14),"one use")
	leader.resume_room(180)
	check(not leader.ready,"wait for remaining crew")
	leader.resume_room(14000)
	check(leader.ready and leader.returning.has(4),"quorum reserves late seat")
	guest.handle(1,leader.sent[1][1],14000)
	check(not guest.ready,"unauthenticated host ignored")
	guest.handle(1,leader.sent[0][1],14001)
	guest.handle(1,leader.sent[1][1],14002)
	check(guest.ready and guest.coordinator==2,"mutual confirmation")
	guest.handle(1,old,14003)
	check(guest.generation==56 and guest.coordinator==2,"stale roster")
	guest.handle(1,PackedByteArray([24,3,0,24,1,1]),14004)
	check(guest.inbox.is_empty(),"nested bundle rejected")
	var isolated=Fake.new()
	isolated.members={2:true}
	isolated.recovering=true
	isolated.threshold=2
	isolated.open=true
	isolated.until84=100
	isolated.resume_room(110)
	check(not isolated.open and not isolated.ready,"no quorum")
	for c in [server,leader,guest,isolated]: c.close()
	print("GUARDS84 ",n-bad,"/",n)
	quit(int(bad>0))
