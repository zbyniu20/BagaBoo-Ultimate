extends SceneTree
# Exercise repeated LAN handovers and refilling the 30th slot. Loss notification
# is injected, all joins, passes, roster messages and pose data use actual ENet.
const Room=preload("res://itch/room.gd")
var rooms=[]
var port=32000+randi()%11000
func _initialize(): call_deferred("run")
func pump(test):
	var until=Time.get_ticks_msec()+8500
	while Time.get_ticks_msec()<until:
		for r in rooms: r.tick(Time.get_ticks_msec())
		if test.call(): return true
		await process_frame
	return false
func full(leader):
	for r in rooms:
		if not r.ready or r.coordinator!=leader.self_id or r.members.size()!=30 or r.generation!=leader.generation or r.successor!=leader.successor or r.fallback!=leader.fallback: return false
	return true
func stop(msg):
	for r in rooms: r.close()
	if msg: printerr("FAIL ",msg)
	quit(0 if not msg else 1)
func run():
	var host=Room.new()
	rooms.append(host)
	if not host.launch(true,false,"","",port): return stop("start")
	for i in 29:
		var r=Room.new()
		rooms.append(r)
		if not r.launch(false,false,host.code,"127.0.0.1",port): return stop("join")
	var changed=0
	var inputs=0
	var pose=PackedByteArray()
	pose.resize(79)
	pose[0]=180
	for i in 100:
		if not await pump(func():return full(host)): return stop("full roster "+str(i))
		var slot=host.successor
		var lost=host
		var gen=host.generation
		rooms.erase(lost)
		host=rooms.filter(func(r):return r.self_id==slot)[0]
		lost.close()
		for r in rooms: r.departed(1)
		if not await pump(func():return rooms.all(func(r):return r.ready and r.members.size()==29 and r.coordinator==slot and r.generation==gen+1)): return stop("migration "+str(i))
		if rooms.filter(func(r):return r.server).size()!=1 or not host.server: return stop("split")
		changed+=1
		if not lost.launch(false,false,host.code,"127.0.0.1",port): return stop("refill")
		rooms.append(lost)
		if not await pump(func():return full(host)): return stop("rejoin "+str(i))
		for r in rooms:
			if r!=host: r.transmit(slot,pose)
		if not await pump(func():return host.inbox.size()==29): return stop("upstream "+str(i))
		inputs+=host.inbox.size()
		host.inbox.clear()
		if changed%20==0: print("round ",changed," seats ",host.members.size()," pose messages ",inputs)
	print("ROTATION84 ",changed,"/100 ",inputs,"/2900")
	stop("")
