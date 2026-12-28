extends RefCounted

# Off the pads, cup both grips, transfer to one hand and let go.
# Holding A is a seated / single-hand alternative, aimed by head yaw.
const CHARGE=.55
const SPAN=5.
const COOLDOWN=10.
var charge:=0.
var grip:=0
var aim:=0.
var point:=Vector3.ZERO
var active:=0.
var cooldown:=0.

func clear():
	charge=0.
	grip=0
	aim=0.

func tick(dt:float,p:int,allowed:bool,origin:Vector3,yaw:float,width:float)->bool:
	cooldown=maxf(0.,cooldown-dt)
	active=maxf(0.,active-dt)
	if not allowed or cooldown>0.:
		clear()
		return false
	if p==3 or p==4:
		if p!=grip: clear()
		grip=p
		charge=minf(CHARGE,charge+dt)
	elif p in [1,2] and grip in [1,2,3] and charge>=CHARGE:
		if grip!=p: aim=0.
		grip=p
		aim+=dt
	elif p==0 and charge>=CHARGE and (grip==4 or aim>=.1):
		# Commit the preview, even if the player turns on the release frame.
		clear()
		active=SPAN
		cooldown=COOLDOWN
		return true
	else:
		clear()
	if charge>=CHARGE:
		var side= -1 if grip==1 else (1 if grip==2 else 0)
		var offset=Vector3(4.2*side,0.,-5.6 if side else -7.)
		point=origin+offset.rotated(Vector3.UP,yaw)
		point.x=clampf(point.x,-width,width)
		point.z=clampf(point.z,-16.8,16.8)
	return false
