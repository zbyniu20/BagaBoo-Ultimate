extends RefCounted
# Test pair. No authority over local unlocks, money, identity or inventory.
const T=preload("res://scripts/wire_text.gd")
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
var run_id:=1
var last_packet:=-1
var last_local:=-1
var last_at:=Vector3.ZERO
var stopped_ms:=0
var waiting:=false
var expired:=false
var case_state:=0
var case_call:=0

func reset_stop():
	last_packet=-1
	last_local=-1
	stopped_ms=0
	arrival=0.
	together=false

func toggle(host:bool):
	reset_stop()
	if step==ROUTE.size() and host and run_id<65535:
		run_id+=1
		step=0
		relay=true
	else: relay=not relay


func release():
	offered=false
	accepted=false
	rider=false
	expires=0

func open(t:int):
	expired=false
	offered=true
	expires=t+10000

func state(c)->Array:
	# Keep the deployed eight-model packet format for older peers.
	var model:int=[0,2,6,7][c.vehicle-8] if c.vehicle in range(8,12) else c.vehicle
	if c.vehicle in range(12,30): model=[1,3,4,0,2,0][(c.vehicle-12)%6]
	return [c.yaw,model,int(c.foot)+2*int(offered)+4*int(accepted)+8*int(relay),step,fposmod(c.time,90.),absf(c.speed),run_id,case_state,case_call]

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

# Only the coordinator advances a stop. A fresh snapshot repeatedly carries
# the committed (run, step) so an acknowledgment survives loss and movement.
func checkpoint(c,remote:Dictionary,_dt:float,t:int,host:bool)->bool:
	waiting=true
	if remote.is_empty() or remote.until<=t or remote.car.size()<9:
		reset_stop()
		return false
	var fields:Array=remote.car
	var serial:int=fields[6]
	var done:int=fields[3]
	if not host and serial==run_id+1 and step>=ROUTE.size()-1 and done==0 and relay:
		run_id=serial
		step=0
		reset_stop()
	if serial!=run_id or not relay:
		reset_stop()
		return false
	if not host and done==step+1:
		step=done
		reset_stop()
		return true
	if step==ROUTE.size() or not (int(fields[2])&8) or done!=step:
		reset_stop()
		return false
	var sent:int=remote.sent
	if last_local>=0 and t-last_local>240: reset_stop()
	if sent<=last_packet:
		if absf(c.speed)>=.5 or c.pos.distance_to(ROUTE[step])>=5.: reset_stop()
		return false
	var now_at:Vector3=remote.at*Vector3(1.,0.,1.)
	var point:Vector3=ROUTE[step]
	var span:=sent-last_packet
	var elapsed:=t-last_local
	var slow:bool=absf(c.speed)<.5 and fields[5]<.5
	var near:bool=c.pos.distance_to(point)<5. and now_at.distance_to(point)<5.
	var stable:bool=last_packet>=0 and span>0 and span<=240 and elapsed>=0 and elapsed<=240 and now_at.distance_to(last_at)<=.025+.0005*span
	if not near or not slow:
		reset_stop()
		return false
	waiting=false
	together=true
	if stable: stopped_ms+=mini(span,elapsed+8)
	else: stopped_ms=0
	last_packet=sent
	last_local=t
	last_at=now_at
	arrival=stopped_ms*.001
	if not host or stopped_ms<1000: return false
	step+=1
	reset_stop()
	return true

func hud(c,host:bool,t:int)->String:
	var role:=T.t("driver") if host else ("Passenger" if rider else "Scout")
	if expired: role+="   0s ×"
	if offered and not rider: role+="   %ds"%maxi(0,ceili((expires-t)*.001))
	if step==ROUTE.size(): return role+"   ✓   4/4"
	if not relay: return role+"   •   Crew & voice"
	var d:Vector3=(ROUTE[step]-c.pos).rotated(Vector3.UP,-c.yaw)
	var arrow:=("←" if d.x<0 else "→") if absf(d.x)>absf(d.z) else ("↑" if d.z<0 else "↓")
	return "%s   %d/4   %s   %s %dm"%[role,step,NAMES[step],((T.t("brake") if absf(c.speed)>=.5 else T.t("wait")+" • 2") if waiting else T.t("brake")+" ✓") if d.length()<5. else arrow,ceili(d.length())]
