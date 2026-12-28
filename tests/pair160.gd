extends "itch82.gd"

# Real loopback transport with deterministic placements at each rendezvous.
func frame160(operate):
	for g in games:
		var v=g.waves.v
		if v.active:
			var net=g.waves.net
			g.city.pos=v.goal
			net.local=v.goal
			var bits=0
			if operate or (v.step==3 and v.role93==0):
				var code=v.duty160(v.role93) if v.step>0 and v.role93>=0 else v.action_code()
				g.city.foot=code in [1,4,5,6,7]
				g.city.speed=2. if code==2 else 0.
				bits=[4,4,0,4,1,3,2,1][code]
			net.press=bits
			v.tick(g,.025,Vector2.ZERO,bits,[],[0.,0.],[true,true],net)
		g.tick82(.025)
	await create_timer(.017).timeout

func jobs160(): return [0]
func run():
	var a=player(0)
	var b=player(1)
	for i in 2:
		press(a,"lan")
		press(b,"join")
	b.edit82="127.0.0.1"
	b.type82("OK")
	b.edit82=a.direct.code
	b.type82("OK")
	check(await pump(func():return games.all(func(g):return g.direct.members.size()==2 and g.waves.net.peers.size()==1)),"localhost")
	if not bad:
		for g in games: press(g,"move")
		check(await pump(func():return games.all(func(g):return g.city and g.street.shared.live and (g.street.shared.seq>=6 or g.street.shared.received>=6))),"port")
	for job in jobs160():
		if bad: break
		for g in games:
			g.waves.mount(g)
			check(g.waves.v.start(g,7,job),"begin")
		for i in 18: await frame160(false)
		for i in 350:
			await frame160(i%8!=0)
			if games.all(func(g):return not g.waves.v.active): break
		for g in games:
			var v=g.waves.v
			print("RAID160 ",[job,v.step,v.desc,v.partners,v.joint160])
			check(g.journal.has("team160_"+str(job)) and v.joint160==31,"joint award")
	for g in games:
		g.leave82()
		for node in g.find_children("*","",true,false):
			if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
				node.stop()
				node.stream=null
	await create_timer(.35).timeout
	for g in games: g.free()
	await create_timer(.25).timeout
	print("PAIR160 ",checks-bad,"/",checks)
	quit(int(bad>0))
