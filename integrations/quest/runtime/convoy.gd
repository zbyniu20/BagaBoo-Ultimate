extends RefCounted
# Test pair. No authority over local unlocks, money, identity or inventory.
const Coast=preload("res://scripts/coast.gd")
const ROUTE:=[Vector3(48,0,0),Vector3(48,0,-108),Vector3(240,0,-108),Vector3(288,0,-180)]
const NAMES:=["Old Port","Breakwater","East Line","Mercy Hospital"]
var offered:=false
var accepted:=false
var expires:=0
var rider:=false
var step:=0
var relay:=false
var arrival:=0.
var together:=false

func release():
	offered=false
	accepted=false
	rider=false
	expires=0

func open(t:int):
	offered=true
	expires=t+10000

func state(c)->Array:
	return [c.yaw,c.vehicle,int(c.foot)+2*int(offered)+4*int(accepted)+8*int(relay),step,fposmod(c.time,90.)]

func follow(c,remote:Dictionary,dt:float,t:int,host:bool)->bool:
	if remote.is_empty() or remote.until<=t or c.foot or c.job or c.load_mask:
		release()
		return false
	var other:Array=remote.car
	var flags:int=other[2]
	var p:Vector3=remote.at*Vector3(1.,0.,1.)
	if flags&1 or p.distance_to(c.pos)>4. or (not rider and expires<=t):
		release()
		return false
	if not offered: return false
	if not (flags&2):
		if rider or accepted: release()
		return false
	accepted=true
	if host and not (flags&4): return false
	rider=true
	if host: return false
	# Passenger follows only after explicit consent, at bounded speed.
	# Reject out-of-road targets and discontinuities. No forced head rotation.
	var seat:=p+Vector3.RIGHT.rotated(Vector3.UP,other[0])*.82
	var next:Vector3=c.pos.move_toward(seat,14.*minf(.08,dt))
	if not Coast.road(p,false) or not c.clearance(next,c.yaw) or Coast.basin(next):
		release()
		return false
	c.pos=next
	c.speed=0.
	return true

func checkpoint(c,remote:Dictionary,dt:float,t:int,host:bool)->bool:
	together=false
	if step==ROUTE.size() or not relay or remote.is_empty() or remote.until<=t or not (int(remote.car[2])&8):
		arrival=0.
		return false
	var peer_step:int=remote.car[3]
	var point:Vector3=ROUTE[step]
	var p:Vector3=remote.at*Vector3(1.,0.,1.)
	var close:bool=c.pos.distance_to(point)<5. and p.distance_to(point)<5.
	together=close and absf(c.speed)<.5
	if host:
		arrival=arrival+minf(.08,dt) if together and peer_step==step else 0.
		if arrival<1.: return false
	elif peer_step!=step+1 or c.pos.distance_to(point)>6.:
		return false
	step+=1
	arrival=0.
	return true

func hud(c,host:bool,t:int)->String:
	var role:="Driver" if host else ("Passenger" if rider else "Scout")
	if offered and not rider: role+="   %ds"%maxi(0,ceili((expires-t)*.001))
	if step==ROUTE.size(): return role+"   ✓   4/4"
	if not relay: return role+"   •   Crew & voice"
	var d:Vector3=(ROUTE[step]-c.pos).rotated(Vector3.UP,-c.yaw)
	var arrow:=("←" if d.x<0 else "→") if absf(d.x)>absf(d.z) else ("↑" if d.z<0 else "↓")
	return "%s   %d/4   %s   %s %dm"%[role,step,NAMES[step],"STOP" if d.length()<5. else arrow,ceili(d.length())]
