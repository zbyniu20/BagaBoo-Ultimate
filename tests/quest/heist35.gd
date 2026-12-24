extends "ab.gd"

# Exercise the exported Quest scripts with two independent local profiles.
var players:=[]
var clock:=2000
var sequence:=0
func exchange(paused:=false,poses:=true):
	clock+=50
	sequence+=1
	for i in 2:
		var a=players[i]
		var b=players[1-i]
		var c=a.city
		var h=a.street.heist
		var dest=b.street.heist
		var s=b.link_ab.session
		var pulse=h.packet(100,clock,paused and i==1)
		if pulse.size():
			check(not dest.read(s,2-i,pulse,clock),"wrong sender")
			var bad=pulse.duplicate()
			bad.encode_u32(1,99)
			check(not dest.read(s,i+1,bad,clock),"wrong generation")
			check(dest.read(s,i+1,pulse,clock),"heartbeat")
			check(not dest.read(s,i+1,pulse,clock),"replay")
		if poses:
			var packet=Packet.encode(100,sequence,clock,36,[c.pos,Vector3.UP*1.6,Vector3.LEFT,Vector3.RIGHT],[Basis.IDENTITY,Basis.IDENTITY,Basis.IDENTITY],-1,a.link_ab.trip.state(c))
			check(b.link_ab.poses.receive(s,i+1,packet,clock),"pose")
	for a in players:
		a.street.heist.tick(a,a.remote_ab(),clock)

func run():
	for i in 2:
		var fn="user://heist35-"+str(OS.get_process_id())+"-"+str(randi())
		var app=preload("res://scenes/station.tscn").instantiate()
		app.journal=preload("res://scripts/journal.gd").new(fn)
		app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
		root.add_child(app)
		app.set_physics_process(false)
		app.journal.mark("lock6")
		app.enter(36)
		var link=app.link_ab
		auth(link.session,i+1)
		check(link.pair(i+1,100,0),"pair")
		link.ready=true
		link.partner_ready=true
		check(link.embark(true),"embark")
		app.street.night.paired=true
		app.ticket_ab=1
		app.bridge_ab=FakeBridge.new()
		app.bridge_ab.begin(1)
		app.bridge_ab.allowed_group=true
		app.room.quiet=false
		players.append(app)
	var host=players[0].street.heist
	var guest=players[1].street.heist
	for a in players:
		for id in 3:
			a.go("break",1)
			a.select()
			check(a.panel=="network" and a.network_choices().size()==15,"network menu")
			a.cursor=12+id
			a.select()
			check(a.city.pair35 and a.street.heist.id==id and a.panel=="","start from menu")
			a.go("network",12+id)
			a.select()
			check(not a.city.pair35,"cancel from menu")
	clock=Time.get_ticks_msec()+200
	host.choose(players[0],0,true,clock)
	guest.choose(players[1],1,false,clock)
	for n in 12: exchange()
	check(not host.synced and not guest.synced,"mismatched invitations")
	for a in players: a.street.heist.cancel(a.city,clock)
	for n in 5: exchange()
	for job in 3:
		var money=[]
		for i in 2:
			var a=players[i]
			a.street.heist.choose(a,job,i==0,clock)
			check(a.city.pair35 and a.street.heist.id==job,"consent")
			money.append(a.city.coins)
		for n in 12: exchange()
		check(host.synced and guest.synced,"ready")
		if job==0:
			for n in 15: exchange(true)
			check(not host.synced and host.step==0,"paused")
			for n in 15: exchange(false,false)
			check(not guest.synced and host.step==0,"stale poses")
			for n in 12: exchange()
		for step in 3:
			for a in players:
				var h=a.street.heist
				var c=a.city
				c.pos=h.target()
				c.foot=h.task() not in [2,5]
				check(c.clearance(c.pos,0.),"site clearance")
				c.speed=4. if h.task()==5 else 0.
				if h.task() in [0,1,4]: a.street.use(a)
			for n in 32: exchange()
			check(host.step==step+1 and guest.step==step+1,"both complete "+str([job,step,host.step,guest.step]))
		for i in 2:
			var a=players[i]
			check(a.journal.has("duo35_"+str(job)) and a.city.coins==money[i],"local record")
			a.street.heist.cancel(a.city,clock)
		for n in 4: exchange()
	host.choose(players[0],1,true,clock)
	guest.choose(players[1],1,false,clock)
	for n in 10: exchange()
	guest.cancel(players[1].city,clock)
	for n in 6: exchange()
	check(not players[0].city.pair35,"partner cancelled")
	for a in players:
		a.bridge_ab=null
		a.ticket_ab=-1
		a.free()
	players.clear()
	await create_timer(.5).timeout
	print("Heist35 ",passed,"/",passed+failed)
	quit(int(failed>0))
