extends RefCounted
# Reliable controls are independent of the legacy station challenge.
# Position, voice playback and privacy remain on the existing group channels.
enum {ROAM, SEEK, INFECTION, ESCAPE, LAVA, HUNT, RESCUE, PORT, RACE, EXHIBIT}
const EN:=["Free Roam","Hide & Seek","Infection","Escape Together","Floor is Lava","Monster Hunt","Rescue","Scary GTA","Workshop race","Monster exhibition"]
const PL:=["Eksploracja","Chowany","Infekcja","Wspólna ucieczka","Gorąca lawa","Łowcy","Ratunek","Scary GTA","Wyścig z warsztatu","Wystawa potworów"]
const Course=preload("res://scripts/course.gd")
const Lab29=preload("res://scripts/menagerie.gd")
const SIZE:=60
const RACE_SIZE:=SIZE+Course.BYTES
const EXHIBIT_SIZE:=SIZE+12
var course:=PackedByteArray()
var plan:={}
var models:={}
var mine:=0
var racers:={}
var verified:={}
var winner:=0
func load_track(j)->bool:
	course=Course.read_slot(j,layout)
	plan=Course.decode(course)
	return not plan.is_empty()
func post(which:int)->Vector3:
	return Course.cell(plan.marks[which])+Vector3.BACK*8
func progress29(id:int)->int:
	return 2 if marked&bit(id) else 1
func race(dt:float,map):
	if elapsed<3.: return
	if elapsed>180.:
		result=2
		return
	for id in crew_at:
		var at:Vector3=crew_at[id]*Vector3(1,0,1)
		var prev:Vector3=racers.get(id,post(0))
		var gap:float=elapsed-verified.get(id,3.)
		if not at.is_finite() or at.distance_to(prev)>minf(2.4,.48+gap*6.): continue
		if not map.clear(prev,at): continue
		racers[id]=at
		verified[id]=elapsed
		if at.distance_to(post(progress29(id)))>.63: continue
		if marked&bit(id):
			winner=id
			result=1
			return
		marked|=bit(id)

const BOARD:=93
const INPUT:=94
var kind:=0
var difficulty:=1
var layout:=0
var epoch:=1
var serial:=0
var seen:={}
var next:=0
var vote:=false
var menu_id:=-1
var votes:=0
var live:=false
var result:=0
var elapsed:=0.
var variant:=0
var marked:=0
var switches:=0
var crew_at:={}
var driving:=0
var using:=0
var noise:=0
var signals:={}
var last_noise:=Vector3.ZERO
var memory:=0.
var hunters:=[Vector3(-9,0,-10),Vector3(9,0,-10)]
var haunt:=0
var task:=0
var first:=0
var hold:=0.
var escape:=Vector3(0,0,-14)
var last_use:={}
var grace:={}
var next_fx:=14.
var inputs:=0

func name_for(pl:bool)->String: return (PL if pl else EN)[kind]
func bit(id:int)->int: return 1<<(id-1)
func count(mask:int)->int:
	var total:=0
	for k in 6: total+=(mask>>k)&1
	return total

func reset():
	epoch+=1
	course.clear()
	plan={}
	models.clear()
	racers.clear()
	verified.clear()
	winner=0
	beacon=0
	helped=0
	relics=0
	pressure=0.
	previous_use=0
	edge=0
	missing=0.
	lock_until=0.
	saved=0
	vote=false
	votes=0
	live=false
	next=0
	result=0
	elapsed=0.
	marked=0
	switches=0
	driving=0
	using=0
	noise=0
	task=0
	hold=0.
	memory=0.
	next_fx=14.
	haunt=0
	inputs=0
	signals.clear()
	crew_at.clear()
	grace.clear()
	last_use.clear()
	hunters=[Vector3(-9,0,-10),Vector3(9,0,-10)]

func consent(g,allowed:bool):
	if live or (kind==PORT and not allowed): return
	vote=not vote
	if g.me==1: votes=(votes|1) if vote else (votes&~1)
	next=0

func start(g,allowed:bool)->bool:
	if live or g.me!=1 or not vote or g.count<2 or votes!=g.full() or (kind==PORT and not allowed): return false
	if kind==RACE and (course.is_empty() or plan.is_empty()): return false
	if kind==EXHIBIT:
		models[1]=mine
		for i in range(1,g.count+1):
			if not models.has(i): return false
	seats=g.count
	variant=randi_range(1,65535)
	first=1+variant%g.count
	marked=bit(first) if kind in [SEEK,INFECTION,RESCUE] else 0
	live=true
	next=0
	return true

func input_for(id:int,flags:int):
	var mask:=bit(id)
	using=(using|mask) if flags&1 else (using&~mask)
	noise=(noise|mask) if flags&2 else (noise&~mask)
	driving=(driving|mask) if kind==PORT and flags&4 else (driving&~mask)
	signals[id]=(flags>>4)&3

func packet(g,t:int)->PackedByteArray:
	var b:=PackedByteArray()
	if t<next or g.count<2 or not g.world: return b
	next=t+(125 if live else 650)
	serial+=1
	b.resize(SIZE)
	if kind==EXHIBIT and vote: b.encode_u16(57,mine)
	if g.me==1 and live:
		if kind==RACE: b.append_array(course)
		if kind==EXHIBIT:
			b.resize(EXHIBIT_SIZE)
			for i in range(1,g.count+1): b.encode_u16(SIZE+2*(i-1),models[i])
		b[59]=winner
	b[0]=BOARD if g.me==1 else INPUT
	b[1]=g.count
	b.encode_u32(2,g.world)
	b.encode_u32(6,serial)
	b.encode_u32(10,epoch)
	b[14]=kind
	b[15]=difficulty
	b[16]=layout
	b[17]=votes if g.me==1 else int(vote)
	b[18]=int(live)
	b[19]=inputs
	if g.me!=1: return b
	b[20]=marked
	b[21]=switches
	b[22]=driving
	b[23]=result
	b[24]=first
	b[25]=task
	b[26]=haunt
	b.encode_u16(27,variant)
	b.encode_u32(29,roundi(elapsed*1000.))
	for i in 2:
		for j in 3: b.encode_s16(33+i*6+j*2,roundi(hunters[i][j]*100.))
	for id in range(1,g.count+1): b[44+id]=signals.get(id,0)
	b[51]=clampi(roundi(hold*10.),0,255)
	b[52]=beacon
	b[53]=helped
	b[54]=relics
	b[55]=roundi(pressure*10.)
	b[56]=saved
	return b

func receive(g,id:int,b:PackedByteArray,allowed:bool)->bool:
	if b.size() not in [SIZE,RACE_SIZE,EXHIBIT_SIZE] or id<1 or id>g.count or id==g.me or b[1]!=g.count or b.decode_u32(2)!=g.world: return false
	var seq:=b.decode_u32(6)
	var rev:=b.decode_u32(10)
	if seq<=seen.get(id,0) or rev<epoch or b[14]>EXHIBIT or b[15]>2 or b[16]>2 or b[18]>1: return false
	if not g.world or not rev: return false
	var ext:=id==1 and b[18]==1
	var expected:=RACE_SIZE if ext and b[14]==RACE else EXHIBIT_SIZE if ext and b[14]==EXHIBIT else SIZE
	if b.size()!=expected or b[59]>g.count: return false
	var same:=rev==epoch and kind==b[14] and difficulty==b[15] and layout==b[16]
	if g.me==1:
		if b[0]!=INPUT or not same or b[17]>1 or b[19]>63: return false
		if not live:
			if kind==EXHIBIT and b[17]:
				var model:=b.decode_u16(57)
				if Lab29.unpack(model).is_empty(): return false
				models[id]=model
			votes=(votes|bit(id)) if b[17] else (votes&~bit(id))
		elif b[18]:
			if b[19]&8: reset()
			else: input_for(id,b[19])
		elif not b[17]: reset()
	else:
		if id!=1 or b[0]!=BOARD or b[17]>g.full() or b[20]>g.full() or b[21]>15 or b[22]>g.full() or b[23]>2 or b[25]>6 or b[26]>3: return false
		if b[52]>3 or b[53]>g.full() or b[54]>g.full() or b[55]>15 or b[56]>g.full(): return false
		if rev==epoch and live and not b[18]: return false
		if b[18] and (not same or not vote or b[17]!=g.full() or (b[14]==PORT and not allowed) or b[24]<1 or b[24]>g.count): return false
		for i in 6:
			if absi(b.decode_s16(33+2*i))>1900 or b[45+i]>3: return false
		if ext and b[14]==RACE:
			var track:=b.slice(SIZE)
			if live and course!=track: return false
			if not live:
				var decoded:=Course.decode(track)
				if decoded.is_empty(): return false
				course=track
				plan=decoded
			winner=b[59]
		if ext and b[14]==EXHIBIT:
			var parsed:={}
			for k in range(1,g.count+1):
				var code:=b.decode_u16(SIZE+2*(k-1))
				if Lab29.unpack(code).is_empty(): return false
				parsed[k]=code
			if live and parsed!=models: return false
			models=parsed
		if rev>epoch:
			reset()
			epoch=rev
		seats=g.count
		beacon=b[52]
		helped=b[53]
		relics=b[54]
		pressure=b[55]*.1
		saved=b[56]
		kind=b[14]
		difficulty=b[15]
		layout=b[16]
		votes=b[17]
		live=bool(b[18])
		marked=b[20]
		switches=b[21]
		driving=b[22]
		result=b[23]
		first=b[24]
		task=b[25]
		haunt=b[26]
		variant=b.decode_u16(27)
		elapsed=b.decode_u32(29)*.001
		for i in 2:
			for j in 3: hunters[i][j]=b.decode_s16(33+i*6+2*j)*.01
		for k in range(1,g.count+1): signals[k]=b[44+k]
		hold=b[51]*.1
	seen[id]=seq
	return true

func spot(i:int)->Vector3:
	var side:=1 if variant&1 else -1
	return [Vector3(-11*side,0,6),Vector3(11*side,0,-6),Vector3(-10*side,2.4,-9),Vector3(10*side,0,10)][i]

func duration()->float: return [720.,540.,360.][difficulty]
func lava()->bool: return kind==LAVA and elapsed>12. and fmod(elapsed-12.,18.)>10.-difficulty
func threats()->int: return 2 if kind in [ESCAPE,HUNT,RESCUE,PORT] and difficulty>0 else int(kind in [ESCAPE,HUNT,RESCUE,PORT])
func needs_rescue()->bool:
	return marked!=0 and kind in [ESCAPE,RESCUE]

func frozen(id:int)->bool:
	return bool(result or (kind==RACE and elapsed<3.) or (kind==SEEK and id==first and elapsed<15.) or (kind in [LAVA,RESCUE,ESCAPE] and marked&bit(id)))

# The host is the only writer. Task index changes rotate jobs even if several
# messages land in the same frame. One turn is consumed per action.
var beacon:=0
var helped:=0
var relics:=0
var pressure:=0.
var previous_use:=0
var edge:=0
var missing:=0.
var seats:=2
var lock_until:=0.
var saved:=0

func runner()->int: return 1+posmod(first-1+task,seats)
func scout()->int: return 1+runner()%seats
func station()->int:
	match kind:
		ROAM: return [[0,2,1],[1,0,3],[3,2,0]][layout][mini(2,task)]
		ESCAPE:
			# The opening two legs always visit both real levers, even with
			# only two players or a variant with repeating bits.
			var bit_index:=1 if task<2 else task+1
			return ((variant>>bit_index)&1)^int(task==1)^int(layout==2)
		RESCUE: return [0,3,2][layout]
		HUNT: return [0,3,1][layout]
		PORT: return [[0,1],[1,3],[3,0]][layout][task%2]
	return 0

func touched(id:int,i:int,r:=1.85)->bool:
	return crew_at.has(id) and crew_at[id].distance_to(spot(i))<r

func use_at(id:int,p:Vector3,map):
	if not using&bit(id) or elapsed<last_use.get(id,0.) or elapsed<lock_until: return
	last_use[id]=elapsed+.24
	match kind:
		ROAM:
			if task<3 and touched(id,station()):
				relics|=bit(id)
				task+=1
		SEEK:
			# A caught player can still release a false ping for the runners.
			if id!=first and marked&bit(id) and edge&bit(id): beacon=1+layout
		INFECTION:
			if not marked&bit(id) and touched(id,[0,3,2][layout]) and not helped&bit(id):
				helped|=bit(id)
				grace[id]=elapsed+5.
		PORT:
			if id!=runner() or not driving&bit(id) or not touched(id,station(),2.1): return
			if layout==1 and not (driving&bit(scout()) and p.distance_to(crew_at[scout()])<4.): return
			if layout==2 and not beacon: return
			advance_turn(id)
		ESCAPE:
			if task>=seats or marked&bit(id): return
			if id==scout() and (layout!=1 or touched(id,3)):
				beacon=1+station()
			if id==runner() and beacon and touched(id,station()):
				switches|=1<<station()
				advance_turn(id)
		HUNT:
			if id!=runner() or task>=6: return
			var partner:=scout()
			if not using&bit(partner) or not touched(partner,station()): return
			for i in threats():
				if p.distance_to(hunters[i])>=2.35 or not map.clear(p,hunters[i]): continue
				if layout==1 and hunters[i].distance_to(spot(3))>4.: continue
				if layout==2 and not noise&bit(partner): continue
				hunters[i]=Vector3(9*(2*i-1),0,-10)
				advance_turn(id)
				break

func advance_turn(id:int):
	helped|=bit(id)
	task+=1
	beacon=0
	lock_until=elapsed+.5

func aid_team(dt:float):
	if kind==PORT and layout==2 and using&bit(scout()) and touched(scout(),1): beacon=1
	if kind==ESCAPE and task>=seats and switches&3==3 and not switches&4:
		for id in crew_at:
			if not marked&bit(id) and using&bit(id) and touched(id,2): switches|=4
	if kind==RESCUE and saved and not switches&8:
		# The revived patient must be escorted. All members hold the shelter
		# together. Losing contact bleeds charge, it never consumes a player.
		var together:=not marked
		for id in crew_at:
			if not using&bit(id) or not touched(id,station(),2.6): together=false
		pressure=clampf(pressure+dt*(1. if together else -.5),0.,1.5)
		if pressure>=1.49:
			switches|=8
			helped=(1<<seats)-1
			for id in crew_at: grace[id]=elapsed+8.
	if kind==LAVA and lava():
		# A high rescuer can pull neighbours out during the next cool spell.
		for id in crew_at:
			if not marked&bit(id) and using&bit(id) and crew_at[id].y>=.34: saved|=bit(id)
	elif kind==LAVA and saved:
		for id in crew_at:
			if not saved&bit(id) or marked&bit(id): continue
			for other in crew_at:
				if marked&bit(other) and crew_at[id].distance_to(crew_at[other])<2.8:
					marked&=~bit(other)
					saved&=~bit(id)
					break

func guidance(me:int)->String:
	if kind==RACE:
		if result: return "★ #%d   %.2f s"%[winner,maxf(0.,elapsed-3.)] if winner else "×  177 s"
		if elapsed<3.: return "S    %d"%ceili(3.-elapsed)
		return "◆  →  F" if marked&bit(me) else "S  →  ◆"
	if kind==EXHIBIT: return "◇   %d / %d"%[me,seats]
	if needs_rescue(): return ""
	var names:=["I","II","III","×2"]
	var label:String=names[station()]
	var turn:="#%d"%runner()
	var guide:="#%d"%scout()
	match kind:
		ROAM: return "◆ %d/3  •  A %s"%[task,label] if task<3 else "◆◆◆  ✓  ∞"
		SEEK:
			if beacon and me==first: return "♫  "+names[beacon-1]
			if me!=first and marked&bit(me): return "A  ♫  →  "+names[layout]
		INFECTION:
			if not marked&bit(me) and not helped&bit(me): return "A  +5s  "+names[[0,3,2][layout]]
		ESCAPE:
			if task<seats:
				var where:=" ×2" if layout==1 else ""
				return guide+" A"+where+" → "+turn+" A "+(label if me==scout() or beacon else "?")+"  %d/%d"%[task,seats]
		RESCUE:
			if not marked and not switches&8: return "Σ A  "+label+"   %.1f/1.5"%pressure
		HUNT:
			return guide+" A "+label+["","  ≤4m","  ♫"][layout]+"  •  "+turn+" A  ☠   %d/6"%task
		PORT:
			return turn+" A "+label+[""," + "+guide+" ≤4m"," • "+guide+" A II "+("✓" if beacon else "")][layout]+"  %d/6"%task
	return ""

func stalk(dt:float,map):
	if elapsed>=next_fx:
		haunt=1+(variant+int(elapsed))%3
		next_fx=elapsed+14.+(variant+int(elapsed))%18
	elif next_fx-elapsed<11.: haunt=0
	memory=maxf(0.,memory-dt)
	for i in threats():
		var h:Vector3=hunters[i]
		var tick:=fmod(elapsed+variant%19+4.*i,24.)
		var target:=spot((int(elapsed/6.)+i+variant)%4)
		var best:=INF
		if memory>0.: target=last_noise+Vector3(i*1.6,0,i)
		for id in crew_at:
			if marked&bit(id): continue
			var p:Vector3=crew_at[id]
			var d:=h.distance_to(p)
			if noise&bit(id) and d<14.:
				last_noise=p
				memory=5.
			if d<best and map.clear(h,p) and (d<2. or (not map.hidden_at(p) and d<8.+difficulty*3.)):
				target=p
				best=d
		if i and best<INF: target=target.lerp(escape,.17)
		if best==INF and memory>0.:
			target=last_noise+Vector3(sin(elapsed+i*PI),0,cos(elapsed+i*PI))*minf(2.,5.-memory)
		if tick<2. and best>3. and memory<=0.: continue
		if tick>22. and best<5.: target=h+(h-target)
		var speed:=1.15+difficulty*.49 if kind!=PORT else 3.8+difficulty
		hunters[i]=map.pursue(h,target,speed*dt)
		for id in crew_at:
			if marked&bit(id) or elapsed<grace.get(id,6.) or hunters[i].distance_to(crew_at[id])>.94 or not map.clear(hunters[i],crew_at[id]): continue
			grace[id]=elapsed+5.
			if kind in [PORT,HUNT]:
				task=maxi(0,task-1)
				beacon=0
			else: marked|=bit(id)
			hunters[i]=Vector3(9*(2*i-1),0,-10)
			break

func step(g,dt:float,map):
	if not live or g.me!=1 or result: return
	if crew_at.size()!=g.count:
		missing+=dt
		if missing>4.: reset()
		return
	seats=g.count
	missing=0.
	edge=using&~previous_use
	previous_use=using
	elapsed+=dt
	if kind==RACE:
		race(dt,map)
		return
	if kind==EXHIBIT: return
	var at_exit:=0
	var old:=marked
	for id in crew_at:
		var p:Vector3=crew_at[id]
		if frozen(id): continue
		if p.distance_to(escape)<2.4: at_exit+=1
		use_at(id,p,map)
		if lava() and p.y<.34: marked|=bit(id)
		for other in crew_at:
			if id==other or p.distance_to(crew_at[other])>1.35 or not map.clear(p,crew_at[other]): continue
			if (kind==INFECTION and old&bit(id) and elapsed>=grace.get(other,0.)) or (kind==SEEK and id==first): marked|=bit(other)
			if kind in [RESCUE,ESCAPE] and using&bit(id) and marked&bit(other):
				marked&=~bit(other)
				saved|=bit(other)
				grace[other]=elapsed+5.
	if threats(): stalk(dt,map)
	aid_team(dt)
	if kind==ESCAPE and task>=seats and switches&7==7:
		var paired:=0
		for id in crew_at:
			if using&bit(id) and not frozen(id) and crew_at[id].distance_to(spot(3))<2.1: paired+=1
		hold=minf(2.,hold+dt) if paired>=2 else 0.
		if hold>=1.99: switches|=8
	match kind:
		SEEK,INFECTION:
			if marked==g.full(): result=1
			elif elapsed>=duration(): result=2
		ESCAPE,RESCUE:
			if marked==g.full(): result=2
			# at_exit is sampled before the hunters move. A late capture
			# must be cleared by a teammate before anyone can extract.
			elif not marked and switches&8 and helped==g.full() and at_exit==g.count and (kind==RESCUE or switches&4): result=1
		LAVA:
			if marked==g.full(): result=2
			elif elapsed>=120.: result=1
		HUNT,PORT:
			if task>=6 and helped==g.full(): result=1
	if kind!=ROAM and not result and elapsed>=duration(): result=2
