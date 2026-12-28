extends RefCounted

# A separate local operation. The existing city drives, road rules and wallet
# remain authoritative. Choices are committed before marking the next waypoint.
const Harbor=preload("res://scripts/harbor135.gd")
const DISTRICTS=["Pier|Molo","Tunnel|Tunel","Docks|Doki"]
const TASKS=["L power / R evacuation|L prąd / R ewakuacja","L workshop / R ferry|L warsztat / R prom","L escort / R cargo|L eskorta / R ładunek"]
const FINALE=["Repair • hold L|Napraw • trzymaj L","Alarm • stop, tap A|Alarm • stań i naciśnij A","Escort • walk with R|Eskorta • idź z R","Cargo • hold both|Ładunek • oba chwyty"]
var id=0
var state=0
var hold=0.
var key=""
func setup(j,i):
	id=i
	key="grid109_"+str(id)
	state=clampi(int(j.data.get(key,0)),0,6)
func spot():
	var offset=[-144,0,144][id]
	var tile=[[0,0],[24,0],[0,-24],[48,12],[12,-36],[-36,-24],[24,-48]][state]
	return Vector3(offset+tile[0],0,tile[1]-192)
func title(a):
	return a.waves.localize(DISTRICTS[id])+"   "+a.waves.localize(Harbor.CHOICE[id][state] if state<3 else FINALE[state-3])
func act(a,p,hit,dt,near):
	if not near or not a.city.foot:
		hold=0.
		return false
	var j=a.journal
	var next=state
	if state<3:
		if hit not in [1,2]: return false
		next=2*state+hit
	else:
		var good=[p==1,absf(a.city.speed)<.2 and hit==4,p==2 and absf(a.city.speed)>.15,p==3][state-3]
		hold=hold+dt if good else 0.
		if not good or (state!=4 and hold<.45): return false
		next=0
	var snap=j.snapshot(a.city)
	if state>=3:
		var sign_key="outcome109_%d_%d"%[id,state]
		if not j.has(sign_key): a.city.coins+=90
		j.data.marks[sign_key]=true
		j.data["outcome109_"+str(id)]=state
		j.data["power135_"+str(id)]=Harbor.TTL
	j.data[key]=next
	if not j.commit(snap,a.city): return false
	state=next
	a.street.restore_grid(a.world)
	hold=0.
	return true
func tick(a,v,p,hit,dt):
	var old=state
	var near=v.pos.distance_to(v.goal)<4.
	if act(a,p,hit,dt,near):
		a.sound.ring(3,v.pos)
		if old>=3:
			v.leave(a)
			v.toast(a.waves.localize(Harbor.ENDS[id][old-3])+" ✓   600s")
			return
		v.goal=spot()
		v.marker.target.position=v.goal
	var rel=a.cam.global_basis.inverse()*(v.goal-v.pos)
	var arrow=("→" if rel.x>0 else "←") if absf(rel.x)>absf(rel.z) else ("↑" if rel.z<0 else "↓")
	v.desc=arrow+" %dm  "%rel.length()+(a.waves.localize("Exit car|Wysiądź") if near and not a.city.foot else title(a))
