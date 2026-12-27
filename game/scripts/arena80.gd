extends RefCounted
const C=preload("res://scripts/charts80.gd")
const TASK=["Tag gold • A|Złap złoty punkt • A","Take turns • A|Na zmianę • A","Pull • both grips|Ciągnij • oba chwyty","Meet in pairs|Stańcie w parze","Guard the lantern|Pilnuj lampy","Follow the wisp • A|Ścigaj ognik • A","Steal • left grip|Kradnij • lewy chwyt","Stay still|Stój","Link hands|Połącz dłonie","Charge • right grip|Ładuj • prawy chwyt","Score before 30s|Zdobądź przed 30 s","Only even seconds|Tylko parzyste sekundy","Hands up|Ręce w górę","Keep moving|Biegnij","Hunt the leader|Ścigaj lidera","Defend in pairs|Brońcie w parze","Alternate grips|Zmieniaj chwyty","A on every beat|A do rytmu","Chase the spiral|Ścigaj spiralę","Wait behind the mark|Czekaj za celem","Reach next stop|Dotrzyj na przystanek","Cash in at the centre|Wróć na środek","Last 20s • double|Ostatnie 20 s ×2","Steal points • A|Kradnij punkty • A","First to five|Kto pierwszy do pięciu"]
var style=0
var form=0
var role=0
var players={}
var actors={}
var outcome=0
var seconds=90.
var clock=0.
var lead=0
var last=0
var token=0
var turn=0
var mode=0
var breaks=0
var joining=4.
var random_seed=0
var selected=false
var local_id=1
var target=Vector3.ZERO
var champion=0
var pulse=0.
var ending=false
var solo=true
var can_show=false
var chosen_map=-1
var boost=0.
var enhanced=false
var sprint=0.
var echo=0.
const POWER=["Reach|Zasięg","Flare dash|Zryw","Break grip|Mocny chwyt","Wind sprint|Bieg z wiatrem","Crush walls|Burzenie","Long throw|Daleki rzut","Double tag|Podwójny cios","Slow rescue|Blokada ratunku","Track nearby|Tropienie","Night rush|Nocny sprint"]
func person(i,p,bot=false):
	return {"id":i,"look":0,"code":0,"bot":bot,"pos":p,"hands":[p+Vector3(-.25,1.3,0),p+Vector3(.25,1.3,0)],"p":0,"tap":false,"mask":0,"score":0,"cool":0.,"safe":0.,"rescue":0.,"ttl":0.,"revived":false,"claw":0,"grasp":0,"dist":0.,"carry":0.,"part":0,"rush":Vector3.ZERO,"beast":false,"last":p,"motion":false,"curl":0}
func down(r): return r.mask>=3
func init_round(v,net):
	local_id=net.me
	mode=v.kind
	if not players.has(local_id): players[local_id]=person(local_id,v.pos)
	if net.me!=net.host: return
	var n=0
	for i in net.peers:
		if net.same(v,net.peers[i]): n+=1
	solo=n==0
	if solo:
		for i in range(41,45): players[i]=person(i,Vector3((i-42.5)*5,0,-7.+i%2*4),true)
	var ids=players.keys()
	ids.sort()
	if mode==9:
		random_seed=randi()%ids.size()
		if role==1: random_seed=ids.find(net.me)
		if role==2 and ids.size()>1 and ids[random_seed]==net.me: random_seed=(random_seed+1)%ids.size()
		players[ids[random_seed]].beast=true
		if style==3 and ids.size()>=4: players[ids[(random_seed+1)%ids.size()]].beast=true
	selected=true
func drop_player(r):
	r.grasp=0
	r.claw=0
	r.carry=0.
	r.part=0
func strike(victim,part):
	if down(victim) or victim.safe>0: return
	if victim.mask&part: part=3
	victim.mask|=part
	victim.safe=3.
	if style==1:
		victim.mask=0
		victim.beast=true
		drop_player(victim)
	elif down(victim):
		victim.ttl=0. if victim.revived or style==2 else 30.
		drop_player(victim)
func capture(r,dt):
	if r.grasp:
		if not players.has(r.grasp) or players[r.grasp].beast or down(players[r.grasp]):
			drop_player(r)
			return
		var victim=players[r.grasp]
		r.carry+=dt
		var side=r.claw-1
		var other=1-side
		var now=r.hands[side].distance_to(r.hands[other])
		if not r.p&(1<<side) or r.carry>(6. if form==2 else 4.):
			victim.rush=(victim.pos-r.pos).normalized()*(10. if form==5 else 6.)
			victim.safe=.85
			drop_player(r)
		elif r.p&(1<<other):
			if r.part==0:
				var h=r.hands[other]-r.hands[side]
				r.part=4 if h.y>.08 else (1 if h.x<0 else 2)
				r.dist=now
			elif now-r.dist>.22 or r.tap or r.bot:
				strike(victim,r.part)
				r.score+=1
				drop_player(r)
		else: r.part=0
		return
	for i in players:
		var q=players[i]
		if q.beast or down(q) or q.safe>0 or r.pos.distance_to(q.pos)>(3. if form==0 else 2.1): continue
		if r.tap:
			strike(q,[1,2,1,2,3,4][randi()%6])
			r.score+=1
			if form==6 and r.cool<=0:
				for other in players.values():
					if other.id!=q.id and not other.beast and other.pos.distance_to(q.pos)<2.35:
						strike(other,1)
						r.cool=6.
						break
			return
		for hand in 2:
			if r.p&(1<<hand) and r.hands[hand].distance_to(q.pos+Vector3.UP*1.35)<(2.11 if form==0 else 1.55):
				r.grasp=i
				r.claw=hand+1
				return
func rescue(r,dt):
	if r.ttl<=0: return
	r.ttl-=dt
	var near=false
	for q in players.values():
		var d=q.pos.distance_to(r.pos)
		if q.beast and d<(5.3 if form==7 else 3.2): return
		if q!=r and not down(q) and not q.beast and d<1.5: near=true
	r.rescue=r.rescue+dt if near else 0.
	if r.rescue>=3:
		r.revived=true
		r.safe=3.
		r.mask=0
		r.ttl=0.
func goal(v):
	var r=11.
	var ang=turn*2.7+v.id
	match v.id:
		2,3,7,8,15: r=0.
		4,12,17,19: r=6.
		5: ang=clock*.34
		14:
			if players.has(lead): return players[lead].pos
		18: ang=clock*.48; r=5+4*sin(clock*.47)
		20: ang=PI*.5*floor(clock/8.)
		21: r=12. if turn%2==0 else 0.
	return Vector3(sin(ang),0,cos(ang))*r
func match_points(v,r,dt):
	if r.cool>0 or r.pos.distance_to(target)>2.6: return
	var buddy=false
	for q in players.values():
		if q.id!=r.id and q.pos.distance_to(r.pos)<2.1: buddy=true
	var win=r.tap
	var amount=1
	match v.id:
		1: win=r.tap and last!=r.id
		2: win=r.p&3==3
		3: win=buddy
		4: win=true
		5: win=r.tap
		6,9: win=r.p&(1 if v.id==6 else 2)!=0
		7: win=not r.motion
		8: win=buddy and r.p&3!=0
		10: amount=3 if clock<30 else 1
		11: win=r.tap and int(clock)%2==0
		12: win=r.p&3==3 or minf(r.hands[0].y,r.hands[1].y)>1.65
		13: win=r.motion
		14: win=r.tap and r.id!=lead
		15: win=buddy and r.tap
		16: win=r.p&(1<<(r.score%2))!=0
		17: win=r.tap and fmod(clock,1.)<.44
		18,20: win=true
		19: win=r.pos.z>target.z
		21: amount=3 if turn%2 else 1
		22: amount=2 if seconds<20 else 1
		23:
			if win and players.has(lead) and lead!=r.id: players[lead].score=maxi(0,players[lead].score-1)
	if win:
		r.score+=amount
		last=r.id
		r.cool=1.6 if v.id in [2,3,4,7,8,15,19] else .72
		turn+=1
		if v.id==1: token+=1
		if v.id==24 and r.score>=5: seconds=0
# Pad positions match the painted lanes on every venue.
func zone81(v,p):
	var pad=1 if p.distance_squared_to(Vector3(0,0,7))<2.25 else (-1 if p.distance_squared_to(Vector3(0,0,-7))<2.25 else 0)
	return pad
func pace81(v,p):
	var pad=zone81(v,p)
	if not pad: return 1.
	return [1.32,1.15,1.24,1.36][v.land.arena%4] if pad>0 else [.72,.56,.63,.77][v.land.arena%4]
func update_bot(v,r,dt):
	var to=target-r.pos
	if mode==9:
		var best=5000.
		for q in players.values():
			if q.beast==r.beast or down(q): continue
			var d=q.pos.distance_squared_to(r.pos)
			if d<best:
				best=d
				to=(q.pos-r.pos)*(1 if r.beast else -1)
		if not r.beast and (best>90 or r.pos.length()>17): to=Vector3(sin(clock+r.id),0,cos(clock+r.id))*10-r.pos
	var s=to.normalized()*dt*pace81(v,r.pos)*(3.46 if r.beast else 2.06)
	if to.length()>.84:
		for k in [0.,1.07,-1.07,2.1]:
			var next=r.pos+s.rotated(Vector3.UP,k)
			if v.land.clear_at(next): r.pos=next; break
	r.p=3
	r.tap=fmod(clock+r.id*.7,1.4)<dt
	for j in 2: r.hands[j]=r.pos+Vector3(.23*(2*j-1),1.3,0)
func update_rules(v,dt):
	clock+=dt
	seconds-=dt
	target=goal(v)
	var survivors=0
	var attackers=0
	var max_points=-1
	for r in players.values():
		r.safe=maxf(0.,r.safe-dt)
		r.cool=maxf(0.,r.cool-dt)
		if r.bot: update_bot(v,r,dt)
		r.motion=r.last.distance_squared_to(r.pos)>.000001
		r.last=r.pos
		if mode==8:
			match_points(v,r,dt)
			if r.score>max_points: lead=r.id; max_points=r.score
		elif r.beast:
			attackers+=1
			capture(r,dt)
			if r.tap:
				for i in v.land.obstacles.size():
					if r.pos.distance_to(v.land.obstacles[i])<(4.6 if form==4 else 2.66) and not breaks&(1<<i):
						breaks|=1<<i
						break
		elif down(r): rescue(r,dt)
		else: survivors+=1
	if mode==9:
		if survivors==0: outcome=1
		elif attackers==0 or seconds<=0: outcome=2
	elif seconds<=0 or (v.id==1 and token>=12):
		champion=lead
		outcome=3
func result(me):
	if outcome==1: return me.beast
	if outcome==2: return not me.beast and not down(me)
	return champion==me.id or (mode==8 and token>=12)
func handover84(v,net):
	if not selected or outcome: return
	joining=0.
	apply_peers(v,net)
	var has_monster=false
	for r in players.values():
		if r.grasp and not players.has(r.grasp): drop_player(r)
		has_monster=has_monster or r.beast
	if v.kind==9 and not has_monster and players.size()>1 and players.has(net.me):
		var player=players[net.me]
		player.mask=0
		player.beast=true
		player.safe=1.
func apply_peers(v,net):
	for id in players.keys():
		if id!=net.me and not players[id].bot and (not net.peers.has(id) or not net.same(v,net.peers[id])): players.erase(id)
	for i in net.peers:
		var q=net.peers[i]
		if not net.same(v,q): continue
		if not players.has(i):
			if selected and net.me==net.host: continue
			players[i]=person(i,q.pos)
		var r=players[i]
		r.pos=q.pos
		r.hands=q.hands
		r.p=q.press
		r.tap=q.trigger
		r.curl=q.curls
		if not r.get("lab_locked",false):
			r.code=q.get("lab",0)
			r.lab_locked=selected
		r.look=q.get("look",0)
		q.trigger=false
func write_board(b):
	if not selected: return
	b.resize(64+players.size()*8)
	b[48]=outcome
	b[49]=champion
	b[50]=clampi(int(seconds),0,255)
	b[51]=turn%256
	b.encode_u32(52,breaks)
	b[56]=mini(255,token)
	b[57]=lead
	var x=64
	for r in players.values():
		b[x]=r.id
		b[x+1]=r.mask
		b[x+2]=int(r.beast)
		b[x+3]=r.grasp
		b[x+4]=r.claw
		b[x+5]=mini(255,r.score)
		b[x+6]=clampi(ceili(r.ttl),0,30)
		b[x+7]=int(r.revived)
		x+=8
static func read_board(b):
	if (b.size()-64)%8 or b.size()>304 or b[48]>3: return null
	var states={}
	for i in range(64,b.size(),8):
		if b[i]==0 or states.has(b[i]) or b[i+1]>7 or b[i+2]>1 or b[i+4]>2 or (b[i+3] and not b[i+4]): return null
		states[b[i]]=b.slice(i,i+8)
	return {"states":states,"outcome":b[48],"champion":b[49],"seconds":b[50],"turn":b[51],"breaks":b.decode_u32(52),"token":b[56],"lead":b[57]}
func apply_board(board):
	outcome=board.outcome
	champion=board.champion
	seconds=board.seconds
	turn=board.turn
	breaks=board.breaks
	lead=board.lead
	token=board.token
	for i in board.states:
		if not players.has(i): continue
		var r=players[i]
		var row=board.states[i]
		r.mask=row[1];r.beast=row[2]==1;r.grasp=row[3];r.claw=row[4];r.score=row[5];r.ttl=row[6]
		r.revived=bool(row[7])
var mantle=preload("res://scripts/mantle85.gd").new()
var lab=0
var last_mask85=-1
func show_actors(a,v,me,dt=.016):
	if can_show and last_mask85>=0 and me.mask&~last_mask85 and not a.setting("quiet_effects"):
		a.sound.ring(0,a.rig.position)
		for hand in 2:
			if a.xr and me.mask&~last_mask85&(1<<hand):
				var controller=a.input_hand(hand)
				if controller and controller.has_method("trigger_haptic_pulse") and controller.get_has_tracking_data():
					controller.trigger_haptic_pulse("haptic",0.,.29,.09,0.)
	last_mask85=me.mask
	mantle.animate(dt,can_show)
	for i in actors.keys():
		if not players.has(i) or actors[i].beast!=players[i].beast or actors[i].code!=players[i].code:
			actors[i].root.free()
			actors.erase(i)
	var held={}
	for q in players.values():
		if q.grasp and q.claw in [1,2]: held[q.grasp]=q
	for i in players:
		var r=players[i]
		if i==local_id:
			for j in 2:
				var present=not can_show or not me.mask&(1<<j)
				a.hands[j].visible=a.xr and present
				if not present and a.crew.local_body:
					a.crew.local_body.arms[j].hide()
					a.crew.local_body.elbows[j].hide()
			continue
		if not actors.has(i): actors[i]=mantle.build(a,v.land,r,form)
		mantle.draw(a,v,r,actors[i],held.get(i),can_show,dt)
# Spectating never changes the runner's authoritative position. Release A
# to stop immediately, even if a different player takes the lead.
func spectate(a,v,dt,follow:bool):
	if not follow: return
	for q in players.values():
		if down(q) or q.beast: continue
		var spot=q.pos+Basis(Vector3.UP,v.yaw)*Vector3(0,0,2.7)
		var base=a.rig.position-Vector3.UP*a.offset
		var next=base.move_toward(spot,2.8*minf(dt,.05))
		if v.land.clear_at(next): a.rig.position=next+Vector3.UP*a.offset
		return

func tick(a,v,dt,axis,p,hit,h,net):
	local_id=net.me
	mode=v.kind
	if not players.has(local_id): players[local_id]=person(local_id,v.pos)
	var me=players[local_id]
	me.pos=v.pos
	me.code=lab
	me.p=p&~(me.mask&3)
	me.tap=hit&4!=0
	me.hands=h
	me.curl=net.curls
	if net.me==net.host:
		apply_peers(v,net)
		if joining>0:
			joining-=dt
			v.desc="READY   %d  •  %d"%[ceili(joining),players.size()]
			if joining>0: return
			init_round(v,net)
		if not outcome: update_rules(v,dt)
	else:
		if not net.peers.has(net.host) or not net.same(v,net.peers[net.host]) or not net.peers[net.host].board:
			v.desc="Waiting for host|Czekam na gospodarza"
			return
		var q=net.peers[net.host]
		if not selected and q.board.outcome: v.desc="Next round|Następna runda"; return
		if not q.board.states.has(net.me): v.desc="Next round|Następna runda"; return
		style=q.style
		form=q.form
		apply_peers(v,net)
		apply_board(q.board)
		selected=true
		clock=90.-seconds
		target=goal(v)
	var changed=false
	for i in v.land.obstacles.size():
		if breaks&(1<<i) and not v.land.broken.has(i): v.land.broken[i]=true; changed=true
	if changed: v.land.refresh()
	show_actors(a,v,me,dt)
	if outcome:
		if not ending:
			ending=true
			if result(me): v.award(a)
			v.active=false
		v.desc=("Victory|Wygrana" if result(me) else "Round over|Koniec rundy")
		return
	var held=false
	for r in players.values():
		if r.grasp==me.id: held=true
	if not held and not down(me):
		var speed=4.25 if not me.beast else [3.9,4.4,4.,4.8,4.,4.3,4.2,4.1,4.4,4.25][form]
		if me.beast and hit&4 and boost<=0:
			boost=6. if enhanced else 8.
			sprint=1.55 if form==1 else (2.65 if form==3 else .76)
			if form==8: echo=4.
			match lab>>6:
				1: echo=5.
				2: sprint+=1.25
				3: boost-=1.5
		boost-=dt
		sprint-=dt
		echo-=dt
		if me.beast and sprint>0: speed+=(2.25 if form==1 else .82)+(.42 if lab>>6==0 else 0.)
		if me.beast and form==9 and seconds<25: speed+=1.02
		v.move(a,axis,dt,speed*pace81(v,v.pos)*(.76 if me.mask else 1.))
		if me.rush.length()>.1:
			var q=v.pos+me.rush*minf(dt,.05)
			if v.land.clear_at(q):
				if a.xr: a.shade_motion(true)
				v.pos=q
				a.rig.position=q+Vector3.UP*a.offset
			me.rush=me.rush.move_toward(Vector3.ZERO,10*dt)
	elif down(me) and not me.ttl:
		spectate(a,v,dt,(p&4)!=0)
	v.land.target.visible=mode==8
	v.land.target.position=target
	var label=TASK[v.id] if mode==8 else (C.MON[form] if me.beast else ("Rescue|Ratunek" if down(me) else "Escape|Uciekaj"))
	v.desc="%ds   %d   "%[seconds,me.score]+label.split("|")[0 if a.english else 1]
	if down(me) and not me.ttl: v.desc+="   A • Hold to follow" if a.english else "   A • Przytrzymaj, by śledzić"
	var zone=zone81(v,v.pos)
	if zone!=0: v.desc+="   »»" if zone==1 else "   ««"
	if me.beast:
		v.desc+=("   A • "+POWER[form].split("|")[0 if a.english else 1]) if boost<=0 else "   %.1fs"%boost
		v.desc+=" • "+mantle.SKILLS[lab>>6].split("|")[0 if a.english else 1]
		if echo>0:
			var near=50.
			for runner in players.values():
				if not runner.beast and not down(runner): near=minf(near,runner.pos.distance_to(me.pos))
			v.desc+="  ~%dm"%near
