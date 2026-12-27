extends SceneTree
const V=preload("res://scripts/voyage80.gd")
const N=preload("res://scripts/mesh80.gd")
const C=preload("res://scripts/charts80.gd")
const L=preload("res://scripts/loft.gd")
const J=preload("res://scripts/journal.gd")
class Lobby:
	var generation=7
	var owner=1
	var coordinator=1
	var self_id=1
	var hidden={}
	var members={1:true,2:true}
	var zone=-1
	func allows(id,g): return members.has(id) and g==generation
var a
var v=V.new()
var n=N.new()
var s=Lobby.new()
var other=N.new()
var peer=Lobby.new()
var bad=0
var count=0
var hands=[Vector3.ZERO,Vector3.ZERO]
func ck(ok,why):
	count+=1
	if not ok:
		bad+=1
		if bad<16: printerr("FAIL ",why)
func _initialize(): call_deferred("run")
func step(bits=0,axis=Vector2.ZERO,dt=.02,tracked=[true,true]):
	v.tick(a,dt,axis,bits,hands,[float(bits&1),float((bits>>1)&1)],tracked,null)
func task():
	var code=v.action_code()
	var stage=v.step
	v.pos=v.goal
	v.prev=0
	v.time=2
	if v.in_city():
		a.city.pos=v.goal
		a.city.foot=code in [1,4,5]
		a.city.speed=2. if code==2 else 0.
		step([4,4,0,4,1,3][code],Vector2.ZERO,.81)
	else:
		match code:
			0,4,17: step(4,Vector2.ZERO,.85)
			1,2,3: step(code)
			5: step(0,Vector2.ZERO,.85)
			6:
				v.pos+=Vector3.BACK*2
				v.move(a,Vector2.ZERO,0.,0.)
				step(0,Vector2.ZERO,.85)
			7: step(0,Vector2.UP,.35)
			8:
				for i in 12:
					v.pos=v.goal+Vector3.BACK.rotated(Vector3.UP,-i*.34)*2
					step()
					if v.step!=stage: break
			9: step(0,Vector2.UP)
			10: step(3,Vector2.ZERO,.88)
			11: step(1); step()
			12: step(1); step(2)
			13: step(2); step(1)
			14: step(4); step(); step(4)
			15,16: step(code-14,Vector2.ZERO,.81)
	ck(v.step==stage+1,["input",v.kind,v.id,stage,code])
func run():
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://loop80-"+str(randi())+".json"
	a.journal=J.new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	ck(v.start(a,1,0),"campaign")
	for i in 36:
		v.id=i
		v.step=0
		v.active=true
		v.remaining=240.
		v.locate(a)
		for j in v.count_steps(): task()
		ck(a.journal.has("voy80_1_"+str(i)),["finish",i])
	ck(J.new(fn).data.get("medals_voy80_1_35",0)>0,"record saved")
	ck(v.start(a,1,1) and v.reverse_run(a) and v.goal==C.route(1,v.count_steps()-1),"reverse order")
	for i in v.count_steps(): task()
	ck(a.journal.has("reverse_voy80_1_1"),"reverse reward")
	v.leave(a)
	ck(v.start(a,4,4),"secret")
	for i in 3: task()
	ck(v.chest!=null,"vault")
	if v.chest:
		v.pos=v.chest.position
		var xp=a.journal.xp()
		step(); step(4); step(); step(4)
		ck(a.journal.xp()==xp+100 and J.new(fn).has("vault80_4"),["exactly once",xp,a.journal.xp(),J.new(fn).has("vault80_4")])
	ck(v.start(a,3,7),"physics")
	hands[0]=v.orb.position
	step(1)
	ck(v.held==0,"pickup")
	step(1,Vector2.ZERO,.02,[false,true])
	ck(v.held==-1 and v.velocity==Vector3.ZERO,"lost hand")
	step(1)
	v.pos=v.goal
	hands[0]=v.goal+Vector3.UP*.43
	step(1); step()
	ck(a.journal.has("voy80_3_7"),"release")
	ck(v.start(a,0,0),"free")
	n.bind_session(s,1)
	peer.self_id=2
	other.bind_session(peer,1)
	ck(not n.consent(2,10),"no implicit consent")
	ck(other.read(peer,1,n.pack(v,false),11),"offer")
	ck(not other.consent(1,12) and other.consent(2,13),"matching only")
	other.local=v.pos+Vector3.RIGHT*2
	other.hands=[Vector3(-.2,1.3,0),Vector3(.2,1.3,0)]
	ck(n.read(s,2,other.pack(v,false),14) and n.consent(2,16),"accepted")
	v.show_crew(a,n,.02)
	ck(v.crew80.has(2) and v.crew80[2].fingers80.size()==2,"model and hands")
	ck(not n.consent(2,17000),"expired")
	other.local.x=700
	var packet=other.pack(v,false)
	packet[17]=255
	packet[20]=128
	ck(not n.read(s,2,packet,18),"bad curls")
	s.hidden[2]=true
	n.bind_session(s,20)
	v.show_crew(a,n,.1)
	ck(not v.crew80.has(2) and not n.consent(1,20),"hidden")
	v.leave(a)
	a.journal.mark("lock6")
	a.enter(36)
	for kind in [5,6,7]:
		for id in [0,0,0,0,0,20,40,12][kind]:
			ck(v.start(a,kind,id),"port")
			for i in v.count_steps(): task()
			ck(not v.active and a.journal.has("voy80_%d_%d"%[kind,id]),["job",kind,id])
			if v.active: v.leave(a)
	s.zone=36
	peer.zone=36
	s.hidden.clear()
	n.bind_session(s,55)
	other.bind_session(peer,55)
	ck(v.start(a,7,3),"shared")
	other.local=v.goal
	ck(n.read(s,2,other.pack(v,true),56),"pair")
	ck(not v.synchronized(n,.6),"no skipping")
	v.ping=true
	ck(n.read(s,2,other.pack(v,true),57) and v.synchronized(n,.1),"paired action")
	v.leave(a)
	var loft=L.new()
	loft.journal=a.journal
	loft.district=0
	loft.courier80(a,true)
	ck(a.journal.data.post80!=0,"delivery offer")
	loft.district=int(a.journal.data.post80)
	var money=a.city.coins
	loft.courier80(a,true)
	var paid=a.city.coins
	loft.courier80(a,true)
	ck(paid>money and a.city.coins==paid and J.new(fn).data.post80==-1,"paid once")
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
	print("LOOPS ",count-bad,"/",count)
	quit(int(bad>0))
