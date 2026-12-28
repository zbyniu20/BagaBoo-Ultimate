extends RefCounted

# L keeps the cross-city getaway. R trades driving for a circuit on foot
# which returns to the parked vehicle. All state belongs to this run only.
const Map=preload("res://scripts/coast.gd")
const Lang=preload("res://scripts/locale_book.gd")
const GETAWAY=[
	[4,2,1,3,0],[4,2,5,0,1],[4,1,2,0,5],[4,0,3,2,4],
	[4,5,3,1,2],[4,2,0,4,3],[4,1,4,2,0],[4,5,2,3,1],
	[4,3,0,2,5],[4,2,3,5,4],[4,0,1,3,2],[4,1,5,0,3]]
const CIRCUIT=[
	[1,2,3,0],[2,3,0,1],[3,0,1,2],[0,1,2,3],
	[3,1,2,0],[0,2,3,1],[1,3,0,2],[2,0,1,3],
	[2,1,3,0],[3,2,0,1],[0,3,1,2],[1,0,2,3]]
const PROMPTS=[
	["On foot • L escape by car / R vault +45","Pieszo • L odjazd / R sejf +45","Zu Fuß • L Autoflucht / R Tresor +45","A pie • L huir en coche / R caja +45","À pied • L fuite en auto / R coffre +45","Te voet • L vluchtauto / R kluis +45","A piedi • L fuga in auto / R caveau +45","A pé • L fugir de carro / R cofre +45"],
	["On foot","Pieszo","Zu Fuß","A pie","À pied","Te voet","A piedi","A pé"],
	["Dial • L− R+ then A","Tarcza • L− R+ potem A","Rad • L− R+ dann A","Dial • L− R+ y A","Cadran • L− R+ puis A","Schijf • L− R+ dan A","Disco • L− R+ poi A","Disco • L− R+ e A"],
	["Transfer • keep a grip","Przekaż • nie puszczaj obu","Übergabe • immer greifen","Pasa • mantén un agarre","Passe • garde une prise","Geef door • blijf grijpen","Passa • tieni una presa","Passe • mantenha a pega"],
	["Release both","Puść oba","Beide loslassen","Suelta ambos","Relâche les deux","Laat beide los","Rilascia entrambi","Solte os dois"],
	["Pressure • L+ R− release in range","Ciśnienie • L+ R− puść w zakresie","Druck • L+ R− im Bereich loslassen","Presión • L+ R− suelta en la zona","Pression • L+ R− relâche dans la zone","Druk • L+ R− los in de zone","Pressione • L+ R− rilascia in zona","Pressão • L+ R− solte na faixa"],
	["Shutter • A once per ●","Śluza • A raz na ●","Tor • A einmal pro ●","Puerta • A una vez por ●","Sas • A une fois par ●","Sluis • A eenmaal per ●","Porta • A una volta per ●","Porta • A uma vez por ●"],
	["Get out • B","Wysiądź • B","Aussteigen • B","Baja • B","Descends • B","Stap uit • B","Scendi • B","Saia • B"],
	["Brake + A","Hamuj + A","Bremsen + A","Frena + A","Freine + A","Rem + A","Frena + A","Freie + A"],
	["On foot • A","Pieszo • A","Zu Fuß • A","A pie • A","À pied • A","Te voet • A","A piedi • A","A pé • A"],
	["Drive through","Przejedź","Durchfahren","Pasa en coche","Traverse en voiture","Rijd erdoor","Attraversa in auto","Passe de carro"],
	["Stop • hold A","Zatrzymaj • trzymaj A","Stopp • A halten","Para • mantén A","Arrête-toi • maintiens A","Stop • houd A vast","Fermati • tieni A","Pare • segure A"],
	["On foot • L","Pieszo • L","Zu Fuß • L","A pie • L","À pied • L","Te voet • L","A piedi • L","A pé • L"],
	["On foot • L+R","Pieszo • L+R","Zu Fuß • L+R","A pie • L+R","À pied • L+R","Te voet • L+R","A piedi • L+R","A pé • L+R"]]
var id
var circuit=false
var path=[]
var dial=0
var count=0
var grip_stage=0
var pressure=0.
var steady=0.
var cycle=-1
var timer=0.
func _init(index): id=index
func text(a,key):
	return PROMPTS[key][Lang.index if Lang.index>=2 else int(not a.english)]

func plan(start):
	# A square must have two open north-south streets. Some avenues are
	# blocked by joined buildings. Check both crossings and avoid the basin.
	var x=Vector3.RIGHT*12.*(-1 if start.x>0 else 1)
	var z=Vector3.BACK*12.*(-1 if start.z> -192 else 1)
	for dx in [x,-x]:
		for dz in [z,-z]:
			var clear=true
			for from in [start,start+dx]:
				for i in 13:
					var here=from+dz*(i/12.)
					if not Map.passage(here,true,true):
						clear=false
						break
			if clear:
				var points=[start+dx,start+dx+dz,start+dz]
				if id%2: points.reverse()
				return [start]+points+[start]
	return [start,start+x,start+2*x,start+x,start]

func reset():
	dial=0
	count=0
	grip_stage=0
	pressure=0.
	steady=0.
	cycle=-1
	timer=0.

func lock_at(step): return CIRCUIT[id][step-1]
func level(): return 1+int(id/4)
func number(): return 1+posmod(id*3+count*2,7)
func band(): return 25.+15.*(id%4)
func transfer():
	var side=1+posmod(id+count,2)
	return [side,3,3-side,0][grip_stage]
func open(): return fmod(timer,2.)<.85 and int(timer/2.)!=cycle
func solve(lock,p,hit,dt):
	timer+=dt
	match lock:
		0:
			if hit==1: dial=posmod(dial-1,8)
			if hit==2: dial=posmod(dial+1,8)
			if hit==4 and dial==number(): count+=1
		1:
			if p==transfer():
				grip_stage+=1
				if grip_stage==4:
					grip_stage=0
					count+=1
			elif p==0: grip_stage=0
		2:
			if p==1 or p==2: pressure=clampf(pressure+dt*(47. if p==1 else -47.),0.,100.)
			steady=steady+dt if p==0 and pressure>=band() and pressure<=band()+14. else 0.
			if steady>.42:
				pressure=0.
				steady=0.
				count+=1
		3:
			if hit==4:
				if open():
					cycle=int(timer/2.)
					count+=1
				elif fmod(timer,2.)>=.85: count=0
	return count>=level()

func hint(a,lock):
	var tail="   %d/%d"%[count,level()]
	match lock:
		0: return text(a,2)+"  %d → %d"%[dial,number()]+tail
		1: return (text(a,4) if grip_stage==3 else text(a,3)+"  "+["","L","R","L+R"][transfer()])+tail
		2: return text(a,5)+"  %d%%  [%d–%d]"%[pressure,band(),band()+14.]+tail
		_: return text(a,6)+("  ●" if open() else "  ×")+tail

func play(a,v,p,hit,valid,dt,distance):
	var prompt=text(a,0)
	var near=distance<4.
	var ready=near and a.city.foot and valid[0] and valid[1]
	if special:
		branch110(a,v,p,hit,dt,ready,distance)
		return
	var tint="37eed1"
	if v.step==0:
		if ready and hit in [1,2]:
			circuit=hit==2
			if circuit: path=plan(v.goal)
			v.next(a)
			return
	else:
		var lock=lock_at(v.step)
		if not ready: reset()
		elif solve(lock,p,hit,dt):
			if v.step==4: v.bonus=45
			v.next(a)
			return
		prompt=hint(a,lock)
		if lock==3 and not open(): tint="ff6162"
		if not a.city.foot: prompt=text(a,1)
	if near and not a.city.foot: prompt=text(a,7)
	v.marker.halo.material_override=a.island.paint(tint)
	var local=a.cam.global_basis.inverse()*(v.goal-v.pos)
	var arrow=("→" if local.x>0 else "←") if absf(local.x)>absf(local.z) else ("↑" if local.z<0 else "↓")
	v.desc="%s %dm  %d/5  %ds\n%s"%[arrow,distance,v.step+1,v.remaining,prompt]

# Three optional operation rules use the existing safe four-corner route.
const Harbor=preload("res://scripts/harbor135.gd")
var approach135=1
var effect135=0
var witness135=Vector3.ZERO
var sheltered135=false
var follower135
var safe135=Vector3.ZERO
var special=false
var exposed=0.
func branch110(a,v,p,hit,dt,ready,distance):
	var label="L bridge / R quay • A auto|L most / R port • A auto"
	timer+=dt
	var action=false
	if v.step==0:
		if ready and hit in [1,2,4]:
			circuit=true
			approach135=2 if hit==2 else 1
			effect135=Harbor.current(a.journal,2 if id==0 else 1)
			witness135=v.goal
			safe135=v.goal
			if id==1:
				a.street.citizen(v.marker,3,true)
				follower135=a.street.people.pop_back()
				follower135.global_position=v.goal
			path=Harbor.route(plan(v.goal),approach135,effect135)
			v.next(a)
			return
	else:
		match id:
			0:
				var tape=[1,2,2,1] if v.step%2 else [2,1,1,2]
				label=("Convoy • replay|Konwój • odtwórz")
				if approach135==2: tape.reverse(); tape[0]=3-tape[0]; tape[3]=3-tape[3]
				var cursor=int(timer/(.82 if effect135==6 else .65))%7
				if cursor<4: label=a.waves.localize(label)+" "+("L" if tape[cursor]==1 else "R")
				else: label=a.waves.localize(label)+" ?"
				if ready and hit:
					count=count+1 if hit==tape[count] else 0
					action=count==4
			1:
				var result=Harbor.current(a.journal,1)
				if hit==1: sheltered135=true
				if hit==2: sheltered135=false
				var seek=v.pos if not sheltered135 and exposed==0 else safe135
				if witness135.distance_to(v.pos)>8.: seek=safe135
				if Map.sight(witness135,seek):
					witness135=witness135.move_toward(seek,dt*(3.7 if Harbor.current(a.journal,0)==5 else 3.1))
				if is_instance_valid(follower135):
					follower135.global_position=witness135
					follower135.visible=witness135.distance_to(v.pos)>1.
					if follower135.visible: follower135.rotation.y=atan2(seek.x-witness135.x,seek.z-witness135.z)
				var beam=fmod(timer,3.)<(.45 if result in [5,6] else 1.15 if result==4 else .85)
				if not sheltered135 and beam and distance>2. and absf(a.city.speed)>.3: exposed=1.5
				exposed=maxf(0.,exposed-dt)
				label="× • stop|× • stój" if beam or exposed else "● • escort A|● • eskorta A"
				if sheltered135: label="R • call witness|R • przywołaj"
				action=not sheltered135 and not beam and exposed==0 and ready and hit==4
			2:
				label="L lift / R fan|L winda / R nawiew"
				if ready:
					pressure=clampf(pressure+dt*(float(p==1)-float(p==2))*75.,0.,100.)
					steady=steady+dt if absf(pressure-20.*v.step)<9. and p==0 else 0.
					action=steady>=(.28 if effect135==6 else .45)
					if hit==4 and approach135==2:
						pressure=maxf(0.,pressure-10.)
		if action:
			safe135=v.goal
			count=0
			v.next(a)
			return
	var extra=["  %d/4"%count,"","  %d → %d"%[pressure,20*v.step]][id]
	if v.step>0 and id==1: extra="  L / R  %dm"%witness135.distance_to(v.pos)
	var delta=a.cam.global_basis.inverse()*(v.goal-v.pos)
	var aim=("→" if delta.x>0 else "←") if absf(delta.x)>absf(delta.z) else ("↑" if delta.z<0 else "↓")
	v.desc=aim+" %dm   %d/5   "%[distance,v.step+1]+a.waves.localize(label)+extra
