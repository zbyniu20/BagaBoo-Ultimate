extends RefCounted
const C=preload("res://scripts/charts80.gd")
const Land=preload("res://scripts/isles80.gd")
const Coast=preload("res://scripts/coast.gd")
const ACTION=["A • light|A • zapal","Left grip|Lewy chwyt","Right grip|Prawy chwyt","Both grips|Oba chwyty","Wait for green • A|Zielone • A","Stand still|Stój bez ruchu","Face the light|Spójrz na światło","Walk backwards|Cofnij się","Circle clockwise|Obejdź zgodnie z zegarem","Sprint in|Wbiegnij","Hands apart|Rozsuń dłonie","Release grips|Puść chwyty","Left then right|Lewy, potem prawy","Right then left|Prawy, potem lewy","A twice|Dwa razy A","Lift left hand / Q|Unieś lewą dłoń / Q","Lift right hand / E|Unieś prawą dłoń / E","Hold A|Przytrzymaj A"]
const ROAD=["Brake + A|Hamuj + A","On foot • A|Pieszo • A","Drive through|Przejedź","Stop • hold A|Zatrzymaj • trzymaj A","On foot • left grip|Pieszo • lewy chwyt","On foot • both grips|Pieszo • oba chwyty"]
var land
var operation
var marker
var kind=0
var id=0
var step=0
var time=0.
var remaining=0.
var pos=Vector3.ZERO
var goal=Vector3.ZERO
var custom=false
var courier101
var home=Transform3D.IDENTITY
var original_fog=0.
var original_far=0.
var hold=0.
var phase=0
var angle=0.
var prev=0
var active=false
var last_site=-1
var event=-1
var event_clock=0.
var wave98=0
var port98=0
var close_site=-1
var desc=""
var msg=""
var delay=0.
var orb
var held=-1
var velocity=Vector3.ZERO
var offset=Vector3.ZERO
var prev_hand=Vector3.ZERO
var prop=0
var charge=0.
var pylon
var yaw=0.
var game
var grid109
var extra110
var pilot_hint=""
func start_grid(a,n):
	grid109=preload("res://scripts/blackout109.gd").new()
	grid109.setup(a.journal,n)
	goal=grid109.spot()
	marker.target.position=goal
	marker.signpost.text="⚡ 59"

var train
var story96
var expert=false
var handoff95=false
var dial94=0
var unlocked94=false
var role93=-1
var heist101
var completed=0
var ping=false
var shared=0
var partners=[]
var joint160=0
# A second handoff after breaching the lock: code 6 is a right grip.
const DUTY160=[[2,1,3,0],[4,5,4,1]]
func duty160(seat):
	if phase==1: return 6 if seat else 7
	return DUTY160[seat][step-1]
var wait_for=0.
var crew80={}
var best=false
var chest
var bonus=0
var stars=0
var remix=false
var starting=0.
var side_task=-1
func toast(s):
	msg=s
	delay=3.
func at_sea(): return land!=null and land.arena<0
func in_city(): return kind in [5,6,7]
func safe(a):
	if not a.city or a.street.ferry.crossing or a.hunt or a.city.chasing or not a.street.night.idle(a): return false
	if a.street.shared.live:
		if a.street.shared.stale or a.street.shared.wanted==a.street.shared.me or a.street.shared.escort==a.street.shared.me: return false
	elif a.street.life.law and a.street.life.law.level>0: return false
	return not a.room.guest and not a.city.online
func start(a,k,n):
	if k in [5,6,7]:
		if not safe(a) or active: return false
		marker=Land.new()
		a.add_child(marker)
		marker.ink=a.island
		marker.beacon(a)
		pos=a.city.pos
	else:
		if a.zone!=-1 or a.spatial_active() or a.room.guest: return false
		if land: leave(a)
		home=a.rig.transform
		original_fog=a.env.fog_density
		original_far=a.cam.far
		a.world.hide()
		a.wrist.suspend()
		a.env.fog_density=.009
		a.cam.far=340.
		land=Land.new()
		land.build(a,14 if k==11 else n+12 if k==10 else (n%12 if k>=8 else -1))
		marker=land
		pos=C.centre(n%12) if k<8 else Vector3(0,0,12)
		yaw=0.
		if k<8:
			land.update_detail(n%12)
			a.journal.mark("port80_"+str(n%12))
		if a.panel!="network": a.go("")
		a.world.hide()
		a.rig.transform=Transform3D(Basis.IDENTITY,pos+Vector3.UP*a.offset)
		a.hud.hide()
	id=n
	grid109=null
	extra110=null
	pilot_hint=""
	prev=0
	kind=k
	heist101=preload("res://scripts/heist101.gd").new(n) if k==7 and not a.waves.net.online and not a.street.shared.live else null
	courier101=null
	operation=null
	if k==6 and n>=40:
		operation=preload("res://scripts/cases81.gd").new()
		operation.setup(a,self)
	time=0.
	step=0
	shared=0
	ping=false
	partners.clear()
	joint160=0
	wait_for=0.
	phase=0
	hold=0.
	event_clock=0.
	event=-1
	remix=false
	bonus=0
	side_task=-1
	stars=0
	custom=false
	active=k!=0
	expert=false
	if k==11:
		train=preload("res://scripts/last_train.gd").new()
		train.setup(a,self)
		return true
	if k==10:
		remaining=180.
		starting=remaining
		story96=preload("res://scripts/echo96.gd").new()
		story96.setup(a,self)
		return true
	if k>=8:
		game=preload("res://scripts/arena80.gd").new()
		return true
	remaining=([0,240,240,0,340,540,440,650][k]+(n%4)*15) if k!=3 else 0
	starting=remaining
	if k==3: make_prop(a,n)
	if active: locate(a)
	return true
func reverse_run(a):
	if kind!=1 or not active or not a.journal.has("voy80_1_"+str(id)): return false
	remix=true
	remaining*=.75
	starting=remaining
	locate(a)
	return true
func leave(a):
	if land:
		a.rig.transform=home
		a.cam.far=original_far
		a.env.fog_density=original_fog
		if is_instance_valid(a.world): a.world.show()
		crew80.clear()
		chest=null
		land.free()
		a.hud.show()
		a.release_hands()
	elif is_instance_valid(marker): marker.free()
	for h in a.hands: h.visible=a.xr
	marker=null
	operation=null
	land=null
	orb=null
	game=null
	story96=null
	train=null
	grid109=null
	extra110=null
	heist101=null
	held=-1
	active=false
	kind=0
	custom=false
	desc=""
	delay=0.
func make_prop(a,n):
	prop=n
	handoff95=false
	orb=Node3D.new()
	land.add_child(orb)
	var color=C.TINT[n/10]
	var shape=["box","gem","roof","pole","box","pole","gem","roof","gem","pole"][n%10]
	var w=.16+.03*(n%3)
	a.island.shape(orb,Vector3.ZERO,Vector3(w,.2+n%4*.04,w),color,shape)
	for j in 2+n%5:
		var r=j*TAU/(2+n%5)
		a.island.shape(orb,Vector3(cos(r)*.105,0,sin(r)*.105),Vector3(.06,.069,.056),"fff6ac")
	reset_prop()
func reset_prop():
	held=-1
	velocity=Vector3.ZERO
	orb.position=pos+Basis(Vector3.UP,yaw)*Vector3(0,1.1,-.62)
func tick_prop(a,dt,h,g,valid,pressed):
	var trigger=pressed&4
	if held<0:
		for i in 2:
			if valid[i] and (g[i]>.57 or trigger) and h[i].distance_to(orb.position)<1.9:
				held=i
				prev_hand=h[i]
				break
	if held>=0:
		var i=held
		var other=1-i
		if valid[other] and g[other]>.57 and g[i]<.3 and h[other].distance_to(orb.position)<.68:
			held=other
			prev_hand=h[other]
			handoff95=true
			velocity=Vector3.ZERO
			toast("Handoff • +25 XP on delivery|Przekazanie • +25 XP po dostawie")
			return false
		if valid[other] and g[other]>.57 and g[i]>.57:
			var width=clampf(h[i].distance_to(h[other]),.22,1.)
			orb.scale=Vector3.ONE*(.65+width)
			orb.rotation.y=atan2(h[other].x-h[i].x,h[other].z-h[i].z)
		if not valid[i]:
			held=-1
			velocity=Vector3.ZERO
		elif g[i]<.3 and not trigger:
			if not a.xr or velocity.length()<1: velocity=-a.cam.global_basis.z*5+Vector3.UP*2
			held=-1
		else:
			velocity=velocity.lerp(((h[i]-prev_hand)/maxf(dt,.001)).limit_length(11),.4)
			prev_hand=h[i]
			orb.position=h[i]+a.cam.global_basis*Vector3(0,0,-.18)
	else:
		velocity.y-=dt*(5.+prop/10)
		orb.position+=dt*velocity
		if orb.position.y<.14:
			orb.position.y=.14
			velocity.y=absf(velocity.y)*(.18+.05*(prop%10))
			velocity*=.75
		if orb.position.distance_to(pos)>19 or not C.clear_land(orb.position): reset_prop()
	return held<0 and orb.position.distance_to(goal+Vector3.UP*.35)<2.
func count_steps():
	if operation: return 4
	return [0,4+id%3,2,1,3,3+id%3,2+id%3,5][kind]
func move(a,axis,dt,scale):
	var b=Basis(Vector3.UP,yaw+a.cam.rotation.y)
	var v=b*Vector3(axis.x,0,-axis.y).limit_length()*scale*dt
	for delta in [Vector3(v.x,0,0),Vector3(0,0,v.z)]:
		if land.clear_at(pos+delta): pos+=delta
	a.rig.transform=Transform3D(Basis(Vector3.UP,yaw),pos+Vector3.UP*a.offset)
func sequence94():
	# Each route gets a distinct two-symbol prefix and one of four final locks.
	return [1<<(id%3),1<<((id/3)%3),1<<((step+id)%3)]
func expert94(dt,hit,p,axis,h):
	var seq=sequence94()
	if dial94<3:
		if hit: dial94=dial94+1 if hit==seq[dial94] else 0
		return false
	match id/9:
		0: return p==0
		1: return p==3
		2:
			hold=hold+dt if axis.length()<.05 and p==0 else 0.
			return hold>.8
		3: return hit==4 and fmod(time,2)<1.
	return false
func lock_hint94():
	if dial94>=3: return ["Release|Puść","L + R","Stand still|Stój","Green • A|Zielone • A"][id/9]
	var line=""
	for key in sequence94(): line+={1:"L ",2:"R ",4:"A "}[key]
	return line+"   %d/3"%dial94
func locate(a):
	dial94=0
	unlocked94=false
	goal=operation.locate(step) if operation else C.target(kind,id,count_steps()-step-1 if remix else step)
	phase=0
	hold=0.
	angle=0.
	if heist101 and heist101.circuit:
		heist101.reset()
		goal=heist101.path[step]
	marker.target.position=goal
	marker.target.show()
	marker.signpost.text=str(step+1)+" / "+str(count_steps())
func action_code():
	match kind:
		1: return ((9 if remix else 0)+id%18+step*(1+id/6)+step*step*(id/18))%18
		2: return (id+step*[7,11,5,13][id/18])%18
		4: return (id*7+step*5)%18
		5: return (id*5+step*3+id/4+step*step)%6
		6: return [[0,2,0,3],[1,4,0,1],[2,1,2,2],[2,2,2,2],[1,3,0,1],[4,5,4,5],[1,0,2,0],[5,2,2,0]][id%8][step]
		7: return heist101.GETAWAY[id][step] if heist101 else [4+id%2,2,1,3,0][step]
	return 0
func check(a,dt,code,p,hit,axis,h):
	var ok=false
	if in_city():
		var c=a.city
		match code:
			0: return not c.foot and absf(c.speed)<1. and hit&4!=0
			1: return c.foot and hit&4!=0
			2: return not c.foot and absf(c.speed)>1.
			3: ok=absf(c.speed)<.5 and p&4!=0
			4: return c.foot and p&1!=0
			5: return c.foot and p&3==3
			6: return c.foot and hit&2!=0
			7: return c.foot and hit&1!=0
	else:
		match code:
			0: return hit&4!=0
			1,2,3: return p&code==code
			4: return fmod(time,2)<1. and hit&4!=0
			5: ok=axis.length()<.1
			6: ok=-a.cam.global_basis.z.dot((goal+Vector3.UP*1.5-a.cam.global_position).normalized())>.76
			7: ok=axis.y<-.4
			8:
				var now=(pos-goal).signed_angle_to(Vector3.FORWARD,Vector3.UP)
				if phase and pos.distance_to(goal)>.44: hold=maxf(0.,hold+wrapf(now-angle,-PI,PI))
				angle=now
				phase=1
				return hold>3.1
			9: return axis.length()>.83
			10: ok=h[0].distance_to(h[1])>.69 or (not a.xr and p&3==3)
			11:
				if p&3: phase=1
				return phase==1 and p&3==0
			12,13,14:
				var mask=[[1,2],[2,1],[4,4]][code-12][phase]
				if hit&mask: phase+=1
				return phase>=2
			15,16: ok=h[code-15].y>1.6 if a.xr else p&(1<<(code-15))!=0
			17: ok=p&4!=0
	hold=hold+dt if ok else 0.
	return hold>(.26 if code==7 else .74)
func award(a):
	var j=a.journal
	var key="voy80_%d_%d"%[kind,id]
	var first=not j.has(key)
	var old_xp=j.xp()
	if remix: key="reverse_"+key
	var snap=j.snapshot(a.city if in_city() else null)
	if kind==10:
		j.data.marks["end97_%d_%d"%[id,story96.ending]]=true
		if story96.found: j.data.marks["relic97_"+str(id)]=true
	var extra93=55 if kind==7 and (partners.size()>0 or joint160==31) else 0
	if kind==7 and joint160==31:
		var team_key="team160_"+str(id)
		if not j.has(team_key): extra93+=80
		j.data.marks[team_key]=true
	if expert:
		key="expert94_"+str(id)
		first=not j.has(key)
		if first: extra93+=120
	if kind==3 and handoff95: extra93+=25
	if kind==2 and extra110 and extra110.earned==3:
		var pilot="pilot110_"+str(id)
		if not j.has(pilot):
			j.data.marks[pilot]=true
			extra93+=75
	if kind==2 and courier101 and courier101.earned==3:
		var stamp="courier101_"+str(id)
		if not j.has(stamp):
			j.data.marks[stamp]=true
			extra93+=60
	if operation and operation.clean and operation.id in [1,7]: bonus=65
	var reward=(60+kind*18 if first else 10)+bonus+extra93+(85 if remix and not j.has(key) else 0)
	best=false
	if kind in [1,2,4,5,6,7]:
		var record101="foot101_"+str(id) if kind==7 and heist101 and heist101.circuit else key
		if kind==7 and heist101 and heist101.special: record101="special110_"+str(id)
		var score=roundi(time*100)
		var prev_time=int(j.data.get("time_"+record101,2147483647))
		best=score<prev_time
		if best: j.data["time_"+record101]=score
		if best and not first: reward+=25
		stars=1+int(time<starting*.72)+int(time<starting*.43)
		j.data["medals_"+record101]=maxi(stars,int(j.data.get("medals_"+record101,0)))
	if in_city(): a.city.coins+=reward
	j.data.xp=int(j.data.get("xp",0))+reward
	j.data.marks[key]=true
	var today=int(Time.get_unix_time_from_system()/86400)
	if kind==10 and id==today%3 and int(j.data.get("night98",-1))!=today:
		j.data.night98=today
		j.data.xp+=125
		j.data.marks["dye98_"+str(id)]=true
	for period in [1,7]:
		var d=today/period
		if (kind==1 and id==d%36) or (kind==8 and id==d%25):
			var tag="cycle80_"+str(period)
			if int(j.data.get(tag,-1))!=d:
				j.data[tag]=d
				j.data.xp+=100*period
	if not j.commit(snap,a.city if in_city() else null):
		toast("Save failed|Błąd zapisu")
		return false
	completed+=1
	a.sound.ring(3,a.rig.position)
	toast("+%d XP"%(j.xp()-old_xp)+("   "+"★".repeat(stars)+"   %.1f s"%time+("  ⚑" if best else "") if stars else ""))
	return true
func next(a):
	step+=1
	phase=0
	ping=false
	wait_for=0.
	if at_sea() and event==4 and hold<.1: bonus+=5
	if step<count_steps():
		locate(a)
		if kind==2 and step==1:
			courier101=preload("res://scripts/courier101.gd").new()
			courier101.launch(id,pos,goal)
			if extra110: extra110.launch(a,self)
		a.sound.ring(2,a.rig.position)
	elif award(a):
		active=false
		custom=false
		marker.target.hide()
		if kind==5: toast(C.NOTES[id])
		if kind==4: vault(a)
		desc=""
		if in_city():
			marker.free()
			marker=null
			operation=null
			heist101=null
			kind=0
		if orb: orb.free(); orb=null; held=-1
	else:
		step-=1
		if not in_city(): remaining=maxf(remaining,10.)
func tick(a,dt,axis,p,h,g,valid,net):
	time+=dt
	delay-=dt
	var hit=p&~prev
	prev=p
	if not land and not in_city(): return
	if train:
		if net and net.online: show_crew(a,net,dt)
		train.tick(a,self,dt,axis,p,net)
		return
	if story96:
		if net and net.online: show_crew(a,net,dt)
		story96.tick(a,self,dt,axis,p,hit)
		return
	if game:
		game.tick(a,self,dt,axis,p,hit,h,net)
		return
	if at_sea():
		if net and net.online: show_crew(a,net,dt)
		var here=C.region(pos)
		land.update_detail(here)
		event_clock-=dt
		if event_clock<=0:
			event=(event+1)%C.EVENTS.size()
			wave98=0
			port98=here
			event_clock=45.
			a.env.fog_density=.024 if event==2 else .009
			if event==5: side_task=here+12*((id+here)%6)
			if event==10: a.env.fog_density=.018
		var wind=6.6 if event==1 else (3.8 if event==3 and absf(pos.x-C.centre(here).x)>46 else 4.6)
		if event==8: wind=7.1 if absf(pos.z-C.centre(here).z)<4. else 4.1
		move(a,axis,dt,wind)
		if event>=6 and not active: tide98(a,p,hit,axis,dt)
		if event==5 and side_task>=0 and pos.distance_to(C.site(side_task))<3.6 and hit&4:
			side_task=-1
			bonus+=40
			remaining+=20.
			toast("Salvage • +20s|Wrak • +20s")
		if chest and pos.distance_to(chest.position)<3.2 and hit&4:
			var j=a.journal
			var key="vault80_"+str(id)
			if not j.has(key):
				var snap=j.snapshot()
				j.data.marks[key]=true
				j.data.xp=int(j.data.get("xp",0))+90
				if j.commit(snap):
					chest.hide()
					toast("+90 XP")
			return
		if pos.distance_to(C.centre(here))<7: a.journal.mark("port80_"+str(here))
		if not active:
			desc=C.DISTRICTS[here]
			if chest and chest.visible: desc="Vault • A  %dm|Skarbiec • A  %dm"%[pos.distance_to(chest.position),pos.distance_to(chest.position)]
			if custom and pos.distance_to(goal)<3: custom=false; marker.target.hide()
			return
	else: pos=a.city.pos
	if not active: return
	if not a.setting("quiet_effects"): marker.halo.rotation.y=time
	var dist=pos.distance_to(goal)
	if grid109:
		if net and net.online: leave(a)
		else: grid109.tick(a,self,p,hit,dt)
		return
	if operation:
		remaining-=dt
		if remaining<=0:
			leave(a)
			toast("Time up|Koniec czasu")
			return
		if net and net.online:
			for member in partners.duplicate():
				var ally=net.peers.get(member,{})
				if not ally or not ally.active or not net.same(self,ally): partners.erase(member)
			if step==0:
				for peer in net.peers:
					var peer_state=net.peers[peer]
					if net.same(self,peer_state) and peer_state.active and not partners.has(peer): partners.append(peer)
		else: partners.clear()
		if not ping and operation.assess(a,self,dt,p,hit,h,valid): ping=true
		if ping and synchronized(net,dt): next(a); return
		var text=operation.label(a,self)
		if ping: text="Wait for crew" if a.english else "Czekaj na ekipę"
		var rel=a.cam.global_basis.inverse()*(goal-pos)
		var heading=("→" if rel.x>0 else "←") if absf(rel.x)>absf(rel.z) else ("↑" if rel.z<0 else "↓")
		desc="%s %dm  %d/4  %ds   "%[heading,dist,step+1,remaining]+text
		return
	if kind==2 and step==1 and courier101:
		var progress101=courier101.earned
		if extra110: pilot_hint=extra110.show(a,self,p,hit,valid[0] and valid[1],dt)
		else: courier101.observe(dt,pos,hit,axis,valid[0] and valid[1])
		if progress101<courier101.earned: a.sound.ring(1,pos)
	if kind==7 and heist101:
		if net and net.online:
			# Restore the canonical shared objective if the crew came online.
			heist101=null
			bonus=0
			locate(a)
			dist=pos.distance_to(goal)
		elif step==0 or heist101.circuit:
			remaining-=dt
			if remaining<=0:
				leave(a)
				toast("Time up|Koniec czasu")
			else: heist101.play(a,self,p,hit,valid,dt,dist)
			return
	var code=action_code()
	if kind==7 and net and net.online and step>0 and partners.size():
		var seats=partners.duplicate()
		seats.append(net.me)
		seats.sort()
		role93=(seats.find(net.me)+id+step-1)%2
		code=duty160(role93)
	else: role93=-1
	marker.halo.material_override=a.island.paint("ff6162" if code==4 and not in_city() and fmod(time,2)>=1 else "37eed1")
	var action=ROAD[code] if in_city() and code<6 else ACTION[code] if not in_city() else ("R  ◆|R  ◆" if code==6 else "L  ◆|L  ◆")
	remaining-=dt*(.85 if at_sea() and event==0 else 1.)
	if expert and not unlocked94 and remaining>0:
		if id>=27: marker.halo.material_override=a.island.paint("37eed1" if fmod(time,2.)<1. else "ff6162")
		if dist<3.2 and valid[0] and valid[1]:
			if expert94(dt,hit,p,axis,h):
				unlocked94=true
				hold=0.
				a.sound.ring(1,goal)
		else:
			dial94=0
			hold=0.
		var hint=lock_hint94().split("|")
		var aim=a.cam.global_basis.inverse()*(goal-pos)
		var guide=("→" if aim.x>0 else "←") if absf(aim.x)>absf(aim.z) else ("↑" if aim.z<0 else "↓")
		desc="%s %dm  •  %ds  "%[guide,dist,remaining]+hint[0 if a.english or hint.size()==1 else 1]
		return
	if at_sea() and event==4 and dist<3.2 and axis.length()<.05 and code!=5: remaining-=dt*.5
	if kind==3:
		action="Grip • deliver and release|Chwyć • zanieś i puść" if held<0 else "Swap hands +25 XP|Zmień dłoń +25 XP"
		if handoff95: action="Deliver +25 XP|Dostarcz +25 XP"
		if tick_prop(a,dt,h,g,valid,p): next(a); return
	elif remaining<=0:
		leave(a)
		toast("Time up|Koniec czasu")
		return
	elif dist<(4. if in_city() else 3.2):
		if valid[0] and valid[1] and not ping and check(a,dt,code,p,hit,axis,h):
			if role93>=0 and step==2 and phase==0:
				phase=1
			else: ping=true
		if ping:
			if not in_city() or synchronized(net,dt):
				next(a)
				return
			action="Rally here • crew|Zbiórka • czekaj na ekipę"
	else:
		hold=0.
		ping=false
		phase=0
	if role93>=0:
		action=("Driver • " if role93==0 else "Scout • ")+action.split("|")[0]+"|"+("Kierowca • " if role93==0 else "Zwiad • ")+action.split("|")[1]
	var local=a.cam.global_basis.inverse()*(goal-pos)
	var arrow=("→" if local.x>0 else "←") if absf(local.x)>absf(local.z) else ("↑" if local.z<0 else "↓")
	desc="%s %dm   %d/%d   %ds   "%[arrow,dist,step+1,count_steps(),maxf(0.,remaining)]+action.split("|")[0 if a.english else 1]
	if kind==7 and heist101:
		desc="%s %dm   %d/%d   %ds   "%[arrow,dist,step+1,count_steps(),maxf(0.,remaining)]+heist101.text(a,8+code)
	if kind==2 and step==1 and courier101:
		desc+="\n"+(pilot_hint if extra110 else courier101.hint())


# Local action is required at every stop. Only wait for players who opted into this job.
func tide98(a,p,hit,axis,dt):
	if wave98<0 or event==8: return
	var n=event-6
	var point=C.centre(port98)+Vector3.FORWARD.rotated(Vector3.UP,PI*.5*(n+wave98))*5.
	var near=pos.distance_to(point)<2.
	var command=["A","L → R","","L + R","◌","L + R → A"][n]
	var button=[4,1 if wave98==0 else 2,0,3,0,3 if wave98==0 else 4][n]
	var threshold=[0.,0.,0.,.75,2.,0.][n]
	if event==10: command="0 m/s"
	var done=near and (hit==button if threshold==0 else p==button and axis.length()<.1)
	hold=hold+dt if done else 0.
	if not done or hold<threshold:
		if delay<=0 and not custom:
			var dir=a.cam.global_basis.inverse()*(point-pos)
			var arrow=("→" if dir.x>0 else "←") if absf(dir.x)>absf(dir.z) else ("↑" if dir.z<0 else "↓")
			toast("%s  %dm   %s   %ds"%[arrow,point.distance_to(pos),command,event_clock])
			delay=.23
		return
	hold=0.
	wave98+=1
	a.sound.ring(1,point)
	if wave98<[3,2,1,1,1,2][n]: return
	wave98=-1
	var tag="tide98_"+str(n)
	var today=int(Time.get_unix_time_from_system()/86400)
	if int(a.journal.data.get(tag,-1))>=today: return
	var before=a.journal.snapshot()
	a.journal.data[tag]=today
	a.journal.data.xp=int(a.journal.data.get("xp",0))+45
	if a.journal.commit(before): toast("+45 XP")
	else: toast("Save failed|Błąd zapisu")
func synchronized(net,dt):
	if not net or not net.online: return true
	if step==0:
		for peer in net.peers:
			var q=net.peers[peer]
			if net.same(self,q) and q.active and not partners.has(peer): partners.append(peer)
	if partners.is_empty(): return true
	wait_for+=dt
	for peer in partners.duplicate():
		var q=net.peers.get(peer,{})
		if not q or not net.same(self,q) or not q.active:
			partners.erase(peer)
			continue
		if q.step>step: continue
		if q.step<step or not q.ping or (not operation and q.pos.distance_to(goal)>4.12): return false
	# Latch the observed rendezvous before the faster client closes its
	# mission. Never grant a joint stage from a timeout or missing peer.
	if kind==7 and not partners.is_empty(): joint160|=1<<step
	return wait_for>=.44

func vault(a):
	if a.journal.has("vault80_"+str(id)): return
	chest=Node3D.new()
	land.add_child(chest)
	var base=C.centre(C.region(goal))
	chest.position=goal.lerp(base,.115)
	chest.look_at(goal)
	var ink=a.island
	for side in [-1,1]:
		ink.shape(chest,Vector3(side*2,1.56,0),Vector3(.32,3.2,4.2),"282841")
		for z in [-1.8,0.,1.8]: ink.shape(chest,Vector3(side*1.82,1.52,z),Vector3(.16,3.,.15),C.TINT[id%12])
	ink.shape(chest,Vector3(0,3.26,0),Vector3(4.4,.28,4.3),"453761")
	ink.shape(chest,Vector3(0,1.55,-2),Vector3(4.1,3.1,.24),"282841")
	ink.shape(chest,Vector3(0,.66,0),Vector3(1.16,1.3,1.16),"8b5369","pole")
	ink.shape(chest,Vector3(0,1.59,0),Vector3(.61,.61,.61),"ffbe49","gem")
func show_crew(a,net,dt):
	for id80 in crew80.keys():
		if not net.peers.has(id80) or not net.same(self,net.peers[id80]):
			crew80[id80].root.free()
			crew80.erase(id80)
	for id80 in net.peers:
		var q=net.peers[id80]
		if not net.same(self,q): continue
		var distance=q.pos.distance_squared_to(pos)
		if not crew80.has(id80):
			if distance>50*50: continue
			var model=a.crew.model(id80,false)
			model.root.reparent(land,false)
			model.root.position=q.pos
			model.head.position.y=1.52
			model.chest.position.y=1.004
			crew80[id80]=model
		var actor=crew80[id80]
		actor.root.visible=distance<55*55 and distance>.35
		if not actor.root.visible: continue
		var weight=1.-exp(-16.*dt)
		actor.root.position=actor.root.position.lerp(q.pos,weight)
		a.crew.dress(actor,q.get("look",0))
		a.crew.set_distance(actor,distance)
		actor.head.rotation.y=atan2(q.pos.x-pos.x,q.pos.z-pos.z)
		actor.chest.rotation.y=actor.head.rotation.y
		for i in 2:
			actor.palms[i].position=actor.palms[i].position.lerp(q.hands[i]-q.pos,weight)
			a.crew.solve_arm(actor,i)
		a.crew.flex80(actor,q.curls,distance)
