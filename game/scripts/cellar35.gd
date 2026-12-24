extends RefCounted

# A separate, address-specific underground space at each district property.
const TRAVEL=preload("res://scripts/drive35.gd")
const NAMES=[
	"Crystal mine|Kopalnia kryształów|Kristallmine|Mina de cristal|Mine de cristal|Kristalmijn|Miniera|Mina",
	"Dry dock|Suchy dok|Trockendock|Dique seco|Cale sèche|Droogdok|Bacino|Doca seca",
	"Tea house|Herbaciarnia|Teehaus|Casa de té|Salon de thé|Theehuis|Sala da tè|Casa de chá",
	"Boiler room|Kotłownia|Heizraum|Calderas|Chaufferie|Ketelhuis|Caldaie|Caldeiras",
	"Data vault|Serwerownia|Serverraum|Servidores|Salle serveurs|Serverruimte|Sala server|Servidores",
	"Crypt|Krypta|Krypta|Cripta|Crypte|Crypte|Cripta|Cripta",
	"Dive bell|Dzwon nurkowy|Taucherglocke|Campana|Cloche|Duikklok|Campana|Sino",
	"Archives|Archiwum|Archiv|Archivo|Archives|Archief|Archivio|Arquivo",
	"Winter garden|Ogród zimowy|Wintergarten|Invernadero|Jardin d’hiver|Wintertuin|Serra|Estufa"]
const LIFT:=Vector3(-3.52,0,0)
const BASE:=Vector3(0,-12,0)
const EXIT:=Vector3(0,-12,4.7)
const PADS=[Vector3(-4,0,3),Vector3(-4,0,-3),Vector3(4,0,-3),Vector3(4,0,3)]
const PATH=[[1,3],[2,1,0],[0,2,3],[3,1,0,2],[0,1,2,3],[3,2],[2,0,1],[1,2,0,3],[3,0,2,1]]
const DARK="182537"
const TEAL="37eed1"
const GOLD="ffbf57"
const LIGHT="fff6ac"
var id:=0
var step:=0
var hold:=0.
var clock:=0.
var inside:=false
var orb:Node3D
var obstacles:Array[AABB]=[]
var key:=""
var done:=false

func build(w,d:int,hue:String,j):
	id=d
	key="cellar35_"+str(id)
	done=j.has(key)
	w.block(LIFT+Vector3.UP*.052,Vector3(1.59,.08,1.59),"ce9bff","pole")
	w.block(LIFT+Vector3.UP*.085,Vector3(1.24,.06,1.24),DARK,"pole")
	for s in [-1,1]:
		w.block(LIFT+Vector3(.32*s,.127,0),Vector3(.12,.028,.91),LIGHT,"box",Vector3(0,-s*.67,0))
	w.block(BASE+Vector3.DOWN*.1,Vector3(13,.2,11.8),["435064","483831","663f41","473345","263554","402c49","244152","544232","234836"][id])
	w.block(BASE+Vector3.UP*5.,Vector3(13,.16,11.8),DARK)
	w.block(EXIT+Vector3.UP*.051,Vector3(1.64,.08,1.64),"ce9bff","pole")
	for s in [-1,1]:
		w.block(BASE+Vector3(s*6.5,2.5,0),Vector3(.19,5.,12),DARK)
		w.block(BASE+Vector3(0,2.5,s*5.91),Vector3(13,5.,.19),DARK)
		w.block(BASE+Vector3(0,.27,s*5.78),Vector3(13,.14,.08),hue)
		for k in 5:
			var p:=BASE+Vector3(s*5.99,0,(k-2)*2.21)
			w.block(p+Vector3.UP*2.35,Vector3(.19,4.7,.22),hue)
			w.block(p+Vector3(-.48*s,4.55,0),Vector3(1.4,.15,.23),LIGHT)
			if id==7:
				for r in 5:
					w.block(p+Vector3(-.13*s,.5+r*.78,0),Vector3(.52,.12,2.2),"9d6044")
					for b in 6:
						w.block(p+Vector3(-.17*s,.88+r*.78,b*.31-.81),Vector3(.45,.6,.23),[GOLD,hue,TEAL,"924a45"][(k+b+r)%4])
		for k in 6:
			w.block(BASE+Vector3(s*(k+.41),.012,0),Vector3(.035,.017,11.4),hue if k%3==0 else DARK)
	for pad in PADS: w.block(BASE+pad+Vector3.UP*.041,Vector3(1.32,.08,1.32),hue,"pole")
	var dims:Vector3=[Vector3(2.,.57,2.),Vector3(4.5,.7,1.64),Vector3(1.7,.85,3.8),Vector3(3.2,.6,2.7),Vector3(4.6,.24,1.56),Vector3(2.2,.62,3.24),Vector3(2.78,.41,2.78),Vector3(3.28,.8,1.76),Vector3(2.4,.51,2.4)][id]
	w.block(BASE+Vector3.UP*dims.y*.5,dims,DARK)
	obstacles.append(AABB(BASE-dims*.5,Vector3(dims.x,5.,dims.z)).grow(.31))
	var top:=BASE+Vector3.UP*dims.y
	match id:
		0:
			for k in 11:
				var p:=top+Vector3(sin(k*2.4)*.68,0,cos(k*2.4)*.68)
				w.block(p+Vector3.UP*1.35,Vector3(.55,2.1+.4*(k%5),.58),[TEAL,"ce9bff",LIGHT][k%3],"gem",Vector3(0,0,sin(k)*.22))
		1:
			w.block(top+Vector3.UP*.46,Vector3(4.47,1.14,1.52),"ba6540","gem")
			w.block(top+Vector3.UP*2.,Vector3(.09,3.9,.09),GOLD)
			for k in 8: w.block(top+Vector3(.72-k*.08,1.32+k*.29,0),Vector3(1.48-k*.16,.28,.083),LIGHT)
		2:
			for k in 5:
				var p:=top+Vector3(0,0,(k-2)*.71)
				w.block(p+Vector3.UP*.19,Vector3(.51,.39,.51),LIGHT,"pole")
				w.block(p+Vector3.UP*2.39,Vector3(.6,1.15,.62),"fb90c4" if k%2 else GOLD,"gem")
				w.block(p+Vector3.UP*3.1,Vector3(.05,1.81,.05),GOLD)
		3:
			for k in 3:
				var p:=top+Vector3(k-1,0,0)
				w.block(p+Vector3.UP*1.92,Vector3(.95,3.86,.95),"a75937","pole")
				for h in 4: w.block(p+Vector3.UP*(.45+h*.91),Vector3(1.05,.11,1.05),GOLD,"pole")
				w.block(p+Vector3(0,1.48,.57),Vector3(.6,.15,.6),"ff6162","pole",Vector3(PI*.5,0,0))
		4:
			for k in 4:
				var p:=top+Vector3(k*1.1-1.65,0,0)
				w.block(p+Vector3.UP*1.73,Vector3(.97,3.46,1.31),"364562")
				for r in 12:
					for s in [-1,1]: w.block(p+Vector3(-.21,.34+r*.24,.67*s),Vector3(.39,.07,.07),TEAL if r%4 else GOLD)
		5:
			for s in [-1,1]:
				for k in 4:
					var v:=top+Vector3(.84*s,.42,k*.71-1.07)
					w.block(v,Vector3(.18,.84,.18),LIGHT,"pole")
					w.block(v+Vector3.UP*.54,Vector3(.12,.31,.12),GOLD,"gem")
			w.block(top+Vector3.UP*1.06,Vector3(1.09,2.2,2.84),"693870","gem")
		6:
			w.block(top+Vector3.UP*1.65,Vector3(2.51,3.38,2.51),"b97743","gem")
			for s in [-1,1]: w.block(top+Vector3(0,1.75,1.1*s),Vector3(1.14,.36,1.14),TEAL,"pole",Vector3(PI*.5,0,0))
			for k in 3: w.block(top+Vector3.UP*(.37+k*.33),Vector3(2.68,.17,2.68),GOLD,"pole")
		7:
			for k in 6:
				w.block(top+Vector3((k%3-1)*.92,.34+k/3*.62,0),Vector3(.84,.6,1.22),"986648")
				w.block(top+Vector3((k%3-1)*.92,.34+k/3*.62,.62),Vector3(.53,.19,.04),LIGHT)
		8:
			w.block(top+Vector3.UP*1.52,Vector3(.47,3.04,.47),"935b3e","pole")
			for k in 10: w.block(top+Vector3(.66*sin(k*2.4),2.19+.45*(k%3),.66*cos(k*2.4)),Vector3(.93,1.61,.91),[TEAL,"43964f","81ce92"][k%3],"gem")
	orb=w.ink.shape(w,BASE,Vector3(.58,.8,.58),TEAL,"gem")
	orb.hide()

func can(p:Vector3)->bool:
	if absf(p.x)>5.36 or absf(p.z)>5.52: return false
	for box in obstacles:
		if box.has_point(p+Vector3.UP): return false
	return true

func target()->Vector3:
	return BASE+PADS[PATH[id][step]]

func tick(pos:Vector3,dt:float):
	if not inside or done: return
	clock+=dt
	orb.position=target()+Vector3.UP*1.29
	orb.scale=Vector3.ONE*(1.12 if pulse() else .55)
	hold=hold+dt if pos.distance_to(target())<1.17 else 0.

func pulse()->bool:
	return id not in [2,3,6] or fmod(clock,2.1)<1.17

func transfer(room,app):
	inside=not inside
	room.pos=EXIT if inside else LIFT
	room.palms.fill(null)
	app.rig.position=room.pos+Vector3.UP*app.offset
	orb.visible=inside and not done
	tick(room.pos,0.)

func use(room,app):
	if room.pos.distance_to(EXIT)<1.2:
		transfer(room,app)
		return
	if done or room.pos.distance_to(target())>1.17 or not pulse(): return
	if id in [1,5,8] and hold<1.5: return
	if step+1<PATH[id].size():
		step+=1
		hold=0.
		tick(room.pos,0.)
		return
	var before=app.journal.snapshot(app.city)
	app.journal.data.marks[key]=true
	app.city.coins=mini(100000000,app.city.coins+95)
	if app.journal.commit(before,app.city):
		done=true
		orb.hide()

func info(pos:Vector3)->Array:
	var hint:="A / SPACE   ↑"
	if pos.distance_to(EXIT)>1.2:
		hint="↑   %.1f m"%pos.distance_to(EXIT) if done else "◆  %d/%d   %.1f m"%[step+1,PATH[id].size(),pos.distance_to(target())]
		if not done and id in [1,5,8]: hint+="   ◷  %.1f/1.5"%minf(1.5,hold)
		if not done and pos.distance_to(target())<1.17: hint+="   A   "+("✓" if pulse() else "…")
	return [TRAVEL.t(NAMES[id]),"−1","✓" if done else "+$95",hint,"A / SPACE    •    B / ESC"]
