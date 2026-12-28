extends RefCounted

const Atlas=preload("res://scripts/atlas.gd")
const Contact=preload("res://scripts/contact118.gd")
const COUNT=36
const Score=preload("res://scripts/score125.gd")
var score
var saved=0
var practice=false
var lang=true
var demo=false

func checkpoint(j):
	if not score or score.dead or score.stage<=saved: return
	var old=j.snapshot()
	j.data["relay125_%d_%d"%[id,branch]]=score.stage
	if j.commit(old): saved=score.stage

func resume_score(j):
	saved=int(j.data.get("relay125_%d_%d"%[id,branch],0))
	score.setup(id,branch,seed_id,saved)
	score.practice=practice
	step=score.stage
	value=score.dial()

var moving=[]
var hunter=preload("res://scripts/stalker130.gd").new()
const Grip=preload("res://scripts/grip136.gd")
var poses=[Grip.new(),Grip.new()]
func tool_index():
	if id==1 or not score: return 2
	return {"G":5,"W":10,"B":7,"T":1,"C":3,"R":6,"V":6,"D":4,"P":0,"S":9}.get(score.kind(),2)

var tools=[Contact.new(),Contact.new()]
var id=1
var branch=0
var step=0
var errors=0
var age=0.
var still=0.
var last=7
var value=0.
var solved=false
var armed=false
var rack
var reader
var lever
var lamps=[]
var tabs=[]
var guard
var logbook=[]
var capture=false
var ticks=0
var waiting=0.
var bad_flash=0.
var seed_id=0

static func available(j,k):
	return k>=0 and k<COUNT and (k<30 or j.has("lock"+str(k-30)))

func mount(a,k):
	id=k
	lang=a.english
	# The normal trail places the roaming enemy on its first movement
	# tick. Until then its model would overlap the camera at (0,0,0).
	a.world.monster.hide()
	practice=a.setting("short_reach")
	seed_id=int(a.journal.data.seed)%997+k
	hunter.setup(k,seed_id)
	rack=Node3D.new()
	a.world.add_child(rack)
	rack.position=Vector3(0,1.18,-.93)
	var ink=a.island
	var frame=Node3D.new()
	rack.add_child(frame)
	ink.shape(frame,Vector3.ZERO,Vector3(1.34,.46,.115),"101b32")
	ink.shape(frame,Vector3(0,.238,0),Vector3(1.37,.028,.154),"f4b65d")
	for side in [-1,1]:
		ink.shape(frame,Vector3(side*.56,-.58,0),Vector3(.048,1.13,.09),"354665")
		ink.shape(frame,Vector3(side*.65,0,.068),Vector3(.024,.44,.03),"a6e2fc")
		var tab=ink.shape(rack,Vector3(side*.23,-.14,.18),Vector3(.24,.11,.14),"37eed1" if side<0 else "ffbf57")
		tabs.append(tab)
	for i in 7:
		var x=(i-3)*.153
		lamps.append(ink.shape(rack,Vector3(x,.08,.066),Vector3(.124,.052,.022),"3a5068"))
		for j in 3:
			ink.shape(frame,Vector3(x+(j-1)*.042,.157,.064),Vector3(.009,.025 if j!=1 else .054,.012),"bad7ee")
	ink.combine(frame,"signal120")
	lever=Node3D.new()
	rack.add_child(lever)
	lever.position=Vector3(0,.22,0)
	ink.shape(lever,Vector3.UP*.15,Vector3(.022,.31,.025),"bdd5f7")
	for s in [-1,1]:
		ink.shape(lever,Vector3(.085*s,.31,0),Vector3(.24,.02,.025),"ffbf57").rotation.z=.62*s
	reader=Label3D.new()
	rack.add_child(reader)
	reader.position=Vector3(0,-.014,.078)
	reader.visible=a.xr
	reader.font_size=42
	reader.pixel_size=.00124
	reader.modulate=Color("f1e7c2")
	reader.outline_size=5
	guard=Node3D.new()
	rack.add_child(guard)
	guard.position=Vector3(-1.3,-1.18,-3.6)
	ink.shape(guard,Vector3.UP*.88,Vector3(.68,1.8,.72),"131025","roof")
	ink.shape(guard,Vector3.UP*1.71,Vector3(.42,.54,.42),"17172c","gem")
	for s in [-1,1]: ink.shape(guard,Vector3(s*.091,1.74,.204),Vector3(.07,.025,.045),"ff6162")
	guard.hide()
	if id>1:
		for i in 4:
			moving.append(ink.shape(rack,Vector3.ZERO,Vector3.ONE,["eab064","82dcd9","e9e9fc","fa958c"][i],"gem" if i==3 else "box"))

		for part in moving: part.hide()

func model():
	if not score or score.dead: return
	var op=score.kind()
	for i in moving.size():
		var m=moving[i]
		var sign_x=-1 if i%2==0 else 1
		m.visible=i<2
		m.rotation=Vector3.ZERO
		m.position=Vector3(.32*sign_x,.35,.01)
		m.scale=Vector3(.12,.12,.1)
		match op:
			"W","D":
				var level=value if op=="W" else score.count+value
				if i==1: level=-value if op=="W" else score.count-value
				m.position.y+=level*.035
				if op=="D": m.scale.y=.12+level*.07
			"B":
				m.rotation.z=sign_x*value*age
				m.scale.x=.32
			"S","T","R","V":
				m.position.x=sign_x*.28+value*.055
				m.rotation.z=value*.17*sign_x
			"C":
				m.scale.x=.25
				m.rotation.z=.7*sign_x if int(value)&(1<<i) else 0.
			"P":
				m.scale.y=.05+score.fill*.29
				m.position.y=.26+m.scale.y/2
			"G":
				m.visible=i<=score.count
				m.position=Vector3(sign_x*(.3+.045*i),.29+i*.069,0)
				m.rotation.z=-sign_x*.58
				m.scale=Vector3(.056,.146,.05)

func hint():
	if not branch: return "←   /   →"
	if score and not solved and not score.dead: return score.text(lang)
	if step==0: return "◀  %d  ▶     →    %d"%[int(value),-2 if branch==1 else 2]
	if step==1: return "×   "+("→" if branch==1 else "←")
	return "●   "+("←" if branch==1 else "→")

func fail():
	errors+=1
	bad_flash=.7
	still=0.
	step=0
	value=0.
	waiting=0.

func run_rule(dt,p,hit,x):
	if step==0:
		if hit:
			value+=1 if hit==2 else -1
			if absf(value)>3: fail()
			elif value==(-2 if branch==1 else 2): step=1
	elif step==1:
		if hit==3-branch:
			step=2
			waiting=0.
		elif hit: fail()
	else:
		waiting+=dt
		if hit==branch: solved=true
		elif hit or waiting>3.+minf(errors,3): fail()

func simulate(dt,p,x=0.):
	if solved or dt<=0 or dt>.1: return
	ticks+=1
	age+=dt
	still+=dt
	bad_flash=maxf(0,bad_flash-dt)
	var hit=p&~last
	last=p
	if capture: logbook.append([ticks,p,x,step,errors,branch])
	if p==0: armed=true
	if not armed: return
	if hit: still=0.
	if not branch:
		if hit in [1,2]:
			branch=hit
			if id>1:
				score=Score.new()
				score.setup(id,branch,seed_id)
				score.practice=practice
		return
	if score:
		var change=score.tick(dt,p,hit)
		if change<0:
			errors+=1
			bad_flash=.7
		step=score.stage
		solved=change==2
		value=score.dial()
		return
	run_rule(dt,p,hit,x)

func show(a):
	model()
	var tint="37eed1" if branch==1 else "ffbf57"
	lever.rotation.z=clampf(-value*.26,-1.,1.)
	for i in 7:
		lamps[i].material_override=a.island.paint("ff6162" if bad_flash>0 else (tint if i==3+roundi(value) else "3a5068"))
	for i in 2:
		var teaching=demo and not branch and i==int(age/1.6)%2 and fmod(age,1.6)<.8
		tabs[i].position.z=.14 if last&(1<<i) or teaching else .18
	guard.visible=hunter.state!=hunter.PATROL
	guard.position=hunter.position
	guard.rotation.z=.12*sin(hunter.clock*7.) if not a.setting("quiet_effects") else 0.
	if hunter.active():
		lever.rotation.z=1.1 if hunter.side==1 else -1.1
		reader.text="!   ○   /   "+("→" if hunter.side==1 else "←")
		return
	reader.text="%02d   /   %02d"%[id,step+1]

func lines(a):
	if hunter.active():
		return ["!",hunter.notice(a.english),"○    /    "+("E →" if hunter.side==1 else "Q ←") if not a.xr else "○   /   "+("→" if hunter.side==1 else "←"),"",""]
	if demo and not branch:
		return ["SIGNAL  /  %02d"%id,a.waves.localize("Grip and release|Chwyć i puść"),["←  Q","○","E  →","○"][int(age/.8)%4],"",""]
	var caption="TUNE • Cut the line / divert" if a.english else "STROJENIE • Odetnij / zwab"
	if id>1:
		caption=Score.NAMES[id].split("|")[int(not lang)]
		if score: caption+="   %d/%d"%[mini(step+1,score.pattern.length()),score.pattern.length()]
		else: caption+= "   ◈ / ◇"
	var action="Q  ←     →  E" if not a.xr else "L  ←     →  R"
	var head="SIGNAL  /  %02d"%id
	if hunter.state==hunter.SUSPECT: head=hunter.notice(a.english)
	return [head,Atlas.PATHS[id][int(a.english)],caption,hint(),action+"    ◇ "+str(errors)]

func play(a,dt,axis,palms,grips,tracked,accept):
	var p=0
	if not a.xr: p=int(Input.is_key_pressed(KEY_Q))+2*int(Input.is_key_pressed(KEY_E))
	else:
		for i in 2:
			var point=a.rig.global_transform*(palms[i]-Vector3.UP*a.offset)
			var local=rack.to_local(point)
			var blocked=local.z<-.06 or absf(local.x)>.95
			tools[i].sample(local,grips[i],tracked[i],tabs[i].position,blocked,.36 if a.setting("short_reach") else .26)
			var pose=poses[i].update(tool_index(),local,tabs[i].position,grips[i],tracked[i] and not blocked,dt)
			if tools[i].held and not a.tracking66.ports[i].control:
				a.hands[i].global_position=rack.to_global(pose)
			if tools[i].held: p|=1<<i
	# A and left/right also work with one controller. A alone chooses right.
	if accept: p=1 if axis.x<-.2 else 2
	var watch=hunter.state
	var stable=not a.xr or tracked[0] or tracked[1]
	var result=hunter.update(dt,p,stable)
	if hunter.state==hunter.WARN and watch!=hunter.WARN and not a.setting("low_sound"):
		a.sound.fx(5,guard.global_position)
	if result<0:
		if score:
			score.reset()
			errors+=1
		else: fail()
	if not stable or hunter.sync_time>0. or hunter.active() or result:
		armed=false
		last=p
		show(a)
		return
	var edge=p&~last
	var prior=errors
	var prev=step
	var before=branch
	simulate(dt,p,axis.x)
	if score and before==0: resume_score(a.journal)
	if score and prev!=step: checkpoint(a.journal)
	if (edge or errors!=prior) and not solved and before:
		var hand=1 if (edge&2) else 0
		hunter.sense(tabs[hand].position,edge,value,score.kind() if score else "",errors!=prior)
	if prev!=step and not a.setting("low_sound"): a.sound.ring(step%4,rack.global_position)
	show(a)
	if solved: finish(a)

func finish(a):
	var j=a.journal
	var old=j.snapshot()
	j.data.erase("relay125_%d_%d"%[id,branch])
	j.data["signal120"]=id*2+branch-1
	if not j.commit(old):
		a.notice("Błąd zapisu","Save failed")
		solved=false
		if score: resume_score(j)
		return
	a.route120=branch
	a.walk.resumed=true
	if branch==1: a.walk.shield=10.
	else: a.walk.decoy=12.
	rack.queue_free()
	a.instrument=null
	a.release_hands()
