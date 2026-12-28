extends "train106.gd"
# Mission state and save behaviour only. The session itself is an in-process
# fixture. No sockets, invitation, microphone or stress test.
func run():
	a=preload("res://scenes/station.tscn").instantiate()
	var path="user://handoff-"+str(randi())
	var journal=preload("res://scripts/journal.gd")
	a.journal=journal.new(path)
	a.medal=preload("res://scripts/medal.gd").new(path+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	w=a.waves
	w.mount(a)
	v=w.v
	var holder=Rail.new()
	holder.start_ticket=33
	var lobby=Lobby.new()
	var old=Wire106.new()
	old.generation=3
	var successor=Wire106.new()
	successor.generation=3
	successor.me=2
	successor.host=2
	var state={"kind":11,"id":0,"step":0,"land":true,"active":true,"train":holder,"ping":false,"shared":0,"game":null}
	holder.advance({1:[Rail.TICKET,4]},.02)
	holder.advance({2:[Rail.LEVER,2]},.02)
	holder.advance({2:[Rail.LAMP,0]},.02)
	holder.advance({2:[Rail.LAMP,2]},.02)
	holder.advance({3:[Rail.RIDER,4]},.02)
	ck(holder.rescued and holder.phase==3,"last decision")
	var before=old.pack(state,false)
	var replacement=Rail.new()
	replacement.receive(before)
	replacement.advance({2:[Rail.GATE,4]},.02)
	ck(replacement.ending==2,"host replaced before payout")
	state.train=replacement
	state.active=false
	var after=successor.pack(state,false)
	for peer_id in range(1,6):
		var profile=path+"-"+str(peer_id)
		a.journal=journal.new(profile)
		var initial=a.journal.xp()
		for replay in 2:
			v.start(a,11,0)
			var client=Wire106.new()
			client.online=true
			client.generation=3
			client.me=3
			ck(client.read(lobby,1,before,1),"before")
			v.train.tick(a,v,.02,Vector2.ZERO,0,client)
			ck(v.active and v.train.rescued,"received rescue")
			client.host=2
			ck(client.read(lobby,2,after,5),"result")
			v.train.tick(a,v,.02,Vector2.ZERO,0,client)
			ck(not v.active and v.train.ending==2,"same result")
			v.leave(a)
			a.journal=journal.new(profile)
			ck(a.journal.xp()==initial+75 and a.journal.has("train105_2"),"one payment")
	# Joining an already completed train must not pay out.
	a.journal=journal.new(path+"-late")
	v.start(a,11,0)
	var late=Wire106.new()
	late.online=true
	late.generation=3
	late.host=2
	late.me=5
	ck(late.read(lobby,2,after,1),"late")
	v.train.tick(a,v,.02,Vector2.ZERO,0,late)
	ck(v.active and not a.journal.has("train105_2"),"no free reward")
	v.leave(a)
	for voice in a.sound.voices: voice.stop()
	await create_timer(.4).timeout
	a.free()
	await process_frame
	print("HANDOFF115 ",checks-bad,"/",checks)
	quit(int(bad>0))
