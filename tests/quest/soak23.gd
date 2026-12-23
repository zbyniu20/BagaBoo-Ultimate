extends SceneTree
# Six independent state machines sharing one Godot process. No network or SDK.
const Party=preload("res://quest/signal_party.gd")
const Packet=preload("res://quest/packet.gd")
const Session=preload("res://quest/session.gd")
func _initialize(): call_deferred("run")
func run():
	var seconds=1800 if OS.get_cmdline_user_args().is_empty() else int(OS.get_cmdline_user_args()[0])
	var start=Time.get_ticks_msec()
	var parties=[]
	var users=[]
	var poses=[]
	for i in 6:
		var s=Session.new()
		var k=s.start(0,true,true)
		s.result(k,"entitlement",true)
		s.result(k,"proof",true)
		s.result(k,"login",true,i+1)
		s.lobby(k,1,5,-1,6,true)
		for j in 6: s.members[j+1]=true
		s.generation=23
		s.begin_world(1)
		users.append(s)
		poses.append(Packet.new())
		var team=Party.new()
		team.configure(i+1,6,23,0)
		parties.append(team)
	var host=parties[0]
	var frames=0
	var errors=0
	var amount=0
	var memory=OS.get_static_memory_usage()
	while Time.get_ticks_msec()-start<seconds*1000:
		var t=Time.get_ticks_msec()-start
		frames+=1
		if host.mode!=Party.Mode.LIVE and host.marks==63: host.start(t)
		for i in 6:
			var p=parties[i]
			if not p.done(i+1): p.submit(p.tone(i+1) if p.mode==Party.Mode.LIVE else 4,t)
			var b=p.tick(t)
			if not b.is_empty():
				if i: host.receive(i+1,b,t)
				else:
					for j in range(1,6): parties[j].receive(1,b,t)
			var pose=Packet.encode(23,frames,t,-1,[Vector3.ZERO,Vector3.UP*1.6,Vector3.LEFT,Vector3.RIGHT],[Basis.IDENTITY,Basis.IDENTITY,Basis.IDENTITY],-1)
			for j in 6:
				if j==i: continue
				if not poses[j].receive(users[j],i+1,pose,t): errors+=1
				amount+=pose.size()
		for i in 6:
			if poses[i].station_rows(users[i],t).size()!=5 or parties[i].mode==Party.Mode.LOST: errors+=1
		if frames%900==0: print("soak ",[t,frames,host.completed,errors,OS.get_static_memory_usage()-memory])
		await create_timer(.06).timeout
	print("END ms frames wins errors delta_bytes pose_bytes ",[Time.get_ticks_msec()-start,frames,host.completed,errors,OS.get_static_memory_usage()-memory,amount])
	quit(int(errors>0 or host.completed==0))
