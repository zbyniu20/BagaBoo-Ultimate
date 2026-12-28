extends RefCounted

# A port day spans three 80 second shifts. Away from the waterfront there
# are no agents to advance. Re-entry samples the same continuous schedule.
const DAY=240.
const TTL=600
const ENDS=[
	["Workshop|Warsztat","Signals|Sygnalizacja","Passengers|Pasażerowie","Ferry cargo|Ładunek promu"],
	["Light|Światło","Alarm|Alarm","Fans|Nawiew","Lift|Winda"],
	["Car ferry|Prom aut","Parts|Części","Emergency lane|Pas służb","Convoy|Konwój"]]
const JOBS=["⚙","◆","✉","!","$","≈"]
const CHOICE=[
	["L power / R evacuation|L prąd / R ewakuacja","L workshop / R signals|L warsztat / R światła","L passengers / R cargo|L pasażer / R ładunek"],
	["L mains / R bypass|L sieć / R obejście","L lights / R alarm|L lampy / R alarm","L fans / R lift|L nawiew / R winda"],
	["L quay / R road|L molo / R droga","L ferry / R parts|L prom / R części","L service / R convoy|L służby / R konwój"]]
var group=[]
var labels=[]
var modes=[0,0,0]
var age=0.
var location=-1
var sub=0.
var tick_at=0.
var seed_id=0
var repair_wait=0.
var dirty=false

static func seconds(j,i):
	if not j.data.has("outcome109_"+str(i)): return 0
	return int(j.data.get("power135_"+str(i),TTL))

static func current(j,i):
	return int(j.data.get("outcome109_"+str(i),0)) if seconds(j,i)>0 else 0

static func district(p):
	if absf(p.z+192.)>66.: return -1
	var index=roundi(p.x/144.)+1
	if index<0 or index>2 or absf(p.x-144.*(index-1))>65.: return -1
	return index

static func post(i):
	return Vector3(144.*(i-1),0,-192.)

static func position_at(i,role,s,mode,now):
	# Two different horizontal pavements per profession. No diagonal
	# shortcuts through joined lots. Switch only at the common entrance.
	var turn=16.+role*1.6
	var time=now+s%31+role*5.7
	var trip=floori(time/turn)
	# Assign a new shift at the common entrance, never mid-leg.
	var shift=posmod(floori((trip*turn-s%31-role*5.7)/80.),3)
	var night=posmod(trip+role+shift,2)
	var z=-24.+12.*(role%3)
	var lane=1.96 if role<3 else -1.96
	var orientation=1 if (night+role+mode)%2 else -1
	var distance=6.+((mode+role*3+i+shift)%4)*2.
	var phase=fposmod(time,turn)/turn
	var fraction=minf(1.,minf(phase,1.-phase)*2.5)
	return post(i)+Vector3((role-2)*4.+distance*fraction*orientation,0,z+lane)

func refresh(j):
	for i in 3: modes[i]=current(j,i)

func create(app):
	var st=app.street
	for i in 6:
		st.citizen(app.world,[2,3,0,1,3,2][i],true)
		var node=st.people.pop_back()
		var tag=Label3D.new()
		node.add_child(tag)
		tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		tag.position.y=2.
		tag.pixel_size=.007
		tag.font_size=42
		tag.modulate=Color("ffdb88")
		labels.append(tag)
		group.append(node)
		node.hide()

func tick(app,dt):
	var j=app.journal
	if dt<=0 or app.paused: return
	if app.street.shared.live:
		for n in group: n.hide()
		location=-1
		return
	age+=dt
	sub+=dt
	if sub>=1.:
		sub-=1.
		j.data["shift135"]=int(age)%240
		for i in 3:
			var left=seconds(j,i)
			if not left: continue
			dirty=true
			j.data["power135_"+str(i)]=left-1
			if left==1: app.street.restore_grid(app.world)
	var pos=app.city.pos
	var i=district(pos)
	if i<0:
		if location>=0:
			for n in group: n.hide()
		location=-1
		return
	repair_wait=maxf(0.,repair_wait-dt)
	if i==0 and modes[0]==3 and repair_wait<=0 and not app.city.foot and absf(app.city.speed)<.25 and pos.distance_to(post(0))<4. and app.city.damage34>0:
		var old=j.snapshot(app.city)
		j.data["damage34_"+str(app.city.vehicle)]=app.city.damage34-1
		repair_wait=2.
		if j.commit(old,app.city):
			app.city.damage34-=1
			app.notice("Warsztat • naprawa","Workshop • repaired")
	if group.is_empty(): create(app)
	location=i
	tick_at-=dt
	if tick_at>0: return
	tick_at=.033
	var mode=modes[i]
	for role in 6:
		var n=group[role]
		var at=position_at(i,role,seed_id,mode,age)
		var distance=pos.distance_squared_to(at)
		var visible=distance<38*38 and distance>1.3
		var previous=n.position
		if visible and n.visible:
			var step=at-previous
			# A live service change may alter the route. Walk to it.
			if step.length_squared()>.00001: n.rotation.y=signf(step.x)*PI/2
			n.position=previous.move_toward(at,.14)
		else: n.position=at
		n.visible=visible
		if not visible: continue
		labels[role].text=["☀ ","◐ ","☾ "][int(age/80.)%3]+JOBS[role]+"  "+("◆" if mode else "○")
		labels[role].visible=distance<14*14
		var moving=previous.distance_squared_to(n.position)>.00001
		for k in 4:
			n.get_child(k+1).rotation.x=.36*sin(age*7+role+PI*(k/2+k%2)) if moving else 0.

func setup(j):
	seed_id=int(j.data.seed)
	age=float(j.data.get("shift135",0))
	refresh(j)

static func route(base,choice,effect):
	var path=base.duplicate()
	if (choice==2)!=(effect in [4,6]): path.reverse()
	return path
