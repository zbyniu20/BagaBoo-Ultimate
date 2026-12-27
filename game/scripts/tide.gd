extends RefCounted
const Lang=preload("res://scripts/locale_book.gd")

const Coast=preload("res://scripts/coast.gd")
const GARAGE := Vector3.ZERO
const CARGO := [Vector3(-12,0,-12),Vector3(12,0,-24),Vector3(0,0,-36)]
const AREAS := [["Górny Wał","High Wall"],["Targ","Market"],["Białe Bloki","Flats"],["Promy","Ferries"],["Reflektory","Searchlights"],["Dno","Below"]]
static var FLEET := [["Iskra","Spark",0,9.,4.8,1.5],["Widmo GT","Ghost GT",180,11.,6.5,1.34],["Tropiciel","Scout",310,8.6,5.6,1.95],["Furgon","Van",460,8.,4.1,1.7],["Holownik","Tow truck",580,7.6,6.,2.05],["Amfibia","Amphibian",820,7.,4.,1.62],["Motocykl","Motorbike",240,11.6,7.8,2.1],["Ślizgacz","Airboat",650,8.2,3.4,1.21],["Zorza XR","Aurora XR",475,12.4,7.3,1.28],["Borsuk 4x4","Badger 4x4",530,9.3,6.1,1.85],["Ryś 900","Lynx 900",420,13.4,8.9,1.78],["Motorówka Manta","Manta launch",690,10.6,4.7,1.35]]+preload("res://scripts/charts80.gd").fleet()
const MODS := [["Sprężarka","Supercharger",125],["Hamulce","Brakes",180],["Pancerz","Armour",240]]
const JOBS := [["Dostawy","Crates",0],["Nocny kurier","Night courier",190],["Widmowy kurier","Ghost run",450],["Napad na wczoraj","Yesterday's heist",1200],
	["Czarny przypływ","Black tide",900],["Pusty fotel","Empty seat",520],["Dwa konwoje","Two convoys",700],["Skarbiec mgły","Fog vault",1800]]
const HOLD:=[1.,1.8,1.2]
var hold:=0.
var escape:=0.
var quiet_vault52:=false
const SITES := [[],[Vector3(-24,0,-12)],[Vector3(24,0,-24),Vector3(12,0,-48)],[Vector3(-24,0,-36),Vector3(24,0,-48),Vector3(0,0,-60)],
	[Vector3(-24,0,-24),Vector3(0,0,-48),Vector3(24,0,-24)],
	[Vector3(-24,0,-12),Vector3(0,0,-24),Vector3(24,0,-12)],
	[Vector3(0,0,-12),Vector3(-12,0,-24),Vector3(12,0,-36)],
	[Vector3(-48,0,-24),Vector3(0,0,-84),Vector3(48,0,-24)]]
const DETAILS:=[
	["Swobodny przewóz skrzyń","Freelance cargo"],
	["Odbierz przesyłkę i wróć do garażu","Collect one parcel and return"],
	["Odwiedź dwa punkty i zgub patrol","Two pickups and a chase"],
	["Odwiedź trzy punkty i uciekaj z łupem","Visit three sites and escape with the loot"],
	["Uruchom trzy syreny i wróć przed końcem cyklu","Sound three sirens and return in one cycle"],
	["Zatrzymaj się na 2 s, by rozpoznać właściwy kurs","Stop for 2 s to identify the true fare"],
	["Dowieź 6 punktów przed rywalem • 1, 2 lub 3 za kurs","Race to 6 points • 1, 2 or 3 per delivery"],
	["Zatrzymaj się przy trzech celach w kolejności","Stop at the three targets in order"]]
var actual:=-1
var tuning_time:=0.
var deciphered:=false
var team:=-1
var scores:=[0,0]
var racing:=false
var last_score:=[]

static func duration(idx:int)->int:
	return 90 if idx in [4,6] else 150

func vault_step()->int:
	return 0 if seals==0 else (1 if seals==1 else (2 if seals==3 else 3))

func active_site(i:int)->bool:
	if job==7: return vault_step()==i
	if not online and job==3: return i==[2,0,1,-1][int(bool(seals&1))+int(bool(seals&2))+int(bool(seals&4))]
	if not online and job==4:
		if seals==0: return i!=1
		if seals in [1,4]: return i==1
	if job==6 and (not racing or seals): return false
	if job==5 and deciphered and actual!=i: return false
	return not (seals&(1<<i))

func hint(en:int)->String:
	if job==7 and seals!=7:
		var step:=vault_step()
		var prompt:String=Lang.word([["Karta","Keycard"],["Skarbiec","Vault"],["Wyłącz alarm","Disable alarm"]][step][en])
		return "%d/3  %s  %.1f s  "%[step+1,prompt,maxf(0.,HOLD[step]-hold)]+"▰".repeat(clampi(int(6.*hold/HOLD[step]),0,6))
	if job==5 and not seals:
		if not deciphered: return Lang.word(["Zatrzymaj się na 2 s   ","Stop for 2 seconds   "][en])+"▰".repeat(mini(4,int(tuning_time*2)))
		return Lang.word(["Prawdziwy kurs • ","Real fare • "][en])+["I","II","III"][maxi(actual,0)]
	if job==6:
		if not racing: return Lang.word(["Drugi konwój • czekam na rywala","Waiting for a rival convoy"][en])
		var side:String=[["Bursztyn","Amber"],["Turkus","Teal"]][maxi(0,team)][en]
		var cargo:int=0 if not seals else (1 if seals==1 else (2 if seals==2 else 3))
		return "%s   %d : %d    "%[Lang.word(side),scores[team],scores[1-team]]+ (Lang.word(["+%d • Do bazy","+%d • Return"][en])%cargo if cargo else Lang.word(["Cel 6 • 1/2/3 pkt","Goal 6 • 1/2/3 pts"][en]))
	if job==4: return Lang.word(["Syreny %d/3","Sirens %d/3"][en])%[int(seals&1)+int((seals>>1)&1)+int((seals>>2)&1)]
	return ""

var owned:=1
var vehicle:=0
var kit:=[]
var response92:=0
var tuning:=0
var foot:=false
var parking:=Vector3.ZERO
var parked_yaw:=0.
var job:=0
var seals:=0
var police:=Vector3.ZERO
var chasing:=false
var tail: Array[Vector3]=[]
var loss:=0
var caught:=0.
var deadline:=0.
var missions:=0
var wins:=0
var pos := GARAGE
var yaw := 0.0
var speed := 0.0
var time := 0.0
var load_mask := 0
var paid := 0
var flooded := false
var driven := 0.0
var impact := 0.0
var mode := 0
var unavailable := 0
var banked := 0
var coins := 0
var contracts := -1
var online := false
var shared81:=false
var recovery81:=0
var reserved33:=false
var busy34:=false
var road35:=false
var pair35:=false
var damage34:=0
var setup34:=0
var paint34:=0

func district() -> int:
	if pos.z < -29: return 5
	if pos.z > -5: return 0
	return (3 if pos.z < -17 else 1)+int(pos.x>0)

func road(p: Vector3) -> bool:
	return Coast.standard(p,foot) if online else Coast.passage(p,foot,false)

# The deck is a union of four-metre half-width roads. Sweep a capsule
# enclosing the chassis so rounding a junction cannot put a bonnet in a wall.
func clearance(at:Vector3,angle:float)->bool:
	if not road(at): return false
	var radius:=.24 if foot else (1.22 if vehicle in [5,7,11] else (.55 if vehicle in [6,10] else 1.02))
	var arm:=0. if foot else (1.08 if vehicle in [6,10] else (.75 if vehicle in [1,2,5,7,11] else .58))
	if not foot and vehicle>=12: arm=[.76,.71,.75,.82,.65,.82][(vehicle-12)%6]
	var forward:=Vector3.FORWARD.rotated(Vector3.UP,angle)*arm
	for k in range(-1,2):
		var p:=at+forward*k
		if absf(p.x)>Coast.EAST-radius or p.z<Coast.NORTH+radius or p.z>Coast.SOUTH-radius: return false
		if foot and Coast.house(p): return true
		# Distance to the nearest island including its corner light posts.
		var dx:=maxf(0.,3.72-absf(wrapf(p.x,-6.,6.)))
		var dz:=maxf(0.,3.72-absf(wrapf(p.z,-6.,6.)))
		if not online and dz<radius:
			if Coast.joined(p): return false
			if dx<radius and Coast.court(p): continue
		if dx*dx+dz*dz<radius*radius: return false
		if foot: break
	return true

# Follow a consenting driver along the deck. A packet may describe a valid
# endpoint on the far side of a wall. Check the travelled segment as well.
func follow_seat(driver:Vector3,angle:float,dt:float,spacing:float,keep_heading:bool)->bool:
	speed=0.
	stride=Vector3.ZERO
	if not driver.is_finite() or not is_finite(angle) or not is_finite(dt) or dt<=0. or dt>.1: return false
	if absf(driver.y-pos.y)>.25 or pos.distance_squared_to(driver)>36.: return false
	driver.y=pos.y
	if not clearance(driver,angle): return false
	var seat:=driver+Vector3.RIGHT.rotated(Vector3.UP,angle)*spacing
	if not clearance(seat,angle): seat=driver
	var delta:=((seat-pos)*(1.-exp(-16.*dt))).limit_length(18.*dt)
	var steps:=maxi(1,ceili(delta.length()/.09))
	var next_yaw:=yaw if keep_heading else rotate_toward(yaw,angle,2.4*dt)
	for i in range(1,steps+1):
		if not clearance(pos+delta*(float(i)/steps),next_yaw): return false
	pos+=delta
	yaw=next_yaw
	return true

func drive_step(distance:float,heading:float):
	var old:=yaw
	var turn:=angle_difference(old,heading)
	var steps:=maxi(1,ceili((absf(distance)+absf(turn))/.10))
	for i in steps:
		var angle:=lerp_angle(old,heading,(i+1.)/steps)
		var delta:=Vector3.FORWARD.rotated(Vector3.UP,angle)*distance/steps
		var candidate:=pos+delta
		if not clearance(candidate,angle):
			# Allow a retreat at the old heading if steering would clip a corner.
			var straight:=pos+Vector3.FORWARD.rotated(Vector3.UP,yaw)*distance/steps
			if not foot and clearance(straight,yaw):
				candidate=straight
				angle=yaw
			elif foot and clearance(pos+Vector3.RIGHT*delta.x,angle) and absf(delta.x)>.00001:
				candidate=pos+Vector3.RIGHT*delta.x
			elif foot and clearance(pos+Vector3.BACK*delta.z,angle):
				candidate=pos+Vector3.BACK*delta.z
			else:
				if foot: yaw=heading
				else: impact=absf(speed)
				speed=0.
				return
		driven+=pos.distance_to(candidate)
		pos=candidate
		yaw=wrapf(angle,-PI,PI)

func remaining() -> float:
	return 90-fmod(time,90)

var stride:=Vector3.ZERO

func tick(dt: float, gas: float, steer: float, brake: bool) -> String:
	if not is_finite(dt) or dt<=0. or not is_finite(gas) or not is_finite(steer) or not stride.is_finite():
		speed=0.
		impact=0.
		stride=Vector3.ZERO
		return ""
	gas=clampf(gas,-1.,1.)
	steer=clampf(steer,-1.,1.)
	time += dt
	var prev := flooded
	flooded = remaining()<24
	var spec:Array=FLEET[vehicle]
	var limit:float=spec[3]+(.65 if tuning&1 else 0.)
	limit*=1.-damage34*.055
	if setup34==1: limit+=1.2
	if vehicle in [7,11] and flooded and Coast.basin(pos): limit+=.65
	var stop:=19. if tuning&2 else 14.
	var style=(vehicle-12)%6 if vehicle>=12 else -1
	if style>=0:
		stop*=[1.17,.92,1.06,.87,1.22,.81][style]
	if setup34==2: stop+=8.
	if response92==1: stop*=1.14; limit*=.94
	if response92==2: stop*=.92; limit*=1.045
	if 21 in kit: stop+=5
	impact=0.
	var heading:=yaw
	if foot:
		speed=(0. if brake else gas*2.8)
		heading=wrapf(yaw-steer*dt*2.,-PI,PI)
	else:
		speed=move_toward(speed,0 if brake else clampf(gas,-.55,1)*limit,dt*(stop if brake else spec[4]+(1.1 if setup34==1 else 0.)+(1.7 if 20 in kit else 0.)))
		var agility=[1.05,.84,1.,.79,1.19,.74][style] if style>=0 else 1.
		if response92==1: agility*=1.1
		if response92==2: agility*=.91
		heading=wrapf(yaw-steer*dt*agility*(float(spec[5])+(.21 if setup34==2 else 0.)+(.35 if 23 in kit else 0.))*clampf(speed/2,-1,1),-PI,PI)
	if foot and not brake and not stride.is_zero_approx():
		var walk_delta:=stride.limit_length(dt*2.8)
		var start:=pos
		for dir in [Vector3.RIGHT,Vector3.BACK]:
			var change:Vector3=dir*walk_delta
			if clearance(pos+change,heading):
				pos+=change
		driven+=pos.distance_to(start)
		speed=pos.distance_to(start)/maxf(dt,.001)
	else:
		drive_step(speed*dt,heading)
	stride=Vector3.ZERO
	if flooded and Coast.basin(pos) and not (not online and foot and Coast.deck(pos)) and (vehicle not in [5,7,11] or foot):
		reset_job()
		foot=false
		pos = GARAGE
		yaw = 0
		speed = 0
		load_mask = 0
		if shared81: recovery81=(recovery81+1)%256
		return "water"
	if job==5 and not deciphered and not foot:
		tuning_time=tuning_time+dt if absf(speed)<.25 else 0.
		if tuning_time>=2: deciphered=true
	if online: return "alarm" if flooded and not prev else ""
	if job: return contract(dt)
	if shared81: return "alarm" if flooded and not prev else ""
	if foot or reserved33 or busy34 or road35 or pair35: return ""
	for i in 3:
		if (load_mask & (1<<i))==0 and pos.distance_to(CARGO[i])<2:
			load_mask |= 1<<i
			return "cargo"
	if load_mask and pos.length()<2:
		paid = load_mask
		for i in 3:
			if paid & (1<<i): coins += [90,160,240][i]
		load_mask = 0
		return "deliver"
	return "alarm" if flooded and not prev else ""

func target() -> Vector3:
	if foot: return parking
	if job==6 and (not racing or seals): return GARAGE
	if job==5 and not seals and actual>=0:
		return SITES[5][actual if deciphered else (actual+1)%3]
	if job:
		var best_distance:=INF
		var point:=GARAGE
		for i in SITES[job].size():
			if not active_site(i): continue
			var p:Vector3=SITES[job][i]
			if pos.distance_to(p)<best_distance:
				best_distance=pos.distance_to(p)
				point=p
		return point
	if load_mask: return GARAGE
	var best := GARAGE
	var dist := INF
	for i in 3:
		if (unavailable & (1<<i)) or (i==2 and flooded and vehicle not in [5,7,11]): continue
		var d := pos.distance_to(CARGO[i])
		if d<dist:
			best=CARGO[i]
			dist=d
	return best

func reset_job():
	quiet_vault52=false
	hold=0.
	escape=0.
	actual=-1
	tuning_time=0.
	deciphered=false
	team=-1
	racing=false
	scores=[0,0]
	job=0
	seals=0
	chasing=false
	tail.clear()
	caught=0
	deadline=0

func home():
	if shared81: recovery81=(recovery81+1)%256
	reset_job()
	pos=GARAGE
	speed=0
	yaw=0
	foot=false
	load_mask=0

func account(p:Array):
	if p.size()<19: return
	owned=int(p[8])
	vehicle=int(p[9])
	tuning=int(p[10])
	if foot!=p[11]:
		parked_yaw=yaw
		speed=0
	foot=p[11]
	if foot and p[12].size()==3: parking=Vector3(p[12][0],0,p[12][2])
	if job!=int(p[13]):
		tuning_time=0.
		deciphered=false
	job=int(p[13])
	seals=int(p[14])
	chasing=p[15].size()==2
	if chasing: police=Vector3(p[15][0],0,p[15][1])
	loss=int(p[16])
	deadline=p[17]
	missions=int(p[18])
	if p.size()>19: wins=int(p[19])
	if p.size()>=25:
		actual=int(p[20])
		team=int(p[21])
		scores=p[22]
		racing=p[23]
		last_score=p[24]
	if p.size()>=28:
		hold=p[25]
		escape=p[26]
		caught=p[27]

func config()->Array:
	return [owned,vehicle,tuning,coins,missions,wins]

func restore(data:Array):
	if data.size()!=6: return
	for i in data.size():
		var number=data[i]
		if typeof(number) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(number) or number<0 or number>(1073741823 if i==0 else 100000000): return
	owned=(int(data[0])&1073741823)|1
	vehicle=clampi(int(data[1]),0,FLEET.size()-1)
	if not owned&(1<<vehicle): vehicle=0
	tuning=int(data[2])&7
	coins=int(data[3])
	missions=int(data[4])&127
	wins=int(data[5])

func action(op:String,idx:int)->String:
	if pair35 and op!="park": return "busy"
	if op=="rescue":
		home()
		return "ok"
	if road35: return "busy"
	if op=="park":
		if foot:
			if parking.distance_to(pos)>2.6: return "walk"
			foot=false
			yaw=parked_yaw
			pos=parking
			speed=0
			return "ok"
		if absf(speed)>.6: return "brake"
		if flooded and Coast.basin(pos) and not Coast.deck(pos): return "submerged"
		parking=pos
		parked_yaw=yaw
		foot=true
		return "ok"
	if foot or pos.length()>2 or load_mask: return "busy"
	if op=="mission" and idx>=0 and idx<JOBS.size():
		if job==idx: return "ok"
		reset_job()
		last_score=[]
		job=idx
		if idx==5: actual=randi_range(0,2)
		if idx==6:
			team=0
			racing=true
		deadline=duration(idx)
		return "ok"
	if job: return "busy"
	if op=="vehicle" and idx>=0 and idx<FLEET.size() and (idx<8 or not online):
		var cost:int=0 if owned&(1<<idx) else FLEET[idx][2]
		if cost>coins: return "funds"
		coins-=cost
		owned|=1<<idx
		vehicle=idx
		return "ok"
	if op=="tune" and idx>=0 and idx<3:
		if tuning&(1<<idx): return "ok"
		if coins<MODS[idx][2]: return "funds"
		coins-=MODS[idx][2]
		tuning|=1<<idx
		return "ok"
	return "busy"

func contract(dt:float)->String:
	deadline-=dt
	if job==6:
		# Offline opponent banks one point every twelve seconds.
		scores[1]=mini(6,int((90-deadline)/12))
		if scores[1]>=6:
			last_score=[0,scores[0],scores[1]]
			loss+=1
			reset_job()
			return "lost"
		if foot: return ""
		if seals and pos.length()<2:
			scores[0]+=1 if seals==1 else (2 if seals==2 else 3)
			seals=0
			if scores[0]>=6:
				last_score=[0,scores[0],scores[1]]
				return reward()
			return "banked"
		if not seals:
			for i in 3:
				if pos.distance_to(SITES[6][i])<2:
					seals=1<<i
					return "cargo"
		return ""
	if chasing:
		if tail.is_empty() or pos.distance_to(tail[-1])>1.2: tail.append(pos)
		if tail.size()>128: tail.pop_front()
		var distance:=police.distance_to(pos)
		escape=escape+dt if distance>24. else 0.
		var budget:=dt*(3.6 if job==2 else 4.25)*(1.2 if distance>14 else 1.)
		while budget>0 and not tail.is_empty():
			var run:=police.distance_to(tail[0])
			police=police.move_toward(tail[0],budget)
			budget-=run
			if budget>=0: tail.pop_front()
		caught=maxf(0,caught+(dt if pos.distance_to(police)<2.1 else -dt))
		if escape>=4.:
			chasing=false
			tail.clear()
			caught=0.
			escape=0.
	if deadline<=0 or caught>(2.8 if tuning&4 else 1.65):
		loss+=1
		reset_job()
		return "lost"
	if foot:
		hold=0.
		return ""
	if job==7 and seals!=7:
		var step:=vault_step()
		hold=hold+dt if pos.distance_to(SITES[7][step])<2 and absf(speed)<.48 else 0.
		if hold+.000001<HOLD[step]: return ""
		hold=0.
		seals|=1<<step
		chasing=step==1 and not (quiet_vault52 and not online)
		if step==1: quiet_vault52=false
		tail.clear()
		escape=0.
		caught=0.
		if chasing: police=pos+Vector3.BACK*10
		return "cargo"
	for i in SITES[job].size():
		if not seals&(1<<i) and pos.distance_to(SITES[job][i])<2:
			if job in [3,4] and not active_site(i): continue
			if job==1 and absf(speed)>.6: continue
			if job==4 and seals in [1,4] and i!=1: continue
			if job==5:
				if i!=actual:
					if not chasing:
						chasing=true
						police=pos+Vector3.BACK*10
						return "decoy"
					return ""
				chasing=false
				seals=7
				return "cargo"
			seals|=1<<i
			if job in [2,3] and not chasing:
				chasing=true
				police=pos+Vector3.BACK*10
			return "cargo"
	if seals==(1<<SITES[job].size())-1 and pos.length()<2:
		if job==2 and chasing: return ""
		return reward()
	return ""

func reward()->String:
	paid=7+job
	missions|=1<<(job-1)
	wins+=1
	coins+=JOBS[job][2]
	reset_job()
	return "deliver"
