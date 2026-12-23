extends "res://scripts/director.gd"
# This file is present only in private staging. It cannot grant permissions to room.gd.
const LinkAB=preload("link.gd")
const Labels=preload("labels.gd")
const States=preload("session.gd").Phase
var link_ab:=LinkAB.new()
var bridge_ab
var ticket_ab:=-1
var sequence_ab:=0
var incoming_ab:=false
var party_ab:=preload("res://scripts/room.gd").new()
var actors_ab:=preload("res://scripts/crew.gd").new()
var sound_ab:AudioStreamPlayer3D
var confirm_ab:=false
var last_rx_ab:=false
var joining_audio_ab:=false
var lamp_ab:Node3D
var barred_ab:=false

func port_ab()->bool:
	return zone==36 and link_ab.session.zone==36 and ticket_ab>0 and street!=null and street.night.paired and hunt==null

func remote_ab()->Dictionary:
	if link_ab.session.hidden.has(link_ab.peer): return {}
	return link_ab.poses.peers.get(link_ab.peer,{})

func city_tick(dt:float,axis:Vector2,brake:bool,palms:=[Vector3.ZERO,Vector3.ZERO],tracked:=[false,false]):
	if not port_ab() or not eligible_ab():
		super.city_tick(dt,axis,brake,palms,tracked)
		return
	var trip=link_ab.trip
	var remote:=remote_ab()
	var host:bool=link_ab.session.self_id==1
	var now:=Time.get_ticks_msec()
	street.night.apps.story.sync(trip,remote,now,host,journal)
	if not street.night.idle(self): trip.release()
	if not host and not remote.is_empty() and remote.until>now:
		city.time=remote.car[4]
	if trip.follow(city,remote,dt,now,host):
		axis.y=0.
		brake=true
		city.yaw=wrapf(city.yaw-axis.x*minf(dt,.08)*1.6,-PI,PI)
		axis.x=0.
	super.city_tick(dt,axis,brake,palms,tracked)
	if trip.checkpoint(city,remote,dt,now,host): sound.ring(trip.step,city.pos)
	if trip.rider and not host: dash.hide()

func embark_ab():
	if not link_ab.embark(journal.has("lock6")): return
	if is_instance_valid(lamp_ab): lamp_ab.queue_free()
	lamp_ab=null
	clear_audio_ab()
	for id in actors_ab.actors.keys(): actors_ab.drop(id)
	enter(36)
	street.night.paired=true
	notice("Duet   •   Port","Pair   •   Port")


func _ready():
	super._ready()
	add_child(actors_ab)
	actors_ab.ink=island
	actors_ab.voice=voice
	if Engine.has_singleton("BagaQuest"): bridge_ab=Engine.get_singleton("BagaQuest")

func label_ab(i:int)->String:
	return Labels.word(i,Lang.index)

func hint_ab()->String:
	var s=link_ab.session
	if s.phase==States.READY and not eligible_ab(): return "EOS ✓ • "+label_ab(1)
	if s.phase>=States.READY and not s.deadline and s.phase!=States.PLAY: return "EOS ✓ • A/B"
	if s.phase==States.PLAY:
		if joining_audio_ab: return label_ab(20)
		return label_ab(18 if s.transmitting else 17)+("   ◖ #"+str(link_ab.peer) if s.speaking.has(link_ab.peer) else "")
	return label_ab(20 if ticket_ab>0 else 21)

func login_ab()->bool:
	# The build review requires a closed adult test deployment. No age or
	# social entitlement is inferred from this diagnostic login attempt.
	return bridge_ab!=null and not barred_ab and not room.access.suspended and room.access.category in ["ADULT","UNKNOWN"] and ((zone==-1 and link_ab.session.zone==-1) or port_ab()) and not room.guest

func eligible_ab()->bool:
	# Only for the isolated, reviewed two-account deployment. The remote service
	# must authorize Connect and each lobby operation. No age/admin assignment.
	return login_ab() and not room.quiet and ticket_ab>0 and link_ab.session.phase>=States.READY and bridge_ab.private_session(ticket_ab)

func network_choices()->Array:
	var s=link_ab.session
	var p:=link_ab.peer
	if not login_ab(): return [label_ab(1)]
	if s.phase==States.SOLO: return [label_ab(0),label_ab(2)]
	if s.phase==States.READY and not eligible_ab(): return ["EOS ID",label_ab(2)]
	if incoming_ab: return [label_ab(6),label_ab(5),label_ab(2)]
	if s.phase==States.READY and not s.deadline: return ["A • "+label_ab(3),"B • EOS ID",label_ab(2)]
	if s.phase==States.LOBBY: return ["A • "+label_ab(4),label_ab(2)]
	if s.phase!=States.PLAY: return [label_ab(2)]
	var options:=[label_ab(2),label_ab(8 if s.ledger.has("door0") else 7),(label_ab(23) if joining_audio_ab else label_ab(9)+on_off(s.listening)),label_ab(10)+on_off(s.armed),label_ab(11)+on_off(s.muted.has(p)),label_ab(19)+" "+str(int(s.levels.get(p,1.)*100))+"%",label_ab(13)+on_off(s.hidden.has(p)),label_ab(14)+on_off(s.personal),label_ab(15),label_ab(12)]
	if port_ab():
		options[1]="Resume"
		options.append("End ride" if link_ab.trip.offered else ("Offer ride   /   10s" if s.self_id==1 else "Request ride   /   10s"))
		options.append(Copy22.t("restart") if s.self_id==1 and link_ab.trip.step==4 else "Night relay   "+on_off(link_ab.trip.relay))
	elif journal.has("lock6"):
		options.append("Waiting for partner" if link_ab.ready else "Enter Port together")
	return options

func stop_ab(reason_ab:=21):
	var stayed:=port_ab()
	if stayed:
		street.night.paired=false
		street.night.apps.story.pairing=false
		street.night.apps.story.pending=0
		street.night.team_status=""
	if bridge_ab and ticket_ab>0: bridge_ab.stop_session()
	ticket_ab=-1
	joining_audio_ab=false
	last_rx_ab=false
	incoming_ab=false
	confirm_ab=false
	link_ab.session.close()
	link_ab=LinkAB.new()
	party_ab.team=[]
	party_ab.guest=0
	clear_audio_ab()
	for id in actors_ab.actors.keys(): actors_ab.drop(id)
	if is_instance_valid(lamp_ab): lamp_ab.queue_free()
	lamp_ab=null
	if stayed:
		go("break")
		notice(label_ab(reason_ab),label_ab(reason_ab))
	elif panel=="network":
		go("top",2)
		notice(label_ab(reason_ab),label_ab(reason_ab))

func disconnect_voice_ab():
	cmd_ab(12)
	joining_audio_ab=false
	confirm_ab=false
	link_ab.session.silence()
	clear_audio_ab()

func clear_audio_ab():
	if is_instance_valid(sound_ab):
		sound_ab.stop()
		sound_ab.queue_free()
	sound_ab=null

func cmd_ab(op:int,bytes:=PackedByteArray())->bool:
	return ticket_ab>0 and bridge_ab.command(ticket_ab,op,link_ab.peer,bytes)

func select():
	if panel!="network" or room.guest:
		super.select()
		return
	var s=link_ab.session
	var peer:=link_ab.peer
	var now_ab:=Time.get_ticks_msec()
	if not login_ab():
		stop_ab(1)
		return
	if s.phase!=States.PLAY and cursor==network_choices().size()-1:
		stop_ab()
		return
	if s.phase==States.SOLO:
		sequence_ab+=1
		s.start(now_ab,login_ab(),bridge_ab!=null)
		ticket_ab=sequence_ab
		if not bridge_ab.begin(ticket_ab):
			stop_ab(1)
			return
	elif s.phase==States.READY and not eligible_ab():
		bridge_ab.pairing(ticket_ab,false)
	elif incoming_ab:
		incoming_ab=false
		if not cmd_ab(2 if cursor==1 else 3):
			stop_ab(16)
			return
		if cursor==1: s.deadline=now_ab+12000
	elif s.phase==States.READY and not s.deadline:
		if cursor==0:
			if not cmd_ab(1):
				stop_ab(1)
				return
			s.deadline=now_ab+12000
		else: bridge_ab.pairing(ticket_ab,false)
	elif s.phase==States.LOBBY: bridge_ab.pairing(ticket_ab,true)
	elif s.phase==States.PLAY:
		match cursor:
			0:
				stop_ab()
				return
			1:
				if port_ab():
					go("")
					return
				var b:=link_ab.press()
				if b.size(): cmd_ab(6,b)
			2:
				if s.listening or joining_audio_ab:
					disconnect_voice_ab()
				elif not bridge_ab.voice_available(ticket_ab):
					notice(label_ab(22),label_ab(22))
				elif not bridge_ab.request_mic(ticket_ab):
					notice(label_ab(24),label_ab(24))
				elif cmd_ab(11):
					joining_audio_ab=true
				else: notice(label_ab(22),label_ab(22))
			3:
				cmd_ab(8)
				confirm_ab=false
				if s.listening and not s.armed and bridge_ab.allowed():
					s.audio(true,true,true,true)
				else:
					s.armed=false
					s.transmitting=false
					notice(label_ab(17),label_ab(17))
			4:
				s.mute(peer,not s.muted.has(peer))
				clear_audio_ab()
			5: s.volume(peer,fposmod(s.levels.get(peer,1.)+.25,1.25))
			6:
				if s.hidden.has(peer): s.hidden.erase(peer)
				else: s.hidden[peer]=true
				clear_audio_ab()
			7: s.personal=not s.personal
			8:
				s.can_report(peer)
				clear_audio_ab()
			10:
				if port_ab():
					if link_ab.trip.offered: link_ab.trip.release()
					elif not city.foot and street.night.idle(self) and not s.hidden.has(peer):
						link_ab.trip.open(now_ab)
						go("")
						return
					else:
						notice("Wróć do auta","Return to a free vehicle")
						return
				elif journal.has("lock6"):
					link_ab.ready=true
					cmd_ab(6,link_ab.event(5,36))
			11:
				if port_ab():
					link_ab.trip.toggle(s.self_id==1)
					go("")
					return
			9:
				s.block(peer)
				barred_ab=true
				stop_ab(1)
				return
	go("network",mini(cursor,network_choices().size()-1))

func event_ab(msg:String,t:int):
	var s=link_ab.session
	if msg.is_empty(): return
	if msg=="voice_ready":
		if joining_audio_ab and s.phase==States.PLAY and bridge_ab.allowed():
			joining_audio_ab=false
			s.audio(true,true,false,true)
		else: disconnect_voice_ab()
		redraw()
		return
	if msg=="voice_error":
		disconnect_voice_ab()
		notice(label_ab(22),label_ab(22))
		return
	if msg=="invite_error":
		notice(label_ab(1),label_ab(1))
		return
	if msg=="denied":
		stop_ab(1)
		return
	if msg=="renew":
		if port_ab():
			stop_ab(1)
			return
		s.renew(t)
		incoming_ab=false
		confirm_ab=false
		joining_audio_ab=false
		last_rx_ab=false
		link_ab=LinkAB.new()
		link_ab.session=s
		party_ab.team=[]
		party_ab.guest=0
		if is_instance_valid(lamp_ab): lamp_ab.queue_free()
		lamp_ab=null
		# Native retains the authenticated user handle for comparison on refresh.
		if not cmd_ab(9): stop_ab(1)
		else:
			clear_audio_ab()
			for id in actors_ab.actors.keys(): actors_ab.drop(id)
	elif msg=="invite":
		if eligible_ab() and not s.deadline: incoming_ab=true
		else: cmd_ab(3)
	elif msg=="expired": incoming_ab=false
	elif msg=="lobby":
		s.deadline=0
		if not s.lobby(s.epoch,1,link_ab.Session.PROTOCOL,-1,2,true): stop_ab(1)
	elif msg.begins_with("pair:"):
		var fields:=msg.split(":")
		s.deadline=0
		if fields.size()!=3 or not link_ab.pair(int(fields[1]),int(fields[2]),t): stop_ab(1)
	elif not s.result(s.epoch,msg,true,1): stop_ab(1)
	if panel=="network": go("network")

func output_ab(peer:int,t:int):
	var s=link_ab.session
	for count in 4:
		var b:PackedByteArray=bridge_ab.pull(ticket_ab,true)
		if b.is_empty(): break
		if not s.listening or s.muted.has(peer) or s.hidden.has(peer) or s.levels.get(peer,1.)<=0 or not actors_ab.actors.has(peer) or b.size()<6 or b.size()>5764 or b.size()%2!=0: continue
		var head:Node3D=actors_ab.actors[peer].head
		var rate:=b.decode_u32(0)
		if rate<8000 or rate>48000 or not head.is_visible_in_tree(): continue
		if is_instance_valid(sound_ab) and (sound_ab.get_parent()!=head or sound_ab.stream.mix_rate!=rate): clear_audio_ab()
		if not is_instance_valid(sound_ab):
			sound_ab=AudioStreamPlayer3D.new()
			var stream:=AudioStreamGenerator.new()
			stream.mix_rate=rate
			stream.buffer_length=.12
			sound_ab.stream=stream
			sound_ab.max_distance=14.
			sound_ab.volume_db=-80.
			head.add_child(sound_ab)
			sound_ab.play()
		var play=sound_ab.get_stream_playback()
		if not play or play.get_frames_available()<(b.size()-4)/2: continue
		var peak:=0.
		for i in range(4,b.size()-1,2):
			var sample_ab:=b.decode_s16(i)/32768.
			peak=maxf(peak,absf(sample_ab))
			play.push_frame(Vector2.ONE*sample_ab)
		if peak>.018: s.speaking[peer]=t+220

func grip_ab()->bool:
	return panel in ["","network"] and xr and xr_focused and left_safe and not checkin.locked and sample_touch(controllers[0]) and controllers[0].get_float("grip")>=.65

func _physics_process(dt:float):
	super._physics_process(dt)
	if ticket_ab<0: return
	if not login_ab() or (link_ab.session.phase>=States.LOBBY and not eligible_ab()) or (panel!="network" and not port_ab()) or (xr and not xr_focused):
		stop_ab()
		return
	var t:=Time.get_ticks_msec()
	var s=link_ab.session
	if (s.listening or joining_audio_ab) and not bridge_ab.allowed(): disconnect_voice_ab()
	if s.transmitting and not grip_ab(): cmd_ab(8)
	if panel not in ["","network"]: confirm_ab=false
	event_ab(bridge_ab.step(ticket_ab),t)
	if ticket_ab<0: return
	for pkt in link_ab.tick(t): cmd_ab(6,pkt)
	if s.phase==States.SOLO:
		stop_ab(16)
		return
	if s.phase!=States.PLAY: return
	var peer:=link_ab.peer
	for i in 12:
		var b:PackedByteArray=bridge_ab.pull(ticket_ab,false)
		if b.size()<3: break
		var reply:=link_ab.receive(b[0],b[1],b.slice(2),t)
		if reply.size(): cmd_ab(6,reply)
	if zone==-1 and link_ab.ready and link_ab.partner_ready: embark_ab()
	if s.hidden.has(peer): link_ab.trip.release()
	var port:=port_ab()
	if port:
		var trip=link_ab.trip
		if trip.offered and not trip.rider and t>=trip.expires:
			trip.expired=true
			trip.release()
		if panel!="": trip.reset_stop()
		if remote_ab().is_empty(): trip.release()
		var tx:="MIC" if s.transmitting else "PTT" if s.armed else "MIC OFF"
		street.night.team_status=tx+"   /   "+trip.hud(city,s.self_id==1,t)
	if link_ab.poses.allow(peer,t,0,link_ab.Packet.CITY_SIZE if port else link_ab.Packet.SIZE):
		link_ab.seq+=1
		var pose_ab:=link_ab.Packet.encode(s.generation,link_ab.seq,t,s.zone,[rig.position,rig.basis*cam.position,rig.basis*hands[0].position,rig.basis*hands[1].position],[cam.global_basis,hands[0].global_basis,hands[1].global_basis],-1,link_ab.trip.state(city) if port else [])
		if pose_ab.size():
			# A paused partner cannot satisfy a stop or drive the other seat.
			if port and panel!="": pose_ab[link_ab.Packet.SIZE+3]&=1
			cmd_ab(5,pose_ab)
	party_ab.guest=s.self_id
	party_ab.personal=s.personal
	party_ab.seat=peer if port and link_ab.trip.rider else 0
	party_ab.team=link_ab.poses.rows(s,t) if port else link_ab.poses.station_rows(s,t)
	actors_ab.update(party_ab,s.zone,rig.position,dt)
	if actors_ab.actors.has(peer) and link_ab.poses.peers.has(peer):
		link_ab.poses.orient(peer,actors_ab.actors[peer],dt,not port)
	else: clear_audio_ab()
	if not port and s.ledger.has("door0") and not is_instance_valid(lamp_ab):
		lamp_ab=Node3D.new()
		add_child(lamp_ab)
		lamp_ab.position=rig.position+rig.basis*Vector3(0,0,-2.5)
		for side in [-1,1]: island.shape(lamp_ab,Vector3(side*.95,1.,0),Vector3(.09,2.,.09),"37eed1")
		island.shape(lamp_ab,Vector3(0,2.,0),Vector3(2.,.1,.1),"37eed1")
		sound.ring(2,lamp_ab.position)
		go("network",1)
	var old_tx:bool=s.transmitting
	var old_rx:bool=last_rx_ab
	if s.armed:
		var held_ab:=grip_ab()
		if not held_ab and panel in ["","network"]:
			confirm_ab=xr and left_safe and not checkin.locked and sample_touch(controllers[0]) and controllers[0].get_float("grip")<.32
		if held_ab and confirm_ab and not s.transmitting and not cmd_ab(7): confirm_ab=false
		s.transmitting=bridge_ab.talking()
		if old_tx and not s.transmitting: confirm_ab=false
	if s.listening: output_ab(peer,t)
	if is_instance_valid(sound_ab) and (not sound_ab.is_visible_in_tree() or s.levels.get(peer,1.)<=0): clear_audio_ab()
	if is_instance_valid(sound_ab):
		var gain_ab:float=s.levels.get(peer,1.) if s.speaking.has(peer) else 0.
		sound_ab.volume_db=linear_to_db(maxf(.0001,lerpf(db_to_linear(sound_ab.volume_db),gain_ab,1.-exp(-20.*dt))))
	last_rx_ab=s.speaking.has(peer)
	if old_tx!=s.transmitting or old_rx!=last_rx_ab: redraw()

func end_session():
	if ticket_ab>0: stop_ab()
	super.end_session()

func _exit_tree():
	if ticket_ab>0 and bridge_ab: bridge_ab.stop_session()
