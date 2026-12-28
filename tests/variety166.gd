extends SceneTree
const Atlas=preload("res://scripts/atlas.gd")
const Walk=preload("res://scripts/walk.gd")
const Basin=preload("res://scripts/basin.gd")
const Driver=preload("act_driver32.gd")
var failures=0
var runs=0
func _initialize(): call_deferred("run")
func attempt(id,hz,pace=2.7):
	var w=Walk.new(Atlas.PATHS[id][2],Atlas.PATHS[id][3],id)
	var b=Basin.new(w)
	w.basin=b
	w.pos=w.points[b.first]
	w.count=b.first
	w.goal=b.first+1
	var dt=1./hz
	for frame in range(hz*100):
		var goal=w.target()
		if not w.can_step(goal):
			print("BAD GOAL ",[id,hz,goal,b.step])
			return false
		var hands=Driver.palms(w)
		var d=goal-w.pos
		var step=d.normalized()*pace*dt if d.length()>.24 and not w.warning() else Vector3.ZERO
		w.pos+=step
		w.time+=dt
		if b.tick(w,dt,hands,step.length()/dt)=="caught": break
		if b.done: return true
	print("STALLED ",[id,hz,b.step,b.act.cue() if b.act else "",w.pos,w.target(),b.act.phase if b.act else 0,b.act.trail if b.act else 0])
	return false
func run():
	guardrails()
	for hz in [25,72,90,120]:
		for id in range(1,36):
			runs+=1
			if not attempt(id,hz): failures+=1
	for id in range(1,36):
		require(attempt(id,72,1.72),"slow walking %d"%id)
	print("VARIETY ",runs-failures,"/",runs)
	quit(int(failures!=0))

# Independent checks. Do not read the generated hand cue for these challenges.
func setup(id):
	var w=Walk.new(Atlas.PATHS[id][2],Atlas.PATHS[id][3],id)
	w.basin=Basin.new(w)
	w.count=w.basin.first
	w.goal=w.count+1
	w.pos=w.target()
	return w

func require(condition,label):
	runs+=1
	if not condition:
		print("FAIL ",label)
		failures+=1

func send(w,pose,frames=8):
	var a=w.basin.act
	var before=a.index
	var hands=[Vector3.UP*(1.55 if pose in ["L","B"] else 1.),Vector3.UP*(1.55 if pose in ["R","B"] else 1.)]
	if pose=="lost": hands=[null,null]
	for frame in frames:
		if a.advance(w.basin,w,.05,hands,0.): break
	return a.index!=before

func guardrails():
	var w=setup(7)
	for frame in 20: w.basin.tick(w,.05,[Vector3.UP*1.5,Vector3.UP*1.5],0.)
	require(w.basin.step==0,"both hands cannot satisfy a single-hand mark")
	w=setup(18)
	w.basin.act.index=2
	w.pos=w.target()
	require(not send(w,"B",18),"full pressure still needs release")
	require(send(w,"D"),"release stored pressure")
	w=setup(20)
	require(not send(w,"L",50),"holding early is not a beat")
	w=setup(20)
	send(w,"D",16)
	send(w,"lost",3)
	require(not send(w,"L",8),"tracking loss cannot arm a beat")
	w=setup(20)
	send(w,"D",16)
	require(send(w,"L"),"on-beat edge")
	for id in [11,15,33]:
		w=setup(id)
		require(send(w,"L"),"start drawing %d"%id)
		w.pos=w.basin.act.anchor(w.basin,1)
		require(not send(w,"L"),"cannot jump to endpoint %d"%id)
	w=setup(15)
	w.basin.act.index=5
	w.pos=w.basin.act.anchor(w.basin,4)
	require(not send(w,"R"),"lightning must reach the terminal")
	w.pos=w.basin.act.anchor(w.basin,5)
	require(send(w,"R"),"ground lightning at terminal")
	w=setup(28)
	for pose in ["L","L","R"]:
		w.pos=w.target()
		send(w,"D",2)
		require(send(w,pose),"record "+pose)
	w.pos=w.target()
	send(w,"D",2)
	require(not send(w,"L"),"forward replay rejected")
	for pose in ["R","L","L"]:
		w.pos=w.target()
		send(w,"D",2)
		require(send(w,pose),"reverse "+pose)
	w.basin.reset()
	require(w.basin.act.memory.is_empty() and not w.basin.act.phase,"retry clears echo")
	var paths=[]
	for side in ["L","R"]:
		w=setup(25)
		require(send(w,side),"select rail "+side)
		paths.append(w.target())
		w.pos=w.target()
		require(send(w,"D"),"cross rail "+side)
		paths.append(w.target())
	require(paths[0]!=paths[2] and paths[1]!=paths[3],"switch changes both following destinations")
	w=setup(35)
	require(send(w,"R"),"set loop")
	w.basin.act.index=w.basin.act.score.size()-1
	require(w.target().is_equal_approx(w.pos) and not send(w,"L",24),"original anchor and original pose required")
	require(send(w,"R",14),"close on cue")
