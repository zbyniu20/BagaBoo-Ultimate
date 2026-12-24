extends RefCounted

# Every step owns its completion condition. Starting another activity never
# grants a payout. The journal stores completed chapters, not live encounters.
const Lang=preload("res://scripts/locale_book.gd")
const Coast=preload("res://scripts/coast.gd")
const Nav=preload("res://scripts/harbor_map.gd")
const Gear=preload("res://scripts/phantoms33.gd")
enum { SEARCH, TRACE, ESCORT, HUNT, DRIVE, HANDOFF, EVADE }
const STORY=[
	["Zaginiony rejestr","The missing ledger"],["Świadek z portu","Harbour witness"],["Miasto po północy","After midnight"]]
const STORYLINE=[
	["Odszukaj rejestr i przechwyć sygnał nadawcy.","Recover the ledger and trace its sender."],
	["Ocal świadka przed widmami. Zawieź go do kryjówki.","Defend the witness and drive to the safe house."],
	["Przebij się przez blokadę i zamknij wyrwę w mieście.","Run the blockade and seal the breach."]]
const SIDE=[["Włamanie do skarbca","Vault break-in"],["Łowca widm","Spectre hunt"],["Przewóz świadka","Witness transfer"],["Kruchy ładunek","Fragile freight"]]
const ORDER=[[SEARCH,TRACE],[HUNT,ESCORT,HANDOFF],[DRIVE,HUNT,EVADE],[SEARCH,EVADE],[HUNT],[ESCORT,HANDOFF],[DRIVE,HANDOFF]]
const PAY=[240,390,690,185,210,165,275]
const TEXT=[
	["Odszukaj turkusowe drzwi. Zbadaj zaplecze.","Find the mint door and search the back rooms."],
	["Stań pieszo w sygnale na 3 s","Stay on foot in the signal for 3 s"],
	["Podejdź pieszo do świadka i naciśnij A","Approach the witness on foot and press A"],
	["Wysiądź przy znaczniku. Odeprzyj widma.","Step out at the marker and repel the spectres."],
	["Przejedź przez 3 bramki. Unikaj zderzeń.","Drive through 3 gates. Avoid collisions."],
	["Zatrzymaj auto w strefie odbioru","Stop your vehicle at the drop-off"],
	["Zgub patrol na 5 s i dotrzyj do celu","Lose the patrol for 5 s and reach the drop"]]
const WEAPON_INFO=[["Precyzyjny strzał • 22 m","Precision shot • 22 m"],["Wachlarz trafień • 10 m","Wide burst • 10 m"],["Zamraża pobliskie widma na 2 s • 6 m","Freeze nearby spectres for 2 s • 6 m"]]
var gear=Gear.new()
var nav=Nav.new()
var patrol_nav=Nav.new()
var pursuer=preload("res://scripts/tide.gd").new()
var roll:=0
var job:=-1
var phase:=0
var step:=-1
var district:=0
var remaining:=0.
var wait:=0.
var integrity:=3
var grace:=0.
var lost:=0.
var captured:=0.
var index:=0
var checkpoints:=[]
var target:=Vector3.ZERO
var address:=Vector3.ZERO
var pin:Node3D
var witness:Node3D
var patrol:Node3D
var ring:Node3D
var pay:=0
var ready:=false
var passenger:=false
var base:=Vector3.ZERO
var east:=Vector3.RIGHT
var north:=Vector3.FORWARD

func build(w,app):
	gear.build(w)
	var selected=app.journal.data.get("weapon33",0)
	if typeof(selected) in [TYPE_INT,TYPE_FLOAT] and int(selected) in range(3): gear.equipped=int(selected)
	pin=w.ink.shape(w,Vector3.ZERO,Vector3(.61,.96,.61),"fb90c4","gem")
	ring=Node3D.new()
	w.add_child(ring)
	for i in 16:
		var a:=i*TAU/16.
		w.ink.shape(ring,Vector3(cos(a)*2.,.04,sin(a)*2.),Vector3(.17,.05,.62),"fb90c4").rotation.y=-a
	for s in [-1,1]:
		w.ink.shape(ring,Vector3(s*2.,1.61,0),Vector3(.08,3.2,.08),"ffbf57")
	w.ink.combine(ring,"ring33")
	witness=Node3D.new()
	w.add_child(witness)
	w.ink.shape(witness,Vector3.UP*1.07,Vector3(.64,.86,.46),"c57947")
	w.ink.shape(witness,Vector3.UP*1.74,Vector3(.58,.57,.53),"192c41","gem")
	w.ink.shape(witness,Vector3(0,1.77,.246),Vector3(.4,.1,.057),"37eed1")
	for s in [-1,1]:
		w.ink.shape(witness,Vector3(.18*s,.37,0),Vector3(.21,.76,.25),"24354b")
		w.ink.shape(witness,Vector3(.39*s,1.2,0),Vector3(.16,.76,.22),"704731")
	w.ink.combine(witness,"witness33")
	patrol=app.crew.vehicle(w,true,2)
	w.ink.shape(patrol,Vector3.UP*1.57,Vector3(1.37,.19,.3),"ff6162")
	clear_visuals()

func clear_visuals():
	for n in [pin,patrol,witness,ring]: n.hide()
	gear.stop()

func cancel(c):
	clear_visuals()
	job=-1
	step=-1
	passenger=false
	c.reserved33=false

func chapter(j)->int:
	var n:=0
	while n<3 and j.has("case33_"+str(n)): n+=1
	return n

func options(app)->Array:
	var en=int(app.english)
	var n:=chapter(app.journal)
	var out=[app.line("Zakończ zlecenie • wolna gra","Cancel job • free roam") if job>=0 else app.line("Swobodna gra","Free roam")]
	out.append(app.line("Fabuła","Story")+"  "+("✓  " if n==3 else "%d/3  "%(n+1))+Lang.word(STORY[n%3][en]))
	for i in 4: out.append(Lang.word(SIDE[i][en])+"  +$%d"%PAY[i+3])
	for i in 3: out.append(("✓  " if gear.equipped==i else "")+Lang.word(Gear.NAME[i][en]))
	out.append(app.street.life.Words.t("city"))
	return out

func describe(app,i:int)->String:
	var en=int(app.english)
	if i==9: return app.street.life.Words.t("overview")
	if i>=6: return Lang.word(WEAPON_INFO[i-6][en])
	if i==0: return app.line("Zwiedzaj budynki • znajdź ukryte skrytki","Explore buildings • find hidden caches")
	if i==1: return Lang.word(STORYLINE[chapter(app.journal)%3][en])
	return Lang.word(TEXT[ORDER[i+1][0]][en])

func completed_runs(j)->int:
	var count=j.data.get("runs33",0)
	return clampi(int(count),0,99999) if typeof(count) in [TYPE_INT,TYPE_FLOAT] else 0

func choose(app,i:int):
	var c=app.city
	if app.street.night.paired: return
	if i==9:
		app.go("life34")
		return
	if i>=6 and i<=8:
		var before=app.journal.snapshot(c)
		app.journal.data.weapon33=i-6
		if app.journal.commit(before,c):
			gear.equipped=i-6
			app.go("cases33",i)
		return
	if i==0:
		cancel(c)
		app.go("")
		return
	if i not in range(1,6): return
	if job>=0 or not app.street.night.idle(app) or app.street.night.apps.task>=0:
		app.notice("Najpierw zakończ bieżące zadanie","Finish your current activity first")
		return
	job=chapter(app.journal)%3 if i==1 else i+1
	phase=0
	passenger=false
	c.reserved33=true
	app.street.night.pin(-1)
	# Jobs start close to the current district and always clear of the flood strip.
	district=Coast.district(c.pos)
	base=c.pos.snapped(Vector3(12,1,12))
	base.x=clampf(base.x,-312.,312.)
	base.z=clampf(base.z,-384.,12.)
	if absf(base.x)<=72 and base.z> -108: base.z=0.
	roll=app.journal.total("case33_")+completed_runs(app.journal)
	east=Vector3.RIGHT*(1. if base.x<0 else -1.)
	if job>=3 and roll%2==1: east=-east
	north=Vector3.FORWARD if base.z> -192 else Vector3.BACK
	pay=PAY[job]
	remaining=300. if job<3 else 190.
	integrity=3
	begin_step(app)
	app.go("")

func begin_step(app):
	clear_visuals()
	step=ORDER[job][phase]
	wait=0.
	grace=0.
	lost=0.
	captured=0.
	index=0
	ready=false
	match step:
		SEARCH:
			var best:=INF
			for i in range(-4,5):
				for j in range(-4,5):
					var x:=int(base.x/12.)+i
					var z:=int(base.z/12.)+j
					if not Coast.building(x,z): continue
					var spot:=Vector3(x*12+6,0,z*12+6)
					if Coast.basin(spot): continue
					var score:=spot.distance_to(base+east*(18 if job==0 else 30))
					if score<best:
						address=spot
						best=score
			target=address+Vector3.BACK*3.35
		TRACE: target=base-east*12
		HUNT:
			target=base+east*12
			if job==2: target=checkpoints.back()
		ESCORT:
			target=base+east*12
			witness.position=target
			witness.show()
		DRIVE:
			var mid:=base+east*24
			match roll%3 if job>=3 else 0:
				0: checkpoints=[base+east*12,base+east*36,base+east*36+north*12]
				1: checkpoints=[base+north*12,mid+north*12,mid+north*24]
				2: checkpoints=[mid,mid+north*24,base-east*12+north*24]
			target=checkpoints[0]
		HANDOFF: target=base-east*36
		EVADE:
			target=base-east*36
			patrol.position=app.city.pos.snapped(Vector3(12,1,12))+east*12
			patrol.position.x=clampf(patrol.position.x,-348.,348.)
			patrol.position.z=clampf(patrol.position.z,-420.,36.)
			patrol.show()
	pin.position=target+Vector3.UP*2.7
	pin.show()
	ring.position=target
	ring.visible=step!=SEARCH

func advance(app):
	if job<0: return
	if phase+1<ORDER[job].size():
		phase+=1
		begin_step(app)
		return
	var c=app.city
	var before=app.journal.snapshot(c)
	var j=app.journal
	if job<3: j.data.marks["case33_"+str(job)]=true
	else: j.data.runs33=mini(99999,completed_runs(j)+1)
	c.coins=mini(100000000,c.coins+pay)
	if not j.commit(before,c):
		ready=true
		return
	app.notice("Zlecenie wykonane  +$%d"%pay,Lang.word("Job complete")+"  +$%d"%pay)
	cancel(c)

func use(app)->bool:
	if job<0: return false
	if step==ESCORT and app.city.foot and app.city.pos.distance_to(target)<2.05:
		passenger=true
		advance(app)
		return true
	return step!=SEARCH

func tick(app,dt:float,tracked:bool):
	if job<0: return
	var c=app.city
	if app.street.night.paired:
		cancel(c)
		return
	if ready:
		if not app.journal.failed: advance(app)
		return
	remaining-=dt
	grace=maxf(0.,grace-dt)
	var p:Vector3=c.pos
	var distance:=p.distance_to(target)
	pin.rotation.y+=dt
	if passenger:
		witness.visible=c.foot
		if c.foot:
			witness.position=p+Vector3.BACK.rotated(Vector3.UP,c.yaw)*1.48
			witness.visible=Coast.sight(p,witness.position)
	if step==DRIVE and c.impact>2.8 and grace<=0:
		grace=1.5
		integrity-=1
	if remaining<=0 or integrity<=0 or captured>=2.6 or (gear.active and gear.shield<=0):
		cancel(c)
		app.notice("Zlecenie przerwane • spróbuj ponownie","Job failed • try again")
		return
	match step:
		TRACE:
			wait=wait+dt if c.foot and distance<1.8 else 0.
			if wait>=3.: advance(app)
		ESCORT: witness.rotation.y=atan2(p.x-target.x,p.z-target.z)
		DRIVE:
			if not c.foot and distance<2.6:
				index+=1
				if index==3: advance(app)
				else:
					target=checkpoints[index]
					pin.position=target+Vector3.UP*2.7
					ring.position=target
		HANDOFF:
			if not c.foot and distance<2.6 and absf(c.speed)<.5: advance(app)
		HUNT:
			if not gear.active and c.foot and distance<3.:
				gear.begin(target,int(job==2))
				pin.hide()
				ring.hide()
			if gear.active:
				gear.tick(app,dt,tracked)
				if gear.kills>=3: advance(app)
		EVADE:
			var seen:bool=p.distance_to(patrol.position)<17. and Coast.sight(patrol.position,p)
			lost=0. if seen else minf(5.,lost+dt)
			captured=captured+dt if seen and p.distance_to(patrol.position)<2.7 else 0.
			pursuer.pos=patrol.position
			pursuer.flooded=c.flooded
			var goal:Vector3=p if seen else patrol_nav.next(pursuer,p)
			var next:Vector3=patrol.position.move_toward(goal,dt*3.2)
			if Coast.passage(next,false,c.flooded):
				patrol.rotation.y=atan2(patrol.position.x-next.x,patrol.position.z-next.z)
				patrol.position=next
			if not c.foot and distance<3 and lost>=5.: advance(app)

func hint(app)->String:
	var c=app.city
	var en=int(app.english)
	var text:String=Lang.word(TEXT[step][en])
	if gear.active:
		text=Lang.word(Gear.NAME[gear.equipped][en])+"  %d/3   ♥ %d    "%[gear.kills,gear.shield]+(app.line("Prawy spust","Right trigger") if app.xr else "F")
		if not c.foot: text=Lang.word(TEXT[HUNT][en])
	elif step==DRIVE: text+="   %d/3  ♥ %d"%[index,integrity]
	elif step==TRACE: text+="  %.1f/3"%wait
	elif step==EVADE: text+="  %.1f/5"%lost
	if step in [DRIVE,HANDOFF,EVADE] and c.foot:
		text=app.line("Wróć do pojazdu • B → Wsiądź","Return to vehicle • B → Get in")
	elif step in [HUNT,ESCORT,TRACE,SEARCH] and not c.foot and c.pos.distance_to(target)<8.:
		text=app.line("Zatrzymaj się • B → Wysiądź","Stop • B → Get out")
	var dst:Vector3=c.parking if c.foot and step in [DRIVE,EVADE,HANDOFF] else target
	var aim:Vector3=nav.next(c,dst) if dst.distance_to(c.pos)>13. else dst
	var v:Vector3=app.rig.basis.inverse()*(aim-c.pos)
	var arrow:="→" if v.x>0 else "←"
	if absf(v.z)>absf(v.x): arrow="↑" if v.z<0 else "↓"
	return "%s   %s %d m    %ds"%[text,arrow,ceili(dst.distance_to(c.pos)),ceili(remaining)]
