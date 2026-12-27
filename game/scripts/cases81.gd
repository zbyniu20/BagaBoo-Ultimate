extends RefCounted
# Optional Nightwire operations, accessed from the Scary GTA menu.
const NAMES=["Back into the bay|Dok do tyłu","Glass cargo|Szklany ładunek","Ghost frequency|Częstotliwość widma","Split lock|Podwójny sejf","Last ambulance|Ostatnia karetka","Midnight rally|Nocny rajd","Camera obscura|Ciemnia","The silent mile|Cichy kilometr","Grid repair|Awaria sieci","The dead drop|Martwa skrzynka","Red tide|Czerwony przypływ","Vault escape|Ucieczka ze skarbca"]
const TASKS=["Park within 1 m|Zaparkuj w promieniu 1 m","Reverse slowly|Cofnij powoli","Hold both grips|Trzymaj oba chwyty","Left • right • left|Lewy • prawy • lewy","On foot • scan the light|Pieszo • patrz na sygnał","Pass at 11–18 km/h|Przejedź 11–18 km/h","Stop on green • A|Zatrzymaj na zielonym • A","Run through • on foot|Przebiegnij pieszo","Hold left • pulse right ×3|Trzymaj lewy • prawy ×3","Hold A • release at 100%|Trzymaj A • puść przy 100%","Drive north ↑|Jedź na północ ↑","Stop for 3 seconds|Postój 3 sekundy","Hands apart • close|Rozsuń i połącz dłonie","Through gate >22 km/h|Przejedź ponad 22 km/h","Crew lock|Zamek ekipy","Creep at 3–9 km/h|Przejedź 3–9 km/h"]
const RUNS=[[5,1,0,1],[2,15,5,0],[4,3,4,8],[3,14,12,8],[13,11,5,11],[13,10,5,13],[4,9,12,4],[15,6,15,0],[8,12,3,14],[7,4,3,7],[6,10,13,0],[14,9,1,13]]
# Intersections on dry streets, in 12 metre tiles. Northbound gates always have a southern approach.
const TRACKS=[
	[[1,-1],[3,-1],[3,-3],[3,-5]],
	[[-2,-1],[-6,-1],[-6,-5],[-10,-5]],
	[[0,1],[2,1],[3,1],[4,1]],
	[[-1,1],[-2,1],[-3,1],[-3,2]],
	[[4,0],[8,0],[8,-6],[13,-6]],
	[[0,-2],[0,-9],[5,-9],[5,-16]],
	[[-1,-1],[-2,-1],[-2,-2],[-3,-2]],
	[[2,0],[5,0],[5,-4],[8,-4]],
	[[-4,0],[-4,-1],[-5,-1],[-5,-2]],
	[[0,1],[-2,1],[-2,2],[0,2]],
	[[-4,0],[-4,-6],[-10,-6],[-10,-9]],
	[[2,1],[2,2],[4,2],[8,2]]]
var id=0
var charge=0.
var phase=0
var code=0
var module
var lamp
var hit_time=0.
var progress=0.
var clean=true
func setup(a,v):
	id=v.id-40
	module=Node3D.new()
	v.marker.target.add_child(module)
	var ink=a.island
	for side in [-1,1]:
		var color=["ffa149","56ecc7","b895ff","f4768d"][id%4]
		var at=Vector3(2.28*side,0,0)
		ink.shape(module,at+Vector3.UP*1.63,Vector3(.095,3.26,.14),"27324b")
		for n in 4:
			ink.shape(module,at+Vector3.UP*(.33+n*.77),Vector3(.14,.37,.18),color)
		ink.shape(module,at+Vector3.UP*3.3,Vector3(.33,.31,.36),color,"gem")
		ink.shape(module,at+Vector3(-.25*side,3.48,0),Vector3(.86,.12,.17),color).rotation.z=-.42*side
		for i in 4:
			ink.shape(module,Vector3(side*1.72,.035,(i-1.5)*.88),Vector3(.14,.024,.72),color)
	ink.combine(module,"gates81_"+str(id%4))
	lamp=ink.shape(v.marker.target,Vector3(0,3.46,0),Vector3(.25,.095,.15),"ffbb50")
func locate(step):
	code=RUNS[id][step]
	charge=0.
	phase=0
	progress=0.
	var tile=TRACKS[id][step]
	return Vector3(tile[0]*12,0,tile[1]*12)
func lock_mask(a,v):
	# A crew may run a mission without the lobby coordinator.
	if v.partners.is_empty(): return 3
	return 1 if a.waves.net.me<v.partners.min() else 2
func label(a,v):
	var txt=TASKS[code]
	if code==14:
		txt="L + R • solo|L + R • solo" if v.partners.is_empty() else ("Hold left • crew|Trzymaj lewy • ekipa" if lock_mask(a,v)==1 else "Hold right • crew|Trzymaj prawy • ekipa")
	var short=txt.split("|")[0 if a.english else 1]
	if code in [2,3,4,8,9,11,12,14]: short+=" %d%%"%int(progress*100.)
	if id in [1,7] and clean: short+="  ◆"
	return short
func assess(a,v,dt,p,hit,h,valid):
	var c=a.city
	var speed=absf(c.speed)
	var dist=c.pos.distance_to(v.goal)
	hit_time=maxf(0.,hit_time-dt)
	if c.impact>2.5 and hit_time<=0:
		hit_time=1.
		clean=false
		if id==1: v.remaining=maxf(0.,v.remaining-8.)
	if id==7 and speed>3.5: clean=false
	var green=fmod(c.time if a.street.shared.live else v.time,3.)<1.6
	lamp.scale.x=.15+2.7*progress
	var tone="ff5858" if code==6 and not green else ("ffbe52" if code==9 and progress<1. else "43ffd5")
	lamp.material_override=a.island.paint(tone)
	v.marker.halo.material_override=lamp.material_override
	if dist>3.6 or not valid[0] or not valid[1]:
		progress=0.
		phase=0
		charge=0.
		return false
	var sustain=false
	var duration=1.
	match code:
		0: sustain=not c.foot and speed<.14 and dist<1.; duration=.55
		1: return not c.foot and c.speed<-.6 and c.speed>=-3.8
		2: sustain=p&3==3 and speed<.28
		3:
			if hit&3:
				phase=phase+1 if (hit&3)==[1,2,1][phase] else 0
			progress=float(phase)/3.
			if phase==3: phase=0; return true
			return false
		4:
			var dir=v.goal+Vector3.UP*1.5-a.cam.global_position
			sustain=c.foot and (dir.length()<.58 or -a.cam.global_basis.z.dot(dir.normalized())>.81)
			duration=1.3
		5: return not c.foot and speed>=3.06 and speed<=5.
		6: return green and speed<.24 and hit&4!=0
		7: return c.foot and speed>1.3
		8:
			if not p&1: phase=0
			elif hit&2: phase+=1
			progress=phase/3.
			return phase>=3
		9:
			if p&4:
				charge+=dt
				if charge>2.25: charge=0.
				progress=clampf(charge/1.4,0,1)
			else:
				var complete=charge>=1.4
				charge=0.
				progress=0.
				return complete
			return false
		10: return not c.foot and c.speed>1 and cos(c.yaw)>.86
		11: sustain=speed<.15; duration=3.
		12:
			if (a.xr and h[0].distance_to(h[1])>.67) or (not a.xr and p&3==3):
				phase=1
				progress=.5
			return phase==1 and ((a.xr and h[0].distance_to(h[1])<.28) or (not a.xr and not p&3))
		13: return not c.foot and speed>6.12
		14:
			var mask=lock_mask(a,v)
			sustain=(p&mask)==mask
			duration=1.4
		15: return not c.foot and speed>=.84 and speed<=2.5
	progress=clampf(progress+dt/duration,0,1) if sustain else 0.
	return progress>=1.
