extends "res://scripts/director.gd"
# This file is present only in private staging. It cannot grant permissions to room.gd.
# Large rooms are a separate opt-in private export. Arena boards
# still use six-seat masks, so never offer, route or run them above six.
const SEATS52:=preload("signal_party.gd").STATION_SEATS
const LinkAB=preload("link.gd")
const Labels=preload("labels.gd")
const States=preload("session.gd").Phase
var link_ab:=LinkAB.new()
var bridge_ab
var ticket_ab:=-1
const Shift24=preload("shift24.gd")
const Tour24=preload("tour24.gd")
const Night24=preload("night24.gd")
var shift24:=Shift24.new()
var tour24:=Tour24.new()
const Field26=preload("field26.gd")
const Yard26=preload("yard26.gd")
var field26:=Field26.new()
var yard26:Yard26
var home26:=Transform3D.IDENTITY
var time26:=0
var count26:=0.
var refresh26:=90
var last_field26:=[]
var last_board26:=0
var local_time26:=0.
var set24:Node3D
var intro24:=-1
var station_text24:=[]
var sequence_ab:=0
var incoming_ab:=false
var party_ab:=preload("res://scripts/room.gd").new()
var actors_ab:=preload("res://scripts/crew.gd").new()
const Party23=preload("signal_party.gd")
var party23:=Party23.new()
var admission23:=preload("arrival.gd").new()
var modal23:=false
var modal_timeout23:=0
var speakers23:={}
var offers23:=0
var muted_all23:=false
var inspect23:=false
var account_shown:=false
var saved_round23:=0
var display23:=""
var seat_ids23:=[]
var last_group_ui23:=0
var dial23:=0
var params23:={}
var last_mode23:=-1

func roster23(msg:String,t:int)->bool:
	var fields=msg.split(":")
	var s=link_ab.session
	if fields.size()<4 or s.phase not in [States.READY,States.LOBBY,States.PLAY] or port_ab(): return false
	var local=int(fields[1])
	var gen=int(fields[2])
	var n=int(fields[3])
	if local<1 or local>n or n<1 or n>SEATS52 or (n>1 and gen<=0): return false
	if fields.size()!=n+4: return false
	var aliases=[]
	for id in n:
		var alias_id=int(fields[id+4])
		if alias_id<=0 or alias_id in aliases: return false
		aliases.append(alias_id)
	if seat_ids23==aliases and gen==admission23.roster: return s.self_id==local
	for k in seat_ids23.size():
		params23[seat_ids23[k]]=[s.muted.has(k+1),s.hidden.has(k+1),s.levels.get(k+1,1.)]
	leave26()
	field26=Field26.new()
	var promoted52=SEATS52==30 and local==1 and party23.me>1 and not seat_ids23.is_empty() and not aliases.has(seat_ids23[0])
	var continuing=local==1 and (party23.me==1 or (promoted52 and party23.revision>0))
	tour24=Tour24.new()
	shift24.weak=false
	shift24.last_stamp=""
	clear_stage24()
	seat_ids23=aliases
	disconnect_voice_ab()
	for id in actors_ab.actors.keys(): actors_ab.drop(id)
	if is_instance_valid(lamp_ab): lamp_ab.queue_free()
	lamp_ab=null
	s.phase=States.READY
	s.deadline=0
	s.muted.clear()
	s.hidden.clear()
	s.levels.clear()
	if not s.lobby(s.epoch,1,5,-1,SEATS52,true): return false
	s.self_id=local
	link_ab=LinkAB.new()
	link_ab.session=s
	if n==1:
		admission23.reset(0,false)
		saved_round23=0
		party23=Party23.new()
		return true
	for id in range(1,n+1):
		s.members[id]=true
		var setting23=params23.get(aliases[id-1],[false,false,1.])
		if setting23[0]: s.mute(id,true)
		if setting23[1]: s.hidden[id]=true
		s.volume(id,setting23[2])
	admission23.reset(gen,local==1)
	s.generation=admission23.world
	link_ab.peer=2 if local==1 else 1
	link_ab.seen=t
	if not s.begin_world(1): return false
	return party23.configure(local,n,maxi(1,s.generation),t,continuing)

func clear_stage24():
	for sign24 in station_text24:
		if is_instance_valid(sign24): sign24.show()
	station_text24.clear()
	if is_instance_valid(set24): set24.queue_free()
	set24=null

func travel24(to_city:bool):
	var s=link_ab.session
	if to_city and (not journal.has("lock6") or party23.count<3 or party23.mode==Party23.Mode.LIVE):
		stop_ab(1)
		return
	disconnect_voice_ab()
	for id in actors_ab.actors.keys(): actors_ab.drop(id)
	clear_stage24()
	link_ab.poses.peers.clear()
	link_ab.poses.looks.clear()
	s.zone=36 if to_city else -1
	enter(s.zone)
	if zone!=s.zone or (to_city and street==null):
		stop_ab(16)
		return
	if to_city:
		street.night.paired=true
		notice("Port • swobodna jazda","Port • free roam")
	else: go("network",1)
	for id in party23.last_seen: party23.last_seen[id]=Time.get_ticks_msec()

func group_options23(options:Array)->Array:
	var s=link_ab.session
	var g=party23
	var leader=g.me==1
	var p=link_ab.peer
	options[1]=line("Gotowy","Ready") if g.mode==Party23.Mode.WAIT else line("Rewanż","Rematch")
	if g.mode==Party23.Mode.LIVE:
		options[1]=line("Nadaj","Transmit")+"   "+["◆","●","▲","■"][dial23]
	if g.done(g.me): options[1]="✓   "+Copy22.t("wait")
	elif not g.request.is_empty(): options[1]=label_ab(20)
	for i in [4,5,6,8,9]: options[i]="#%d   "%p+options[i]
	options.append(line("Wybierz osobę","Select player")+"   #%d"%p)
	options.append(label_ab(11)+"   "+line("Wszyscy","All")+"   "+on_off(muted_all23))
	if leader:
		options.append("Start   "+("✓" if g.marks==g.full() else "…"))
		options.append(label_ab(4)+"   %d/%d"%[g.count,SEATS52])
		options.append(line("Anuluj zaproszenia","Cancel invites")+"   %d/3"%offers23)
	if g.count==2 and journal.has("lock6") and g.mode!=Party23.Mode.LIVE:
		options.append(line("Port • czekaj","Port • waiting") if link_ab.ready else line("Port • duet","Port • pair"))
	shift24.job_id=-1
	shift24.travel_id=-1
	shift24.recover_id=-1
	if g.mode!=Party23.Mode.LIVE:
		if leader:
			shift24.job_id=options.size()
			options.append(line("Zmień misję","Next mission")+" • "+g.caption(Lang.index==1))
			var saved=shift24.stored(journal)
			# Expiry must not turn a highlighted checkpoint into Port consent or a mic test.
			shift24.recover_id=options.size()
			if saved.is_empty():
				options.append(line("Brak punktu zapisu","No checkpoint"))
			else:
				options.append(line("Wznów ","Restore ")+(g.JOBS_PL if Lang.index==1 else g.JOBS)[saved[0]]+"  %d/24"%saved[1])
		if g.count>=3 and journal.has("lock6"):
			shift24.travel_id=options.size()
			options.append("Port • "+on_off(tour24.willing)+"   %d/%d"%[tour24.votes(),g.count])
	shift24.mic_id=options.size()
	options.append(line("Próba mikrofonu • lokalna","Local mic test • 5s"))
	shift24.info_id=options.size()
	options.append(line("Zapisz raport lokalnie","Save local report"))
	if g.mode==Party23.Mode.LIVE:
		for i in 4:
			var action_label=(line("Nadaj","Transmit") if g.job==0 else line("Wybierz","Choose"))+"   "+["◆","●","▲","■"][i]
			if g.done(g.me): action_label="✓   "+Copy22.t("wait")
			elif not g.can_act(g.me): action_label=Copy22.t("wait")
			elif not g.request.is_empty(): action_label=label_ab(20)
			if i==0: options[1]=action_label
			else: options.insert(1+i,action_label)
	var f=field26
	f.menu_id=-1
	if g.count<=6 and g.mode!=Party23.Mode.LIVE:
		f.menu_id=options.size()
		var title=f.name_for(Lang.index==1) if f.kind!=f.PORT or journal.has("lock6") else line("Zablokowane","Locked")
		options.append(title+"   "+on_off(f.vote)+"   %d/%d"%[f.count(f.votes),g.count])
		if leader:
			options.append(line("Tryb","Mode")+" • "+title)
			if f.kind==f.RACE: options.append(f.Course.t(5)+"  %d/3"%(1+f.layout))
			elif f.kind!=f.EXHIBIT:
				options.append(line("Trasa","Route")+" • "+["Radar","Foundry","Prism"][f.layout])
				options.append(line("Poziom","Difficulty")+" • "+str(f.difficulty+1))
			options.append("Start • "+title)
	return options

func group_action23()->bool:
	var g=party23
	var s=link_ab.session
	network_choices()
	var f=field26
	if f.menu_id>=0 and cursor>=f.menu_id:
		if tour24.flags or tour24.willing or link_ab.ready or offers23:
			notice("Anuluj Port i zaproszenia","Cancel Port votes and invites")
			return true
		var allowed=journal.has("lock6")
		if cursor==f.menu_id: f.consent(g,allowed)
		elif g.me==1:
			var choice:=int(cursor-f.menu_id)
			if (f.kind==f.EXHIBIT and choice==2) or (f.kind==f.RACE and choice==3): choice=4
			match choice:
				1:
					f.reset()
					f.kind=(f.kind+1)%10
					if f.kind==f.PORT and not allowed: f.kind=f.RACE
					if f.kind==f.RACE: f.layout=f.Course.host_slot(journal)
				2:
					f.reset()
					f.layout=(f.layout+1)%3
				3:
					f.reset()
					f.difficulty=(f.difficulty+1)%3
				4:
					if f.kind==f.RACE and not f.load_track(journal):
						notice("Zapisz tor w wybranym miejscu","Save a course in this slot")
						return true
					if not f.start(g,allowed): notice("Czekaj na głosy","Wait for votes")
		return true
	if (f.vote or f.votes) and (cursor in [1,12,13,shift24.job_id,shift24.travel_id,shift24.recover_id] or (g.count==2 and cursor==15)):
		notice("Anuluj gotowość na arenie","Cancel arena votes")
		return true
	if cursor==shift24.mic_id:
		disconnect_voice_ab()
		if not bridge_ab.has_method("probe_mic") or not bridge_ab.voice_available(ticket_ab):
			notice(label_ab(22),label_ab(22))
		elif not bridge_ab.request_mic(ticket_ab):
			notice(label_ab(24),label_ab(24))
		elif bridge_ab.probe_mic(ticket_ab):
			shift24.probe_until=Time.get_ticks_msec()+5000
		else: notice(label_ab(22),label_ab(22))
		return true
	if cursor==shift24.info_id:
		if shift24.export_summary(g,journal,checkin,zone,last_field26): notice("Zapisano beta26.json","Saved beta26.json")
		else: notice("Błąd zapisu","Save failed")
		return true
	if cursor==shift24.job_id or cursor==shift24.recover_id:
		var saved=shift24.stored(journal)
		if cursor==shift24.job_id: g.choose((g.job+1)%5)
		elif saved.size(): g.choose(saved[0],saved[1])
		else:
			notice("Brak punktu zapisu","No checkpoint")
			return true
		link_ab.ready=false
		link_ab.partner_ready=false
		tour24.reset_for(g)
		return true
	if cursor==shift24.travel_id:
		tour24.toggle(g,journal.has("lock6"))
		return true
	if cursor==1:
		if g.mode==Party23.Mode.LIVE:
			if not g.done(g.me) and g.request.is_empty():
				if g.submit(dial23,Time.get_ticks_msec()): sound.ring(dial23,rig.position)
		else: g.submit(4,Time.get_ticks_msec())
	elif cursor==10:
		link_ab.peer=link_ab.peer%g.count+1
		if link_ab.peer==s.self_id: link_ab.peer=link_ab.peer%g.count+1
	elif cursor==11:
		muted_all23=not muted_all23
		clear_audio_ab()
		s.speaking.clear()
	elif g.me==1 and cursor==12:
		if tour24.flags or tour24.willing: notice("Anuluj Port","Cancel Port votes")
		elif offers23: notice("Anuluj lub poczekaj","Cancel pending invites or wait")
		elif not g.start(Time.get_ticks_msec()): notice("Czekaj na gotowość grupy","Wait for everyone to be ready")
		else:
			dial23=0
			cursor=1
	elif g.me==1 and cursor==13:
		if g.count>=SEATS52: notice("Pokój pełny","Room full")
		elif g.mode==Party23.Mode.LIVE: notice("Zaproś po rundzie","Invite between rounds")
		elif offers23>=3: notice("Limit zaproszeń","Three invites pending")
		else: bridge_ab.pairing(ticket_ab,true)
	elif g.me==1 and cursor==14: cmd_ab(14)
	elif g.count==2 and cursor==(15 if g.me==1 else 12) and journal.has("lock6") and g.mode!=Party23.Mode.LIVE:
		link_ab.ready=true
		cmd_ab(6,link_ab.event(5,36))
	else: return false
	return true

func group_tick23(t:int)->bool:
	var g=party23
	var s=link_ab.session
	var prior=shift24.weak
	var status=shift24.monitor(g,t)
	if status<0:
		stop_ab(16)
		return false
	if status==1 and not prior:
		disconnect_voice_ab()
		g.publish_at=0
		g.retry_at=0
	if status==2:
		g.publish_at=0
		g.retry_at=0
		notice("Połączono • głos wyłączony","Reconnected • voice off")
	if status==1 and g.me==1 and g.mode==Party23.Mode.LIVE:
		g.until=maxi(g.until,t+3000)
	if zone==-1 and g.count<=6 and g.mode!=Party23.Mode.LIVE:
		tick26(t)
		if ticket_ab<0: return false
		if spatial_active(): return true
	elif spatial_active() or field26.live:
		leave26()
		field26.reset()
	if g.count>=3:
		var board=tour24.packet(g,t)
		if board.size():
			for id in s.members:
				if id!=g.me and (id==1 or g.me==1): bridge_ab.command(ticket_ab,6,id,board)
		if tour24.city!=(zone==36):
			travel24(tour24.city)
			return false
		if tour24.city: return true
	shift24.persist(g,journal)
	if g.mode==Party23.Mode.LIVE and g.job:
		if not is_instance_valid(set24):
			if world:
				for sign24 in world.find_children("*","Label3D",true,false):
					if sign24.visible:
						station_text24.append(sign24)
						sign24.hide()
			set24=Night24.new()
			add_child(set24)
			set24.build(island)
		set24.update(g,actors_ab.actors,t,setting("quiet_effects"))
	elif is_instance_valid(set24): clear_stage24()
	var message=g.tick(t)
	if message.size():
		if g.me==1:
			for id in range(2,g.count+1): bridge_ab.command(ticket_ab,6,id,message)
		else: bridge_ab.command(ticket_ab,6,1,message)
	if g.mode==Party23.Mode.WON and saved_round23!=g.round_id:
		saved_round23=g.round_id
		var badge="radio23" if not g.job else "night24_"+str(g.job)
		if not journal.has(badge): journal.mark(badge)
		sound.ring(4,rig.position)
	if last_mode23!=g.mode:
		last_mode23=g.mode
		dial23=0
		cursor=1
	if t>=last_group_ui23:
		last_group_ui23=t+125
		if bridge_ab.has_method("level"): shift24.level=bridge_ab.level(ticket_ab)
		var key=g.summary(t)+str(g.request.size())+str([field26.votes,field26.kind,field26.layout,field26.difficulty,g.job,shift24.weak,shift24.level,tour24.flags,shift24.probe_until>t,flash_time>0])
		if display23!=key:
			display23=key
			redraw()
	return true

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
	if tour24.city:
		var host_row=link_ab.poses.peers.get(1,{})
		if not street.shared.live and not host_row.is_empty() and host_row.until>Time.get_ticks_msec(): city.time=host_row.car[4]
		super.city_tick(dt,axis,brake,palms,tracked)
		return
	var trip=link_ab.trip
	var remote:=remote_ab()
	var host:bool=link_ab.session.self_id==1
	var now:=Time.get_ticks_msec()
	street.night.apps.story.sync(trip,remote,now,host,journal)
	if not street.night.idle(self): trip.release()
	if not street.shared.live and not host and not remote.is_empty() and remote.until>now:
		city.time=remote.car[4]
	if trip.follow(city,remote,dt,now,host):
		axis.y=0.
		brake=true
		city.yaw=wrapf(city.yaw-axis.x*minf(dt,.08)*1.6,-PI,PI)
		axis.x=0.
	super.city_tick(dt,axis,brake,palms,tracked)
	if city.pair35:
		street.heist.tick(self,remote,now)
	elif trip.checkpoint(city,remote,dt,now,host): sound.ring(trip.step,city.pos)
	if trip.rider and not host: dash.hide()

func embark_ab():
	if not link_ab.embark(journal.has("lock6")): return
	if is_instance_valid(lamp_ab): lamp_ab.queue_free()
	lamp_ab=null
	disconnect_voice_ab()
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
	vault30.available=bridge_ab!=null and bridge_ab.has_method("cloud_available") and bridge_ab.cloud_available()

func label_ab(i:int)->String:
	return Labels.word(i,Lang.index)

func hint_ab()->String:
	var s=link_ab.session
	if intro24>=0: return intro_hint24()
	if inspect23:
		return line("Podaj numer prywatnie gospodarzowi","Share only with the host") if account_shown else line("Odczyt Meta ID…","Reading Meta ID…")
	if s.phase==States.SOLO and cursor==0 and can_inspect():
		return line("Dla testera • bez logowania do Epic","For testers • no Epic login")
	if bridge_ab==null and OS.has_feature("android"): return "Q01 • "+line("Brak modułu Quest","Quest plugin missing")
	if journal.damaged: return "S02 • "+line("Uszkodzony zapis","Save damaged")
	if s.phase==States.SOLO and journal.restored_from!="": return "S01 • "+line("Odzyskano zapis","Save recovered")
	if s.phase==States.SOLO and room.quiet: return "Q02 • "+line("Tryb prywatny","Invites disabled")
	if incoming_ab: return line("Zaproszenie","Invitation")+"   %ds"%maxi(0,ceili((shift24.incoming-Time.get_ticks_msec())/1000.))
	if s.phase==States.READY and not eligible_ab(): return "EOS ✓ • "+label_ab(1)
	if s.phase==States.SOLO and cursor==2 and bridge_ab and bridge_ab.has_method("probe_mic"): return line("Kalibracja i sterowanie","Calibration and controls")
	if s.phase==States.LOBBY: return "Private • %d/3   •   10s"%offers23
	if s.phase>=States.READY and not s.deadline and s.phase!=States.PLAY: return "EOS ✓ • Private"
	if s.phase==States.PLAY and party23.count and not port_ab():
		if shift24.weak: return line("Odzyskiwanie połączenia","Reconnecting • voice off")
		if not s.generation: return label_ab(20)
		if shift24.probe_until>Time.get_ticks_msec(): return line("Próba lokalna","Local only")+"   %d%%"%shift24.level
		var audio="MIC" if s.transmitting else "PTT" if s.armed else "RX" if s.listening else "OFF"
		if s.transmitting: audio+=" %d%%"%shift24.level
		if joining_audio_ab: audio="…"
		var info=party23.summary(Time.get_ticks_msec())
		if Lang.index==1: info=info.replace("Ready","Gotowi").replace("Signal restored","Odzyskano sygnał").replace("Signal lost","Utracono sygnał")
		return "#%d   %s   "%[s.self_id,audio]+info
	if s.phase==States.PLAY:
		if joining_audio_ab: return label_ab(20)
		return label_ab(18 if s.transmitting else 17)+("   ◖ #"+str(link_ab.peer) if s.speaking.has(link_ab.peer) else "")
	return label_ab(20 if ticket_ab>0 else 21)

func login_ab()->bool:
	# The build review requires a closed adult test deployment. No age or
	# social entitlement is inferred from this diagnostic login attempt.
	return bridge_ab!=null and not barred_ab and not room.access.suspended and room.access.category in ["ADULT","UNKNOWN"] and ((zone==-1 and link_ab.session.zone==-1) or port_ab()) and not room.guest

func eligible_ab()->bool:
	# Only for the isolated, reviewed adult deployment. The remote service
	# must authorize Connect and each lobby operation. No age/admin assignment.
	return login_ab() and not room.quiet and ticket_ab>0 and link_ab.session.phase>=States.READY and bridge_ab.private_session(ticket_ab)

func intro_hint24()->String:
	match intro24:
		0: return line("Sprawdź dłonie • puść oba chwyty","Check hands • release both grips")
		1: return line("Spójrz wprost • A ustawia wysokość","Look ahead • A calibrates height")
		2: return line("Gotowy • A zatwierdza • B wraca","Ready • A confirms • B returns")
	return line("Lewy chwyt nadaje po zgodzie","Opt in • hold left grip to talk")

func can_inspect()->bool:
	return bridge_ab!=null and bridge_ab.has_method("inspect_account")

func network_choices()->Array:
	var s=link_ab.session
	var p:=link_ab.peer
	if not login_ab(): return [label_ab(1)]
	if intro24>=0: return [line("Pierwsze kroki","First steps")+"   %d / 4"%(intro24+1),label_ab(2)]
	if inspect23: return [label_ab(2)]
	if s.phase==States.SOLO:
		var choices=[label_ab(0)]
		if can_inspect():
			choices=[line("Pokaż moje Meta ID","Show my Meta ID"),line("Multiplayer • zaloguj","Multiplayer • sign in")]
		else: choices.append(line("Meta ID niedostępne","Meta ID unavailable"))
		if bridge_ab.has_method("probe_mic"): choices.append(line("Pierwsze kroki","First steps"))
		choices.append(label_ab(2))
		return choices
	if s.phase==States.READY and not eligible_ab(): return ["EOS ID",label_ab(2)]
	if incoming_ab: return [label_ab(6),label_ab(5),label_ab(2)]
	if s.phase==States.READY and not s.deadline: return [line("Utwórz pokój","Create private room"),line("Dołącz • mój EOS ID","Join • my EOS ID"),label_ab(2)]
	if s.phase==States.LOBBY: return [label_ab(4)+"   /   EOS ID",line("Anuluj zaproszenia","Cancel invites"),label_ab(2)]
	if s.phase!=States.PLAY: return [label_ab(2)]
	var options:=[label_ab(2),label_ab(8 if s.ledger.has("door0") else 7),(label_ab(23) if joining_audio_ab else label_ab(9)+"   "+on_off(s.listening)),label_ab(10)+"   "+on_off(s.armed),label_ab(11)+"   "+on_off(s.muted.has(p)),label_ab(19)+" "+str(int(s.levels.get(p,1.)*100))+"%",label_ab(13)+"   "+on_off(s.hidden.has(p)),label_ab(14)+"   "+on_off(s.personal),label_ab(15),label_ab(12)]
	if port_ab():
		options[1]="Resume"
		if tour24.city:
			options.append(line("Wybierz osobę","Select player")+"   #%d"%p)
			options.append(label_ab(11)+"   "+line("Wszyscy","All")+"   "+on_off(muted_all23))
			if s.self_id==1: options.append(line("Wróćcie na stację","Return party to station"))
			return options
		options.append("End ride" if link_ab.trip.offered else ("Offer ride   /   10s" if s.self_id==1 else "Request ride   /   10s"))
		options.append(Copy22.t("restart") if s.self_id==1 and link_ab.trip.step==4 else "Night relay   "+on_off(link_ab.trip.relay))
		for i in 3: options.append(street.heist.option(i))
	elif party23.count>1: return group_options23(options)
	elif journal.has("lock6"):
		options.append("Waiting for partner" if link_ab.ready else "Enter Port together")
	return options

func stop_ab(reason_ab:=21):
	waves.net.reset()
	waves.reset(self)
	leave26()
	field26=Field26.new()
	var stayed:=port_ab()
	clear_stage24()
	shift24=Shift24.new()
	tour24=Tour24.new()
	intro24=-1
	if stayed:
		street.heist.cancel(city,Time.get_ticks_msec())
		street.shared.stop(self)
		street.night.paired=false
		street.night.apps.story.pairing=false
		street.night.apps.story.pending=0
		street.night.team_status=""
	if bridge_ab and ticket_ab>0: bridge_ab.stop_session()
	ticket_ab=-1
	party23=Party23.new()
	admission23.reset(0,false)
	modal23=false
	offers23=0
	inspect23=false
	account_shown=false
	saved_round23=0
	seat_ids23.clear()
	params23.clear()
	last_mode23=-1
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
	shift24.probe_until=0
	cmd_ab(12)
	joining_audio_ab=false
	confirm_ab=false
	link_ab.session.silence()
	clear_audio_ab()

func clear_audio_ab(which:=0):
	for id in speakers23.keys():
		if which and id!=which: continue
		var source=speakers23[id]
		if is_instance_valid(source):
			source.stop()
			source.queue_free()
		speakers23.erase(id)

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
	if inspect23:
		close_account()
		return
	if s.phase!=States.PLAY and cursor==network_choices().size()-1:
		stop_ab()
		return
	if intro24>=0:
		if intro24==1 and xr:
			if checkin.locked or not checkin.left or not checkin.right:
				notice("Sprawdź kontrolery","Check tracking")
				return
			calibrate()
		intro24+=1
		if intro24>=4: intro24=-1
		go("network",0)
		return
	if s.phase==States.SOLO:
		close30()
		if cursor==2:
			intro24=0
			go("network",0)
			return
		if cursor not in [0,1] or (cursor==1 and not can_inspect()):
			stop_ab()
			return
		sequence_ab+=1
		s.start(now_ab,login_ab(),bridge_ab!=null)
		ticket_ab=sequence_ab
		inspect23=cursor==0 and can_inspect()
		if not (bridge_ab.inspect_account(ticket_ab) if inspect23 else bridge_ab.begin(ticket_ab)):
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
	elif s.phase==States.LOBBY:
		if cursor==0: bridge_ab.pairing(ticket_ab,true)
		else: cmd_ab(14)
	elif s.phase==States.PLAY:
		if not s.generation and cursor!=0: return
		if shift24.weak and cursor!=0: return
		if tour24.city and cursor>=10:
			if cursor==10:
				link_ab.peer=link_ab.peer%party23.count+1
				if link_ab.peer==s.self_id: link_ab.peer=link_ab.peer%party23.count+1
			elif cursor==11:
				muted_all23=not muted_all23
				s.speaking.clear()
				clear_audio_ab()
			elif cursor==12 and party23.me==1: tour24.toggle(party23,true)
			redraw()
			return
		var shown23=cursor
		if party23.count>1 and not port_ab():
			if party23.mode==Party23.Mode.LIVE:
				if cursor in range(1,5):
					dial23=cursor-1
					cursor=1
				elif cursor>4: cursor-=3
			flash_time=0
			if group_action23():
				if flash_time<=0: go("network",shown23)
				else: redraw()
				return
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
					shift24.probe_until=0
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
				clear_audio_ab(peer)
			5: s.volume(peer,fposmod(s.levels.get(peer,1.)+.25,1.25))
			6:
				if s.hidden.has(peer): s.hidden.erase(peer)
				else: s.hidden[peer]=true
				clear_audio_ab(peer)
			7: s.personal=not s.personal
			8:
				s.can_report(peer)
				clear_audio_ab(peer)
				go("network",shown23)
				notice("Wyciszono • zgłoś ręcznie: zbyniu20@gmail.com","Muted • report manually to zbyniu20@gmail.com")
				return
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
			12,13,14:
				if port_ab() and not tour24.city and not s.hidden.has(peer):
					link_ab.trip.release()
					link_ab.trip.relay=false
					street.heist.choose(self,cursor-12,s.self_id==1,now_ab)
					go("")
					if not city.pair35 and not street.night.idle(self):
						notice(street.life.Words.t("busy"),street.life.Words.t("busy"))
					return
			11:
				if port_ab() and not city.pair35:
					link_ab.trip.toggle(s.self_id==1)
					go("")
					return
			9:
				s.block(peer)
				barred_ab=true
				stop_ab(1)
				return
		cursor=shown23
	go("network",mini(cursor,network_choices().size()-1))

func close_account(failed:=false):
	stop_ab()
	go("network",0)
	if failed: notice("Brak Meta ID • sprawdź dostęp do bety","No Meta ID • check beta access")

func event_ab(msg:String,t:int):
	var s=link_ab.session
	if msg.is_empty(): return
	if inspect23:
		if msg=="entitlement" and not account_shown and s.result(s.epoch,msg,true): return
		if msg=="account" and s.phase==States.PROOF and not account_shown:
			account_shown=true
			s.deadline=t+25000
			redraw()
		else: close_account(msg!="account_closed" or not account_shown)
		return
	if msg.begins_with("offers:"):
		offers23=clampi(int(msg.get_slice(":",1)),0,3)
		redraw()
		return
	if msg in ["upgrade","full"]:
		s.deadline=0
		go("network")
		if msg=="full": notice("Pokój pełny","Room full")
		else: notice("Sprawdź wersję i głos","Check version and voice build")
		return
	if msg.begins_with("roster:"):
		if not roster23(msg,t): stop_ab(1)
		else: go("network",1 if party23.count else 0)
		return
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
		party23=Party23.new()
		seat_ids23.clear()
		params23.clear()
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
		if eligible_ab() and not s.deadline:
			incoming_ab=true
			shift24.incoming=t+10000
		else: cmd_ab(3)
	elif msg=="expired": incoming_ab=false
	elif msg=="lobby":
		s.deadline=0
		if not s.lobby(s.epoch,1,link_ab.Session.PROTOCOL,-1,SEATS52,true): stop_ab(1)
	elif msg.begins_with("pair:"):
		var fields:=msg.split(":")
		s.deadline=0
		if fields.size()!=3 or not link_ab.pair(int(fields[1]),int(fields[2]),t): stop_ab(1)
	elif not s.result(s.epoch,msg,true,1): stop_ab(1)
	if panel=="network": go("network")

func station_tags23():
	# Number the avatars below eye level. The upper HUD is reserved for the clue.
	for id in actors_ab.actors:
		var actor:Dictionary=actors_ab.actors[id]
		var tag:Label3D=actor.tag
		if tag.get_parent()!=actor.chest:
			tag.reparent(actor.chest,false)
			tag.position=Vector3(0.,-.015,-.26)
			tag.pixel_size=.0035
			tag.outline_size=12
			tag.no_depth_test=true
			tag.render_priority=2
			tag.outline_render_priority=1

func output_ab(t:int):
	var s=link_ab.session
	for count in 20:
		var b:PackedByteArray=bridge_ab.pull(ticket_ab,true)
		if b.is_empty(): break
		if muted_all23 or b.size()<17 or b.size()>23049 or (b.size()-9)%8!=0: continue
		var peer:=int(b[0])
		if peer==s.self_id or not s.allows(peer,s.generation) or s.muted.has(peer) or s.hidden.has(peer) or s.levels.get(peer,1.)<=0 or not actors_ab.actors.has(peer): continue
		var head:Node3D=actors_ab.actors[peer].head
		var rate:=b.decode_u32(1)
		if rate<8000 or rate>48000 or not head.is_visible_in_tree(): continue
		var source=speakers23.get(peer)
		if is_instance_valid(source) and (source.get_parent()!=head or source.stream.mix_rate!=rate): clear_audio_ab(peer)
		if not is_instance_valid(source) or not speakers23.has(peer):
			source=AudioStreamPlayer3D.new()
			var stream:=AudioStreamGenerator.new()
			stream.mix_rate=rate
			stream.buffer_length=.12
			source.stream=stream
			source.max_distance=14.
			source.volume_db=-80.
			head.add_child(source)
			source.play()
			speakers23[peer]=source
		var play=source.get_stream_playback()
		var frames:=(b.size()-9)/8
		if not play or play.get_frames_available()<frames: continue
		var peak:=b.decode_float(5)
		var samples:=b.slice(9).to_vector2_array()
		if play.push_buffer(samples) and peak>.018: s.speaking[peer]=t+220

func grip_ab()->bool:
	return panel in ["","network"] and xr and xr_focused and left_safe and not checkin.locked and sample_touch(input_hand(0)) and input_hand(0).get_float("grip")>=.65

func parent_menu():
	if intro24>=0:
		intro24=-1
		go("network",2)
		return
	super.parent_menu()

func _process(dt:float):
	super._process(dt)
	if spatial_active(): yard26.quality(dt,refresh26)
	if ticket_ab>0 and panel=="network" and not blocked and (not xr or not checkin.locked): checkin.sample(dt)

func _physics_process(dt:float):
	if modal23:
		if Time.get_ticks_msec()>=modal_timeout23:
			stop_ab(16)
			return
		if room.access.suspended or (xr and not xr_focused) or bridge_ab.modal_open(ticket_ab): return
		modal23=false
		for id in party23.last_seen: party23.last_seen[id]=Time.get_ticks_msec()
	super._physics_process(dt)
	cloud_tick30(Time.get_ticks_msec())
	if ticket_ab<0: return
	if spatial_active() and (blocked or (xr and checkin.locked)):
		stop_ab()
		return
	if not login_ab() or (link_ab.session.phase>=States.LOBBY and not eligible_ab()) or (panel!="network" and not port_ab()) or (xr and not xr_focused):
		stop_ab()
		return
	var t:=Time.get_ticks_msec()
	var s=link_ab.session
	if (s.listening or joining_audio_ab) and not bridge_ab.allowed(): disconnect_voice_ab()
	if s.transmitting and not grip_ab(): cmd_ab(8)
	if panel not in ["","network"]: confirm_ab=false
	if inspect23:
		if t>=s.deadline: close_account(true)
		else: event_ab(bridge_ab.step(ticket_ab),t)
		return
	event_ab(bridge_ab.step(ticket_ab),t)
	if ticket_ab<0: return
	if incoming_ab and t>=shift24.ui_next:
		shift24.ui_next=t+250
		redraw()
	var radio_group=party23.count>1 and (zone==-1 or (zone==36 and party23.count>=3))
	if radio_group:
		s.advance(t)
		var hello=admission23.tick(t)
		if hello.size(): bridge_ab.command(ticket_ab,6,1,hello)
	else:
		for pkt in link_ab.tick(t): cmd_ab(6,pkt)
	if s.phase==States.SOLO:
		stop_ab(16)
		return
	if s.phase!=States.PLAY: return
	var peer:=link_ab.peer
	if port_ab(): street.shared.bind(self,s)
	waves.net.send(self,s,t)
	for i in 48:
		var b:PackedByteArray=bridge_ab.pull(ticket_ab,false)
		if b.size()<3: break
		if b[1]==0 and b[2]==181:
			if port_ab(): street.shared.read_frame(self,s,b[0],b.slice(2),t)
			continue
		if b[1]==0 and b[2]==180:
			waves.net.read(s,b[0],b.slice(2),t)
			continue
		if b[1]==0 and b.size()==23 and b[2]==35:
			if not radio_group and port_ab() and b[0]==peer: street.heist.read(s,peer,b.slice(2),t)
			continue
		if b[1]==0 and b.size()==15:
			if radio_group or b[0]==peer: link_ab.poses.read_cosmetic(s,b[0],b.slice(2),t)
			continue
		if radio_group:
			var id=int(b[0])
			if id==s.self_id or not s.allows(id,s.generation): continue
			if b[1]==1 and b.size()==16:
				var response=admission23.answer(id,b.slice(2))
				if response.size(): bridge_ab.command(ticket_ab,6,id,response)
				if s.generation==0 and admission23.world:
					s.generation=admission23.world
					party23.world=s.generation
				continue
			if not s.generation: continue
			if b[1]==0:
				if link_ab.poses.receive(s,id,b.slice(2),t):
					party23.last_seen[id]=t
					link_ab.seen=t
			elif b[1]==1:
				if party23.count<=6 and b.size()-2 in [Field26.SIZE,Field26.RACE_SIZE,Field26.EXHIBIT_SIZE] and zone==-1 and party23.mode!=Party23.Mode.LIVE:
					if field26.receive(party23,id,b.slice(2),journal.has("lock6")) and id==1: last_board26=t
				elif party23.count>=3 and b.size()==Tour24.SIZE+(6 if party23.count>6 else 2) and not field26.live:
					tour24.receive(party23,id,b.slice(2),journal.has("lock6"))
				elif party23.count==2 and b.size()==11 and b[2]==5: link_ab.receive(id,1,b.slice(2),t)
				else: party23.receive(id,b.slice(2),t)
			continue
		var reply:=link_ab.receive(b[0],b[1],b.slice(2),t)
		if reply.size(): cmd_ab(6,reply)
	if radio_group and not s.generation:
		if t-link_ab.seen>12000: stop_ab(16)
		return
	if radio_group and not group_tick23(t): return
	if zone==-1 and not spatial_active() and link_ab.ready and link_ab.partner_ready and party23.mode!=Party23.Mode.LIVE:
		embark_ab()
		radio_group=false
	if s.hidden.has(peer): link_ab.trip.release()
	var port:=port_ab()
	if port:
		street.shared.advance(self,s,dt,t)
		street.shared.broadcast(self,s,t)
		var trip=link_ab.trip
		if not radio_group:
			if s.hidden.has(peer): street.heist.cancel(city,t)
			var pulse35:PackedByteArray=street.heist.packet(s.generation,t,panel!="")
			if pulse35.size(): cmd_ab(5,pulse35)
		if trip.offered and not trip.rider and t>=trip.expires:
			trip.expired=true
			trip.release()
		if panel!="": trip.reset_stop()
		if remote_ab().is_empty(): trip.release()
		var tx:="MIC" if s.transmitting else "PTT" if s.armed else "MIC OFF"
		street.night.team_status=tx+"   /   "+("PORT    %d/%d"%[party23.count,SEATS52] if tour24.city else street.heist.hud(city) if city.pair35 else trip.hud(city,s.self_id==1,t))
	if link_ab.poses.allow(0 if radio_group else peer,t,0,link_ab.Packet.CITY_SIZE if port else link_ab.Packet.SIZE):
		link_ab.seq+=1
		var root_ab:=rig.position
		var bias_ab:=Vector3.ZERO
		if spatial_active():
			root_ab.y-=offset
			bias_ab.y=offset
		var pose_ab:=link_ab.Packet.encode(s.generation,link_ab.seq,t,s.zone,[root_ab,rig.basis*cam.position+bias_ab,rig.basis*hands[0].position+bias_ab,rig.basis*hands[1].position+bias_ab],[cam.global_basis,hands[0].global_basis,hands[1].global_basis],-1,link_ab.trip.state(city) if port else [])
		if pose_ab.size():
			# A paused partner cannot satisfy a stop or drive the other seat.
			if port and panel!="": pose_ab[link_ab.Packet.SIZE+3]&=1
			var look=link_ab.poses.cosmetic(s.generation,link_ab.seq,shop.saved,t)
			if radio_group:
				for id in s.members:
					if id!=s.self_id:
						# Distribute outgoing poses over three ticks in large groups.
						if party23.count>12 and id!=1 and (link_ab.seq+id)%3 and look.is_empty(): continue
						bridge_ab.command(ticket_ab,5,id,pose_ab)
						if look.size(): bridge_ab.command(ticket_ab,5,id,look)
			else:
				cmd_ab(5,pose_ab)
				if look.size(): cmd_ab(5,look)
	party_ab.guest=s.self_id
	party_ab.personal=s.personal
	party_ab.seat=peer if port and link_ab.trip.rider else 0
	party_ab.team=link_ab.poses.rows(s,t) if port or spatial_active() else link_ab.poses.station_rows(s,t)
	if radio_group and not port and not spatial_active() and party23.count>2:
		for row in party_ab.team:
			var seat=posmod(row[0]-s.self_id,party23.count)
			if party23.count>6:
				# Preserve a clear centre. Four staggered rows in the radio lobby.
				row[2][0]+=((seat-1)%8-3.5)*.94
				row[2][2]-=1.9+((seat-1)/8)*1.05
			else: row[2][0]+=(seat-party23.count*.5)*1.12
			row[2][2]-=.8
	if port:
		for row80 in party_ab.team:
			var remote80=waves.net.peers.get(row80[0],{})
			if remote80 and t-remote80.t<1250:
				row80[12]=remote80.vehicle
				if remote80.has("paint"): row80.append(remote80.paint)
	party_ab.remote_speakers=s.speaking
	actors_ab.visible=waves.v.land==null
	actors_ab.update(party_ab,s.zone,rig.position,dt,spatial_active())
	if actors_ab.visible:
		for id80 in actors_ab.actors:
			var a80=actors_ab.actors[id80]
			var q80=waves.net.peers.get(id80,{})
			actors_ab.flex80(a80,q80.get("curls",0),a80.root.global_position.distance_squared_to(cam.global_position) if q80 and not q80.land else INF)
	if spatial_active(): labels26()
	if radio_group and not port and not spatial_active(): station_tags23()
	for id in actors_ab.actors:
		if link_ab.poses.peers.has(id): link_ab.poses.orient(id,actors_ab.actors[id],dt,not port and not spatial_active())
	if not port and not spatial_active() and s.ledger.has("door0") and not is_instance_valid(lamp_ab):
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
			confirm_ab=xr and left_safe and not checkin.locked and sample_touch(input_hand(0)) and input_hand(0).get_float("grip")<.32
		if held_ab and confirm_ab and not s.transmitting and not cmd_ab(7): confirm_ab=false
		s.transmitting=bridge_ab.talking()
		if old_tx and not s.transmitting: confirm_ab=false
	if s.listening: output_ab(t)
	for id in speakers23.keys():
		var source=speakers23[id]
		if not is_instance_valid(source) or not source.is_visible_in_tree() or not actors_ab.actors.has(id) or s.levels.get(id,1.)<=0:
			clear_audio_ab(id)
			continue
		var gain:float=s.levels.get(id,1.)*.19 if s.speaking.has(id) else 0.
		source.volume_db=linear_to_db(maxf(.0001,lerpf(db_to_linear(source.volume_db),gain,1.-exp(-20.*dt))))
	last_rx_ab=not s.speaking.is_empty()
	if old_tx!=s.transmitting or old_rx!=last_rx_ab: redraw()

func redraw():
	if spatial_active():
		hud26()
		return
	if panel!="network" or party23.count<2 or zone!=-1 or not hud:
		super.redraw()
		return
	var actions=network_choices()
	if actions.is_empty(): return
	cursor=posmod(cursor,actions.size())
	var heading="STATION 59   /   %s     •     %d / %d"%[party23.caption(Lang.index==1).to_upper(),party23.count,SEATS52]
	var hint=hint_ab()
	var guide=party23.hint(Lang.index==1)
	if party23.mode==Party23.Mode.WON: guide=line("Sukces • rewanż lub zmiana misji","Success • rematch or change mission")
	if party23.mode==Party23.Mode.LOST: guide=line("Porażka • spróbuj ponownie","Failed • try again")
	if field26.menu_id>=0 and cursor>=field26.menu_id:
		heading="ARENA • %d / %d"%[field26.count(field26.votes),party23.count]
		guide=line("A • głos na tryb, gospodarz startuje","A • vote for mode, host starts") if cursor==field26.menu_id else line("Zmiana kasuje głosy","Changes reset votes")
		hint=["Radar","Foundry","Prism"][field26.layout]+"  •  "+line("Poziom ","Difficulty ")+str(field26.difficulty+1)
		if field26.kind==field26.RACE: hint=field26.Course.t(5)+"  %d/3"%(1+field26.layout)+"   S → ◆ → F"
		if field26.kind==field26.EXHIBIT: hint=lab29.t(6)
	if flash_time>0: hint=flash
	if journal.failed: hint=Copy22.t("again")
	hud.categories([],cursor)
	hud.show_text([heading,"‹  "+actions[cursor]+"  ›",guide,hint,
		("‹ ›   A   /   B" if xr else "← →   Enter   /   Esc")+"    •    "+label_ab(2)],false)

func end_session():
	close30()
	# Android may temporarily take focus for the permission or private ID
	# dialog. Never capture audio or broadcast poses while it owns focus.
	if ticket_ab>0 and bridge_ab and bridge_ab.has_method("modal_open") and bridge_ab.modal_open(ticket_ab):
		disconnect_voice_ab()
		modal23=true
		modal_timeout23=Time.get_ticks_msec()+30000
		room.access.suspended=true
		return
	if ticket_ab>0: stop_ab()
	super.end_session()

func _exit_tree():
	close30()
	if ticket_ab>0 and bridge_ab: bridge_ab.stop_session()

func map_crew()->Array:
	if not port_ab(): return []
	var crew_points:=[]
	for id in link_ab.poses.peers:
		var peer=link_ab.poses.peers[id]
		if not link_ab.session.hidden.has(id) and peer.until>=Time.get_ticks_msec(): crew_points.append(peer.at)
	return crew_points

func map_destination(p:Vector3)->Vector3:
	if port_ab() and city.pair35 and street.heist.step<3: return street.heist.target()
	if port_ab() and link_ab.trip.step in range(4) and link_ab.trip.relay:
		return link_ab.trip.ROUTE[link_ab.trip.step]
	return p

func spatial_active()->bool: return is_instance_valid(yard26)
func spatial_moving()->bool: return spatial_active() and (yard26.motion.drift.length()>.3 or absf(yard26.speed26)>.3)
func spatial_air()->bool: return spatial_active() and yard26.motion.height>.085
func spatial_step(dt,palms,tracked,move,axis,action,back):
	var f=field26
	if f.live and not f.result and not shift24.weak and not journal.data.get("no_tips28",false):
		var goal:=[28,f.kind,f.epoch,f.task,f.switches,f.marked,f.beacon]
		var tip:=coach.t(21)
		if f.kind in [f.SEEK,f.INFECTION]: tip=coach.team(25).split("\n")[int(bool(f.marked&f.bit(party23.me)))]
		elif f.needs_rescue(): tip=line("Czekaj na ratunek","Wait for rescue") if f.frozen(party23.me) else line("A przy oznaczonym graczu","A near marked player")
		elif f.kind==f.ROAM: tip=line("Zbadaj tunele i podesty","Explore tunnels and platforms")
		if f.kind==f.EXHIBIT: tip=lab29.t(3)
		if f.kind==f.RACE: tip=f.guidance(party23.me)
		coach.observe(dt,goal,INF,0,tip)
	elif coach.context: coach.reset()
	yard26.move26(self,dt,palms,tracked,move,axis,action,back)

func leave26():
	if not spatial_active(): return
	wrist.reset()
	last_field26=[field26.kind,field26.layout,field26.difficulty,yard26.peak_tier,refresh26]
	yard26.queue_free()
	if is_instance_valid(lamp_ab): lamp_ab.show()
	yard26=null
	for id in actors_ab.actors.keys(): actors_ab.drop(id)
	link_ab.poses.peers.clear()
	link_ab.poses.looks.clear()
	if is_instance_valid(world): world.show()
	rig.transform=home26
	release_hands()
	cursor=1
	display23=""
	down=true

func tick26(t:int):
	var g=party23
	var f=field26
	var s=link_ab.session
	if f.kind==f.EXHIBIT and not f.live: f.mine=lab29.current(journal)
	var dt:=clampf((t-time26)*.001,0.,.1)
	time26=t
	if f.inputs&8 and g.me==1: f.reset()
	if f.live and g.me!=1 and t-last_board26>3500:
		# Lost reliable host state. Leave the session instead of replaying input.
		stop_ab(16)
		return
	if f.live and not spatial_active():
		clear_stage24()
		home26=rig.transform
		world.hide()
		if is_instance_valid(lamp_ab): lamp_ab.hide()
		for id in actors_ab.actors.keys(): actors_ab.drop(id)
		link_ab.poses.peers.clear()
		link_ab.poses.looks.clear()
		var runtime=XRServer.find_interface("OpenXR") if xr else null
		if runtime and runtime.has_method("get_display_refresh_rate"):
			var rate:float=runtime.get_display_refresh_rate()
			refresh26=72 if rate>0 and rate<80 else 90
		yard26=Yard26.new()
		add_child(yard26)
		yard26.build26(island,f,g,actors_ab,s.hidden)
		local_time26=f.elapsed
		rig.transform=Transform3D(Basis.IDENTITY,yard26.foot+Vector3.UP*offset)
		release_hands()
		count26=0.
	if not f.live: leave26()
	if spatial_active():
		if not shift24.weak:
			f.crew_at.clear()
			f.crew_at[g.me]=yard26.previous
			for id in link_ab.poses.peers:
				var peer=link_ab.poses.peers[id]
				if peer.until>=t and absf(peer.at.x)<18. and absf(peer.at.z)<18. and absf(peer.at.y)<8.:
					f.crew_at[id]=peer.at+Vector3(peer.q[0],0,peer.q[2])
			f.step(g,dt,yard26)
			if f.result:
				count26+=dt
				if count26>7. and g.me==1: f.reset()
		if g.me!=1 and not shift24.weak:
			# Smooth the elevator and falling platform between reliable snapshots.
			local_time26=clampf(local_time26+dt,f.elapsed,f.elapsed+.16)
		yard26.sync26(dt,setting("quiet_effects"),local_time26 if g.me!=1 else f.elapsed)
	var board=f.packet(g,t)
	if board.size():
		for id in s.members:
			if id!=g.me and (id==1 or g.me==1): bridge_ab.command(ticket_ab,6,id,board)

func labels26():
	var f=field26
	for k in yard26.cars:
		var car=yard26.cars[k]
		car.visible=bool(f.driving&f.bit(k)) and f.crew_at.has(k) and not link_ab.session.hidden.has(k)
		if not car.visible: continue
		var p:Vector3=f.crew_at[k]
		var d:Vector3=p-car.position
		if d.length()>.02: car.rotation.y=atan2(-d.x,-d.z)
		car.position=p
		if k==party23.me:
			car.rotation.y=yard26.steer
			car.visible=false
	for id in actors_ab.actors:
		var actor=actors_ab.actors[id]
		var role=" ●" if f.marked&f.bit(id) else ""
		actor.tag.text="#%d"%id+role+[""," L"," R"," ↑↑"][f.signals.get(id,0)]
		actor.tag.modulate=Color("ff6162" if role!="" else "37eed1")

func hud26():
	var f=field26
	var me=party23.me
	var action=line("A • użyj","A • use")
	if f.kind==f.PORT: action=line("A • auto | lewy drążek • jedź","A • car | left stick • drive")
	var hint=""
	match f.kind:
		f.SEEK,f.INFECTION:
			hint=line("Łap","Tag") if f.marked&f.bit(me) else line("Uciekaj","Run")
			if f.kind==f.SEEK and f.elapsed<15.: hint+=" • %ds"%ceili(15.-f.elapsed)
			hint+="   %d/%d"%[f.count(f.marked),party23.count]
		f.LAVA: hint=line("Na podesty!","Climb!") if f.lava() else line("Znajdź podest","Find high ground")
		f.PORT: hint=line("Jedź do znacznika i wciśnij A","Drive to beacon and press A")+" %d/6"%f.task
		f.ROAM: hint=line("Zbadaj tunele i podesty","Explore tunnels and platforms")
		_:
			if f.needs_rescue():
				hint=line("Czekaj na ratunek","Wait for rescue") if f.frozen(me) else line("A przy oznaczonym graczu","A near marked player")
			elif f.switches&3!=3: hint=line("Dźwignie I i II","Levers I and II")
			elif f.kind==f.HUNT: hint=line("A blisko łowcy","A near hunter")+" %d/6"%f.task
			elif f.kind==f.ESCAPE and not f.switches&4: hint=line("Szuflada III na piętrze","Drawer III upstairs")
			elif not f.switches&8: hint=line("Dwie osoby • trzymaj A przy ×2","Pair up • hold A at ×2")+" %.1f/2"%f.hold
			else: hint=line("Wszyscy do bramy","All to the gate")
	if f.frozen(me) and not f.needs_rescue(): hint=line("Czekaj","Wait")+" • "+hint
	if f.result: hint=line("Cel osiągnięty","Goal reached") if f.result==1 else line("Koniec rundy","Round over")
	if f.kind==f.LAVA and not f.lava():
		hint+=" • %ds"%ceili((22.-f.difficulty-f.elapsed) if f.elapsed<12. else (10.-f.difficulty-fmod(f.elapsed-12.,18.)))
	if f.kind==f.SEEK and me!=f.first and f.marked&f.bit(me): hint=line("Złapany • obserwuj","Caught • spectate")
	if f.kind==f.LAVA and f.frozen(me): hint=line("Poza grą • obserwuj","Out • spectate")
	if f.result and f.kind in [f.SEEK,f.INFECTION]:
		hint=line("Wszyscy złapani","All caught") if f.result==1 else line("Uciekinierzy wygrali","Runners win")
	if not f.result and f.guidance(me)!="": hint=f.guidance(me)
	if f.kind in [f.RACE,f.EXHIBIT]:
		action=""
		hint=f.guidance(me)
		if f.kind==f.RACE and not f.result and f.elapsed>=3.:
			var d:Vector3=cam.global_basis.inverse()*(f.post(f.progress29(me))-yard26.previous)
			hint+="   "+(("→" if d.x>0 else "←") if absf(d.x)>absf(d.z) else ("↑" if d.z<0 else "↓"))+"  %.1f m"%d.length()
	if shift24.weak: hint=line("Czekam na sieć","Reconnecting")
	var tx="MIC" if link_ab.session.transmitting else "PTT" if link_ab.session.armed else "MIC OFF"
	hud.categories([],0)
	hud.show_text([f.name_for(Lang.index==1)+" • %ds   "%int(f.elapsed)+tx,"",coach.message,hint,action+line("   B • powrót grupy","   B • return group")],false)

# Save traffic never owns a multiplayer ticket. Give up the plugin immediately
# on navigation, loss of focus or a multiplayer login; queued changes are durable.
var transfer30:=-1
var deadline30:=0

func close30(retry:=true):
	if transfer30<=0: return
	bridge_ab.stop_session()
	transfer30=-1
	if retry: vault30.abort()
	if panel=="saves30": go(panel)

func cloud_tick30(now:int):
	var v=vault30
	if not v.enabled or not v.available or ticket_ab>0 or not login_ab() or room.active or blocked or (xr and not xr_focused) or zone!=-1 or panel not in ["","top","section","saves30"]:
		close30()
		return
	if transfer30<0:
		if now<v.next or v.confirm!="" or v.status in ["blocked","account"]: return
		if not v.conflict.is_empty() and v.choice=="" and v.next!=0: return
		if v.status=="ok" and v.next!=0 and v.seen==journal.revision: return
		sequence_ab+=1
		if not bridge_ab.cloud_begin(sequence_ab):
			v.abort()
			if panel=="saves30": redraw()
			return
		v.busy=true
		transfer30=sequence_ab
		deadline30=now+45000
		if panel=="saves30": go(panel)
		return
	if now>=deadline30:
		close30()
		return
	var event:String=bridge_ab.step(transfer30)
	match event:
		"","entitlement","proof","invalid_user": return
		"login","created":
			if not v.start(journal,bridge_ab.cloud_tag(transfer30)):
				close30(false)
			elif not bridge_ab.cloud_transfer(transfer30,PackedByteArray()): close30()
		"read30","empty30":
			var raw:PackedByteArray=bridge_ab.cloud_result(transfer30) if event=="read30" else PackedByteArray()
			var action=v.received(journal,raw.get_string_from_utf8(),event=="empty30")
			if action=="write":
				if not bridge_ab.cloud_transfer(transfer30,v.pack(v.pending).to_utf8_buffer()): close30()
			else:
				close30(false)
				if action=="reload": reload30()
		"wrote30":
			if not bridge_ab.cloud_transfer(transfer30,PackedByteArray()): close30()
		_: close30()
