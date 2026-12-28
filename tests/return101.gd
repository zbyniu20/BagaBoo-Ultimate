extends SceneTree
# One role per OS process. Only barriers and the room invitation use files.
# Poses and actor creation always use the shipped ENet and gameplay paths.
var dir:String
var role:String
var port:int
var a
var room
var net
var checks=0
var failed=0
var old_body=0
var old_seat=0
var returned=false
var initial_generation=0
var legs=[]
const ROLES=["host","observer","guest"]

func _initialize(): call_deferred("run")
func ck(condition,label):
	checks+=1
	if not condition:
		failed+=1
		printerr("FAIL ",role," ",label)

func tell(name,value="ok"):
	var f=FileAccess.open(dir.path_join(role+"-"+name+".part"),FileAccess.WRITE)
	f.store_string(str(value))
	f.close()
	DirAccess.rename_absolute(dir.path_join(role+"-"+name+".part"),dir.path_join(role+"-"+name))

func says(who,name):
	var path=dir.path_join(who+"-"+name)
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""

func quiet():
	var s=a.speech
	return not s.live and not s.hear and not s.pending and not s.mic and s.voices.is_empty() and not s.sent and not s.played

func hands(id):
	return [Vector3(-.25,1.1+.05*id,-.36),Vector3(.34,1.24,-.26-.03*id)]

func pump(ok,label):
	var timeout=Time.get_ticks_msec()+20000
	while Time.get_ticks_msec()<timeout:
		if room.open:
			var p=a.waves.position(a)
			var h=hands(room.self_id)
			net.input(a,1 if role=="guest" and not returned else 0,[p+h[0],p+h[1]],p,[1. if role=="guest" and not returned else 0.,0.],[true,true])
			a.tick82(1./60.)
		if not quiet(): ck(false,"voice became active");return false
		if ok.call(): return true
		await process_frame
	ck(false,[label,room.members.keys(),net.peers.keys(),a.people.actors.keys(),room.status])
	return false

func barrier(label):
	tell(label)
	return await pump(func():return ROLES.all(func(who):return says(who,label)=="ok"),label)

func seated(n):
	if not room.ready or room.rtc or room.members.size()!=n or a.people.actors.size()!=n-1 or net.peers.size()!=n-1: return false
	for i in room.members:
		if i==room.self_id: continue
		if not net.peers.has(i) or not a.people.actors.has(i) or not room.poses.has(i): return false
		var q=net.peers[i]
		var actor=a.people.actors[i]
		for hand in 2:
			if actor.palms[hand].position.distance_to(hands(i)[hand])>.026: return false
		if actor.head.position.distance_to(room.poses[i][0])>.026: return false
	return true

func audit(n,guest):
	ck(quiet(),"voice off")
	ck(room.generation==initial_generation and room.coordinator==1 and room.zone==-1 and room.migrations==0,"room unchanged")
	ck(a.people.get_child_count()==n-1 and a.view.team.size()==n-1,"single scene node per actor")
	ck(net.roster.size()==n-1 and net.received.size()==n-1,"roster and serials")
	var seen={}
	for i in room.members:
		if i==room.self_id: continue
		var q=net.peers[i]
		var actor=a.people.actors[i]
		var node=actor.root.get_instance_id()
		ck(not seen.has(node) and actor.root.is_visible_in_tree(),"visible unique root")
		seen[node]=true
		var seat=posmod(i-room.self_id,30)
		var radius=2.+floori((seat-1)/8.)
		var expected=a.waves.position(a)+radius*Vector3(sin(seat*PI/4.),0,-cos(seat*PI/4.))
		ck(q.pos.is_finite() and q.pos.distance_to(Vector3.ZERO)<.021,"station origin")
		ck(actor.root.global_position.is_finite() and actor.root.global_position.distance_to(expected)<.03,"station seating")
		ck(room.poses[i][0].is_finite() and room.poses[i][0].length()<=2.81,"head bounds")
		for index in 2:
			var hand=actor.palms[index]
			ck(q.hands[index].distance_to(q.pos+hands(i)[index])<.018,"quantized hand")
			ck(hand.global_position.is_finite() and hand.global_position.distance_to(expected+hands(i)[index])<.04,"world hand")
		if i==guest:
			if not returned:
				old_body=node
				ck(q.press==1 and q.curls==1023,"guest grip before exit")
			else:
				ck(node!=old_body,"new actor")
				ck(q.press==0 and q.curls==0 and not q.trigger,"neutral grip on return")
	legs.append(room.members.size())

func scenario():
	ck(quiet(),"default state")
	if role=="host":
		if not room.launch(true,false,"","",port): return false
		tell("code",room.code)
	else:
		if not await pump(func():return says("host","code")!="","invitation"): return false
		if role=="guest" and not await pump(func():return says("observer","joined")!="","observer joins first"): return false
		if not room.launch(false,false,says("host","code"),"127.0.0.1",port): return false
		if not await pump(func():return room.ready,"initial ready"): return false
		tell("joined",room.self_id)
	if not await pump(func():return seated(3) and says("guest","joined")!="","first three actors"): return false
	old_seat=int(says("guest","joined"))
	initial_generation=room.generation
	audit(3,old_seat)
	if not await barrier("first"): return false
	if role=="guest":
		a.leave82()
		await process_frame
		await process_frame
		ck(not room.open and not net.online and not a.people.actors and a.people.get_child_count()==0,"local exit cleanup")
		ck(not room.poses and not net.peers and quiet(),"local state cleared")
		ck(net.press==0 and net.curls==0 and net.hands==[Vector3.ZERO,Vector3.ZERO],"old input cleared")
		legs.append(0)
	else:
		if not await pump(func():return seated(2) and not room.members.has(old_seat),"departure observed"): return false
		await process_frame
		await process_frame
		ck(not is_instance_id_valid(old_body) and not a.people.actors.has(old_seat),"prior node freed")
		ck(not net.received.has(old_seat) and not net.peers.has(old_seat),"former peer discarded")
		ck(not room.poses.has(old_seat),"former head discarded")
		ck(not net.lag89.has(old_seat),"former prediction discarded")
		ck(not room.counts.has(old_seat),"former rate window discarded")
		audit(2,-1)
	if not await barrier("absent"): return false
	returned=true
	if role=="guest":
		if not room.launch(false,false,says("host","code"),"127.0.0.1",port): return false
		if not await pump(func():return room.ready,"return ready"): return false
		tell("return",room.self_id)
	if not await pump(func():return seated(3) and says("guest","return")!="","three actors restored"): return false
	var new_seat=int(says("guest","return"))
	ck(room.members.has(new_seat) and not room.members.has(old_seat),"new admission with no stale seat")
	ck(not room.poses.has(old_seat),"no old pose after return")
	audit(3,new_seat)
	var until=Time.get_ticks_msec()+1250
	if not await pump(func():return Time.get_ticks_msec()>until,"stability window"): return false
	ck(seated(3),"stable return")
	audit(3,new_seat)
	if role!="guest": old_body=a.people.actors[new_seat].root.get_instance_id()
	if not await barrier("again"): return false
	if role=="guest":
		a.leave82()
		if not room.launch(false,false,says("host","code"),"127.0.0.1",port): return false
		if not await pump(func():return room.ready,"rapid admission"): return false
		tell("rapid",room.self_id)
	if not await pump(func():return says("guest","rapid")!="" and not room.members.has(new_seat) and seated(3),"rapid rebuild"): return false
	await process_frame
	await process_frame
	var rapid=int(says("guest","rapid"))
	ck(not room.poses.has(new_seat) and not net.received.has(new_seat),"rapid departure cleanup")
	if role!="guest": ck(not is_instance_id_valid(old_body),"rapid old root freed")
	audit(3,rapid)
	print("RETURN101 ",role," seats=",old_seat,"->",new_seat,"->",rapid," members=",legs," voice_off=",quiet())
	return await barrier("last")

class RosterFixture extends "res://itch/room.gd":
	var frames=[]
	func send_wire(id,bytes,reliable=true):
		if id==12 and bytes[0]==ROSTER: frames.append(bytes)
		return true

func hot_slot():
	# Deliver two authentic rosters in the same frame. The old serial must
	# not suppress packet number one from a new occupant of seat 30.
	var host=RosterFixture.new()
	host.server=true
	host.ready=true
	host.self_id=1
	host.generation=703
	host.code="11111111"
	host.fallback="22222222"
	host.successor=2
	host.next_ip="127.0.0.1"
	host.seats={1:1}
	for i in range(1,31):
		host.members[i]=true
		if i!=1: host.seats[i+10]=i
	host.broadcast()
	room.code=host.code
	room.handle(1,host.frames.pop_back(),100)
	ck(room.ready and room.members.size()==30,"full roster")
	net.bind_session(room,100)
	var sender=preload("res://scripts/mesh80.gd").new()
	sender.generation=room.generation
	sender.serial=500
	sender.press=1
	ck(net.read(room,30,sender.pack(a.waves.v,false),100),"old serial")
	room.poses[30]=[Vector3.UP*1.6,0.]
	a.actors82(.02)
	ck(a.people.actors.has(30),"initial body")
	host.departed(40)
	host.pending[91]=800
	var hello=PackedByteArray([host.HELLO,host.VERSION])
	hello.append_array(host.code.to_ascii_buffer())
	host.accept_peer(91,hello,101)
	ck(host.seats.get(91)==30 and host.frames.size()==2,"publish vacancy before immediate reuse")
	for frame in host.frames: room.handle(1,frame,101)
	ck(room.members.has(30) and not room.poses.has(30) and not a.people.actors.has(30),"same-frame replacement")
	ck(not net.received.has(30) and not net.peers.has(30),"old serial removed")
	sender.serial=0
	sender.press=0
	ck(net.read(room,30,sender.pack(a.waves.v,false),102) and net.peers[30].press==0,"accept new serial one")
	host.close()
	a.leave82()
	await process_frame
	await process_frame

func queued_frames():
	# Isolated fixture. Seven logical seats activate bundle encoding. There
	# is no socket or microphone, no audio is transmitted to the test room.
	var r=preload("res://itch/room.gd").new()
	var s=preload("res://itch/speech83.gd").new()
	root.add_child(s)
	r.speech=s
	s.direct=r
	r.server=true
	r.seats={1:1,12:2,13:3}
	for i in range(1,8): r.members[i]=true
	r.mail90=[[2,6],[3,4],[2,5]]
	r.inbox=[[2,null],[3,null]]
	r.names={2:"Former",3:"Current"}
	r.poses={2:Vector3.UP,3:Vector3.LEFT}
	r.counts={2:5,3:7}
	s.new_voice(2,0,1)
	var old=s.voices[2]
	var player=old.player.get_instance_id()
	var voice=PackedByteArray([s.AUDIO,2])
	voice.resize(s.N+s.HEADER)
	old.queue[1]=voice
	s.sources={2:Vector3.UP,3:Vector3.ZERO}
	s.last[2]=5
	s.active[2]=5
	var motion=PackedByteArray([r.DATA,3])
	motion.resize(75)
	r.queue84(13,voice)
	r.queue84(13,motion)
	r.queue84(13,voice)
	r.queue84(14,voice)
	r.departed(12)
	await process_frame
	await process_frame
	ck(not s.voices.has(2) and old.queue.is_empty() and not is_instance_id_valid(player),"queued audio and player released")
	ck(not s.active.has(2) and not s.last.has(2) and not s.sources.has(2) and s.sources.has(3),"audio metadata")
	ck(not r.poses.has(2) and not r.names.has(2) and not r.counts.has(2),"roster buffers")
	ck(r.mail90==[[3,4]] and r.inbox==[[3,null]],"mixed pending messages")
	ck(not r.bundles.has(14) and r.bundles.has(13) and r.bundles[13].slice(3)==motion,"drop only departed audio, preserve other sender")
	s.suspend84()
	ck(s.sources.is_empty(),"spatial cache cleared on migration")
	r.close()
	s.free()

func run():
	var args=OS.get_cmdline_user_args()
	if args.size()!=3: quit(2);return
	role=args[0]
	dir=args[1]
	port=int(args[2])
	if not role in ROLES: quit(2);return
	if role=="host": await queued_frames()
	a=preload("res://scenes/station.tscn").instantiate()
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	room=a.direct
	net=a.waves.net
	if role=="host": await hot_slot()
	var ok=await scenario()
	ck(ok,"completed")
	a.leave82()
	await process_frame
	a.free()
	await process_frame
	print("RETURN101 ",role," checks=",checks," errors=",failed)
	quit(int(failed>0))
