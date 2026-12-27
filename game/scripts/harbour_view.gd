extends RefCounted

const City=preload("res://scripts/tide.gd")
const LIME:="37eed1"
const GOLD:="ffbf57"
const NAVY:="101529"
const RED:="ff6162"
var lamp:Node3D
var carriage:Node3D
var blades:=[]
var dots:=[]
var cop:Node3D
var pointer:Node3D
var mirror:Node3D
var ink
var ticker:=0.

func build(w):
	ink=w.ink
	radio_build(w)
	# Cantilever lamps and overhead tram power. One shared static batch per finish.
	for z in [-9,-21,-33]:
		for side in [-1,1]:
			var p:=Vector3(3.55*side,0,z)
			w.block(p+Vector3.UP*2.35,Vector3(.108,4.7,.108),NAVY)
			w.block(p+Vector3.UP*.61,Vector3(.18,1.22,.18),"33465b")
			w.block(p+Vector3(-.57*side,4.59,0),Vector3(1.32,.11,.13),NAVY)
			w.block(p+Vector3(-1.04*side,4.47,0),Vector3(.58,.14,.28),"ffe1ae")
			for y in [1.32,1.53]:
				w.block(p+Vector3.UP*y,Vector3(.131,.089,.131),LIME if side==1 else RED)
		w.block(Vector3(0,4.56,z),Vector3(7.14,.043,.043),NAVY)
		w.block(Vector3(0,4.13,z),Vector3(2.42,.68,.09),"16203a")
		for i in 5:
			w.block(Vector3(.38*(i-2),4.12,z+.062),Vector3(.095,.38,.04),RED if i==2 else LIME,"box",Vector3(0,0,.49 if i<2 else -.49))
	# The elevated line sits above the second crossing. Its pylons are off the road.
	for j in [-1,1]:
		w.block(Vector3(0,5.92,-18+j*1.14),Vector3(76,.27,.25),NAVY)
		w.block(Vector3(0,6.06,-18+j*1.14),Vector3(76,.05,.22),LIME)
		for x in [-30,30]:
			w.block(Vector3(x,3,-18+j),Vector3(.51,6,.5),NAVY)
	for i in 44:
		w.block(Vector3(i*1.6-34,5.83,-18),Vector3(.43,.2,2.4),"47576b")
	carriage=Node3D.new()
	w.add_child(carriage)
	for j in [-1,0,1]:
		var center:=Vector3(5.18*j,0,0)
		ink.shape(carriage,center,Vector3(4.95,2.35,2.46),"742643")
		ink.shape(carriage,center+Vector3.UP*1.2,Vector3(5.02,.16,2.51),NAVY)
		for s in [-1,1]:
			ink.shape(carriage,center+Vector3(0,-.55,s*1.25),Vector3(4.9,.13,.06),GOLD)
			for k in 5:
				ink.shape(carriage,center+Vector3((k-2)*.94,.37,s*1.24),Vector3(.72,.93,.05),"fff6ac" if k!=2 else NAVY)
			var side=center+Vector3(0,0,s*1.286)
			for k in 5:
				var p=side+Vector3((k-2)*.94,.37,0)
				if k==2:
					ink.shape(carriage,p+Vector3.DOWN*.43,Vector3(.866,1.91,.044),NAVY)
					for t in [-1,1]:
						ink.shape(carriage,p+Vector3(t*.196,.02,s*.041),Vector3(.314,.746,.028),"43869a")
						ink.shape(carriage,p+Vector3(t*.358,-.44,s*.04),Vector3(.036,1.758,.027),GOLD)
				else:
					ink.shape(carriage,p+Vector3.UP*.13,Vector3(.713,.036,.031),NAVY)
					ink.shape(carriage,p+Vector3.DOWN*.24,Vector3(.296,.031,.321),"795061" if (k+j)%3 else "2c4553","pole").rotation.x=PI*.5
					ink.shape(carriage,p+Vector3(0,-.418,s*.018),Vector3(.544,.123,.039),NAVY)
			for y in [-.901,1.02]:
				ink.shape(carriage,side+Vector3.UP*y,Vector3(4.846,.056,.042),GOLD)
			ink.shape(carriage,center+Vector3(1.553*s,-1.177,0),Vector3(1.194,.421,1.967),NAVY)
	for s in [-1,1]:
		ink.shape(carriage,Vector3(s*7.7,.1,0),Vector3(.1,.38,1.4),RED)
	ink.combine(carriage,"train65")
	# A striped harbour light, tidal markers and flood barriers.
	var tower:=Vector3(6,0,-66)
	for i in 7:
		w.block(tower+Vector3.UP*(1.15+i*2.3),Vector3(4.36-i*.29,2.32,4.36-i*.29),"e6d6c3" if i%2 else "8f304c","pole")
	w.block(tower+Vector3.UP*16.1,Vector3(4.55,.34,4.55),NAVY,"pole")
	w.block(tower+Vector3.UP*17.4,Vector3(2.82,2.3,2.82),GOLD,"pole")
	w.block(tower+Vector3.UP*19.31,Vector3(4.29,1.68,4.29),NAVY,"roof")
	lamp=Node3D.new()
	w.add_child(lamp)
	lamp.position=tower+Vector3.UP*17.32
	for i in 6:
		ink.shape(lamp,Vector3(0,0,2.+i*.72),Vector3(.4+i*.29,.83,.44),"fff6ac")
	ink.combine(lamp,"beacon65")
	for x in range(-24,25,12):
		for z in [-6,-30]:
			for side in [-1,1]:
				var p:=Vector3(x+side*3.75,0,z)
				w.block(p+Vector3.UP*2.44,Vector3(.2,4.9,.22),"435274")
				for k in 4:
					w.block(p+Vector3.UP*(.33+k*.46),Vector3(.23,.18,.26),GOLD if k%2 else RED)
				for k in 2:
					w.block(Vector3(x+side*(1.85+k*.75),4.53,z+.17),Vector3(.91,.18,.18),LIME if z==-6 else GOLD,"box",Vector3(0,0,side*.4))
			w.block(Vector3(x,4.56,z),Vector3(7.85,.73,.28),NAVY)
			w.block(Vector3(x,4.94,z),Vector3(7.85,.06,.34),LIME if z==-6 else RED)
			for k in 7: w.block(Vector3(x,4.5+.18*sin(float(k)*PI/3),z+.15)+Vector3.RIGHT*(k-3)*.26,Vector3(.2,.095,.07),LIME)
	for i in 5:
		var base:=Vector3(-30,0,-6-i*12)
		w.block(base+Vector3.UP*6,Vector3(.7,12,.7),"728492","pole")
		var rotor:=Node3D.new()
		w.add_child(rotor)
		rotor.position=base+Vector3.UP*12
		blades.append(rotor)
		for j in 3:
			var angle:=j*TAU/3
			ink.shape(rotor,Vector3(-sin(angle),cos(angle),0)*2.65,Vector3(.49,5.4,.33),"e6d6c3","roof").rotation.z=angle
		ink.shape(rotor,Vector3.ZERO,Vector3.ONE*.88,RED,"gem")
		ink.combine(rotor,"wind65")
	for s in [-1,1]:
		for i in 6:
			var base:=Vector3(s*365.,0,-42-i*12.)
			w.block(base,Vector3(4.2,2.5,3.8),"442949","gem")
			w.block(base+Vector3.UP*1.25,Vector3(3.2,1.4,3.45),"725985")
			for k in 4: w.block(base+Vector3(-s*1.62,1.36,k*.76-1.11),Vector3(.1,.31,.52),GOLD)
	# Repeat a row of ivory sleepers to distinguish the market and garage at speed.
	for x in [-24,-12,0,12,24]:
		for k in 7:
			w.block(Vector3(x+(k-3)*.86,.03,-9),Vector3(.48,.025,1.2),"d7d1bf")

func dashboard(dash):
	var root:=Node3D.new()
	dash.add_child(root)
	root.position=Vector3(.59,1.22,-1.02)
	root.rotation=Vector3(-.25,-.36,0)
	var panel:=Node3D.new()
	root.add_child(panel)
	ink.shape(panel,Vector3.ZERO,Vector3(.285,.31,.018),NAVY)
	for i in 5: ink.shape(panel,Vector3((i-2)*.048,0,.011),Vector3(.005,.25,.002),"557298")
	for i in 6: ink.shape(panel,Vector3(0,(i-2.5)*.048,.011),Vector3(.20,.005,.002),"557298")
	ink.combine(panel,"city_plan")
	garage_dot=ink.shape(root,chart(Vector3.ZERO),Vector3(.024,.024,.004),LIME)
	radio_dot=ink.shape(root,Vector3.ZERO,Vector3.ONE*.021,"ce9bff","gem")
	pointer=ink.shape(root,Vector3.ZERO,Vector3(.021,.032,.006),"fff6ac","roof")
	cop=ink.shape(root,Vector3.ZERO,Vector3.ONE*.016,RED,"gem")
	for i in 3: dots.append(ink.shape(root,Vector3.ZERO,Vector3.ONE*.015,GOLD,"gem"))
	mirror=Node3D.new()
	dash.add_child(mirror)
	mirror.position=Vector3(0,1.895,-.86)
	ink.shape(mirror,Vector3.ZERO,Vector3(.37,.125,.02),NAVY)
	ink.shape(mirror,Vector3(0,0,.015),Vector3(.124,.114,.05),"5d6484","gem")
	for s in [-1,1]: ink.shape(mirror,Vector3(s*.024,0,.04),Vector3(.021,.009,.006),RED)

var garage_dot:Node3D
var overview:=false

func chart(at:Vector3)->Vector3:
	var d:=Vector2(at.x,-at.z-(192. if overview else 30.))*(.00035 if overview else .004)
	var factor:=maxf(1.,maxf(absf(d.x)/.13,absf(d.y)/.142))
	return Vector3(d.x/factor,d.y/factor,.016)

func update(city,stamp:float):
	if stamp<ticker: return
	ticker=stamp+.04
	overview=absf(city.pos.x)>31. or city.pos.z< -64. or city.pos.z>5.
	garage_dot.position=chart(Vector3.ZERO)
	radio_dot.visible=radio_step<4 and not city.job and not city.load_mask
	if radio_dot.visible: radio_dot.position=chart(STATIONS[radio_step])+Vector3.BACK*.012
	for i in 4:
		flags[i].visible=i==radio_step and radio_dot.visible
		flags[i].position.y=2.7+.12*sin(stamp*2.)
	ferry.position=Vector3(sin(city.time*TAU/90.)*27.,.31+.14*sin(city.time),-437.)
	if radio_step==4: lamp.rotation.z=.35
	carriage.position=Vector3(fposmod(city.time*5.2,90.)-45,7.36,-18)
	lamp.rotation.y=city.time*.82
	for i in blades.size(): blades[i].rotation.z=i+city.time*.8
	pointer.position=chart(city.pos)+Vector3.BACK*.015
	pointer.rotation.z=city.yaw
	cop.visible=city.chasing
	if city.chasing: cop.position=chart(city.police)
	mirror.visible=city.job==5 and not city.seals
	for i in 3:
		var dot=dots[i]
		var sites=City.SITES[city.job] if city.job else City.CARGO
		dot.visible=i<sites.size()
		if not dot.visible: continue
		var point:Vector3=sites[i]
		var mask:int=city.seals if city.job else (city.unavailable if city.online or city.shared81 else city.load_mask)
		dot.visible=(not (mask&(1<<i))) and (not city.flooded or not City.Coast.basin(point) or city.vehicle in [5,7,11])
		if city.job and not city.active_site(i): dot.hide()
		dot.position=chart(point)
		dot.scale=Vector3.ONE*(.010+i*.006 if city.job==6 else .017)

# Optional local lighthouse restoration. This never changes the server wallet.
const STATIONS:=[Vector3(-12,0,0),Vector3(-24,0,-48),Vector3(24,0,-36),Vector3(12,0,0)]
var radio_step:=0
var tuning:=0.
var flags:=[]
var radio_dot:Node3D
var ferry:Node3D
func radio_build(w):
	for pt in STATIONS:
		var pole:Vector3=pt+Vector3.RIGHT*3.25
		w.block(pole+Vector3.UP*2.,Vector3(.1,4.,.1),GOLD,"pole")
		w.block(pole+Vector3.UP*3.84,Vector3(.77,.15,.77),LIME,"pole")
		var flag=ink.shape(w,pt+Vector3.UP*2.7,Vector3(.42,.52,.42),"ce9bff","roof")
		flag.rotation.x=PI
		flags.append(flag)
	ferry=Node3D.new()
	w.add_child(ferry)
	ink.shape(ferry,Vector3.ZERO,Vector3(6,1.08,2.4),RED)
	ink.shape(ferry,Vector3(0,.95,0),Vector3(4.,1.16,1.9),"fff0cf")
	for i in 6:
		ink.shape(ferry,Vector3((i-2.5)*.57,1.04,.965),Vector3(.39,.42,.09),NAVY)
	ink.combine(ferry,"last_ferry")

func radio(city,dt:float,passenger:bool)->bool:
	if radio_step>=4 or city.job or passenger or city.load_mask:
		tuning=0.
		return false
	var distance:float=city.pos.distance_to(STATIONS[radio_step])
	if distance<2.1 and absf(city.speed)<.65: tuning+=dt
	else: tuning=0.
	if tuning<1.2: return false
	tuning=0.
	radio_step+=1
	return true

# Only build these three meshes on first use. All ornamental parts are batched.
var stations:=[]
var timer_ring:Node3D
func vault_update(w,c,stamp:float,calm:bool):
	var step:int=c.vault_step() if c.job==7 else 3
	if stations.is_empty() and step==3: return
	if stations.is_empty():
		for i in 3:
			var model:=Node3D.new()
			w.add_child(model)
			stations.append(model)
			model.position=City.SITES[7][i]+Vector3.UP*2.85
			var accent:String=[GOLD,"ce9bff",LIME][i]
			for j in 24:
				var a:=TAU*j/24.
				ink.shape(model,Vector3(.99*sin(a),.99*cos(a),0),Vector3(.208,.055,.05),accent).rotation.z=-a
			if i==0:
				ink.shape(model,Vector3.ZERO,Vector3(1.38,.86,.09),"ecedfa")
				for signum in [-1,1]:
					ink.shape(model,Vector3(.0,.21,.06*signum),Vector3(1.38,.15,.035),NAVY)
					ink.shape(model,Vector3(-.39,-.15,.06*signum),Vector3(.34,.21,.04),"e79b37")
					for j in 3: ink.shape(model,Vector3(.06+j*.16,-.15,.06*signum),Vector3(.085,.085,.04),NAVY)
			elif i==1:
				ink.shape(model,Vector3.ZERO,Vector3(1.24,1.24,.23),"495780")
				ink.shape(model,Vector3.ZERO,Vector3(1.02,1.02,.32),NAVY)
				for j in 8:
					var a:=TAU*j/8
					ink.shape(model,Vector3(.33*sin(a),.33*cos(a),0),Vector3(.16,.27,.39),accent).rotation.z=-a
				ink.shape(model,Vector3.ZERO,Vector3(.44,.44,.55),GOLD,"gem")
			else:
				ink.shape(model,Vector3(0,-.2,0),Vector3(.14,1.06,.14),"edf4ff")
				ink.shape(model,Vector3(0,.27,0),Vector3.ONE*.28,GOLD,"gem")
				for signum in [-1,1]:
					for j in 9:
						var a:=(j-4)*.21
						ink.shape(model,Vector3(.63*cos(a)*signum,.22+.63*sin(a),0),Vector3(.09,.11,.08),accent).rotation.z=a*signum
			ink.combine(model,"fog-vault"+str(i))
		timer_ring=Node3D.new()
		w.add_child(timer_ring)
		for j in 24:
			var a:=TAU*j/24.
			ink.shape(timer_ring,Vector3(1.92*sin(a),.09,1.92*cos(a)),Vector3(.42,.075,.16),LIME).rotation.y=a
		ink.combine(timer_ring,"checkpoint-circle")
	for i in 3: stations[i].visible=i==step
	timer_ring.visible=step<3
	if step==3: return
	var target:Vector3=City.SITES[7][step]
	var delta:Vector3=c.pos-target
	var mesh:Node3D=stations[step]
	if delta.length_squared()>.4: mesh.rotation.y=atan2(delta.x,delta.z)
	mesh.position.y=2.85+(0. if calm else sin(stamp*1.6)*.08)
	timer_ring.position=target
	var size:=1.-.7*clampf(c.hold/City.HOLD[step],0.,1.)
	timer_ring.scale=Vector3(size,1.,size)
