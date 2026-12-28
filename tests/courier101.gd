extends SceneTree
# Current target and gesture are known to the driver. Movement, obstacles and
# the time limit use the game loop, never a write to the pawn transform.
const V=preload("res://scripts/voyage80.gd")
const J=preload("res://scripts/journal.gd")
const Bonus=preload("res://scripts/courier101.gd")
var v=V.new()
var a
var bad:=0
var checks:=0
var walked:=0.
var stats:={}
var grid:=AStarGrid2D.new()
const DT=1./30.
func _initialize(): call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		bad+=1
		if bad<12: printerr("FAIL ",label)
func frame(axis:=Vector2.ZERO,bits:=0):
	var before=v.pos
	v.tick(a,DT,axis,bits,[Vector3.ZERO,Vector3.ZERO],[float(bits&1),float((bits>>1)&1)],[true,true],null)
	walked+=before.distance_to(v.pos)
func map():
	var c=preload("res://scripts/charts80.gd").centre(v.id%12)
	grid.region=Rect2i(int(c.x)-56,int(c.z)-75,113,151)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	grid.fill_solid_region(grid.region,false)
	for obstacle in v.land.obstacles:
		for x in range(roundi(obstacle.x)-2,roundi(obstacle.x)+3):
			for z in range(roundi(obstacle.z)-2,roundi(obstacle.z)+3):
				if grid.region.has_point(Vector2i(x,z)) and obstacle.distance_to(Vector3(x,0,z))<1.78:
					grid.set_point_solid(Vector2i(x,z))
func vec(p): return Vector2i(roundi(p.x),roundi(p.z))
func go(point,stage):
	var path=grid.get_id_path(vec(v.pos),vec(point))
	if path.is_empty(): return false
	for i in range(1,path.size()+1):
		var next=point if i==path.size() else Vector3(path[i].x,0,path[i].y)
		for j in 35:
			if not v.active or stage!=v.step: return true
			var d=next-v.pos
			if d.length()<.13: break
			var local=Basis(Vector3.UP,-v.yaw-a.cam.rotation.y)*d
			frame(Vector2(local.x,-local.z).normalized())
		if v.pos.distance_to(next)>.15 and stage==v.step: return false
	return true
func finish(stage):
	var code=v.action_code()
	var stop=v.goal
	if code in [6,8]: stop+=Vector3.BACK*1.6
	if not go(stop,stage): return false
	for i in 115:
		if v.step!=stage: return true
		match code:
			0,4,17: frame(Vector2.ZERO,4 if i%2==0 and code!=17 or code==17 else 0)
			1,2,3: frame(Vector2.ZERO,code)
			5,6: frame()
			7,9: frame(Vector2.UP)
			8:
				var p=v.goal+Vector3.BACK.rotated(Vector3.UP,-i*.081)*1.6
				var d=p-v.pos
				frame(Vector2(d.x,-d.z).limit_length(.15)/.15)
			10: frame(Vector2.ZERO,3)
			11: frame(Vector2.ZERO,1 if i%2==0 else 0)
			12,13: frame(Vector2.ZERO,1 if (code+i)%2==0 else 2)
			14: frame(Vector2.ZERO,4 if i%2==0 else 0)
			15,16: frame(Vector2.ZERO,code-14)
	return false
func earn():
	var b=v.courier101
	for part in 3:
		var spot=b.origin+b.forward*b.span*(part+.5)/3.
		if b.mode==3: spot+=Vector3.UP.cross(b.forward)*b.side*2.35
		var found=false
		for shift in [0.,1.,-1.,2.,-2.,3.,-3.,4.,-4.]:
			var candidate=spot+shift*b.forward
			if not grid.is_point_solid(vec(candidate)) and v.land.clear_at(candidate) and candidate.distance_to(v.goal)>3.5:
				spot=candidate
				found=true
				break
		if not found or not go(spot,1): return false
		for j in 35:
			if b.earned>part: break
			var bits=0
			if b.mode==0 and j==2: bits=2 if part==1 else 1
			if b.mode==2 and j in [2,8]: bits=4
			frame(Vector2.ZERO,bits)
		if part>=b.earned: return false
	return true

func challenges():
	for mode in 5:
		var b=Bonus.new()
		b.launch(mode*12,Vector3.ZERO,Vector3.FORWARD*42.)
		for part in 3:
			var spot=Vector3.FORWARD*(7+part*14)
			if mode==3: spot+=Vector3.LEFT*(2. if part!=1 else -2.)
			for j in 33:
				var hit=0
				if mode==0 and j==2: hit=2 if part==1 else 1
				if mode==2 and j in [2,8]: hit=4
				b.observe(DT,spot,hit,Vector2.ZERO,true)
			ck(b.earned==part+1,[mode,part,b.hint()])
		ck(b.hint()=="★ 3/3","medal")
		b.launch(mode*12,Vector3.ZERO,Vector3.FORWARD*42.)
		for i in 90: b.observe(DT,Vector3.FORWARD*7.,1,Vector2.ZERO,false)
		ck(b.earned==0,"tracking")
func run():
	challenges()
	var fn="user://courier-"+str(randi())+".json"
	a=preload("res://scenes/station.tscn").instantiate()
	a.journal=J.new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	for i in 60:
		ck(v.start(a,2,i),i)
		map()
		var pair=v.action_code()*18
		ck(finish(0),[i,0,v.action_code(),v.pos,v.goal])
		if v.step==1:
			pair+=v.action_code()
			stats[pair]=true
			ck(finish(1),[i,1,v.action_code(),v.pos,v.goal])
		ck(not v.active and a.journal.has("voy80_2_"+str(i)),["finish",i])
		v.leave(a)
		await process_frame
	ck(stats.size()==60,stats.size())
	for i in 60:
		ck(v.start(a,2,i),i)
		map()
		ck(finish(0) and earn() and finish(1),["bonus",i,v.desc,v.pos])
		ck(J.new(fn).has("courier101_"+str(i)),["stamp",i])
		v.leave(a)
		await process_frame
	var fresh=J.new(fn)
	for i in 60: ck(fresh.has("voy80_2_"+str(i)),["saved",i])
	for node in a.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.2).timeout
	a.free()
	await create_timer(.2).timeout
	print("COURIER101 ",checks-bad,"/",checks," pairs=",stats.size()," metres=",walked)
	quit(int(bad>0))
