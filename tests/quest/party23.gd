extends SceneTree
# Real station, menu, pose and audio playback. UDP transport and account
# events are local doubles only. This file is never part of game resources.
const Party=preload("res://quest/signal_party.gd")
class Adapter:
	var ports:=[]
	var me:=0
	var live:=false
	var grant:=true
	var udp:=PacketPeerUDP.new()
	var events:=[]
	var bytes:=0
	var duplicate:=0
	var inbound:=[]
	var audio:=[]
	var max_queue:=0
	func begin(_t):
		live=true
		events=["entitlement","proof","login"]
		return true
	func step(_t):
		return events.pop_front() if events.size() else ""
	func private_session(_t): return live
	func allowed(): return grant
	func request_mic(_t): return grant
	func probe_mic(_t): return grant and live
	func level(_t): return 42
	func voice_available(_t): return true
	func talking(): return false
	func stop_session(): live=false
	func command(_t,op,id,b):
		if op==11: events.append("voice_ready")
		if op not in [5,6]: return true
		if id<1 or id>ports.size() or id==me: return false
		udp.set_dest_address("127.0.0.1",ports[id-1])
		var msg=PackedByteArray([op-5])
		msg.append_array(b)
		bytes+=msg.size()
		return udp.put_packet(msg)==OK
	func pull(_t,sound):
		if sound: return audio.pop_front() if audio.size() else PackedByteArray()
		if not udp.get_available_packet_count(): return PackedByteArray()
		var msg=udp.get_packet()
		var id=ports.find(udp.get_packet_port())+1
		if not id or not msg.size(): return PackedByteArray()
		var frame=PackedByteArray([id])
		frame.append_array(msg)
		return frame
	func tones():
		for i in range(1,ports.size()+1):
			if i==me: continue
			var b=PackedByteArray()
			b.resize(3849)
			b[0]=i
			b.encode_u32(1,48000)
			b.encode_float(5,.19)
			for k in 480:
				var v=.19*sin(TAU*k*(i+2)/480.)
				b.encode_float(9+8*k,v)
				b.encode_float(13+8*k,v)
			audio.append(b)
		max_queue=maxi(max_queue,audio.size())

var app
var bridge=Adapter.new()
func _initialize(): call_deferred("run")
func press(index:int):
	app.cursor=index
	app.select()

func run():
	var args=OS.get_cmdline_user_args()
	if args[0]=="cycles":
		await cycles()
		return
	var id=int(args[0])
	var n=int(args[1])
	bridge.me=id
	for port in args.slice(2): bridge.ports.append(int(port))
	if bridge.udp.bind(0 if id>n else bridge.ports[id-1],"127.0.0.1")!=OK: quit(1);return
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new("user://party23")
	app.medal=preload("res://scripts/medal.gd").new("user://party23.cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	if id==1: app.journal.mark("lock6")
	if id==2: app.apply_language(1)
	app.bridge_ab=bridge
	app.go("top")
	press(2)
	if app.panel!="network" or app.room.quiet: quit(1);return
	press(0)
	for i in 3: app._physics_process(.02)
	if id==1:
		press(0)
		bridge.events.append("lobby")
		app._physics_process(.02)
	else:
		bridge.events.append("invite")
		app._physics_process(.02)
		press(1)
	if id>n:
		bridge.events.append("full")
		app._physics_process(.02)
		var denied=bridge.live and not app.link_ab.session.deadline and app.party23.count==0 and app.link_ab.session.phase==app.States.READY
		denied=denied and app.speakers23.is_empty() and not app.room.admin and app.actors_ab.actors.is_empty() and not bridge.bytes
		app.stop_ab()
		bridge.udp.close()
		app.queue_free()
		print("OVERFLOW23 simulated full result ",int(not denied))
		await create_timer(.25).timeout
		quit(int(not denied))
		return
	var roster="roster:%d:932:%d"%[id,n]
	for i in n: roster+=":"+str(i+201)
	bridge.events.append(roster)
	app._physics_process(.02)
	if app.party23.count!=n or app.room.admin: quit(1);return
	if OS.get_environment("QUEST_FIELD26")=="1":
		await expedition26(id,n)
		return
	if OS.get_environment("QUEST_SHIFT24")=="1":
		await expedition24(id,n)
		return
	var g=app.party23
	var s=app.link_ab.session
	var t0=Time.get_ticks_msec()
	var first=-1
	var mute_test=false
	var sounds=0
	var done_at=0
	var peak=0
	var result=1
	var max_us=0
	var ticks=0
	var total_us=0
	var issued=0
	while Time.get_ticks_msec()-t0<42000:
		var now=Time.get_ticks_msec()
		if not bridge.live: break
		if first<0 and app.actors_ab.actors.size()==n-1:
			var visible=true
			for avatar in app.actors_ab.actors.values():
				if not avatar.head.is_visible_in_tree() or avatar.boss: visible=false
			if visible:
				first=now-t0
				press(2)
		if first>=0 and s.listening and not mute_test:
			bridge.tones()
			app.output_ab(now)
			sounds=app.speakers23.size()
			if sounds!=n-1 or s.speaking.size()!=n-1: break
			for member in app.actors_ab.actors:
				var avatar=app.actors_ab.actors[member]
				if avatar.tag.get_parent()!=avatar.chest or not app.speakers23.has(member) or app.speakers23[member].get_parent()!=avatar.head:
					printerr("ERROR audio or label assignment")
					quit(1)
					return
			press(4)
			bridge.tones()
			app.output_ab(now)
			if app.speakers23.has(app.link_ab.peer) or app.speakers23.size()!=n-2: break
			press(4)
			press(11)
			bridge.tones()
			app.output_ab(now)
			if not app.speakers23.is_empty(): break
			press(11)
			mute_test=true
		if mute_test:
			if g.mode==Party.Mode.WON and g.round_id==2:
				if not done_at: done_at=now
				if now-done_at>2400:
					result=int(not app.journal.has("radio23") or g.completed!=2 or g.strikes or g.beat!=24 or app.journal.has("lock6")!=(id==1))
					break
			elif g.mode==Party.Mode.LIVE:
				if not g.done(id) and g.request.is_empty(): press(1+g.tone(id))
			elif g.mode==Party.Mode.LOST: break
			elif not g.done(id) and g.request.is_empty(): press(1)
			elif id==1 and g.marks==g.full() and now-issued>500:
				issued=now
				press(12)
		if s.listening: bridge.tones()
		var start=Time.get_ticks_usec()
		app._physics_process(.025)
		var cost=Time.get_ticks_usec()-start
		max_us=maxi(max_us,cost)
		total_us+=cost
		ticks+=1
		peak=maxi(peak,OS.get_static_memory_usage())
		await create_timer(.02).timeout
	var visible=app.actors_ab.actors.size()
	var summary=[id,n,first,visible,sounds,g.completed,g.beat,g.strikes,bridge.bytes,peak,int(total_us/maxi(1,ticks)),max_us,bridge.max_queue,Time.get_ticks_msec()-t0]
	bridge.events.append("voice_error")
	app._physics_process(.02)
	if s.listening or s.armed or app.speakers23.size() or not bridge.live: result=1
	press(0)
	if app.ticket_ab>=0 or app.panel!="top" or app.actors_ab.actors.size(): result=1
	print("RADIO23 ",summary," result ",result)
	bridge.udp.close()
	app.queue_free()
	await create_timer(.35).timeout
	quit(result)
var failures:=0
var checks:=0

func expect(value,where):
	checks+=1
	if not value:
		failures+=1
		if failures<=6: printerr("FAIL ",where)

func sign_in():
	app.go("network")
	press(0)
	for i in 3: app._physics_process(.02)
	expect(app.link_ab.session.phase==app.States.READY,"connect")

func cycles():
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new("user://cycle23")
	app.medal=preload("res://scripts/medal.gd").new("user://cycle23.cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	app.bridge_ab=bridge
	app.room.quiet=false
	bridge.me=1
	app.go("network")
	press(2)
	expect(app.intro24==0 and not bridge.live,"tutorial without login")
	for i in 4: press(0)
	expect(app.intro24==-1 and not bridge.live,"tutorial end")
	var old=PackedByteArray()
	for cycle in 20:
		sign_in()
		press(0)
		var t=Time.get_ticks_msec()
		app.event_ab("lobby",t)
		app.event_ab("roster:1:421:3:12:34:56",t)
		var s=app.link_ab.session
		expect(not s.armed and not s.listening and s.members.size()==3,"fresh")
		if not cycle:
			app.journal.data.shift24=[1,6,int(Time.get_unix_time_from_system())]
			app.network_choices()
			var restore_slot=app.shift24.recover_id
			var mic_slot=app.shift24.mic_id
			app.journal.data.shift24[2]-=3601
			app.network_choices()
			expect(restore_slot>=0 and app.shift24.recover_id==restore_slot and mic_slot==app.shift24.mic_id,"expiry keeps menu stable")
			press(restore_slot)
			expect(not app.tour24.willing and app.shift24.probe_until==0 and app.party23.job==0,"expired action inert")
			app.journal.data.erase("shift24")
			press(app.shift24.mic_id)
			expect(app.shift24.probe_until>t and not s.armed and not s.listening,"local test")
			press(2)
			app._physics_process(.02)
			expect(s.listening and app.shift24.probe_until==0,"listen replaces probe")
			app.group_tick23(t+2400)
			expect(app.shift24.weak and not s.listening,"gap silence")
			for id in app.party23.last_seen: app.party23.last_seen[id]=t+2500
			app.group_tick23(t+2500)
			expect(not app.shift24.weak and not s.listening and app.shift24.recovered==1,"auto return muted")
		press(4)
		expect(s.muted.has(2),"target 34")
		app.event_ab("roster:1:422:2:12:56",t)
		expect(not s.muted.has(2),"replacement not muted")
		app.event_ab("roster:1:423:6:12:19:22:30:34:56",t)
		expect(s.muted.size()==1 and s.muted.has(5),"mute follows alias 34")
		expect(not app.roster23("roster:1:423:7:12:19:22:30:34:56:90",t),"reject seventh")
		expect(not app.roster23("roster:1:423:2:12:12",t),"reject duplicate")
		var host=app.party23
		if old.size(): expect(not host.receive(2,old,t),"previous room")
		var guests=[]
		for i in range(2,7):
			var p=Party.new()
			p.configure(i,6,host.world,t)
			guests.append(p)
		for beat in range(-1,24):
			press(1 if beat<0 else 1+host.tone(1))
			for p in guests:
				expect(p.receive(1,host.state(t),t),"state")
				expect(p.submit(4 if beat<0 else p.tone(p.me),t),"choice")
				old=p.request
				expect(host.receive(p.me,old,t),"submission")
			if beat<0:
				press(12)
				expect(host.mode==Party.Mode.LIVE,"ready")
			app.group_tick23(t)
		expect(host.mode==Party.Mode.WON and app.journal.has("radio23"),"round")
		press(0)
		expect(not bridge.live and app.ticket_ab<0 and app.panel=="top" and s.members.is_empty(),"cleanup")
		await process_frame
	sign_in()
	var now=Time.get_ticks_msec()
	app.event_ab("invite",now)
	press(1)
	app.event_ab("roster:2:441:2:41:55",now)
	app.party23.last_seen[1]=now-30001
	expect(not app.group_tick23(now) and not bridge.live and app.panel=="top","owner vanished")
	sign_in()
	app.event_ab("invite",now)
	press(1)
	app.event_ab("full",now)
	expect(bridge.live and not app.link_ab.session.deadline and app.party23.count==0,"full")
	app.event_ab("denied",now)
	expect(not bridge.live and app.ticket_ab<0 and app.journal.has("radio23"),"offline with progress")
	print("LIFECYCLE23 ",checks-failures,"/",checks," | 20 cycles")
	app.queue_free()
	await create_timer(.2).timeout
	quit(int(failures!=0))

# Exercise the new menus, four complete missions and an opted-in round trip.
func expedition24(id,n):
	var g=app.party23
	var t0=Time.get_ticks_msec()
	var first_city=0
	var station_again=0
	var city_visible=false
	var replicated=false
	var max_serial=0
	var passed=false
	var changed_at=0
	var city_mark=0
	var driving_seen=id==2
	var verified=0
	app.journal.mark("lock6")
	while Time.get_ticks_msec()-t0<160000 and bridge.live:
		var now=Time.get_ticks_msec()
		app._physics_process(.025)
		if not bridge.live: break
		if app.zone==36:
			if not first_city: first_city=now
			if app.actors_ab.actors.size()==n-1:
				city_visible=true
				if not city_mark: city_mark=now
			var town=app.street.shared
			if town.live:
				max_serial=maxi(max_serial,town.seq if id==1 else town.received)
				if id==2:
					app.city.foot=now-first_city>1750
					app.city.parking=Vector3(12,0,-12)
					app.city.vehicle=16
					app.journal.data["paint34_16"]=3
					app.street.life.blocks.refresh(app)
				elif app.actors_ab.actors.has(2):
					var driver=app.actors_ab.actors[2]
					if driver.get("spec",-1)==16 and driver.get("paint81",0)==3 and driver.car.visible: driving_seen=true
				if id==1 and town.seq>=2 and not app.street.life.event.active:
					app.street.life.event.offer(app)
					app.street.life.event.active=true
				if max_serial>=4 and town.nodes.size()==23 and app.street.life.event.active:
					if id==2: replicated=true
					elif town.parking.has(2) and town.parking[2].model==16 and town.parking[2].paint==3:
						replicated=town.parking[2].body.position.distance_to(Vector3(12,0,-12))<.05
			if id==1 and city_visible and now-city_mark>4000:
				app.go("network")
				press(12)
		elif first_city:
			if not station_again: station_again=now
			if now-station_again>2000:
				passed=city_visible and driving_seen and replicated and g.completed==4 and verified==4 and not app.room.admin and app.zone==-1 and app.panel=="network" and not app.link_ab.session.listening
				break
		elif g.job==0:
			if id==1 and app.actors_ab.actors.size()==n-1:
				app.network_choices()
				press(app.shift24.job_id)
		elif g.mode==Party.Mode.LIVE:
			if g.can_act(id) and not g.done(id) and g.request.is_empty(): press(1+g.tone(id))
		elif g.mode==Party.Mode.LOST: break
		elif g.mode==Party.Mode.WON:
			if verified<g.job and app.journal.has("night24_"+str(g.job)):
				verified+=1
				changed_at=now
			if g.job<4:
				if id==1 and now-changed_at>1100:
					app.network_choices()
					press(app.shift24.job_id)
			elif not app.tour24.willing:
				app.network_choices()
				press(app.shift24.travel_id)
		elif not g.done(id) and g.request.is_empty(): press(1)
		elif id==1 and g.marks==g.full(): press(12)
		await create_timer(.02).timeout
	print("RADIO23 SHIFT24 ",[id,n,verified,g.job,g.beat,g.strikes,g.completed,first_city,city_visible,replicated,max_serial,station_again,app.zone,app.panel,Time.get_ticks_msec()-t0]," result ",int(not passed))
	app.stop_ab()
	bridge.udp.close()
	app.queue_free()
	await create_timer(.2).timeout
	quit(int(not passed))

func expedition26(id,n):
	var f=app.field26
	var g=app.party23
	var begin=Time.get_ticks_msec()
	var entered=0
	var seen=false
	var moved=false
	var restored=false
	var home=app.rig.transform
	while Time.get_ticks_msec()-begin<18000:
		app._physics_process(.025)
		if not bridge.live: break
		if app.spatial_active():
			if not entered: entered=Time.get_ticks_msec()
			if app.actors_ab.actors.size()==n-1 and f.crew_at.size()==n:
				var all_near=true
				for peer in app.actors_ab.actors:
					var here=app.actors_ab.actors[peer].root.position
					if here.distance_to(f.crew_at[peer])>.12 or here.z<12.: all_near=false
				seen=seen or all_near
			if id==1 and Time.get_ticks_msec()-entered>1450 and app.yard26.foot.z>10.9:
				app.spatial_step(.025,[Vector3.ZERO,Vector3.ZERO],[false,false],Vector2.UP*-1,Vector2.ZERO,false,false)
			if f.crew_at.has(1) and f.crew_at[1].z<11.3: moved=true
			if id==2 and Time.get_ticks_msec()-entered>4100:
				f.inputs|=8
		elif entered:
			restored=app.world.visible and app.rig.transform==home and not f.vote
			break
		elif app.actors_ab.actors.size()==n-1:
			app.network_choices()
			if not f.vote: press(f.menu_id)
			elif id==1 and f.votes==g.full(): press(f.menu_id+4)
		await create_timer(.02).timeout
	var ok=restored and seen and moved and not app.room.admin and app.panel=="network" and not app.link_ab.session.listening
	print("RADIO23 FIELD26 ",[id,n,entered,seen,moved,restored,bridge.bytes]," result ",int(not ok))
	app.stop_ab()
	bridge.udp.close()
	app.queue_free()
	await create_timer(.2).timeout
	quit(int(not ok))
