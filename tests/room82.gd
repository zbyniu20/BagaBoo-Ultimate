extends SceneTree
const Room=preload("res://itch/room.gd")
var rooms=[]
var fails=0
var checks=0
var port=33000+randi()%10000
func check(ok,label):
	checks+=1
	if not ok:
		fails+=1
		printerr("FAIL ",label)
func _initialize(): call_deferred("run")
func pump(test,limit=4000):
	var end=Time.get_ticks_msec()+limit
	while Time.get_ticks_msec()<end:
		for r in rooms: r.tick(Time.get_ticks_msec())
		if test.call(): return true
		await process_frame
	return false
func run():
	var h=Room.new()
	rooms.append(h)
	check(h.launch(true,false,"","",port),"host")
	var wrong=Room.new()
	rooms.append(wrong)
	check(wrong.launch(false,false,"11111111" if h.code!="11111111" else "22222222","127.0.0.1",port),"bad join")
	check(await pump(func():return not wrong.open) and not wrong.ready and h.members.size()==1,"deny")
	rooms.erase(wrong)
	for k in 29:
		var c=Room.new()
		rooms.append(c)
		check(c.launch(false,false,h.code,"127.0.0.1",port),"join")
	check(await pump(func():return rooms.all(func(r):return r.members.size()==30),8500),"30 connected")
	if fails:
		for r in rooms:r.close()
		quit(1)
		return
	var a=rooms[1]
	var b=rooms[2]
	var raw=PackedByteArray()
	raw.resize(79)
	raw[0]=180
	for k in 6:
		a.transmit(1,raw)
		if await pump(func():return h.inbox.size()>0,120): break
	check(await pump(func():return h.inbox.size()==1),"client → host")
	if h.inbox:
		var row=h.inbox.pop_front()
		check(row[0]==a.self_id,"seat")
		h.relay(row[0],row[1])
		check(await pump(func():return b.inbox.size()==1),"relay")
		check(not a.inbox,"no echo")
	var bogus=h.envelope(1,raw,[Vector3.UP,0.])
	h.handle(h.seats.find_key(a.self_id),bogus,Time.get_ticks_msec())
	check(h.inbox.is_empty(),"no identity substitution")
	for i in 29: rooms[i].vote()
	check(not await pump(func():return h.zone==36,200),"unanimous only")
	rooms[29].vote()
	check(await pump(func():return rooms.all(func(r):return r.zone==36 and r.generation==h.generation)),"all moved")
	var city=PackedByteArray()
	city.resize(260)
	city[0]=181
	h.transmit(b.self_id,city)
	check(await pump(func():return b.inbox.size()==1 and b.inbox[0][1].size()==260),"city packet")
	for r in rooms: r.vote()
	check(await pump(func():return rooms.all(func(r):return r.zone==-1)),"station")
	var former=a.self_id
	a.close()
	check(await pump(func():return not b.members.has(former) and h.members.size()==29),"player left")
	check(a.launch(false,false,h.code,"127.0.0.1",port),"rejoin")
	check(await pump(func():return a.ready and b.members.size()==30),"roster restored")
	for r in rooms: r.vote()
	check(await pump(func():return rooms.all(func(r):return r.zone==36)),"back to city")
	for round84 in 2:
		var old=rooms.filter(func(r):return r.server)[0]
		var leader=old.successor
		var pins=old.fallback
		var g=old.generation
		rooms.erase(old)
		var slots=rooms.map(func(r):return r.self_id)
		old.close()
		var ok=await pump(func():return rooms.all(func(r):return r.ready and r.coordinator==leader and r.members.size()==rooms.size()),19000)
		check(ok,"successor")
		if not ok:
			for r in rooms: print(r.self_id," ",r.status," ",r.members.size()," ",r.coordinator)
			break
		check(rooms.filter(func(r):return r.server).size()==1,"single host")
		check(rooms.map(func(r):return r.self_id)==slots,"stable slots")
		check(rooms.all(func(r):return r.zone==36 and r.generation==g+1 and r.code==pins),"same city")
		var current=rooms.filter(func(r):return r.server)[0]
		var peer=rooms.filter(func(r):return not r.server)[0]
		current.transmit(peer.self_id,city)
		check(await pump(func():return peer.inbox.size()==1),"new city authority")
		peer.inbox.clear()
		peer.transmit(leader,raw)
		check(await pump(func():return current.inbox.size()==1),"new upstream")
	for r in rooms: r.vote()
	check(await pump(func():return rooms.all(func(r):return r.zone==-1)),"new host vote")
	var promoted=rooms.filter(func(r):return r.server)[0]
	var removed=rooms.filter(func(r):return r.self_id==promoted.successor)[0]
	promoted.remove84(promoted.seats.find_key(removed.self_id))
	check(await pump(func():return not removed.open and not removed.recovering and promoted.members.size()==27),"removal does not trigger migration")
	for r in rooms:r.close()
	print("DIRECT82 ",checks-fails,"/",checks)
	quit(int(fails>0))
