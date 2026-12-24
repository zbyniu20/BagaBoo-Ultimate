extends RefCounted

# Local spectral combat. Aim follows the tracked controller in world space.
const Coast=preload("res://scripts/coast.gd")
const SEA="37eed1"
const GOLD="ffbf57"
const VIOLET="ce9bff"
const COLOUR=[SEA,GOLD,VIOLET]
const NAME=[["Pistolet jonowy","Ion pistol"],["Rozpraszacz","Scatter gun"],["Impuls stazy","Stasis pulse"]]
const RANGE=[22.,10.,6.]
const WAIT=[.29,.87,2.4]
var bodies:=[]
var guns:=[]
var health:=[0,0,0]
var freeze:=[0.,0.,0.]
var beam:Node3D
var dot:Node3D
var equipped:=0
var cooldown:=0.
var shield:=5
var grace:=0.
var clock:=0.
var active:=false
var held:=true
var shots:=0
var kills:=0
var origin:Vector3
var last_hit:=false

func build(w):
	for i in 3:
		var b:=Node3D.new()
		w.add_child(b)
		var ink=w.ink
		var hue:String=COLOUR[i]
		var dark:String=["144349","602637","312653"][i]
		ink.shape(b,Vector3.ZERO,Vector3(.78,1.14,.65) if i!=1 else Vector3(1.34,.73,.75),dark,"gem")
		ink.shape(b,Vector3(0,.29,0),Vector3(.57,.57,.53),"0b1020","gem")
		for s in [-1,1]:
			ink.shape(b,Vector3(s*.105,.32,.256),Vector3(.135,.072,.062),hue,"gem")
			if i==0: ink.shape(b,Vector3(s*.28,.69,0),Vector3(.16,.68,.16),hue,"roof").rotation.z=-s*.47
			elif i==1: ink.shape(b,Vector3(s*.66,.23,0),Vector3(.8,.16,.48),hue,"gem").rotation.z=s*.48
			else:
				for k in 5: ink.shape(b,Vector3(s*(.29+k*.095),.08+k*.08,.03),Vector3(.13,.74-.08*k,.2),hue,"roof")
		for j in 5:
			ink.shape(b,Vector3((j-2)*.14,-.38-.086*(j%3),0),Vector3(.15,.83-.05*i,.16),hue if j==2 else dark,"roof").rotation.z=PI+.15*(j-2)
		ink.combine(b,"spectre33_"+str(i))
		bodies.append(b)
		var g:=Node3D.new()
		w.add_child(g)
		ink.shape(g,Vector3(0,0,-.12),Vector3(.08,.095,.25),"24354b")
		ink.shape(g,Vector3(0,-.068,-.04),Vector3(.061,.144,.069),"101529").rotation.x=-.19
		if i==2:
			for j in 9:
				var a:=TAU*j/9
				ink.shape(g,Vector3(.104*cos(a),.104*sin(a),-.25),Vector3(.031,.075,.09),hue).rotation.z=a
		else:
			for k in i+1:
				var x:float=(k-i*.5)*.064
				ink.shape(g,Vector3(x,.022,-.24),Vector3(.057,.24,.057),dark,"pole").rotation.x=PI*.5
				ink.shape(g,Vector3(x,.022,-.36),Vector3(.055,.039,.055),hue,"pole").rotation.x=PI*.5
		ink.shape(g,Vector3(0,.061,-.12),Vector3(.034,.012,.17),hue)
		ink.combine(g,"launcher33_"+str(i))
		guns.append(g)
	beam=w.ink.shape(w,Vector3.ZERO,Vector3.ONE,SEA)
	dot=w.ink.shape(w,Vector3.ZERO,Vector3.ONE*.083,GOLD,"gem")
	stop()

func hide_gear():
	for g in guns: g.hide()
	dot.hide()
	beam.hide()
	held=true

func stop():
	active=false
	for b in bodies: b.hide()
	hide_gear()

func begin(at:Vector3,difficulty:int):
	stop()
	origin=at
	active=true
	clock=0.
	kills=0
	shots=0
	cooldown=0.
	shield=5
	grace=3.
	for i in 3:
		var spawn:=at+Vector3((i-1)*2.12,0,-6.-i*1.35)
		if not Coast.sight(at,spawn) or not Coast.passage(spawn,true,true):
			var dir:=1 if at.x<0 else -1
			spawn=at+Vector3(dir*(5.+i*1.3),0,(i-1)*1.5)
		bodies[i].position=spawn+Vector3.UP*1.45
		bodies[i].show()
		health[i]=[2,3,2][i]+difficulty
		freeze[i]=0.

func shot(start:Vector3,aim:Vector3):
	if not active or cooldown>0 or not aim.is_finite() or aim.length_squared()<.9: return
	cooldown=WAIT[equipped]
	shots+=1
	last_hit=false
	var hits:=[]
	var nearest:=INF
	for i in 3:
		if health[i]<=0: continue
		var d:Vector3=bodies[i].position-start
		var distance:=d.length()
		if distance>RANGE[equipped]: continue
		if not Coast.sight(start*Vector3(1,0,1),bodies[i].position*Vector3(1,0,1)): continue
		if equipped!=2:
			var tolerance:float=.55+distance*(.034 if equipped==0 else .32)
			if aim.dot(d)<=0 or aim.cross(d).length()>tolerance: continue
		if equipped==0:
			if distance>=nearest: continue
			hits.clear()
			nearest=distance
		hits.append(i)
	for i in hits:
		last_hit=true
		if equipped==2: freeze[i]=2.
		health[i]-=[1,2,1][equipped]
		if health[i]<=0:
			kills+=1
			bodies[i].hide()

func tick(app,dt:float,tracked:bool):
	if not active: return
	clock+=dt
	cooldown=maxf(0.,cooldown-dt)
	grace=maxf(0.,grace-dt)
	var p:Vector3=app.city.pos
	for i in 3:
		if health[i]<=0: continue
		var b=bodies[i]
		freeze[i]=maxf(0.,freeze[i]-dt)
		var at:Vector3=b.position*Vector3(1,0,1)
		var close:=at.distance_to(p)
		if freeze[i]<=0 and close>1.3:
			var desired:Vector3=at.move_toward(p,dt*[1.18,.81,1.52][i])
			for axis in [Vector3.RIGHT,Vector3.BACK]:
				var next:Vector3=at+(desired-at)*axis
				if Coast.passage(next,true,app.city.flooded): at=next
		b.position=at+Vector3.UP*(1.46+.15*sin(clock*2.7+i))
		b.rotation.y=atan2(p.x-at.x,p.z-at.z)
		b.rotation.z=.42 if freeze[i]>0 else 0.
		if close<1.65 and grace<=0 and freeze[i]<=0 and Coast.sight(at,p):
			shield-=1
			grace=1.6
	if not app.city.foot or not tracked:
		hide_gear()
		return
	var anchor:Transform3D=app.controllers[1].global_transform if app.xr else app.cam.global_transform.translated_local(Vector3(.19,-.17,-.35))
	for i in 3: guns[i].visible=i==equipped
	guns[equipped].global_transform=anchor
	var aim:Vector3=-anchor.basis.z.normalized()
	var start:Vector3=anchor.origin
	var trigger:bool=app.controllers[1].get_float("trigger")>.6 if app.xr else Input.is_key_pressed(KEY_F)
	if trigger and not held: shot(start,aim)
	held=trigger
	var span:float=RANGE[equipped]
	for j in range(1,ceili(span*4)+1):
		if not Coast.road((start+aim*j*.25)*Vector3(1,0,1),true):
			span=(j-1)*.25
			break
	dot.visible=span>.45
	dot.position=start+aim*span
	beam.visible=span>.45 and not app.setting("quiet_effects")
	if beam.visible:
		beam.global_transform=anchor.translated_local(Vector3(0,0,-span*.5)).scaled_local(Vector3(.008,.008,span))
		beam.material_override=app.island.paint("fff6ac" if cooldown>WAIT[equipped]-.12 else COLOUR[equipped])
