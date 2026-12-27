extends SceneTree
const Room=preload("res://itch/room.gd")
const Release=preload("res://scripts/release99.gd")
var checks=0
var bad=0
var rooms=[]
var a
var v
func ck(value,msg):
	checks+=1
	if not value:
		printerr("FAIL ",msg)
		bad+=1
func _initialize(): call_deferred("run")
func pump(test,limit=4000):
	var end=Time.get_ticks_msec()+limit
	while Time.get_ticks_msec()<end:
		for room in rooms: room.tick(Time.get_ticks_msec())
		if test.call(): return true
		await process_frame
	return false
func tick(p,dt=.02):
	v.tick(a,dt,Vector2.ZERO,p,[Vector3.ZERO,Vector3.ZERO],[0.,0.],[true,true],null)
func content():
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://test100-"+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	var w=a.waves
	w.mount(a)
	v=w.v
	w.open(a,"monster")
	w.cur=8
	w.choose(a)
	for i in 4:
		w.cur=i
		w.choose(a)
	ck(w.lab==85,"four controls")
	w.cur=4
	w.choose(a)
	ck(a.journal.data.get("lab86")==85,"lab saved")
	w.close(a)
	ck(v.start(a,9,0),"arena")
	var ar=v.game
	ar.local_id=1
	var hero=ar.person(1,v.pos)
	var toy=ar.person(2,v.pos+Vector3.FORWARD*2)
	ar.players={1:hero,2:toy}
	ar.can_show=true
	ar.show_actors(a,v,hero)
	ar.strike(toy,1)
	ar.show_actors(a,v,hero)
	ck(not ar.actors[2].arms[0].visible and ar.actors[2].arms[1].visible and ar.mantle.loose.size()==1,"detached")
	ar.show_actors(a,v,hero)
	ck(ar.mantle.loose.size()==1,"no duplicate")
	ar.can_show=false
	ar.show_actors(a,v,hero)
	ck(ar.mantle.loose.is_empty() and ar.actors[2].palms[0].visible,"comfort")
	v.leave(a)
	for k in 3:
		for ending in 3:
			ck(v.start(a,10,k),"start")
			var e=v.story96
			e.rest=500.
			v.pos=e.RELICS[k]
			if ending==2: tick(4); tick(0)
			for s in 3:
				v.pos=v.goal
				match k:
					0:
						for mask in [[1,2,4],[2,4,1],[4,2,1]][s]: tick(mask); tick(0)
					1: tick([1,2,3][s],1.9); tick(0)
					2:
						for j in s+1:
							v.time=(floor(v.time/3.)+1)*3.
							tick(4)
							tick(0)
				ck(v.step==s+1,[k,s,ending])
			v.pos=v.goal
			if ending!=2: tick(4); tick(0); ck(v.active,"no secret bypass")
			tick([1,2,4][ending])
			ck(not v.active and a.journal.has("end97_%d_%d"%[k,ending]),"ending")
			v.leave(a)
	var combos={}
	for i in 36:
		v.id=i
		v.step=0
		v.dial94=0
		v.hold=0.
		v.time=0.
		combos[str(v.sequence94())+str(i/9)]=true
		for n in v.sequence94(): ck(not v.expert94(.02,n,n,Vector2.ZERO,[]),"sequence")
		ck(v.expert94(1.,4,[0,3,0,4][i/9],Vector2.ZERO,[]),"lock")
	ck(combos.size()==36,"unique locks")
	ck(v.start(a,0,0),"free roam")
	for n in [0,1,3,4,5]:
		v.event=6+n
		v.wave98=0
		v.port98=0
		for j in [3,2,1,1,1,2][n]:
			v.pos=v.C.centre(0)+Vector3.FORWARD.rotated(Vector3.UP,PI*.5*(n+j))*5.
			var bit=[4,1 if j==0 else 2,0,3,0,3 if j==0 else 4][n]
			v.tide98(a,bit,bit,Vector2.ZERO,2.1)
		ck(v.wave98==-1 and a.journal.data.has("tide98_"+str(n)),"daily event")
	v.leave(a)
	ck(v.start(a,3,1),"cargo")
	var h=[v.orb.position,v.orb.position]
	v.tick_prop(a,.02,h,[1.,0.],[true,true],1)
	v.tick_prop(a,.02,h,[0.,1.],[true,true],2)
	ck(v.held==1 and v.handoff95,"hand to hand")
	v.leave(a)
	w.open(a,"diagnostics")
	ck(w.rows.size()==9,"diagnostics")
	w.close(a)
	a.journal.mark("lock6")
	a.enter(36)
	w.open(a,"setup92")
	w.cur=2
	w.choose(a)
	ck(a.city.response92==2,"tuning")
	a.direct.ready=true
	a.direct.driver92=2
	a.city.pos=Vector3(0,0,-12)
	a.city.foot=true
	w.net.peers[2]={"pos":Vector3(0,0,-13),"yaw":0.,"foot":false}
	ck(a.passenger92(.1,false) and a.city.pos.z< -12.1,"follow driver")
	ck(not a.passenger92(.1,true) and not a.direct.driver92,"step out")
	a.direct.ready=false
	a.queue_free()
func run():
	content()
	await process_frame
	var host=Room.new()
	var port=randi_range(34233,42345)
	ck(host.launch(true,false,"","",port),"host")
	rooms.append(host)
	for i in 5:
		var r=Room.new()
		ck(r.launch(false,false,host.code,"127.0.0.1",port),"join")
		rooms.append(r)
	ck(await pump(func(): return rooms.all(func(r): return r.members.size()==6 and (r.server or r.backups.size()==2))),"plans")
	var sender=rooms[2]
	var guest=rooms[3]
	ck(sender.send90(guest.self_id,0),"invite")
	ck(await pump(func():return guest.incoming90.has(sender.self_id)),"receive")
	ck(guest.send90(sender.self_id,1),"confirm")
	ck(await pump(func():return sender.friends90.has(guest.self_id)) and rooms[4].mail90.is_empty(),"targeted")
	sender.incoming90={20:[0,1]}
	sender.expire90(5)
	ck(sender.incoming90.is_empty(),"timeout")
	sender.outgoing90={1:[0,9223372036854],5:[0,9223372036854],6:[0,9223372036854]}
	ck(not sender.send90(guest.self_id,0),"three pending")
	sender.outgoing90.clear()
	sender.sent90.clear()
	guest.blocked90[sender.self_id]=true
	ck(sender.send90(guest.self_id,4),"message sent")
	await pump(func():return false,120)
	ck(guest.mail90.size()==1,"blocked")
	var leader=host.successor
	var lost=rooms.filter(func(r):return r.self_id==leader)[0]
	for r in [host,lost]:
		rooms.erase(r)
		r.close()
	var success=await pump(func():return rooms.all(func(r):return r.ready and r.members.size()==4 and r.coordinator==3),34000)
	ck(success,"host and primary lost")
	ck(rooms.filter(func(r):return r.server).size()==1,"one replacement")
	for r in rooms: r.close()
	print("PASS100 ",checks-bad,"/",checks)
	quit(int(bad>0))
