extends RefCounted

enum {PATROL,SUSPECT,WARN,CHASE,SEARCH,CALM}
const TITLE=["Conductor|Konduktor","Gardener|Ogrodnik","Usher|Bileter","Archivist|Archiwistka","Double|Dubler","Watchmaker|Zegarmistrz"]
const SIGNS=["ϟ","♧","⇄","▥","◐","◷"]
var species=0
var state=PATROL
var side=1
var timer=0.
var still=0.
var hold=0.
var alert=0.
var serial=0
var seen=Vector3.ZERO
var position=Vector3.ZERO
var losses=0
var wins=0
var help=false
var sync_time=0.
var seed_id=0
var previous=0
var rhythm=0.
var clock=0.
var old_time=-5.
var echo=false
var hint_time=0.
var pattern155=[]
var prefix155=0
var last155=0
var tactic155=0
var repel155=0

func warn155():
	var l=side
	var r=3-side
	pattern155=[[l,r],[r,l],[l,l],[r,r],[l,r,l],[r,l,r]][species]
	prefix155=0
	last155=0
	tactic155=posmod(seed_id+serial+species+losses+previous,3)

func counter155(p):
	var hit=p&~last155
	last155=p
	if not hit or prefix155>=pattern155.size(): return false
	if hit==pattern155[prefix155]: prefix155+=1
	else: prefix155=int(hit==pattern155[0])
	if prefix155<pattern155.size(): return false
	repel155+=1
	return true

func symbols():
	var s=""
	for i in range(prefix155,pattern155.size()): s+="← " if pattern155[i]==1 else "→ "
	return s

func setup(k,s):
	species=k/5 if k<30 else k-30
	seed_id=s
	position=Vector3(-1.3,-1.18,-3.6)

func observed(p,amount,op):
	if p==0: return false
	var result=false
	match species:
		0: result=p!=previous
		1: result=op in ["G","D","P"]
		2: result=absf(amount)>1.
		3: result=op in ["C","P","T"]
		4: result=previous==p
		5: result=absf(clock-old_time-rhythm)<.12
	previous=p
	rhythm=clock-old_time
	old_time=clock
	return result

# Only a physical contact, never the player transform, supplies a trace.
func sense(point,p,amount,op,broken):
	if sync_time>0 or (state!=PATROL and not (broken and echo and state in [SUSPECT,CALM])): return
	var sensed=observed(p,amount,op)
	if not sensed and not broken: return
	serial+=1
	seen=point
	side=1 if point.x<0 else 2
	echo=not broken
	timer=.34+.055*((seed_id+serial)%5)
	state=SUSPECT
	still=0.
	hold=0.

func result(ok):
	if ok:
		wins+=1
		if wins>=2:
			help=false
			losses=0
	else:
		losses+=1
		wins=0
		help=losses>=2

func active():
	return state in [WARN,CHASE]

func update(dt,p,stable=true):
	if not stable:
		sync_time=.45
		return 0
	if sync_time>0:
		sync_time=maxf(0.,sync_time-dt)
		return 0
	clock+=dt
	timer=maxf(0.,timer-dt)
	match state:
		PATROL:
			position.x=sin(clock*.65)*2.
		SUSPECT:
			position.x=move_toward(position.x,seen.x,dt*1.6)
			if timer==0.:
				if echo:
					state=CALM
					timer=.6
				else:
					state=WARN
					warn155()
					alert=1.8+.12*((serial+seed_id)%5)+(1.25 if help else 0.)
					timer=alert
		WARN,CHASE:
			still=still+dt if p==0 else 0.
			hold=hold+dt if p==3-side else 0.
			if counter155(p) or still>=.92 or hold>=.38:
				if hold>=.38: seen.x=-seen.x*7.
				state=SEARCH
				timer=1.1
				result(true)
				return 1
			if state==WARN and timer==0:
				state=CHASE
				timer=.85
			elif state==CHASE:
				var approach=Vector3(seen.x,-1.18,-.54)
				if timer>.37: approach.x+=(tactic155-1)*1.48
				position=position.move_toward(approach,dt*(3.3+species*.38))
				if timer==0:
					result(false)
					state=SEARCH
					timer=1.55
					return -1
		SEARCH:
			position=position.move_toward(Vector3(seen.x,-1.18,-2.5),dt*4.)
			if timer==0:
				state=CALM
				timer=.7
		CALM:
			position=position.move_toward(Vector3(-1.3,-1.18,-3.6),dt*5.)
			if timer==0: state=PATROL
	return 0

func notice(en):
	var name=TITLE[species].split("|")[int(not en)]
	if not active(): return "◇  "+name
	return "!  "+name+"  %.1f  "%timer+("Release / hold " if en else "Puść / trzymaj ")+("→" if side==1 else "←")
