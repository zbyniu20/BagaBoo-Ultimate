extends "heist101.gd"
# Read the goal to plan along connected streets. No position, yaw, velocity,
# progression, cooldown or time writes. A 20 Hz driver uses the stock Spark.
var turns=0
var hits=0
func motor(gas,steer,brake,buttons=0):
	var car=a.city
	var origin=car.pos
	var event=car.tick(DT,gas,steer,brake)
	var delta=car.pos.distance_to(origin)
	if delta>.5 or event=="water":
		ck(false,["jump",event,delta])
		return false
	if car.impact>0.: hits+=1
	metres+=delta
	steps+=1
	v.tick(a,DT,Vector2(steer,gas),buttons,[],[float(buttons&1),float((buttons>>1)&1)],[true,true],w.net)
	return true
func road(to):
	var car=a.city
	var start=car.pos.snapped(Vector3.ONE*12.)
	var queue=[start]
	var parent={start:null}
	var i=0
	while i<queue.size() and not parent.has(to):
		var p=queue[i]
		i+=1
		for d in [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
			var q=p+d*12.
			if not parent.has(q) and clear_edge(p,q):
				queue.append(q)
				parent[q]=p
	if not parent.has(to): return false
	var path=[to]
	var node=to
	while node!=start:
		var prev=parent[node]
		if prev!=start and node-prev!=prev-parent[prev]: path.push_front(prev)
		node=prev
	for point in path:
		turns+=1
		var forward=Vector3.FORWARD.rotated(Vector3.UP,car.yaw)
		var inverse=-1. if forward.dot(car.pos.direction_to(point))<-.45 else 1.
		for frame in 2600:
			var d=car.pos.distance_to(point)
			if d<.54 and absf(car.speed)<.04: break
			var heading=Vector3.FORWARD.rotated(Vector3.UP,car.yaw)
			var turn=heading.signed_angle_to(car.pos.direction_to(point)*inverse,Vector3.UP)
			var speed=absf(car.speed)
			var gas=clampf(d*.12,.16,.96)
			if absf(turn)>.15: gas=.195
			var brake=d<.33+speed*speed/28.
			if not motor(gas*inverse,clampf(-turn*3.*inverse,-1.,1.),brake): return false
			if not v.active: return v.step==5
			if car.impact>0.: return false
		if car.pos.distance_to(point)>.6: return false
	return true

func drive_job(i):
	a.enter(36)
	a.go("")
	w.open(a,"city")
	choose(2)
	choose(i)
	if not v.active or v.kind!=7: return false
	for index in 5:
		if v.step!=index: return false
		var code=v.action_code()
		if not road(v.goal): return false
		if v.step==index+1: continue
		var pedestrian=index==0 or code in [1,4,5]
		if pedestrian and a.city.action("park",0)!="ok": return false
		for frame in 22:
			if v.step!=index: break
			if not motor(0.,0.,true,[4,4,0,4,1,3][code]): return false
		if v.step!=index+1: return false
		if pedestrian and a.city.action("park",0)!="ok": return false
		motor(0.,0.,true)
	return not v.active and a.journal.has("voy80_7_"+str(i))

func run():
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://getaway-"+str(randi())+".json"
	a.journal=J.new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.journal.mark("lock6")
	w=a.waves
	v=w.v
	for i in 12:
		var ok=drive_job(i)
		ck(ok,[i,v.step,a.city.pos,v.goal,v.desc,v.remaining,hits])
		if not ok: break
		print("ROAD ",i+1," ",snappedf(v.time,.1)," s")
		await process_frame
	var saved=J.new(fn)
	for i in 12:
		ck(saved.data.get("time_voy80_7_"+str(i),0)>0 and not saved.data.has("time_foot101_"+str(i)),"independent record "+str(i))
	ck(hits==0,"collision")
	for n in a.find_children("*","",true,false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream=null
	await create_timer(.3).timeout
	a.free()
	await process_frame
	print("GETAWAY101 ",checks-bad,"/",checks," ticks=",steps," distance=",snappedf(metres,.01)," turns=",turns," impacts=",hits)
	quit(int(bad>0))
