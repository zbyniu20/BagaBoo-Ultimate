extends SceneTree
# 30 ENet peers inside one process. Real itch host and observer scenes, 28
# scripted pedestrians. Inspect the relay receiver, not the sender's own model.
const Room=preload("res://itch/room.gd")
const MeshNet=preload("res://scripts/mesh80.gd")
const Map=preload("res://scripts/coast.gd")
const City=preload("res://scripts/tide.gd")
const EDGE=Vector3(Map.EAST-.327,0,Map.NORTH+.367)
const STEP=Vector3(-2.8,0,0)
const N=30
var viewers=[]
var links=[]
var sources=[]
var captures={}
var clock=0
var checks=0
var errors=0
var subject
var observer
var probe=City.new()
var port=32000+randi()%11000
var series={}
var packet_counts={}
var received=-1
var worst_gap=0
var last_frame=0
var frames=0

class Pedestrian:
	var net=MeshNet.new()
	var city=City.new()
	var street
	var crew={"local_style":0}
	var waves
	var link
	func _init(r,v):
		link=r
		street={"shared":self}
		waves={"v":v}
		city.foot=true
		city.online=true
	func local(_a):
		return {"foot":true,"busy":false,"ready":true,"paint":0,"speed":city.speed,"park":Vector3.ZERO,"heading":0.,"yaw":0.,"impact":0.,"recovery":0}
	func send(a,pose,stamp):
		net.bind_session(link,stamp)
		city.pos=pose[0]
		link.head=pose[1]-pose[0]
		net.input(a,0,[pose[2],pose[3]],city.pos,[0.,0.],[true,true])
		var seq=net.serial
		net.send(self,link,stamp)
		return seq!=net.serial

func _initialize(): call_deferred("run")
func ck(condition,label):
	checks+=1
	if not condition:
		errors+=1
		printerr("FAIL ",label)

func viewer():
	var a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://accuracy-"+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.journal.mark("lock6")
	a.enter(-1)
	viewers.append(a)
	links.append(a.direct)
	return a

func poll(stamp):
	var dt=clampf((stamp-clock)*.001,.001,.1)
	clock=stamp
	for a in viewers: a.tick82(dt)
	for i in range(2,links.size()):
		links[i].tick(stamp)
		links[i].inbox.clear()

func ready(test):
	var stop=Time.get_ticks_msec()+15000
	while Time.get_ticks_msec()<stop:
		poll(Time.get_ticks_msec())
		if test.call(): return true
		await process_frame
	return false

func pose(origin,t):
	var head=Vector3(.034+.073*sin(2.4*t),1.623+.041*cos(3.1*t),-.023)
	var left=Vector3(-.292,.984+.172*sin(4.8*t),-.473+.177*cos(4.8*t))
	var right=Vector3(.325,1.131+.164*cos(4.8*t),-.324-.178*sin(4.8*t))
	return [origin,origin+head,origin+left,origin+right]

func sample(reference,stamp):
	for s in sources:
		var id=s.link.self_id
		var point=Vector3(-24.-(id%10)*12.,0,-12.*(1+floori(id/10.)))
		var target=reference if id==N else pose(point,0.)
		var sent=s.send(observer,target,stamp)
		if sent and id==N: captures[s.net.serial]=[stamp,target]
	poll(stamp)

func metric(key,value):
	if not series.has(key): series[key]=[]
	series[key].append(value)
	if not is_finite(value): ck(false,"non-finite "+key)

func measure(phase,target,stamp):
	var net=observer.waves.net
	var id=net.received.get(N,-1)
	if not captures.has(id) or not observer.people.actors.has(N):
		ck(false,"missing source, pose or avatar")
		return
	var actor=observer.people.actors[N]
	var q=net.peers[N]
	var p=actor.root.global_position
	var raw=[q.pos,q.pos+observer.direct.poses[N][0],q.hands[0],q.hands[1]]
	var model=[p,actor.head.global_position,actor.palms[0].global_position,actor.palms[1].global_position]
	var sent=captures[id]
	if received!=id:
		packet_counts[phase]=packet_counts.get(phase,0)+1
		received=id
		if last_frame: worst_gap=maxi(worst_gap,stamp-last_frame)
		last_frame=stamp
		for i in 4:
			metric("wire "+["root","head","left","right"][i],raw[i].distance_to(sent[1][i])*100.)
	metric(phase+" age_ms",stamp-sent[0])
	for i in 4:
		metric(phase+" "+["root","head","left","right"][i],model[i].distance_to(target[i])*100.)
	if actor.detail!=2 or actor.head.mesh!=observer.people.silhouettes.get("Head"):
		ck(false,"far silhouette")
	if observer.people.actors.size()!=N-1 or not observer.direct.ready or observer.street.shared.stale:
		ck(false,"incomplete city")
	frames+=1

func window(label,duration,start,walking=false,skip=0):
	var begin=Time.get_ticks_msec()
	var first=true
	while Time.get_ticks_msec()-begin<duration:
		var stamp=Time.get_ticks_msec()
		var t=(stamp-begin)*.001 if walking else 0.
		var target=pose(start+STEP*t,4.5 if label=="stop" else t)
		if not probe.clearance(target[0],0.): ck(false,["illegal probe",target[0]])
		subject.city.speed=2.8 if walking else 0.
		sample(target,stamp)
		if label=="stop" and stamp-begin<skip:
			measure("brake",target,stamp)
		if label!="" and stamp-begin>=skip:
			if first: last_frame=0; first=false
			measure(label,target,stamp)
		await process_frame

func approach(origin,destination):
	var span=absf(destination-origin)/2.8
	var begin=Time.get_ticks_msec()
	while span>0.:
		var now=Time.get_ticks_msec()
		var ratio=(now-begin)*.001/span
		if ratio>=1.: break
		subject.city.speed=2.8
		sample(pose(Vector3(lerpf(origin,destination,ratio),0,0),0.),now)
		await process_frame

func test_predictions():
	# Feed the real encoder/reader with controlled samples between LAN trials.
	var r=Room.new()
	r.ready=true
	r.members={1:true,30:true}
	r.self_id=1
	r.zone=36
	r.generation=55
	var receiver=MeshNet.new()
	receiver.bind_session(r,100)
	var sender=MeshNet.new()
	sender.generation=55
	sender.state81={"foot":true,"busy":false,"ready":true,"paint":0,"speed":2.8,"park":Vector3.ZERO,"heading":0.,"yaw":0.,"impact":0.,"recovery":0}
	var t=100
	for row in [[15.4,true,2.8],[12.5,true,2.8],[12.15,true,2.8],[12.,true,0.],[11.65,false,2.8],[11.3,false,2.8],[6.,true,2.8],[5.65,true,2.8]]:
		sender.local=Vector3(row[0],0,0)
		sender.state81.foot=row[1]
		sender.state81.speed=row[2]
		ck(receiver.read(r,30,sender.pack(observer.waves.v,true),t),"prediction fixture")
		var base=receiver.peers[30].pos
		var point=receiver.predicted89(30,t+100)
		if row[0]==12.15:
			ck(point.x<base.x and point.distance_to(base)<=.49,"walk bound")
			ck(receiver.predicted89(30,t+181)==base,"stale pose")
		else: ck(point==base,["no lead",row])
		t+=125
	r.close()

func run_test():
	var host=viewer()
	observer=viewer()
	if not host.direct.launch(true,false,"","",port): return false
	if not observer.direct.launch(false,false,host.direct.code,"127.0.0.1",port): return false
	if not await ready(func():return observer.direct.ready): return false
	for i in range(2,N):
		var r=Room.new()
		links.append(r)
		if not r.launch(false,false,host.direct.code,"127.0.0.1",port): return false
	if not await ready(func():return links.all(func(r):return r.ready and r.members.size()==N)): return false
	for r in links: r.vote()
	if not await ready(func():return links.all(func(r):return r.zone==36) and observer.city!=null): return false
	for i in range(2,N):
		var s=Pedestrian.new(links[i],observer.waves.v)
		sources.append(s)
		if s.link.self_id==N: subject=s
	if not subject: return false
	probe.foot=true
	probe.online=true
	test_predictions()
	await window("",1450,EDGE)
	if not observer.people.actors.has(N): return false
	var body=observer.people.actors[N]
	var node_id=body.root.get_instance_id()
	var farthest=true
	for other in observer.people.actors.values():
		if other.root.position.length_squared()>body.root.position.length_squared()+.1: farthest=false
	ck(farthest and body.root.position.distance_to(EDGE)<.03,"farthest peer at edge")
	print("ACCURACY101 seat=",subject.link.self_id," peers=",links.size()," range=",snappedf(EDGE.length(),.01),"m clip=",observer.cam.far,"m")
	await window("still",1650,EDGE)
	await window("walk",4500,EDGE,true)
	await window("stop",2050,EDGE+STEP*4.5,false,1050)
	# Reset the probe origin for the separate LOD sweep. The preceding
	# edge-to-centre change is not a walk and must settle before sampling.
	await window("",1450,Vector3(4.,0,0))
	var observed=[]
	var previous=4.
	for pair in [[4.,0],[6.5,0],[7.3,1],[14.5,1],[15.4,2],[12.5,2],[11.7,1],[5.5,1],[4.5,0]]:
		await approach(previous,pair[0])
		previous=pair[0]
		await window("",750,Vector3(pair[0],0,0))
		var level=body.detail
		observed.append(level)
		ck(level==pair[1] and body.root.get_instance_id()==node_id,["detail transition",pair,level])
		ck(body.root.position.distance_to(Vector3(pair[0],0,0))<.08,["location",pair,body.root.position])
	await window("",850,Vector3(15.4,0,0))
	ck(body.detail==2,"pre-jump silhouette")
	await window("",850,Vector3(12.5,0,0))
	ck(body.detail==2,"no LOD jump on instant relocation")
	print("ACCURACY101 lod=",observed," frames=",frames," packets=",packet_counts," gap_ms=",worst_gap)
	for name in series:
		var arr=series[name]
		arr.sort()
		print("%s n=%d p50=%.3f p95=%.3f max=%.3f"%[name,arr.size(),arr[ceili(.5*arr.size())-1],arr[ceili(.95*arr.size())-1],arr[-1]])
		if name.begins_with("wire "): ck(arr[-1]<2.31,"quantization "+name)
		if not name.ends_with("age_ms") and (name.begins_with("still ") or name.begins_with("stop ")):
			ck(arr[-1]<3.,"settled "+name)
	ck(packet_counts.get("walk",0)>18,"live samples")
	return true

func run():
	ck(await run_test(),"completed relay test")
	for r in links: r.close()
	for a in viewers:
		a.leave82()
		for node in a.find_children("*","",true,false):
			if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
				node.stop()
				node.stream=null
	await create_timer(.3).timeout
	for a in viewers: a.free()
	for s in sources: s.street.clear()
	await process_frame
	await process_frame
	print("ACCURACY101 checks=",checks," errors=",errors)
	quit(int(errors>0))
