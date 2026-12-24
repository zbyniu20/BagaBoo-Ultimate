extends RefCounted

# A selected run uses the same world coordinates as free roam. The start
# rings are lift platforms for the upper level. The player supplies throttle,
# brakes and lateral steering. The headset stays level on banks and inclines.
const Road=preload("res://scripts/arteries35.gd")
const GPS=preload("res://scripts/harbor_map.gd")
const Lang=preload("res://scripts/locale_book.gd")
const NAMES=[
	"Salt snake|Wąż solny|Salzschlange|Serpiente de sal|Serpent de sel|Zoutslang|Serpente di sale|Serpente de sal",
	"Shipyard locks|Śluzy stoczni|Werftschleusen|Esclusas|Écluses|Werfsluizen|Chiuse|Eclusas",
	"Lantern alley|Aleja lampionów|Lampiongasse|Faroles|Lampions|Lampionstraat|Lanterne|Lanternas",
	"Furnace tunnel|Tunel pieców|Ofentunnel|Túnel del horno|Tunnel du four|Oventunnel|Forno|Túnel do forno",
	"Sky viaduct|Wiadukt w chmurach|Wolkenbrücke|Viaducto|Viaduc|Wolkenbrug|Viadotto|Viaduto",
	"Echo vault|Tunel echa|Echotunnel|Túnel de eco|Tunnel des échos|Echotunnel|Tunnel eco|Túnel do eco",
	"Tidal bridge|Most przypływu|Gezeitenbrücke|Puente mareal|Pont des marées|Getijdenbrug|Ponte di marea|Ponte das marés",
	"Harbour sprint|Sprint portowy|Hafensprint|Esprint del puerto|Sprint du port|Havensprint|Sprint al porto|Sprint do porto",
	"Glass canal|Szklany kanał|Glaskanal|Canal de cristal|Canal de verre|Glaskanaal|Canale di vetro|Canal de vidro"]
const TITLE="Scenic routes|Trasy specjalne|Panoramarouten|Rutas especiales|Parcours|Speciale routes|Percorsi|Percursos"
const EXIT="End route|Zakończ trasę|Route beenden|Fin de ruta|Fin du parcours|Route stoppen|Fine percorso|Fim do percurso"
const START="Stop in the ring|Zatrzymaj się w kole|Im Ring halten|Para en el aro|Arrête-toi dans le cercle|Stop in de ring|Fermati nel cerchio|Para no círculo"
const RETURN="Return to vehicle|Wróć do pojazdu|Zum Fahrzeug|Vuelve al vehículo|Rejoins le véhicule|Terug naar voertuig|Torna al veicolo|Volta ao veículo"
const FREE="Loan included|Bezpłatny pojazd|Leihfahrzeug gratis|Préstamo gratis|Prêt gratuit|Gratis leenvoertuig|Prestito gratuito|Empréstimo gratuito"
const TASK=["Slalom|Slalom|Slalom|Eslalon|Slalom|Slalom|Slalom|Slalom","Buoys|Boje|Bojen|Boyas|Bouées|Boeien|Boe|Boias","Precision|Precyzja|Präzision|Precisión|Précision|Precisie|Precisione|Precisão","Sprint|Sprint|Sprint|Sprint|Sprint|Sprint|Sprint|Sprint"]
const RULE=[0,1,2,3,2,0,3,3,1]
const LANES=[[-1.85,1.85,-1.85,1.85,0.],[1.6,0.,-1.6,0.,1.6],[0.,0.,0.,0.,0.],[0.,0.,0.,0.,0.],[-.7,.7,.7,-.7,0.],[1.65,-1.65,0.,1.65,-1.65],[0.,0.,0.,0.,0.],[-1.6,-1.6,1.6,1.6,0.],[-1.7,-1.7,0.,1.7,1.7]]
const GATES=[22.,46.,72.,98.,122.]
var nav=GPS.new()
var id:=-1
var running:=false
var forward:=1
var elapsed:=0.
var along:=0.
var lateral:=0.
var slide:=0.
var gate:=0
var hits:=0
var bumps:=0
var prev:=-1
var ride:=-1
var goal:=Vector3.ZERO
var height:=0.
var portal:Node3D
var markers:=[]
var cockpit:Node3D
var hull:Node3D
var bars:Node3D
var limit:=0.
var notice_time:=0.
var instant:=""
var wet:=false
var shells:={}
var deadline:=23.
var lock_time:=0.
var lock_gate:=-1
const LOCK="Brake • lock|Hamuj • śluza|Bremsen • Schleuse|Frena • esclusa|Freine • écluse|Rem • sluis|Frena • chiusa|Freia • eclusa"
const DRIFT="Crosscurrent|Prąd boczny|Querströmung|Corriente lateral|Courant latéral|Dwarsstroom|Corrente laterale|Corrente lateral"
const COAST="Release throttle|Puść gaz|Gas loslassen|Suelta el gas|Relâche les gaz|Gas los|Lascia il gas|Solte o acelerador"
const ECHO="Fading gates|Znikające bramki|Verblassende Tore|Puertas fugaces|Portes fugaces|Vervagende poorten|Varchi a tempo|Portões fugazes"

func advice(i:int)->String:
	match i:
		1: return t(LOCK)+"  1 s"
		2: return "12–23 km/h"
		4: return "12–16 / 17–23 km/h"
		5: return t(ECHO)
		6: return t(COAST)
		8: return t(DRIFT)
	return t(TASK[RULE[i]])

static func t(row:String)->String:
	return row.split("|")[Lang.index]

func build(w):
	for i in Road.TUNNEL:
		var shell=w.get_script().new()
		shell.ink=w.ink
		w.add_child(shell)
		Road.shell(shell,i)
		shells[i]=shell
	portal=w.ink.shape(w,Vector3.ZERO,Vector3(.74,1.1,.74),"37eed1","gem")
	portal.hide()
	for i in 5:
		var frame:=Node3D.new()
		w.add_child(frame)
		for s in [-1,1]:
			w.ink.shape(frame,Vector3(0,1.32,s),Vector3(.15,2.64,.15),"ffbf57")
			w.ink.shape(frame,Vector3(0,2.72,s),Vector3(.32,.44,.32),"37eed1","gem")
		w.ink.shape(frame,Vector3.UP*2.83,Vector3(.1,.13,2.16),"fff6ac")
		w.ink.combine(frame,"gate35")
		frame.hide()
		markers.append(frame)
	cockpit=Node3D.new()
	w.add_child(cockpit)
	hull=Node3D.new()
	bars=Node3D.new()
	cockpit.add_child(hull)
	cockpit.add_child(bars)
	for s in [-1,1]:
		w.ink.shape(hull,Vector3(s*.53,.74,-1.23),Vector3(.17,.18,1.64),"34cbbb").rotation.y=-s*.39
		w.ink.shape(bars,Vector3(.32*s,1.01,-.74),Vector3(.18,.06,.076),"ffbf57")
		w.ink.shape(bars,Vector3(.34*s,1.13,-.78),Vector3(.041,.31,.045),"1b2435")
		w.ink.shape(bars,Vector3(.34*s,1.27,-.78),Vector3(.2,.14,.045),"73aafb","gem")
	w.ink.shape(bars,Vector3(0,1.,-.74),Vector3(.78,.059,.067),"2c4457")
	w.ink.shape(bars,Vector3(0,.99,-.75),Vector3(.29,.21,.17),"364363","gem")
	w.ink.shape(hull,Vector3(0,.63,-1.41),Vector3(1.34,.32,1.42),"265273","gem")
	w.ink.combine(hull,"prow35")
	w.ink.combine(bars,"bars35")
	cockpit.hide()

func rows(j)->Array:
	var out:=[t(EXIT)]
	for i in 9: out.append(("✓ " if j.has("road35_"+str(i)) else "")+t(NAMES[i]))
	return out

func detail(j,i:int)->String:
	if i<0: return t(TITLE)+"  %d/9"%j.total("road35_")
	var result:=advice(i)+"   •   4/5"
	if i in Road.CANAL or i in [0,5]: result+="   "+t(FREE)

	return result

func point(d:float)->Vector3:
	return Road.center(id,d if forward==1 else Road.LENGTH-d)

func choose(app,i:int):
	var c=app.city
	if i==0:
		if id>=0: end(app,false)
		app.go("")
		return
	if i not in range(1,10) or id>=0 or not app.street.life.idle(app) or c.busy34 or c.foot:
		app.notice(t(RETURN) if c.foot else app.street.life.Words.t("busy"),t(RETURN) if c.foot else app.street.life.Words.t("busy"))
		return
	app.street.life.route=-1
	app.street.life.event.reset(c)
	app.street.night.pin(-1)
	id=i-1
	c.road35=true
	forward=1 if c.pos.x<=Road.origin(id)+72 else -1
	goal=point(0.)*Vector3(1,0,1)
	portal.position=goal+Vector3.UP*3.97
	portal.show()
	app.go("")

func launch(c,gentle:=false):
	if shells.has(id): shells[id].show()
	lock_time=0.
	lock_gate=-1
	instant=""
	notice_time=0.
	running=true
	prev=c.vehicle
	wet=id in Road.CANAL
	ride=prev
	if wet and ride not in [5,7,11]: ride=11
	if id in [0,5] and ride not in [6,10]: ride=10
	limit=c.FLEET[ride][3]
	if ride==prev:
		limit*=1.-c.damage34*.055
		if c.setup34==1: limit+=1.2
	# Loan a stock drivetrain when the selected speed band would be unreachable.
	if id in [2,4] and limit*(.65 if gentle else 1.)<5.2:
		limit=9.
	# Preserve a reachable target even in comfort mode and in a damaged van.
	deadline=maxf(23.,ceilf(165./maxf(1.,limit*(.65 if gentle else 1.))+4.))
	elapsed=0.
	along=0.
	slide=0.
	lateral=0.
	gate=0
	hits=0
	bumps=0
	c.speed=0.
	portal.hide()
	for k in 5:
		var marker=markers[k]
		marker.position=point(GATES[k])+Vector3.BACK*float(LANES[id][k])*forward
		marker.scale.z=1.45 if id==7 else 3.3 if RULE[id]==3 else 1.65 if RULE[id]==2 else 1.3
		marker.show()
	goal=markers[0].position*Vector3(1,0,1)
	locate(c,0.)

func locate(c,dt:float):
	var center:=point(along)
	c.pos=Vector3(center.x,0,center.z+lateral*forward)
	height=center.y
	var yaw:=Road.tangent(id,along if forward==1 else Road.LENGTH-along)+(PI if forward<0 else 0.)
	c.yaw=lerp_angle(c.yaw,yaw,minf(1.,dt*5.)) if dt>0 else wrapf(yaw,-PI,PI)
	display(c,wet,ride in [6,10],height,slide,elapsed)

func free_view(c):
	display(c,not c.foot and c.vehicle in [7,11],not c.foot and c.vehicle in [6,10],0.,0.,c.time)

func display(c,boat:bool,bike:bool,h:float,tilt:float,phase:float):
	cockpit.visible=boat or bike
	if not cockpit.visible: return
	hull.visible=boat
	bars.visible=bike
	cockpit.position=c.pos+Vector3.UP*h
	cockpit.rotation.y=c.yaw
	bars.rotation.z=-tilt*.048
	hull.position.y=.043*sin(phase*3.)
	hull.rotation.z=-tilt*.026

func drive(app,dt:float,axis:Vector2,brake:bool):
	var c=app.city
	var step:=minf(dt,.1)
	c.time+=step
	elapsed+=step
	notice_time-=step
	var accelerate:float=c.FLEET[ride][4]
	c.speed=move_toward(c.speed,0. if brake else maxf(0.,axis.y)*limit,step*((8. if wet else 15.) if brake else accelerate))
	var steer:=clampf(axis.x,-1.,1.)
	slide=move_toward(slide,steer*(4.4 if ride in [6,10] else 3.8),step*(6.4 if wet else 18.))
	var current_z:=sin(along*.11)*1.32 if id==8 else 0.
	lateral+=(slide+current_z)*step*minf(1.,c.speed*.55)
	var margin:=2.68 if wet else 3.37 if ride in [6,10] else 2.92
	if absf(lateral)>margin:
		lateral=signf(lateral)*(margin-.12)
		slide=0.
		if notice_time<=0:
			c.speed*=.46
			bumps+=1
			instant="!  −54%"
			notice_time=.9
	var ds:float=step*c.speed
	var current:=point(along)
	var slope:=(point(minf(144.,along+.2))-current).length()/maxf(.001,minf(.2,144.-along))
	along=minf(Road.LENGTH,along+ds/maxf(1.,slope))
	if id==1 and gate in [1,3] and along>=GATES[gate] and lock_gate!=gate:
		along=GATES[gate]
		c.speed=0.
		lock_time=lock_time+step if brake else 0.
		if lock_time<1.:
			locate(c,step)
			return
		lock_time=0.
		lock_gate=gate
	if id==5:
		for k in range(gate,5):
			markers[k].visible=GATES[k]-along<9. or fmod(elapsed,2.6)<1.55
	c.driven+=ds
	locate(c,step)
	if gate<5 and along>=GATES[gate]:
		var good:bool=absf(lateral-LANES[id][gate])<=markers[gate].scale.z
		if RULE[id]==2: good=good and c.speed*3.6>=12. and c.speed*3.6<=23.
		if id==4: good=good and (c.speed*3.6<=16. if gate%2==0 else c.speed*3.6>=17.)
		if id==6: good=good and axis.y<.12
		if good: hits+=1
		instant="✓" if good else "×"
		notice_time=.72
		markers[gate].hide()
		gate+=1
		goal=(markers[gate].position if gate<5 else point(144.))*Vector3(1,0,1)
	if along>=Road.LENGTH: end(app,true)

func end(app,finished:bool):
	var c=app.city
	if running:
		c.pos=point(144. if finished or along>=72. else 0.)*Vector3(1,0,1)
		c.speed=0.
		if finished:
			var win:bool=hits>=4 and (RULE[id]!=3 or elapsed<=deadline)
			var key:="road35_"+str(id)
			var result:="%d/5  %.1f s "%[hits,elapsed]+("✓" if win else "×")
			if win and not app.journal.has(key):
				var before=app.journal.snapshot(c)
				app.journal.data.marks[key]=true
				c.coins=mini(100000000,c.coins+120)
				if app.journal.commit(before,c): result+="  +$120"
			app.notice(result,result)
	if shells.has(id): shells[id].hide()
	for m in markers: m.hide()
	cockpit.hide()
	portal.hide()
	c.road35=false
	height=0.
	id=-1
	running=false

func hint(c)->String:
	if not running: return t(START)+"   "+t(NAMES[id])
	var note:=advice(id)
	if id==4: note="12–16 km/h" if gate%2==0 else "17–23 km/h"
	if id==1 and gate in [1,3]: note=t(LOCK)+" %.1f s"%(1.-lock_time)
	if RULE[id]==3: note+=" ≤ %d s"%int(deadline)
	return "%s   %d/5   %d km/h   %.1f s  %s"%[note,hits,roundi(c.speed*3.6),elapsed,instant if notice_time>0 else ""]
