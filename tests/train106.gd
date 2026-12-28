extends "midnight101.gd"
const Rail=preload("res://scripts/last_train.gd")
const Wire106=preload("res://scripts/mesh80.gd")
class Lobby:
	var hidden={}
	var zone=-1
	func allows(i,g): return i in range(1,6) and g==3

func sync_test(count):
	var host=Rail.new()
	host.start_ticket=91
	var team={}
	for n in count: team[n+1]=[Vector3.ZERO,0]
	team[1]=[Rail.TICKET,4]
	host.advance(team,.02)
	team.erase(1)
	team[2]=[Rail.LEVER,1]
	host.advance(team,.02)
	team[2]=[Rail.LAMP,0]
	host.advance(team,.02)
	team[2][1]=2
	host.advance(team,.02)
	ck(host.phase==2,"wrong lamp")
	team[2][1]=1
	host.advance(team,.02)
	team[2]=[Vector3.ZERO,4]
	for i in 32: host.advance(team,.02)
	team[2][1]=0
	host.advance(team,.02)
	ck(host.seconds>4 and host.phase==3,"decoy")
	var owner=Wire106.new()
	owner.generation=3
	var client=Wire106.new()
	client.me=2
	client.generation=3
	var lobby=Lobby.new()
	var state={"kind":11,"id":0,"step":0,"land":true,"active":true,"train":host,"ping":false,"shared":0,"game":null}
	client.train_input(1,true)
	client.train_input(0,true)
	ck(owner.read(lobby,2,client.pack(state,false),30) and owner.peers[2].press==1,"brief gesture sent")
	ck(owner.read(lobby,2,client.pack(state,false),40) and owner.peers[2].press==0,"released")
	client.train_input(2,true)
	client.train_input(0,false)
	ck(client.pack(state,false)[11]==0,"no carryover")
	var b=owner.pack(state,false)
	ck(client.read(lobby,1,b,50),"wire")
	ck(not client.read(lobby,1,b,51),"stale")
	var replica=Rail.new()
	replica.receive(client.peers[1].train)
	ck(replica.phase==3 and replica.seconds>4 and replica.rail==1,"migration")
	var broken=b.duplicate()
	broken[65]=4
	ck(not Rail.valid_frame(broken),"bad rail")
	replica.advance({2:[Rail.RIDER,4]},.02)
	replica.advance({2:[Rail.GATE,0]},.02)
	replica.advance({2:[Rail.GATE,4]},.02)
	ck(replica.ending==1,"rescued after migration")
	print("Relay participants ",count," / frame ",b.size())

func snap(k):
	if shots.is_empty(): return
	w.delay=0.
	w.control(a,.02,Vector2.ZERO,Vector2.ZERO,false,false,[0.,0.],[true,true])
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	ck(img.save_png(shots+"/train"+str(k)+".png")==OK,"frame")

func run():
	for n in [2,4,5]: sync_test(n)
	var lever=Rail.new()
	for i in [1,2]:
		var move=Vector3.DOWN if i==1 else Vector3.RIGHT
		for tracked in [true,false,true]:
			ck(lever.gesture(i,1,[Vector3.ZERO,Vector3.ZERO],[tracked,true])==0,"neutral")
		ck(lever.gesture(i,1,[move*.15,Vector3.ZERO],[true,true])==1,"pull")
		lever.gesture(i,0,[Vector3.ZERO,Vector3.ZERO],[true,true])
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://train-"+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	w=a.waves
	v=w.v
	var xp=a.journal.xp()
	for k in 4:
		key(KEY_V)
		select(2)
		select(9)
		select(3)
		ck(v.active and v.kind==11,"phone")
		tick()
		await snap(k*3)
		walk(Rail.TICKET)
		tap(4)
		walk(Rail.LEVER)
		var side=1+k%2
		tap(side)
		walk(Rail.LAMP)
		tap(3-side)
		ck(v.train.phase==2,"wrong switch")
		tap(side)
		await snap(k*3+1)
		walk(Vector3(3 if side==2 else -3,0,-3))
		for t in 36: tick(4)
		tick()
		if k<2:
			walk(Rail.RIDER)
			tap(4)
		await snap(k*3+2)
		walk(Rail.GATE)
		tap(4)
		ck(not v.active and v.train.ending==(side if k<2 else 0),["end",k,v.desc,v.train.phase])
		print("Rail ",k," ending ",v.train.ending," lost ",v.train.lost," time ",v.time)
		leave()
	ck(a.journal.xp()==xp+225,"unique awards")
	ck(preload("res://scripts/journal.gd").new(fn).total("train105_")==3,"disk")
	print("Train106 ",checks-bad,"/",checks)
	for voice in a.sound.voices: voice.stop()
	await create_timer(.4).timeout
	a.free()
	await process_frame
	quit(int(bad>0))
