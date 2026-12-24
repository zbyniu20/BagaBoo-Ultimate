extends RefCounted

# One local incident at a time. Offers don't reserve the player's vehicle.
const Coast=preload("res://scripts/coast.gd")
const Words=preload("res://scripts/words34.gd")
enum { POWER, MEDIC, RADAR, STASH, ECHO }
const REWARD=[85,65,95,55,80]
const NAMES=["power","medic","radar","stash","echo"]
const AQUA="37eed1"
const GOLD="ffbf57"
const DARK="18253b"
var models:=[]
var kind:=-1
var phase:=0
var active:=false
var delay:=32.
var left:=0.
var hold:=0.
var target:=Vector3.ZERO
var district:=0
var points:Array[Vector3]=[]
var next_kind:=0
var remaining:=[]
var rng=RandomNumberGenerator.new()
var recent:=[]
var touch:=false
var serial:=0
var marker:Node3D
var muted:=false

func build(w,app):
	var ink=w.ink
	touch=app.xr
	rng.seed=int(app.journal.data.seed)
	next_kind=(int(app.journal.data.seed)+app.street.life.blocks.number(app.journal,"next34",4))%5
	for id in 5:
		var n:=Node3D.new()
		w.add_child(n)
		for j in 16:
			var a:=TAU*j/16.
			ink.shape(n,Vector3(1.86*cos(a),.045,1.86*sin(a)),Vector3(.1,.045,.58),GOLD if j%2 else AQUA).rotation.y=-a
		match id:
			POWER:
				ink.shape(n,Vector3(0,.92,0),Vector3(1.08,1.84,.5),DARK)
				for s in [-1,1]:
					for k in 5: ink.shape(n,Vector3(.23*s,.37+k*.27,.26),Vector3(.33,.17,.08),GOLD if (k+s)%3 else "ff6162")
					ink.shape(n,Vector3(.57*s,1.05,0),Vector3(.12,2.1,.2),AQUA)
			MEDIC:
				ink.shape(n,Vector3(0,.44,0),Vector3(.63,.82,.59),"587985","pole")
				ink.shape(n,Vector3(0,1.1,.12),Vector3.ONE*.65,"925d72","gem")
				for s in [-1,1]:
					ink.shape(n,Vector3(.18*s,.17,.58),Vector3(.26,.26,.95),DARK)
					ink.shape(n,Vector3(.14*s,1.14,.41),Vector3(.105,.056,.06),GOLD)
					ink.shape(n,Vector3(.33*s,.5,.21),Vector3(.13,.21,.57),"d89159").rotation.x=-.65
					ink.shape(n,Vector3(.16*s,.26,.95),Vector3(.3,.38,.16),"d89159")
					ink.shape(n,Vector3(.15*s,2.05,0),Vector3(.37,.59,.22),"ff6789","gem").rotation.z=-.66*s
				ink.shape(n,Vector3(0,1.34,.08),Vector3(.73,.18,.7),DARK,"pole")
				ink.shape(n,Vector3(0,.68,.29),Vector3(.4,.1,.1),GOLD)
			RADAR:
				for s in [-1,1]:
					for j in 6:
						ink.shape(n,Vector3(2.42*s,.26+j*.52,0),Vector3(.18,.52,.18),AQUA if j%2 else DARK)
				ink.shape(n,Vector3.UP*3.22,Vector3(5.,.21,.17),GOLD)
			STASH:
				ink.shape(n,Vector3.UP*.43,Vector3(1.18,.81,.82),"754063")
				for s in [-1,1]:
					ink.shape(n,Vector3(.38*s,.43,0),Vector3(.14,.87,.86),GOLD)
				ink.shape(n,Vector3.UP*1.35,Vector3.ONE*.61,"fb90c4","gem")
			ECHO:
				for i in 12:
					var a:=TAU*i/12.
					ink.shape(n,Vector3(.84*cos(a),1.52+.84*sin(a),0),Vector3(.16,.41,.13),"ce9bff" if i%2 else AQUA,"gem").rotation.z=a
				ink.shape(n,Vector3.UP*1.52,Vector3(.51,.89,.51),GOLD,"gem")
		ink.combine(n,"incident34_"+str(id))
		n.hide()
		models.append(n)
	marker=ink.shape(w,Vector3.ZERO,Vector3(.55,.79,.55),"ffbf57","gem")
	marker.hide()

func draw():
	kind=next_kind
	if remaining.is_empty(): remaining=[POWER,MEDIC,RADAR,STASH,ECHO]
	remaining.erase(kind)
	recent.append(kind)
	if recent.size()>2: recent.pop_front()
	var choices:=remaining.duplicate()
	if choices.is_empty():
		choices=[POWER,MEDIC,RADAR,STASH,ECHO]
		for id in recent: choices.erase(id)
	next_kind=choices[rng.randi_range(0,choices.size()-1)]

func controls(s:String)->String:
	if touch: return s
	return s.replace("A •","SPACE •").replace("• A","• SPACE").replace("B →","ESC →").replace("B •","ESC •")

func offer(app):
	# Vary the district, approach street and order. The flood strip is never
	# a mandatory stop, including when a high tide begins during an event.
	if kind>=0: return
	var c=app.city
	draw()
	var p:Vector3=c.pos.snapped(Vector3(12,1,12))
	p.x=clampf(p.x,-300.,300.)
	p.z=clampf(p.z,-384.,12.)
	if absf(p.x)<=84 and p.z> -108: p.z=0.
	var dir:=Vector3.RIGHT*(1. if p.x<0 else -1.)
	if serial%2: dir=-dir
	var north:=Vector3.FORWARD if p.z> -192 else Vector3.BACK
	serial+=1
	var offset:=12.*(1+serial%3)
	points=[p+dir*offset]
	if kind==POWER: points.append(p-dir*12.+north*12.)
	if kind==RADAR:
		points=[p+dir*12.,p+dir*36.,p+dir*48.]
	elif kind==ECHO:
		points.append(p+dir*offset+north*12.)
		points.append(p+north*12.)
	phase=0
	left=60.
	hold=0.
	district=Coast.district(points[0])
	locate()
	var msg:=controls(Words.t("alert"))+" • "+name34()
	app.notice(msg,msg)

func name34()->String:
	return Words.t(NAMES[kind]) if kind>=0 else Words.t("look")

func locate():
	target=points[phase]
	var model=models[kind]
	model.position=target
	model.rotation.y=PI/2 if kind==RADAR else 0.
	model.show()
	marker.position=target+Vector3.UP*3.91
	marker.show()

func accept(app):
	if kind<0: offer(app)
	active=true
	left=115.
	app.city.busy34=true
	app.street.night.pin(-1)

func reset(c):
	for m in models: m.hide()
	marker.hide()
	kind=-1
	active=false
	delay=28.+float(serial%4)*7.
	c.busy34=false

func complete(app,steal:=false):
	var c=app.city
	var life=app.street.life
	var j=app.journal
	var before=j.snapshot(c)
	j.data.next34=posmod(next_kind-int(j.data.seed),5)
	var payout:int=155 if steal else REWARD[kind]
	c.coins=mini(100000000,c.coins+payout)
	if not steal:
		life.progress(app,district)
		app.street.night.yield_income()
	if not j.commit(before,c):
		reset(c)
		return
	reset(c)
	life.blocks.refresh(app)
	var msg:=Words.t("keep" if steal else "paid")+"  +$%d"%payout
	app.notice(msg,msg)
	if steal: life.law.report(app,2)

func advance(app):
	if phase+1>=points.size():
		complete(app)
		return
	phase+=1
	hold=0.
	locate()

func interact(app)->bool:
	var c=app.city
	if kind<0 or not c.foot or c.pos.distance_to(target)>2.05: return false
	if not active: accept(app)
	match kind:
		POWER: advance(app)
		STASH: app.go("choice34",0)
		ECHO:
			var aim:Vector3=-app.cam.global_basis.z
			var to:Vector3=target-c.pos
			if to.length()<.5 or aim.dot(to.normalized())>.72: advance(app)
	return true

func tick(app,dt:float):
	if kind<0:
		if muted: return
		delay-=dt
		if delay<=0.: offer(app)
		return
	left-=dt
	var c=app.city
	if left<=0:
		if active: app.notice(Words.t("expired"),Words.t("expired"))
		reset(c)
		return
	var diff:Vector3=c.pos-target
	var d:=diff.length()
	models[kind].visible=d<85.
	marker.visible=d<85.
	if not active: return
	if kind==MEDIC:
		hold=hold+dt if c.foot and d<1.85 and absf(c.speed)<.16 else 0.
		if hold>=3.: complete(app)
	elif kind==RADAR and not c.foot and absf(diff.z)<2.13 and absf(diff.x)<.68:
		var kmh:float=absf(c.speed)*3.6
		if kmh>=9 and kmh<=21: advance(app)

func hint(c)->String:
	var info:String=Words.t(["relay","aid","pace","inspect","lookat"][kind])
	if kind==MEDIC: info+=" %.1f/3"%hold
	elif points.size()>1: info+=" %d/%d"%[phase+1,points.size()]
	if kind==RADAR and c.foot: info=Words.t("drive")
	if kind!=RADAR and not c.foot and c.pos.distance_to(target)<7: info=Words.t("exit")
	return controls(info)+"   %ds"%ceili(left)
