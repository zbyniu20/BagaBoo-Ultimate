extends RefCounted

# A separate instance per boarding. Actor IDs are input sources only.
const TICKET=Vector3(0,0,9)
const LEVER=Vector3(-3,0,5)
const LAMP=Vector3(3,0,5)
const RIDER=Vector3(-4,0,-6)
const GATE=Vector3(0,0,-15)
const ENDS=["Empty carriage|Pusty wagon","Mira is home|Mira wróciła","A seat for two|Dwa miejsca"]
var phase=0
var rail=0
var rescued=false
var ending=-1
var danger=Vector3(0,0,-12)
var lure=Vector3.ZERO
var seconds=0.
var cooldown=0.
var lost=0
var grace=0.
var waiting=0.
var down={}
var charge={}
var ghost
var switch_arm
var lamp
var paper
var passenger
var glint
var clock
var pad
var sweep
var shadow
var last=-1
var target=Vector3.ZERO
var alt=false
var seen=false
var start_ticket=0
var sound_at=0.
var attempts=0
var grab_origin=[null,null]
var board

func setup(a,v):
	var l=v.land
	var art=a.island
	var original=v.id
	v.id=2
	var model=preload("res://scripts/echo96.gd").new()
	model.setup(a,v)
	v.id=original
	model.relic.hide()
	ghost=model.watcher
	clock=model.warning
	l.target.hide()
	v.delay=0.
	v.pos=Vector3(0,0,12)
	a.rig.position=v.pos+Vector3.UP*a.offset
	alt=a.journal.has("train105_1")
	start_ticket=randi_range(1,2147483646)
	paper=art.shape(l,TICKET+Vector3.UP*1.24,Vector3(.72,.37,.036),"ffd489")
	for x in [-.24,.24]:
		art.shape(paper,Vector3(x/.72,0,.65),Vector3(.04,.94,.18),"784033")
	var stamp=Label3D.new()
	paper.add_child(stamp)
	stamp.position.z=.7
	stamp.scale=Vector3(1.,1.9,1.)
	stamp.font_size=56
	stamp.text="59  /  00:00"
	stamp.pixel_size=.0024
	stamp.modulate=Color("281323")
	stamp.outline_size=0
	# One instance group per moving part. The front and rear lenses share
	# a cutout so both approach directions show the position of the lamp.
	for p in [LEVER,LAMP]:
		l.part(p+Vector3.UP*.43,Vector3(.58,.86,.54),"283952")
		l.part(p+Vector3.UP*.89,Vector3(.69,.09,.63),"fdba6b")
		for height in [.16,.72]:
			l.part(p+Vector3.UP*height,Vector3(.61,.052,.57),"70849e")
	l.bake(l)
	switch_arm=Node3D.new()
	l.add_child(switch_arm)
	switch_arm.position=LEVER+Vector3.UP*.94
	l.part(Vector3.UP*.29,Vector3(.07,.58,.07),"89a7cb")
	l.part(Vector3.UP*.58,Vector3(.42,.12,.12),"ef7057")
	l.bake(switch_arm)
	lamp=Node3D.new()
	l.add_child(lamp)
	lamp.position=LAMP+Vector3.UP*1.26
	l.part(Vector3.ZERO,Vector3(.44,.55,.42),"12223a")
	l.part(Vector3.ZERO,Vector3(.35,.38,.48),"90ffcc")
	l.part(Vector3.UP*.31,Vector3(.52,.08,.54),"e9af55")
	l.part(Vector3.UP*.41,Vector3(.1,.16,.12),"ffd584")
	for sign_x in [-1,1]:
		l.part(Vector3(.226*sign_x,0,0),Vector3(.028,.22,.21),"90ffcc")
	l.bake(lamp)
	glint=art.shape(l,Vector3.ZERO,Vector3(.34,.36,.34),"78ffd7","gem")
	passenger=Node3D.new()
	l.add_child(passenger)
	passenger.position=RIDER
	l.part(Vector3.UP*.81,Vector3(.75,1.52,.68),"335273",1)
	l.part(Vector3.UP*1.65,Vector3(.48,.57,.45),"d89a75",3)
	l.part(Vector3.UP*1.38,Vector3(.68,.2,.6),"fb6958",2)
	l.part(Vector3.UP*1.855,Vector3(.55,.20,.51),"363654",3)
	l.part(Vector3(.12,1.14,.16),Vector3(.12,.48,.12),"fb6958",2)
	for side in [-1,1]:
		l.part(Vector3(side*.096,1.66,.196),Vector3(.047,.079,.04),"101728",3)
		l.part(Vector3(side*.24,1.12,0),Vector3(.147,.5,.152),"335273",2,0,side*.31)
		l.part(Vector3(side*.33,.87,0),Vector3(.165,.18,.17),"f7cc85",3)
	l.bake(passenger)
	sweep=art.shape(l,Vector3.ZERO,Vector3(3.2,.015,.48),"d09a67")
	shadow=art.shape(l,Vector3.ZERO,Vector3(1.,.026,3.8),"0b1021","pole")
	pad=art.shape(l,Vector3.ZERO,Vector3(1.6,.035,1.6),"67dbda","pole")
	v.desc="MIRA  •  ?   ↑"
	for i in 2:
		var nameplate=Label3D.new()
		if not i: board=nameplate
		l.add_child(nameplate)
		nameplate.position=[TICKET,GATE][i]+Vector3.UP*2.35
		nameplate.font_size=64
		nameplate.pixel_size=.005
		nameplate.outline_size=14
		nameplate.text=["59   /   M _ R A","00 : 00   /   59"][i]

# Position, switch, passenger and decoy survive a coordinator handover.
func encode(b):
	b.resize(88)
	b[64]=phase
	b[65]=rail
	b[66]=int(rescued)
	b[67]=ending+1
	for i in 2:
		b.encode_s16(68+i*2,roundi(danger[i*2]*100))
		b.encode_s16(72+i*2,roundi(lure[i*2]*100))
	b.encode_u16(76,roundi(seconds*100))
	b.encode_u16(78,roundi(cooldown*100))
	b.encode_u32(80,start_ticket)
	b[84]=int(alt)
	b[85]=mini(255,lost)
	b.encode_u16(86,roundi(grace*100))

static func valid_frame(b):
	if b.size()!=88 or b[64]>4 or b[65]>2 or b[66]>1 or b[67]>3 or b[84]>1: return false
	if (b[64]==4)!=(b[67]>0) or (b[64]>=2)!=(b[65]>0): return false
	for i in [68,70,72,74]:
		if absi(b.decode_s16(i))>1800: return false
	return b.decode_u16(76)<=500 and b.decode_u16(78)<=1000 and b.decode_u16(86)<=300 and b.decode_u32(80)>0

func receive(b):
	if not valid_frame(b): return
	phase=b[64]
	rail=b[65]
	rescued=bool(b[66])
	ending=b[67]-1
	danger=Vector3(b.decode_s16(68),0,b.decode_s16(70))*.01
	lure=Vector3(b.decode_s16(72),0,b.decode_s16(74))*.01
	seconds=b.decode_u16(76)*.01
	cooldown=b.decode_u16(78)*.01
	start_ticket=b.decode_u32(80)
	alt=bool(b[84])
	lost=b[85]
	grace=b.decode_u16(86)*.01

func input_for(who,at,p,dt):
	var hit=p&~down.get(who,0)
	down[who]=p
	var old=phase
	if phase==0 and at.distance_to(TICKET)<1.55 and hit: phase=1
	elif phase==1 and at.distance_to(LEVER)<1.55 and hit:
		rail=1 if hit&1 or (hit&4 and at.x<LEVER.x) else 2
		phase=2
		grace=2.
	elif phase==2 and at.distance_to(LAMP)<1.55 and hit:
		if hit&rail or hit&4: phase=3
		else: attempts+=1
	elif phase==3 and at.distance_to(RIDER)<1.55 and hit:
		rescued=true
	elif phase==3 and at.distance_to(GATE)<1.55 and hit:
		ending=0 if not rescued else rail
		phase=4
	elif phase in [2,3] and cooldown<=0:
		# A held away from objectives targets the opposite rail.
		if p==4 or p==3:
			charge[who]=charge.get(who,0.)+dt
		elif p==0:
			if charge.get(who,0.)>=.55:
				lure=Vector3(-5 if at.x>=0 else 5,0,at.z)
				seconds=5.
				cooldown=10.
				charge.clear()
			charge.erase(who)
	if old!=phase:
		attempts=0
		waiting=0.
		charge.clear()
	elif hit and not rescued and phase!=2: attempts+=1

func advance(team,dt):
	if phase==4: return
	waiting+=dt
	seconds=maxf(0.,seconds-dt)
	cooldown=maxf(0.,cooldown-dt)
	grace=maxf(0.,grace-dt)
	for who in down.keys():
		if not team.has(who):
			down.erase(who)
			charge.erase(who)
	for who in team:
		var row=team[who]
		input_for(who,row[0],row[1],dt)
		if phase==4: return
	if phase<2 or grace>0: return
	var aim=LEVER if phase==2 else GATE
	var closest=INF
	for row in team.values():
		var dist=danger.distance_to(row[0])
		if dist<closest and phase==3:
			closest=dist
			aim=row[0]
	if seconds>0: aim=lure
	danger=danger.move_toward(aim,dt*(3.6 if seconds>0 else maxf(1.12,2.1-mini(lost,4)*.24)))
	if seconds<=0 and closest<1.05:
		lost+=1
		danger=LEVER
		grace=3.
		phase=2
		waiting=0.

func guide(a,v):
	var verb=""
	match phase:
		0:
			target=TICKET
			verb="A • Ticket|A • Bilet"
		1:
			target=LEVER
			verb="L tunnel / R bridge|L tunel / R most"
		2:
			target=LAMP
			verb=("L • Lamp|L • Lampa" if rail==1 else "R • Lamp|R • Lampa")
		3:
			target=RIDER if not rescued and v.pos.z>-8 else GATE
			verb="A • Rescue Mira or pass|A • Ratuj Mirę lub omiń" if target==RIDER else "A • Board|A • Wsiądź"
	verb=a.waves.localize(verb)
	if a.xr and phase in [1,2]: verb+=(" ↓ / A" if phase==1 else " ↔ / A")
	if not a.xr: verb=a.waves.Cues.keys(verb)
	if phase==3 and v.pos.z>-.4:
		target=Vector3(-3 if rail==1 else 3,0,-2.5)
		verb="Cross the points|Przejdź przez zwrotnicę"
	var d=a.cam.global_basis.inverse()*(target-v.pos)
	var arrow=("→" if d.x>0 else "←") if absf(d.x)>absf(d.z) else ("↑" if d.z<0 else "↓")
	v.goal=target
	pad.position=target+Vector3.UP*.095
	var label=a.waves.localize(verb)+"   "+arrow+" %.1f m"%d.length()
	if waiting>6 and d.length()>1.55: label+="   "+arrow.repeat(3)
	if (waiting>12 or attempts>=3) and d.length()<1.55: label+="   ◇ → ◆ → ◇"
	if phase==3 and v.pos.z>-.4:
		label+=("  ←" if rail==1 else "  →")
	if phase>=2:
		label+="\n"+("♪ %.1f"%seconds if seconds>0 else ("! %.1f m"%danger.distance_to(v.pos)))
		if cooldown==0: label+=("  A " if a.xr else "  SPACE ")+"0.6s → ♪"
	v.desc=label

# When both hands are available, pull down / turn sideways. The A shortcut
# is intentionally identical for seated and single-hand players.
func gesture(phase_now,p,h,valid):
	var result=p&4
	for i in 2:
		var bit=1<<i
		if not valid[i] or not h[i].is_finite() or not (p&bit) or phase_now not in [1,2]:
			grab_origin[i]=null
			if valid[i] and phase_now not in [1,2]: result|=p&bit
			continue
		if grab_origin[i]==null: grab_origin[i]=h[i]
		var stroke=h[i]-grab_origin[i]
		if stroke.length()>.65:
			grab_origin[i]=null
			continue
		if (-stroke.y if phase_now==1 else absf(stroke.x))>=.11: result|=bit
	return result

const JOBS=["Dispatch|Rozkład","Points|Zwrotnica","Mira|Mira","Decoy|Wabik","Gate|Brama"]
static func duties(ids,who,round_id):
	var slot=ids.find(who)
	var jobs=[]
	if slot<0: return jobs
	for i in 5:
		if (i+round_id)%ids.size()==slot: jobs.append(i)
	return jobs

func crew_guide(a,v,net):
	var ids=[net.me]
	var request=false
	for who in net.peers:
		var q=net.peers[who]
		if q.active and net.same(v,q):
			ids.append(who)
			request=request or q.get("ping",false)
	if ids.size()<2: return
	ids.sort()
	var jobs=duties(ids,net.me,start_ticket%ids.size())
	var detail=["  %d/4"%(phase+1),"  "+["?","←","→"][rail],"  ✓" if rescued else "  %.0fm"%v.pos.distance_to(RIDER),"  %.0fs"%cooldown,"  %.0fm"%v.pos.distance_to(GATE)]
	var words=[]
	for i in jobs: words.append(a.waves.localize(JOBS[i])+detail[i])
	board.text=("!   " if request else "")+"   •   ".join(words)
	if request: v.desc+="   !"

func tick(a,v,dt,axis,p,net):
	if not v.active: return
	var delta=Basis(Vector3.UP,v.yaw+a.cam.rotation.y)*Vector3(axis.x,0,-axis.y).limit_length()*dt*(2.8 if a.setting("slow_walk") else 4.4)
	var pos=v.pos+delta
	pos.x=clampf(pos.x,-5.7,5.7)
	pos.z=clampf(pos.z,-17.,17.)
	# Crossing the points requires the selected side. Mira opens the inner track on a later trip.
	if phase<3 and v.pos.z>=-.4: pos.z=maxf(-.4,pos.z)
	if phase==3 and absf(pos.z+1.)<.6 and pos.x*(1 if rail==2 else -1)<(0. if alt else 1.5):
		pos.z=v.pos.z
	v.pos=pos
	a.rig.transform=Transform3D(Basis(Vector3.UP,v.yaw),pos+Vector3.UP*a.offset)
	lamp.visible=pos.distance_to(LAMP)>.42
	switch_arm.visible=pos.distance_to(LEVER)>.42
	var online=net!=null and net.online
	if online:
		if net.me!=net.host:
			var host=net.peers.get(net.host)
			if not host or not net.same(v,host) or not host.get("train"):
				v.desc="Wait for host|Czekaj na gospodarza"
				return
			var b=host.train
			if b[64]<4: seen=true
			if b[64]==4 and (not seen or start_ticket!=b.decode_u32(80)):
				v.desc="Next train|Następny pociąg"
				return
			receive(b)
		else:
			var team={net.me:[pos,p]}
			for who in net.peers:
				var peer=net.peers[who]
				if net.same(v,peer) and peer.active:
					team[who]=[peer.pos,peer.press]
			advance(team,dt)
	else: advance({1:[pos,p]},dt)
	if last!=phase:
		if not a.setting("low_sound"): a.sound.fx(1 if phase==2 else 0,pos)
		last=phase
	ghost.position=danger
	ghost.rotation.y=atan2(pos.x-danger.x,pos.z-danger.z)
	clock.text="♪" if seconds>0 else ("!" if phase>=2 else "◇")
	switch_arm.rotation.z=[0.,.66,-.66][rail]
	lamp.rotation.y=PI+(.74 if rail==1 else -.74) if phase>=3 else PI
	glint.visible=seconds>0
	glint.position=lure+Vector3.UP
	board.text="59   /   M _ R A" if phase==0 else "59   /   MIRA"
	paper.visible=phase==0
	passenger.visible=not rescued
	shadow.position=danger+Vector3(0,.098,1.3)
	sweep.position=Vector3(3.1,.084,0 if v.land.quiet else sin(v.time*.72)*12.)
	if not v.land.quiet:
		paper.rotation.y=.35*sin(v.time*2.)
		if phase>=2 and v.time>sound_at:
			sound_at=v.time+clampf(danger.distance_to(pos)*.16,.5,2.4)
			if not a.setting("low_sound"): a.sound.fx(5,danger+Vector3.UP)
	if phase!=4:
		guide(a,v)
		if online: crew_guide(a,v,net)
		return
	pad.hide()
	var j=a.journal
	var key="train105_"+str(ending)
	var before=j.snapshot()
	if not j.has(key): j.data.xp=int(j.data.get("xp",0))+65  # A new mark contributes the other 10 XP.
	j.data.marks[key]=true
	j.data["last_train"]=ending
	if not j.commit(before):
		v.active=false
		v.desc="Save failed|Błąd zapisu"
		return
	v.desc=ENDS[ending]
	v.active=false
