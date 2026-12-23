extends RefCounted

const GARAGE := Vector3.ZERO
const CARGO := [Vector3(-12,0,-12),Vector3(12,0,-24),Vector3(0,0,-36)]
const AREAS := [["Górny Wał","High Wall"],["Targ","Market"],["Białe Bloki","Flats"],["Promy","Ferries"],["Reflektory","Searchlights"],["Dno","Below"]]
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
	return absf(p.x)<=16 and p.z>=-40 and p.z<=4 and (absf(wrapf(p.x,-6,6))<3.6 or absf(wrapf(p.z,-6,6))<3.6)

func remaining() -> float:
	return 90-fmod(time,90)

func tick(dt: float, gas: float, steer: float, brake: bool) -> String:
	time += dt
	var prev := flooded
	flooded = remaining()<24
	speed = move_toward(speed,0 if brake else clampf(gas,-.55,1)*9,dt*(14 if brake else 4.8))
	yaw = wrapf(yaw-steer*dt*1.50*clampf(speed/2,-1,1),-PI,PI)
	var next := pos+Vector3.FORWARD.rotated(Vector3.UP,yaw)*speed*dt
	if road(next):
		driven += pos.distance_to(next)
		pos = next
	else:
		speed = 0
	if flooded and pos.z < -29:
		pos = GARAGE
		yaw = 0
		speed = 0
		load_mask = 0
		return "water"
	if online: return "alarm" if flooded and not prev else ""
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
