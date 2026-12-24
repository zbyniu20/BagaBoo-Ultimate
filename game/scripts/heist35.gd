extends RefCounted

# Two consenting players. A separate bounded heartbeat leaves the deployed
# vehicle packet intact. No inventory, balance or profile is accepted from a peer.
const Lang=preload("res://scripts/locale_book.gd")
const GPS=preload("res://scripts/harbor_map.gd")
const MAGIC:=35
const SIZE:=21
const NAMES=[
	"Mirror vault|Lustrzany skarbiec|Spiegeltresor|Bóveda espejo|Coffre miroir|Spiegelkluis|Caveau specchio|Cofre espelho",
	"Last ferry|Ostatni prom|Letzte Fähre|Último ferry|Dernier ferry|Laatste pont|Ultimo traghetto|Último ferry",
	"Black signal|Czarny sygnał|Schwarzes Signal|Señal negra|Signal noir|Zwart signaal|Segnale nero|Sinal negro"]
const TASKS=[
	"A • Cut power|A • Odetnij prąd|A • Strom aus|A • Corta la luz|A • Coupe le courant|A • Stroom uit|A • Stacca la luce|A • Corta a luz",
	"A • Open vault|A • Otwórz skarbiec|A • Tresor öffnen|A • Abre la bóveda|A • Ouvre le coffre|A • Open kluis|A • Apri caveau|A • Abre o cofre",
	"Park at the beacon|Zaparkuj przy sygnale|Am Signal parken|Aparca en la señal|Gare-toi au signal|Parkeer bij het sein|Parcheggia al segnale|Estaciona no sinal",
	"On foot • keep watch|Pieszo • stój na czatach|Zu Fuß • Wache|A pie • vigila|À pied • surveille|Te voet • wacht|A piedi • sorveglia|A pé • vigia",
	"A • Take the case|A • Zabierz walizkę|A • Koffer holen|A • Toma la maleta|A • Prends la valise|A • Pak koffer|A • Prendi valigia|A • Pega na mala",
	"Drive through • 8–22 km/h|Przejedź • 8–22 km/h|Fahren • 8–22 km/h|Cruza • 8–22 km/h|Passe • 8–22 km/h|Rijd • 8–22 km/h|Passa • 8–22 km/h|Passa • 8–22 km/h"]
# West and east players take different roles at each stage.
const SITES=[
	[[Vector3(-24,0,0),Vector3(-12,0,0)],[Vector3(-48,0,-12),Vector3(-36,0,-12)],[Vector3(-72,0,-12),Vector3(-72,0,0)]],
	[[Vector3(24,0,0),Vector3(36,0,0)],[Vector3(60,0,0),Vector3(60,0,-12)],[Vector3(84,0,0),Vector3(84,0,-12)]],
	[[Vector3(-12,0,12),Vector3(12,0,12)],[Vector3(12,0,24),Vector3(-12,0,24)],[Vector3(36,0,24),Vector3(-36,0,24)]]]
const ROLES=[[[0,1],[4,3],[2,2]],[[2,4],[5,2],[4,2]],[[3,0],[1,3],[5,5]]]
var id:=-1
var role:=0
var step:=0
var serial:=0
var seq:=0
var last_seq:=0
var generation:=0
var next_send:=0
var send_until:=0
var pair_serial:=0
var received:={}
var ready:=false
var synced:=false
var since:=-1
var local_since:=-1
var hold:=0.
var end_at:=0
var start_at:=0
var crossing_until:=0
var issued:=false
var newest_pose:=-1
var pose_time:=0
var nav=GPS.new()
var flag:Node3D
var partner:Node3D

func build(w):
	flag=w.ink.shape(w,Vector3.ZERO,Vector3(.66,.84,.66),"ffbf57","gem")
	partner=w.ink.shape(w,Vector3.ZERO,Vector3(.54,.8,.54),"37eed1","gem")
	for n in [flag,partner]:
		w.ink.shape(n,Vector3.DOWN*2.7,Vector3(4.,.093,4.),"ffbf57" if n==flag else "37eed1","pole")
		n.hide()

func option(i:int)->String:
	return ("×  " if i==id else "◆  ")+NAMES[i].split("|")[Lang.index]

func clear_step():
	ready=false
	hold=0.
	since=-1
	local_since=-1
	crossing_until=0
	issued=false

func cancel(c,t:int):
	if id<0: return
	id=-1
	step=0
	c.pair35=false
	synced=false
	clear_step()
	flag.hide()
	partner.hide()
	send_until=t+1500
	next_send=0

func choose(app,index:int,host:bool,t:int):
	var c=app.city
	if id>=0:
		cancel(c,t)
		return
	if index not in range(3) or not app.street.night.paired or not app.street.night.idle(app) or app.street.night.apps.task>=0 or not app.journal.has("lock6"): return
	serial+=1
	id=index
	role=0 if host else 1
	step=0
	pair_serial=0
	c.pair35=true
	synced=false
	start_at=t
	end_at=t+300000
	next_send=0
	clear_step()
	app.street.night.pin(-1)

func target(other:=false)->Vector3:
	return SITES[id][mini(step,2)][1-role if other else role]

func task(other:=false)->int:
	return ROLES[id][mini(step,2)][1-role if other else role]

func use(c):
	if id>=0 and step<3 and synced and c.foot and c.pos.distance_to(target())<2.35 and task() in [0,1,4]:
		ready=true

func packet(gen:int,t:int,paused:bool)->PackedByteArray:
	var b:=PackedByteArray()
	if (id<0 and t>=send_until) or t<next_send or gen<=0: return b
	next_send=t+135
	seq+=1
	b.resize(SIZE)
	b[0]=MAGIC
	b.encode_u32(1,gen)
	b.encode_u32(5,seq)
	b.encode_u32(9,serial)
	b.encode_u32(13,pair_serial)
	b[17]=id+1
	b[18]=step
	b[19]=int(ready and not paused)
	b[20]=int(paused)
	return b

func read(s,sender:int,b:PackedByteArray,t:int)->bool:
	if b.size()!=SIZE or b[0]!=MAGIC or sender!=3-s.self_id or s.zone!=36 or s.hidden.has(sender) or not s.allows(sender,b.decode_u32(1)): return false
	if generation!=s.generation:
		generation=s.generation
		last_seq=0
		newest_pose=-1
		received={}
	var order:=b.decode_u32(5)
	if order<=last_seq or not b.decode_u32(9) or b[17]>3 or b[18]>3 or b[19]>1 or b[20]>1: return false
	last_seq=order
	received={"id":b[17]-1,"step":b[18],"ready":b[19]==1,"paused":b[20]==1,"serial":b.decode_u32(9),"echo":b.decode_u32(13),"at":t}
	return true

func eligible(k:int,d:float,foot:bool,speed:float,pressed:bool)->bool:
	match k:
		2: return not foot and speed<.5 and d<3.
		3: return foot and speed<.4 and d<2.35
		5: return not foot and d<3.6 and speed*3.6>=8. and speed*3.6<=22.
	return foot and pressed and d<2.35

func tick(app,remote:Dictionary,t:int):
	if id<0: return
	var c=app.city
	if step==3:
		if t>end_at: cancel(c,t)
		return
	if t>end_at or not app.street.night.paired or not app.journal.has("lock6"):
		cancel(c,t)
		return
	if not received.is_empty() and pair_serial>0 and (received.serial!=pair_serial or received.id!=id):
		cancel(c,t)
		return
	if pair_serial==0 and received.get("id",-1)==id and received.at>start_at and received.step==0:
		pair_serial=received.serial
	var same:bool=pair_serial!=0 and received.serial==pair_serial and received.echo==serial and received.id==id
	if not same or t-received.at>620 or remote.is_empty() or remote.until<=t or remote.car.size()!=9:
		synced=false
		flag.hide()
		partner.hide()
		clear_step()
		if t-start_at>20000 and (received.is_empty() or t-received.at>3000 or not same): cancel(c,t)
		return
	if remote.sent>newest_pose:
		newest_pose=remote.sent
		pose_time=t
	if t-pose_time>450 or received.paused or app.panel!="":
		clear_step()
		synced=false
		return
	synced=true
	flag.position=target()+Vector3.UP*2.32
	partner.position=target(true)+Vector3.UP*2.32
	flag.show()
	partner.show()
	var d:float=c.pos.distance_to(target())
	var own:=eligible(task(),d,c.foot,absf(c.speed),ready)
	if task()==5:
		if own: crossing_until=t+3500
		own=crossing_until>t
	ready=own
	if own: issued=true
	var other:Vector3=remote.at*Vector3(1.,0.,1.)
	var valid:=eligible(task(true),other.distance_to(target(true)),bool(remote.car[2]&1),remote.car[5],received.ready)
	if task(true)==5 and valid: since=t
	if task(true)==5: valid=since>=0 and t-since<3500 and received.ready
	if role==0:
		if received.step!=step or not received.ready or not valid or not own:
			local_since=-1
			hold=0.
			return
		if local_since<0: local_since=t
		hold=minf(1.,(t-local_since)/750.)
		if hold<1.: return
	elif received.step!=step+1 or not issued: return
	step+=1
	clear_step()
	if step==3:
		flag.hide()
		partner.hide()
		end_at=t+5500
		# Local completion record only. No remote transfer of money or unlocks.
		var before=app.journal.snapshot()
		app.journal.data.marks["duo35_"+str(id)]=true
		app.journal.commit(before)

func hud(c)->String:
	if id<0: return ""
	if step>=3: return "✓   "+NAMES[id].split("|")[Lang.index]+"   3/3"
	if not synced: return NAMES[id].split("|")[Lang.index]+"   •   "+("2P ≠" if received.get("id",-1) not in [-1,id] else "2P …")
	var dst:=target()
	if c.foot and task() in [2,5]: dst=c.parking
	var p:Vector3=nav.next(c,dst) if dst.distance_to(c.pos)>13. else dst
	var v:Vector3=(p-c.pos).rotated(Vector3.UP,-c.yaw)
	var arrow:="←" if v.x<0 else "→"
	if absf(v.z)>absf(v.x): arrow="↑" if v.z<0 else "↓"
	var info:String=TASKS[task()].split("|")[Lang.index]
	if c.foot and task() in [2,5]: info=preload("res://scripts/drive35.gd").t("B → Get in|B → Wsiądź|B → Einsteigen|B → Sube|B → Monte|B → Instappen|B → Sali|B → Entra")
	return "%d/3  %s  %s %dm  %s"%[step+1,info,arrow,ceili(dst.distance_to(c.pos)),"✓" if ready else "◆"]
