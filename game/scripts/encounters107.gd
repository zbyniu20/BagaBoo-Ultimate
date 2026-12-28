extends RefCounted

# A playable overture to a normal route, or a relay of three short encounters.
const Atlas=preload("res://scripts/atlas.gd")
const ROUTES=[1,5,10,15,20,25]
const ACTS=[
	"Tune antenna • tap L/R|Dostrój antenę • klikaj L/R",
	"Graft • hold then release|Szczepienie • trzymaj i puść",
	"Ballast • hold L/R, then stop|Balast • trzymaj L/R i puść",
	"Storm • connect in order|Burza • łącz po kolei",
	"Shadow • move sideways|Cień • przesuń się w bok",
	"Clock • stop each on ●|Zegar • zatrzymaj na ●"]
const THREAT=["Conductor • release|Konduktor • puść","Gardener • stay still|Ogrodnik • stój","Double • opposite grip|Dubler • drugi chwyt"]
const PALETTE=["56ecdf","95d26a","ffa765","ae8af2","ff6287","f7dc82"]
var world=0
var branch=0
var step=0
var previous=3
var value=0.
var age=0.
var calm=0.
var evasion=0.
var faults=0
var victory=false
var echo=0
var warning=0.
var cooldown=5.
var code=-1
var leg=0
var stand
var moving
var stalker
var ticks=0
var noise=0.
var copied=0

static func itinerary(n):
	# A finite versioned list avoids typing arbitrary external data or profile keys.
	if n not in range(12): return []
	var order=[n%6,(n+1+n/6)%6,(n+3+n/6)%6]
	return order

static func tag(n):
	return "E1-%02d-%d"%[n,(7*n+3)%10] if n in range(12) else ""

static func parse_tag(token):
	for n in 12:
		if token==tag(n): return n
	return -1

static func resume_leg(j,n):
	if n not in range(12): return 0
	var key="baton111_"+tag(n)
	var result=j.data.get(key,0)
	if typeof(result) not in [TYPE_FLOAT,TYPE_INT] or (result!=1 and result!=2): return 0
	return int(result)

func mount(a,k,n=-1,index=0):
	world=k
	code=n
	leg=index
	stand=Node3D.new()
	a.world.add_child(stand)
	stand.position=Vector3(0,1.21,-1.7)
	var ink=a.island
	var tint=PALETTE[k]
	ink.shape(stand,Vector3(0,-.4,0),Vector3(1.48,.08,.51),"182338")
	moving=Node3D.new()
	stand.add_child(moving)
	match k:
		0:
			ink.shape(moving,Vector3.ZERO,Vector3(.048,.86,.06),tint)
			for s in [-1,1]:
				ink.shape(moving,Vector3(.19*s,.25,0),Vector3(.51,.045,.04),"faf6c5").rotation.z=.62*s
		1:
			ink.shape(stand,Vector3(0,-.25,0),Vector3(.42,.3,.42),"995632","pole")
			for s in [-1,1]:
				ink.shape(moving,Vector3(.16*s,.06,0),Vector3(.2,.65,.18),tint,"gem").rotation.z=-.6*s
		2:
			ink.shape(moving,Vector3.ZERO,Vector3(1.22,.04,.05),"badcea")
			for s in [-1,1]: ink.shape(moving,Vector3(.52*s,-.08,0),Vector3(.21,.21,.23),tint,"pole")
		3:
			for i in 4:
				ink.shape(stand,Vector3(i*.33-.5,0,0),Vector3(.2,.57,.27),tint,"pole")
			ink.shape(moving,Vector3(0,.35,0),Vector3(.11,.11,.11),"ffee91","gem")
		4:
			ink.shape(stand,Vector3.ZERO,Vector3(1.29,.74,.05),"f4d189")
			ink.shape(moving,Vector3(0,0,.056),Vector3(.28,.44,.03),"24193a","roof")
			ink.shape(moving,Vector3(0,.21,.056),Vector3(.15,.16,.03),"110d23","gem")
		5:
			for i in 12:
				var t=TAU*i/12.
				ink.shape(stand,Vector3(sin(t),cos(t),0)*.35,Vector3(.05,.06,.05),tint)
			ink.shape(moving,Vector3(0,.15,0),Vector3(.045,.3,.05),"ffffce")
	stalker=Node3D.new()
	stand.add_child(stalker)
	ink.shape(stalker,Vector3.ZERO,Vector3(.79,1.61,.71),"100d20","roof")
	for s in [-1,1]: ink.shape(stalker,Vector3(.121*s,.18,.29),Vector3(.11,.06,.1),"ff8764")
	stalker.hide()

func clear_step():
	value=0.
	step=0
	calm=0.
	ticks=0

func fault():
	faults+=1
	clear_step()

func in_window():
	return fmod(age,2.)<.85

func simulate(dt,p,x):
	if victory: return
	var hit=p&~previous
	previous=p
	age+=dt
	if not branch:
		if hit in [1,2]: branch=hit
		return
	var predator=world%3
	if warning>0:
		warning-=dt
		var safe=[p==0,p==0 and absf(x)<.1,p==3-echo][predator]
		evasion=evasion+dt if safe else 0.
		if evasion>=.24 or warning<=0:
			if evasion<.24: fault()
			warning=0.
			calm=0.
			cooldown=5.+mini(faults,4)
		return
	# Signal changes draw the conductor. Moving the vine stirs the
	# gardener. The double keeps a memory of the last grip.
	if predator==0 and hit: noise+=.26
	elif predator==1 and (p or absf(x)>.1): noise+=dt*1.6
	elif predator==2 and hit in [1,2]:
		if copied and copied!=hit: noise+=.64
		copied=hit
	cooldown-=dt
	if cooldown<=0 or noise>1.15:
		noise=0.
		evasion=0.
		warning=2.+.35*mini(faults,4)
		echo=copied if copied else branch
		calm=0.
		return
	var direction=1 if branch==2 else -1
	match world:
		0:
			if hit in [1,2]:
				value+=1 if hit==2 else -1
				if absf(value)>4.: fault()
			victory=value==direction*3
		1:
			if p==branch: value+=dt
			elif value>0:
				if not p and value>=.58 and value<=1.5: victory=true
				else: fault()
			if value>1.5: fault()
		2:
			value+=dt*(int(p==2)-int(p==1))
			value=clampf(value,-1.,1.)
			calm=calm+dt if not p and absf(value-.56*direction)<.145 else 0.
			victory=calm>=.42
		3:
			if hit:
				if hit==[branch,3-branch,3-branch,branch][step]: step+=1
				else: fault()
			victory=step==4
		4:
			value=clampf(value+x*dt,-1.,1.)
			calm=calm+dt if absf(value-direction*.65)<.12 and p==branch else 0.
			victory=calm>.36
		5:
			if hit:
				if hit==(branch if step==0 else 3-branch) and in_window() and int(age/2.)+1>ticks:
					step+=1
					ticks=int(age/2.)+1
				else: fault()
			victory=step==2

func cue(a):
	var side="L" if branch==1 else "R"
	var line=a.waves.localize(ACTS[world])
	if not branch: line=a.waves.localize("L • shield / R • decoy|L • osłona / R • wabik")
	elif warning>0:
		line="! "+a.waves.localize(THREAT[world%3])+("  "+("R" if echo==1 else "L") if world%3==2 else "")+" %.1f"%warning
	else:
		match world:
			0: line+="   %d → %d"%[value,3 if branch==2 else -3]
			1: line+="  "+side+"  %.1f / 0.6–1.5 s"%value
			2: line+="   %d → %d"%[value*100,56 if branch==2 else -56]
			3: line+=("  L R R L" if branch==1 else "  R L L R")+"  "+str(step)+"/4"
			4: line+="  %d → %d  "%[value*100,65 if branch==2 else -65]+side
			5: line+="  "+("●" if in_window() and int(age/2.)+1>ticks else "×")+"  "+("L" if (branch==1)==(step==0) else "R")
	if not a.xr: line=a.waves.Cues.keys(line)
	return line

func play(a,dt,axis,grips,valid):
	var p=0
	if a.xr:
		if not valid[0] or not valid[1]:
			previous=3
			calm=0.
			return
		p=int(grips[0]>.55)+2*int(grips[1]>.55)
	else: p=int(Input.is_key_pressed(KEY_Q))+2*int(Input.is_key_pressed(KEY_E))
	simulate(dt,p,axis.x)
	match world:
		0: moving.rotation.z=-value*.32
		1: moving.scale=Vector3.ONE*(.5+value*.64)
		2: moving.rotation.z=-value*.68
		3: moving.position.x=step*.33-.5
		4: moving.position.x=value*.46
		5: moving.rotation.z=-PI*age
	stalker.visible=warning>0
	stalker.position=Vector3(1,0,-clampf(warning,.12,3.))
	if not victory: return
	var j=a.journal
	var snap=j.snapshot()
	j.data.marks["echo107_%d_%d"%[world,branch]]=true
	if code>=0:
		var baton="baton111_"+tag(code)
		if leg==2:
			j.data.marks["relay111_"+tag(code)]=true
			j.data.erase(baton)
		else: j.data[baton]=leg+1
	if not j.commit(snap):
		victory=false
		clear_step()
		a.notice("Błąd zapisu","Save failed")
		return
	a.sound.ring(3,a.rig.position)
	if code>=0:
		if leg<2: a.open_echo(itinerary(code)[leg+1],code,leg+1)
		else:
			a.enter(-1)
			a.notice(tag(code)+"  3/3 • Zmień role",tag(code)+"  3/3 • Swap roles")
		return
	stand.queue_free()
	if branch==1: a.walk.shield=8.
	else: a.walk.decoy=10.
	a.walk.resumed=true
	a.overture=null
	a.release_hands()
