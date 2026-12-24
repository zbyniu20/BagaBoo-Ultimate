extends "field26.gd"

func run():
	root.add_child(crew)
	crew.ink=ink
	for n in range(2,7):
		for k in [Field.RACE,Field.EXHIBIT]: shared(n,k)
	var app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new("user://host29-"+str(OS.get_process_id()))
	root.add_child(app)
	app.set_physics_process(false)
	app.party23.configure(1,3,121,0)
	var f=app.field26
	for kind in [f.RACE,f.EXHIBIT]:
		f.kind=kind
		var items=app.group_options23(["","","","","","","","","",""])
		check(items[-1].begins_with("Start") and items.size()-f.menu_id==(4 if kind==f.RACE else 3),"menu")
	var raw=f.Course.encode({3:1,15:3},[350,210,90])
	app.journal.data.course29_1=raw.hex_encode()
	f.layout=1
	check(f.load_track(app.journal) and f.course==raw,"host saved slot")
	f.layout=2
	check(not f.load_track(app.journal),"no missing slot fallback")
	f.kind=Field.RACE
	f.layout=1
	f.votes=app.party23.full()
	f.vote=true
	check(f.load_track(app.journal) and f.start(app.party23,false),"selected saved race")
	var yard=Yard.new()
	app.add_child(yard)
	app.yard26=yard
	yard.build26(app.island,f,app.party23,app.actors_ab)
	app.rig.transform=Transform3D(Basis.IDENTITY,yard.foot)
	app.cam.rotation=Vector3.ZERO
	for i in 950:
		var step=1./72.
		yard.move26(app,step,[Vector3.ZERO,Vector3.ZERO],[false,false],Vector2.UP*-1.,Vector2.ZERO,false,false)
		f.crew_at={1:yard.previous,2:f.post(0),3:f.post(0)}
		f.step(app.party23,step,yard)
		if i==170: check(yard.previous.distance_to(f.post(0))<.001,"no early movement")
		if i==300:
			app.wrist.sample(app,.25,true)
			check(app.wrist.goal_visible,"wrist shows gate")
		if f.result: break
	check(f.result==1 and f.winner==1 and f.elapsed>7.,"real stick traversal")
	f.reset()
	app.leave26()
	app.free()
	ink.free()
	crew.free()
	print("Crew29 ",checks-failed,"/",checks)
	quit(int(failed>0))

func shared(n,k):
	var host=Field.new()
	var g=team(1,n)
	var clients=[]
	host.kind=k
	host.consent(g,false)
	check(not host.start(g,false),"no forced play")
	for i in range(2,n+1):
		var player=team(i,n)
		var client=Field.new()
		client.kind=k
		client.mine=i
		client.consent(player,false)
		var b=client.packet(player,10)
		check(host.receive(g,i,b,false),"accept signed-in member")
		check(not host.receive(g,i,b,false),"duplicate")
		clients.append(client)
	if k==Field.RACE:
		check(not host.start(g,false),"no track")
		host.course=host.Course.encode({252:3},[350,210,90])
		host.plan=host.Course.decode(host.course)
	check(host.start(g,false),"all consent")
	var packet=host.packet(g,1100)
	var y=Yard.new()
	root.add_child(y)
	y.build26(ink,host,g,crew,{2:true})
	y.sync26(.01,false)
	y.quality(.01,90)
	for i in range(2,n+1):
		var client=clients[i-2]
		var player=team(i,n)
		var bad=packet.duplicate()
		bad.encode_u16(160 if k==Field.RACE else 60,999)
		check(not client.receive(player,1,bad,false),"invalid geometry or design")
		check(not client.receive(player,1,packet.slice(0,59),false),"truncated")
		check(client.receive(player,1,packet,false) and client.live,"join")
		check(client.plan==host.plan and client.models==host.models,"identical content")
		bad=packet.duplicate()
		bad.encode_u32(6,5)
		if k==Field.RACE: bad[60]^=1
		else: bad[60]=5
		check(not client.receive(player,1,bad,false),"immutable while live")
	if k==Field.RACE:
		for id in range(1,n+1): host.crew_at[id]=host.post(0)
		for j in 59: host.step(g,.05,y)
		check(not host.marked and host.frozen(1),"countdown")
		host.crew_at[n]=host.post(2)
		for j in 10: host.step(g,.05,y)
		check(not host.result and not host.marked,"early finish ignored")
		for i in range(1,131):
			host.crew_at[n]=host.post(0)+Vector3.FORWARD*.1*i
			host.step(g,.05,y)
		check(host.result==1 and host.winner==n,"winner")
		var result=host.packet(g,1400)
		check(clients[0].receive(team(2,n),1,result,false) and clients[0].winner==n,"replicated result")
		check(not y.clear(Vector3(2.5,0,1.5),Vector3(2.5,0,3.5)),"no walking through low walls")
	else:
		var tags=0
		for child in y.get_children():
			if child is Label3D:
				tags+=1
				check(child.text!="#2","privacy")
		check(tags==n-1,"gallery seats")
	host.reset()
	check(not host.live and not host.vote and not host.marked and host.models.is_empty(),"fresh vote for rematch")
	y.free()
