extends SceneTree
# Two independent scenes and profiles. Only 82-byte Port frames cross
# loopback. Entitlement, identity, lobby transitions and travel are fixtures.
const Link=preload("res://quest/link.gd")
const Run=preload("res://scripts/last_run.gd")
var app
func _initialize(): call_deferred("start")

func start():
	var args=OS.get_cmdline_user_args()
	var id=int(args[0])
	var local=PacketPeerUDP.new()
	if local.bind(int(args[id]),"127.0.0.1")!=OK: quit(1);return
	local.set_dest_address("127.0.0.1",int(args[3-id]))
	var link=Link.new()
	var s=link.session
	var k=s.start(0,true,true)
	s.result(k,"entitlement",true)
	s.result(k,"proof",true)
	s.result(k,"login",true,id)
	if not link.pair(id,100,0): quit(1);return
	link.ready=true
	link.partner_ready=true
	app=preload("res://scenes/station.tscn").instantiate()
	var fn="user://duo22-"+str(id)
	var j=preload("res://scripts/journal.gd").new(fn)
	app.journal=j
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	app.go("run22",int(j.data.seed)%3)
	app.select()
	if link.embark(j.has("lock6")): quit(1);return
	j.mark("lock6")
	if not link.embark(j.has("lock6")): quit(1);return
	app.enter(36)
	var c=app.city
	c.foot=true
	var night=app.street.night
	night.paired=true
	var story=night.apps.story
	story.pairing=true
	if id==1:
		story.sharing=3
		story.share_until=Time.get_ticks_msec()+5000
		story.pairing=false
		story.sync(link.trip,{},Time.get_ticks_msec(),true,j)
		if link.trip.case_state!=7 or link.trip.case_call!=0: quit(1);return
		story.pairing=true
	var count=0
	var result=1
	for tick in range(1,700):
		var now=Time.get_ticks_msec()
		while local.get_available_packet_count():
			var message=local.get_packet()
			if local.get_packet_port()==int(args[3-id]): link.receive(3-id,0,message,now)
		story.sync(link.trip,link.poses.peers.get(3-id,{}),now,id==1,j)
		var stage=Run.progress(j)
		if stage in [1,2,3]:
			night.pin(22+stage)
			c.pos=Run.STOPS[stage-1]
			if id==2: story.set_channel(stage if stage<3 else int(args[3]))
			app.street.use(app)
		var data=link.Packet.encode(100,tick,now,36,[c.pos,Vector3.UP*1.6,Vector3.LEFT,Vector3.RIGHT],[Basis.IDENTITY,Basis.IDENTITY,Basis.IDENTITY],-1,link.trip.state(c))
		if tick%5: local.put_packet(data)
		if tick%3==0: local.put_packet(data)
		if stage==4 and story.remote_step==4 and j.has("tower22" if args[3]=="1" else "ferry22"):
			count+=1
			if count>20:
				result=0
				break
		await create_timer(.02).timeout
	print("Duo22 ",id," ending ",args[3]," stage ",Run.progress(j)," remote ",story.remote_step," result ",result)
	local.close()
	app.enter(-1)
	app.queue_free()
	await create_timer(.3).timeout
	quit(result)
