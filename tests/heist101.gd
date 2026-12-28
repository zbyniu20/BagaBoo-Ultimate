extends SceneTree
# Feed the same stride vector, parking action and grip/button masks as the game.
# Never modify position, timers, progress, awards or goal state.
const J=preload("res://scripts/journal.gd")
const H=preload("res://scripts/heist101.gd")
const C=preload("res://scripts/coast.gd")
const DT=.05
var a
var w
var v
var checks=0
var bad=0
var metres=0.
var steps=0
var paths={}
var lanes={}
var edges={}

func ck(ok,msg):
	checks+=1
	if not ok:
		printerr("FAIL ",msg)
		bad+=1
func _initialize(): call_deferred("run")
func tick(bits=0,delta=Vector3.ZERO,tracked=true):
	var before=a.city.pos
	a.city.stride=delta.limit_length(DT*2.8)
	a.city.tick(DT,0.,0.,false)
	var ds=before.distance_to(a.city.pos)
	if ds>DT*2.8+.001: ck(false,"discontinuity")
	metres+=ds
	steps+=1
	v.tick(a,DT,Vector2(delta.x,-delta.z).limit_length(),bits,[],[float(bits&1),float((bits>>1)&1)],[tracked,tracked],w.net)
func tap(mask):
	tick(mask)
	tick()
func clear_edge(p,q):
	var key=Vector2i(hash(p),hash(q))
	if edges.has(key): return edges[key]
	for i in 13:
		var point=p.lerp(q,i/12.)
		if C.basin(point) or not a.city.clearance(point,0.):
			edges[key]=false
			return false
	edges[key]=true
	return true

func walk(to):
	var start=a.city.pos.snapped(Vector3.ONE*12.)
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
	var path=[]
	while to!=start:
		path.push_front(to)
		to=parent[to]
	for goal in path:
		for j in 100:
			if a.city.pos.distance_to(goal)<.01: break
			tick(0,goal-a.city.pos)
		if a.city.pos.distance_to(goal)>.01: return false
	tick()
	return true

func solve(job,index):
	var lock=job.lock_at(index)
	if lock==1:
		tick(job.transfer())
		tick(0,Vector3.ZERO,false)
		ck(job.grip_stage==0,"tracking loss resets transfer")
	if lock==2:
		tick(1)
		tick(2)
		ck(job.pressure==0.,"vent")
	if lock==0:
		tap(4)
		ck(job.count==0,"incorrect dial")
	for i in 320:
		if not v.active or v.step!=index: break
		match lock:
			0: tap(4 if job.dial==job.number() else 2)
			1: tick(job.transfer())
			2: tick(1 if job.pressure<job.band()+3. else 0)
			3:
				if job.open() and fmod(job.timer,2.)<.72: tap(4)
				else: tick()
	tick()
	return v.step==index+1

func choose(i):
	for j in i: w.keypress(a,KEY_RIGHT)
	w.keypress(a,KEY_ENTER)
func heist(i):
	a.enter(36)
	a.go("")
	w.open(a,"city")
	choose(2)
	choose(i)
	if not v.active or v.kind!=7: return false
	var job=v.heist101
	paths[str(job.CIRCUIT[i])]=true
	lanes[str(job.GETAWAY[i])]=true
	ck(a.city.action("park",0)=="ok" and a.city.foot,"get out")
	if not walk(v.goal): return false
	var origin=v.goal
	var coins=a.city.coins
	tap(2)
	if not job.circuit or v.step!=1: return false
	for index in range(1,5):
		if not walk(v.goal): return false
		ck(solve(job,index),[i,index,"lock"])
		if bad: return false
	ck(a.city.pos.distance_to(origin)<.02,"closed loop")
	ck(not v.active and a.journal.has("voy80_7_"+str(i)) and a.city.coins==coins+231,"award")
	var result=J.new(fn_record).data
	ck(result.get("time_foot101_"+str(i),0)>0 and result.get("medals_foot101_"+str(i),0)>0,"foot record")
	ck(not result.has("time_voy80_7_"+str(i)) and not result.has("medals_voy80_7_"+str(i)),"road record untouched")
	var earned=a.city.coins
	tap(4)
	ck(a.city.coins==earned,"no duplicate")
	return true

var fn_record:String
func run():
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://heist101-"+str(randi())+".json"
	fn_record=fn
	a.journal=J.new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.journal.mark("lock6")
	w=a.waves
	v=w.v
	for row in H.PROMPTS: ck(row.size()==8 and not row.has(""),"eight languages")
	for i in 12:
		var ok=heist(i)
		ck(ok,[i,v.step,a.city.pos,v.goal,v.desc])
		if not ok: break
	ck(paths.size()==12 and lanes.size()==12,"different plans")
	var saved=J.new(fn)
	for i in 12: ck(saved.has("voy80_7_"+str(i)),["saved",i])
	for node in a.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.3).timeout
	a.free()
	await process_frame
	print("HEIST101 checks=",checks," errors=",bad," routes=",paths.size()," ticks=",steps," metres=",snappedf(metres,.01))
	quit(int(bad>0))
