extends RefCounted

# Name, warning, gait, hearing radius, pursuit speed, time before a search ends.
const TYPES := [
	["Słuchacz","Listener","Zmieniaj ręce","Alternate hands",0,6.,1.4,2.1],
	["Stroiciel","Tuner","Zejdź z liny","Release rope",1,5.,1.7,1.8],
	["Wskazówka","Long Hand","Przejdź w świetle","Walk in light",2,4.2,1.5,2.6],
	["Ogrodnik","Gardener","Po dotyku odsuń się","Back away after touching",3,5.,1.3,2.8],
	["Prządka","Weaver","Nie skacz","Stay grounded",4,6.,1.7,1.6],
	["Sadownik","Orchard keeper","Ukryj odłamek echem","Mask the shard with echo",5,6.2,1.6,2.2],
	["Wodzirej","Ringmaster","Ruszaj się w rytm","Move on beat",6,4.,1.4,2.4],
	["Kasjerka","Cashier","Idź pojedynczo","Spread out",7,5.,1.45,2.5],
	["Nagrodzik","Prize","Nie biegnij","Slow down",8,5.3,1.8,1.9],
	["Bibliotekarz","Archivist","Ostrożnie z echem","Stay quiet",9,6.4,1.34,2.5],
	["Piorunojad","Storm eater","Zejdź ze skraju","Stay in the middle",10,5.5,1.5,2.2],
	["Dubler","Double","Zmień prowadzącą dłoń","Change your leading hand",11,5.8,1.65,2.3],
	["Bileter","Usher","Unikaj światła","Avoid the light",12,5.1,1.82,1.6],
	["Sufler","Prompter","Trzymaj się celu","Stay on course",13,6.,1.44,2.],
	["Minutnik","Timer","Uważaj w drodze powrotnej","Watch your return",14,6.,1.68,2.4],
	["Pasażer","Passenger","Nie stój przy nim","Keep moving",15,3.8,1.25,2.6]]
const BY_LEVEL := [0,1,2,0,1,3,5,4,3,5,7,6,8,7,6,10,9,11,10,9,12,13,11,12,13,15,14,0,14,0,2,4,8,11,13,15]
var heard:=false
var variation:=0
var kind:=0
var skin: Array
var hunting:=false
var focus:=Vector3.ZERO
var position:=Vector3.ZERO
var memory:=0.
var searches:=0
var heading:=Vector3.ZERO
var last_seen:=Vector3.ZERO
var probe:=0.
var scout:=Vector3.ZERO
var scout_active:=false
var cover:=false
var alarm:=0.
var last_cover:=Vector3.ZERO
var cover_age:=10.
func lookout(w,dt:float,vel:float):
	scout_active=false
	cover=false
	cover_age+=dt
	alarm=maxf(0.,alarm-dt)
	if not w.replay or w.shared_clock: return
	var shelter:Vector3=w.points[w.points.size()/2-1]
	if w.pos.distance_to(shelter)<.78 and vel<.16 and not w.trap:
		cover=true
		last_cover=shelter
		cover_age=0.
	if w.falls>=2 or not (hunting or searches>0) or w.decoy>0 or w.shield>0: return
	# A second lookout investigates the refuge, then scans the other exit.
	scout_active=true
	var post:Vector3=w.points[w.points.size()/2+1]
	if cover_age<3.6: post=last_cover
	var dest:=post+Vector3(cos(w.time)*.73,1.53,sin(w.time)*.73)
	if scout.is_zero_approx(): scout=w.guardian_point()+Vector3.UP*2.
	scout=scout.move_toward(dest,dt*1.12)
	if not cover and vel>.24 and scout.distance_to(w.pos+Vector3.UP*1.53)<1.9: alarm=1.3

var ambush:=false
var delay:=0.
var sudden:=0.
var next_event:=0.
var last_touch:=-20.
var crowd:=0
var signal_noise:=0.
var shared: Array=[]
var total:=0
var last_scare:=-1
var rng:=RandomNumberGenerator.new()

func _init(id: int):
	kind=BY_LEVEL[id]
	skin=TYPES[kind]
	rng.randomize()
	next_event=rng.randf_range(5.5,10.)

func detects(w,vel: float)->bool:
	var phase:=fmod(w.beat_clock,2.4)
	match kind:
		0: return w.trap
		1: return w.gear.hanging or w.gear.carrying>=0
		2: return phase>1.6 and vel>.4
		3: return w.time-last_touch<.7
		4: return w.lift>.12
		5: return w.found
		6: return fmod(phase,.8)>.58 and vel>1.1
		7: return crowd>0
		8: return vel>1.8
		9: return w.noise>.06 or vel>2.3
		10: return w.pos.distance_to(w.guardian_point())>1 and w.pos.distance_to(w.relic())<1
		11: return w.echo.size()>1 and w.echo[-1]==w.echo[-2]
		12: return phase<.7 and vel>.1
		13: return w.pos.distance_to(w.target())>4.45
		14: return w.returning
		15: return vel<.14
	return false

func patrol(w)->Vector3:
	var t:float=w.danger_angle()+variation*.67
	var center:Vector3=w.guardian_point()
	var cross:Vector3=(center-w.points[w.points.size()/2-1]).normalized().cross(Vector3.UP)
	var along:=cross.cross(Vector3.DOWN)
	var b:=sin(t*(1.15+.09*(kind%4)))
	var c:=cos(t*.91)
	match kind:
		0: return center+cross*2.35*sin(t*1.35)
		1: return center+Vector3.UP*(1.6+1.55*b)
		2: return center+Vector3(sin(t),0,cos(t))*1.56
		3: return center+cross*snappedf(1.7*b,.4)
		4: return center+cross*b+Vector3.UP*(1.55+1.5*c)
		5: return center+along*b*1.75+cross*c*.67
		6: return center+cross*signf(b)*pow(absf(b),.4)*1.6
		7: return center+along*snappedf(c,.5)*1.8
		8: return center+cross*(1.35-absf(c)*1.23)
		9: return center+cross*clampf(4*b,-1.7,1.7)
		10: return center+cross*snappedf(b,.5)*1.45+along*c*.58
		11: return center+cross*b*1.4-along*b*c
		12: return center-cross*(1.65*c)
		13: return center+along*cos(2*t)*1.4+cross*b*.8
		14: return center+Vector3(sin(t*1.25)*2,0,sin(2.5*t)*.95)
	return center+cross*c+Vector3.UP*maxf(0,1.9*b)

func tick(w,dt:float,vel:float):
	sudden-=dt
	if w.time>=next_event:
		last_scare=rng.randi_range(0,3)
		next_event=w.time+rng.randf_range(7.,15.)
		sudden=1.5
		total+=1
	var home:Vector3=w.guardian_point()
	lookout(w,dt,vel)
	var sound:bool=heard or w.gear.tapped or (w.cargo_hand>=0 and vel>1.92)
	var seen:bool=w.pos.distance_to(home)<skin[5] and (detects(w,vel) or vel>2.62 or w.noise>.12 or sound)
	if w.exploring():
		var b=w.basin
		if b.alert>0:
			seen=true
			cover=false
		elif b.hiding and not sound:
			cover=true
			alarm=0.
	if cover: seen=false
	elif alarm>0 and not w.shared_clock: seen=true
	signal_noise=1.0 if seen else 0.
	if w.shared_clock:
		# The server chooses one target and one displacement for this zone.
		hunting=shared.size()==4 and shared[3]>0
		if hunting:
			focus=Vector3(shared[0],0,shared[1])
			position=home.move_toward(focus,shared[2]*float(skin[6]))
		else: position=patrol(w)
		return
	if w.decoy>0 or w.shield>0:
		memory=0
		hunting=false
	elif seen:
		if not hunting:
			delay=.52
			position=patrol(w)
			searches+=1
			ambush=searches>=2 and w.falls<2 and searches%2==0
		var movement:Vector3=w.pos-last_seen
		if movement.length()>.001 and movement.length()<.23:
			heading=heading.lerp(movement.normalized()*.08,clampf(dt*6.,0.,1.))
		elif movement.length()>=.23: heading=Vector3.ZERO
		last_seen=w.pos
		memory=skin[7]
		hunting=true
		probe=0.
		focus=w.pos
		if w.exploring() and w.basin.alert>0 and not sound:
			# Investigate the sound source, without following a silent escape.
			focus=w.basin.source
			last_seen=focus
		elif ambush:
			# Predict the exit from the last observed direction, with a fallback on the deck.
			var ahead:Vector3=w.pos+heading*8.
			focus=ahead if heading.length()>.025 and w.allowed(ahead) else w.pos.move_toward(w.target(),.62)
	elif hunting:
		probe+=dt
		# Search two flanks around the last sound, never read the hidden player.
		var side:=Vector3.UP.cross(heading.normalized())
		if side.is_zero_approx(): side=Vector3.RIGHT
		focus=last_seen+side*sin(probe*4.2)*.82+heading*4.
	memory-=dt
	delay-=dt
	if memory<=0: hunting=false
	if hunting:
		if delay<=0: position=position.move_toward(focus,dt*float(skin[6])*(.78 if w.falls>=2 else 1.))
	else: position=patrol(w)
