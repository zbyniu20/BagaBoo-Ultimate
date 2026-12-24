extends RefCounted
# Reliable controls are independent of the legacy station challenge.
# Position, voice playback and privacy remain on the existing group channels.
enum {ROAM, SEEK, INFECTION, ESCAPE, LAVA, HUNT, RESCUE, PORT}
const EN:=["Free Roam","Hide & Seek","Infection","Escape Together","Floor is Lava","Monster Hunt","Rescue","Scary GTA"]
const PL:=["Eksploracja","Chowany","Infekcja","Wspólna ucieczka","Gorąca lawa","Łowcy","Ratunek","Scary GTA"]
const SIZE:=60
const BOARD:=91
const INPUT:=92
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
var hunters:=[Vector3(-9,0,-12),Vector3(9,0,-12)]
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
	hunters=[Vector3(-9,0,-12),Vector3(9,0,-12)]

func consent(g,allowed:bool):
	if live or (kind==PORT and not allowed): return
	vote=not vote
	if g.me==1: votes=(votes|1) if vote else (votes&~1)
	next=0

func start(g,allowed:bool)->bool:
	if live or g.me!=1 or not vote or g.count<2 or votes!=g.full() or (kind==PORT and not allowed): return false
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
	return b

func receive(g,id:int,b:PackedByteArray,allowed:bool)->bool:
	if b.size()!=SIZE or id<1 or id>g.count or id==g.me or b[1]!=g.count or b.decode_u32(2)!=g.world: return false
	var seq:=b.decode_u32(6)
	var rev:=b.decode_u32(10)
	if seq<=seen.get(id,0) or rev<epoch or b[14]>PORT or b[15]>2 or b[16]>2 or b[18]>1: return false
	if not g.world or not rev: return false
	var same:=rev==epoch and kind==b[14] and difficulty==b[15] and layout==b[16]
	if g.me==1:
		if b[0]!=INPUT or not same or b[17]>1 or b[19]>63: return false
		if not live:
			votes=(votes|bit(id)) if b[17] else (votes&~bit(id))
		elif b[18]:
			if b[19]&8: reset()
			else: input_for(id,b[19])
		elif not b[17]: reset()
	else:
		if id!=1 or b[0]!=BOARD or b[17]>g.full() or b[20]>g.full() or b[21]>15 or b[22]>g.full() or b[23]>2 or b[25]>6 or b[26]>3: return false
		if rev==epoch and live and not b[18]: return false
		if b[18] and (not same or not vote or b[17]!=g.full() or (b[14]==PORT and not allowed) or b[24]<1 or b[24]>g.count): return false
		for i in 6:
			if absi(b.decode_s16(33+2*i))>1900 or b[45+i]>3: return false
		if rev>epoch:
			reset()
			epoch=rev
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
func frozen(id:int)->bool:
	return bool(result or (kind==SEEK and ((id==first and elapsed<15.) or (id!=first and marked&bit(id)))) or (kind in [LAVA,RESCUE,ESCAPE] and marked&bit(id)))

func use_at(id:int,p:Vector3):
	if not using&bit(id) or elapsed<last_use.get(id,0.): return
	last_use[id]=elapsed+.35
	if kind==PORT:
		if driving&bit(id) and task<6 and p.distance_to(spot(task%2))<2.1:
			task+=1
		return
	for i in 3:
		if p.distance_to(spot(i))>1.65: continue
		if i==2 and kind==ESCAPE and switches&3!=3: return
		switches|=1<<i
	if kind==HUNT and switches&3==3:
		for i in threats():
			if p.distance_to(hunters[i])<2.35:
				task+=1
				hunters[i]=Vector3(9*(2*i-1),0,-13)
				break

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
			if kind==PORT: task=maxi(0,task-1)
			elif kind==HUNT: task=maxi(0,task-1)
			else: marked|=bit(id)
			hunters[i]=Vector3(9*(2*i-1),0,-13)
			break

func step(g,dt:float,map):
	if not live or g.me!=1 or result: return
	if crew_at.size()!=g.count: return
	elapsed+=dt
	var at_exit:=0
	var old:=marked
	for id in crew_at:
		var p:Vector3=crew_at[id]
		if frozen(id): continue
		if p.distance_to(escape)<2.4: at_exit+=1
		use_at(id,p)
		if lava() and p.y<.34: marked|=bit(id)
		for other in crew_at:
			if id==other or p.distance_to(crew_at[other])>1.35 or not map.clear(p,crew_at[other]): continue
			if (kind==INFECTION and old&bit(id)) or (kind==SEEK and id==first): marked|=bit(other)
			if kind in [RESCUE,ESCAPE] and using&bit(id) and marked&bit(other):
				marked&=~bit(other)
				grace[other]=elapsed+5.
	if threats(): stalk(dt,map)
	if kind in [ROAM,HUNT,RESCUE,ESCAPE] and switches&3==3:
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
			elif switches&8 and at_exit==g.count and (kind==RESCUE or switches&4): result=1
		LAVA:
			if marked==g.full(): result=2
			elif elapsed>=120.: result=1
		HUNT,PORT:
			if task>=6: result=1
	if kind!=ROAM and not result and elapsed>=duration(): result=2
