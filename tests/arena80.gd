extends SceneTree
const C=preload("res://scripts/charts80.gd")
const V=preload("res://scripts/voyage80.gd")
const N=preload("res://scripts/mesh80.gd")
const G=preload("res://scripts/arena80.gd")
var bad=0
var checks=0
class Lobby:
	var generation=7
	var owner=1
	var self_id=1
	var hidden={}
	var zone=-1
	func allows(id,g): return id in [1,2] and g==generation
func ck(ok,msg):
	checks+=1
	if not ok:
		bad+=1
		if bad<10: printerr("FAIL ",msg)
func _initialize(): call_deferred("run")
func run():
	var a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://arena80-"+str(Time.get_unix_time_from_system())+'-'+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	var v=V.new()
	var net=N.new()
	var h=[Vector3(-.2,1.1,0),Vector3(.2,1.2,0)]
	for i in 37:
		ck(v.start(a,8 if i<25 else 9,i if i<25 else i-25),i)
		var g=v.game
		var shell=v.land.get_child_count()
		v.land.broken[0]=true
		v.land.refresh()
		ck(shell==v.land.get_child_count() and shell>=6,"arena shell after destruction")
		v.land.broken.clear()
		v.land.refresh()
		g.form=i%10
		g.style=i%4
		g.role=1 if i%2 else 2
		for j in 965:
			g.tick(a,v,.1,Vector2.ZERO,0,0,h,net)
			if g.outcome: break
		ck(g.outcome>0,i)
		v.leave(a)
	var g=G.new()
	var r=g.person(1,Vector3.ZERO)
	var t=g.person(2,Vector3.FORWARD)
	r.beast=true
	g.players={1:r,2:t}
	r.p=1
	g.capture(r,.02)
	ck(r.grasp==2,"catch")
	r.p=3
	g.capture(r,.02)
	r.hands[1].x+=.51
	g.capture(r,.02)
	ck(t.mask==2 and not g.down(t),"arm")
	g.strike(t,1)
	ck(t.mask==2,"grace")
	t.safe=0
	g.strike(t,1)
	ck(g.down(t),"both")
	g.players[3]=g.person(3,t.pos)
	for j in 4: g.rescue(t,1.)
	ck(g.down(t),"blocked rescue")
	r.pos=Vector3.RIGHT*5
	for j in 4: g.rescue(t,1.)
	ck(not g.down(t),"rescued")
	t.safe=0
	g.strike(t,4)
	ck(g.down(t) and t.ttl==0,"head")
	var s=Lobby.new()
	net.bind_session(s,0)
	var other=N.new()
	s.self_id=2
	other.bind_session(s,0)
	v.start(a,9,1)
	var b=other.pack(v,false)
	ck(net.read(s,2,b,0),"peer")
	ck(not net.read(s,2,b,1),"repeat")
	v.game.apply_peers(v,net)
	v.game.init_round(v,net)
	b=net.pack(v,false)
	ck(other.read(s,1,b,12),"board")
	ck(other.peers[1].board.states.size()==2,"two seats")
	for j in b.size(): ck(not other.read(s,1,b.slice(0,j),14),"short")
	net.bind_session(Lobby.new(),2000)
	ck(net.peers.is_empty(),"stale")
	v.leave(a)
	print("ARENA ",checks-bad,"/",checks)
	# Let deferred 3D playback reach the mixer before shutting down the scene.
	await physics_frame
	await process_frame
	for node in a.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.28).timeout
	a.free()
	await create_timer(.28).timeout
	quit(int(bad>0))
