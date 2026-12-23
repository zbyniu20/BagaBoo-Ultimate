extends RefCounted

const GARAGE := Vector3.ZERO
const CARGO := [Vector3(-12,0,-12),Vector3(12,0,-24),Vector3(0,0,-36)]
const AREAS := [["Górny Wał","High Wall"],["Targ","Market"],["Białe Bloki","Flats"],["Promy","Ferries"],["Reflektory","Searchlights"],["Dno","Below"]]
const FLEET := [["Iskra","Spark",0,9.,4.8,1.5],["Widmo GT","Ghost GT",180,11.,6.5,1.34],["Tropiciel","Scout",310,8.6,5.6,1.95],["Furgon","Van",460,8.,4.1,1.7],["Holownik","Tow truck",580,7.6,6.,2.05],["Amfibia","Amphibian",820,7.,4.,1.62]]
const MODS := [["Sprężarka","Supercharger",125],["Hamulce","Brakes",180],["Pancerz","Armour",240]]
const JOBS := [["Dostawy","Crates",0],["Nocny kurier","Night courier",190],["Widmowy kurier","Ghost run",450],["Napad na wczoraj","Yesterday's heist",1200]]
const SITES := [[],[Vector3(-24,0,-12)],[Vector3(24,0,-24),Vector3(12,0,-48)],[Vector3(-24,0,-36),Vector3(24,0,-48),Vector3(0,0,-60)]]
var owned:=1
var vehicle:=0
var kit:=[]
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
var mode := 0
var unavailable := 0
var banked := 0
var coins := 0
var contracts := -1
var online := false

func district() -> int:
	if pos.z < -29: return 5
	if pos.z > -5: return 0
	return (3 if pos.z < -17 else 1)+int(pos.x>0)

func road(p: Vector3) -> bool:
	return absf(p.x)<=27.58 and p.z>=-63.58 and p.z<=4 and (absf(wrapf(p.x,-6,6))<3.6 or absf(wrapf(p.z,-6,6))<3.6)

func remaining() -> float:
	return 90-fmod(time,90)

func tick(dt: float, gas: float, steer: float, brake: bool) -> String:
	time += dt
	var prev := flooded
	flooded = remaining()<24
	var spec:Array=FLEET[vehicle]
	var limit:float=spec[3]+(.65 if tuning&1 else 0.)
	var stop:=19. if tuning&2 else 14.
	if 21 in kit: stop+=5
	if foot:
		speed=gas*2.8
		yaw=wrapf(yaw-steer*dt*2.,-PI,PI)
	else:
		speed=move_toward(speed,0 if brake else clampf(gas,-.55,1)*limit,dt*(stop if brake else spec[4]+(1.7 if 20 in kit else 0.)))
		yaw=wrapf(yaw-steer*dt*(float(spec[5])+(.35 if 23 in kit else 0.))*clampf(speed/2,-1,1),-PI,PI)
	var next := pos+Vector3.FORWARD.rotated(Vector3.UP,yaw)*speed*dt
	if road(next):
		driven += pos.distance_to(next)
		pos = next
	else:
		speed = 0
	if flooded and pos.z < -29 and (vehicle!=5 or foot):
		reset_job()
		foot=false
		pos = GARAGE
		yaw = 0
		speed = 0
		load_mask = 0
		return "water"
	if online: return "alarm" if flooded and not prev else ""
	if job: return contract(dt)
	if foot: return ""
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
	if job:
		var best_distance:=INF
		var point:=GARAGE
		for i in SITES[job].size():
			if seals&(1<<i): continue
			var p:Vector3=SITES[job][i]
			if pos.distance_to(p)<best_distance:
				best_distance=pos.distance_to(p)
				point=p
		return point
	if load_mask: return GARAGE
	var best := GARAGE
	var dist := INF
	for i in 3:
		if (unavailable & (1<<i)) or (i==2 and flooded): continue
		var d := pos.distance_to(CARGO[i])
		if d<dist:
			best=CARGO[i]
			dist=d
	return best

func reset_job():
	job=0
	seals=0
	chasing=false
	tail.clear()
	caught=0
	deadline=0

func home():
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
	job=int(p[13])
	seals=int(p[14])
	chasing=p[15].size()==2
	if chasing: police=Vector3(p[15][0],0,p[15][1])
	loss=int(p[16])
	deadline=p[17]
	missions=int(p[18])
	if p.size()>19: wins=int(p[19])

func config()->Array:
	return [owned,vehicle,tuning,coins,missions,wins]

func restore(data:Array):
	if data.size()!=6: return
	for number in data:
		if typeof(number) not in [TYPE_INT,TYPE_FLOAT] or number<0 or number>100000000: return
	owned=(int(data[0])&63)|1
	vehicle=clampi(int(data[1]),0,5)
	if not owned&(1<<vehicle): vehicle=0
	tuning=int(data[2])&7
	coins=int(data[3])
	missions=int(data[4])&7
	wins=int(data[5])

func action(op:String,idx:int)->String:
	if op=="rescue":
		home()
		return "ok"
	if op=="park":
		if foot:
			if parking.distance_to(pos)>2.6: return "walk"
			foot=false
			yaw=parked_yaw
			pos=parking
			speed=0
			return "ok"
		if absf(speed)>.6: return "brake"
		parking=pos
		parked_yaw=yaw
		foot=true
		return "ok"
	if foot or pos.length()>2 or load_mask: return "busy"
	if op=="mission" and idx>=0 and idx<JOBS.size():
		reset_job()
		job=idx
		deadline=150
		return "ok"
	if job: return "busy"
	if op=="vehicle" and idx>=0 and idx<FLEET.size():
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
	if chasing:
		if tail.is_empty() or pos.distance_to(tail[-1])>1.2: tail.append(pos)
		if tail.size()>128: tail.pop_front()
		police=police.move_toward(tail[0],dt*(3.6 if job==2 else 4.25))
		if police.distance_to(tail[0])<.05: tail.pop_front()
		caught=maxf(0,caught+(dt if pos.distance_to(police)<2.1 else -dt))
	if deadline<=0 or caught>(2.8 if tuning&4 else 1.65):
		loss+=1
		reset_job()
		return "lost"
	if foot: return ""
	for i in SITES[job].size():
		if not seals&(1<<i) and pos.distance_to(SITES[job][i])<2:
			seals|=1<<i
			if job>=2 and not chasing:
				chasing=true
				police=pos+Vector3.BACK*10
			return "cargo"
	if seals==(1<<SITES[job].size())-1 and pos.length()<2:
		paid=7+job
		missions|=1<<(job-1)
		wins+=1
		coins+=JOBS[job][2]
		reset_job()
		return "deliver"
	return ""
