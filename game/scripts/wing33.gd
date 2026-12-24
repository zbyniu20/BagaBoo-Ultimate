extends RefCounted

# A west passage through three furnished rooms. The exterior address,
# rather than the save seed, determines the layout and the loot identity.
const INK="182537"
const TEAL="37eed1"
const GOLD="ffbf57"
const LIGHT="fff6ac"
const OUT:=Vector3(-15.9,0,0)
var address:Vector3
var key:String
var variant:int
var route:Array[Vector3]=[]
var cache:Node3D
var latch:Node3D
var unlocked:=false
var looted:=false
var box_at:Vector3
var switch_at:Vector3
var theme:int
var method:int
var clock:=0.
var dwell:=0.
var relay:=false

func setup(room,w,at:Vector3,hue:String):
	address=at
	var x:=floori(at.x/12.)+30
	var z:=floori(at.z/12.)+36
	key="city33_%d"%(x+60*z)
	looted=room.journal.has(key)
	variant=posmod(31*x+17*z+x*z*11,27)
	theme=posmod(x*7+z*13+room.district,9)
	method=posmod(x+3*z+room.district,4)
	var tints:=["7a5444","42576d","672f57","604238","33455a","372949","286a75","564558","255c4b"]
	var tint:String=tints[theme]
	w.block(Vector3(-11,-.11,0),Vector3(12.1,.22,10.94),tint)
	w.block(Vector3(-11,3.83,0),Vector3(12,.21,10.94),INK)
	for side in [-1,1]:
		room.wall(w,Vector3(-11,1.9,5.44*side),Vector3(12.,3.8,.14),INK)
		w.block(Vector3(-11,.33,5.32*side),Vector3(12.,.12,.09),hue)
	room.wall(w,Vector3(-17,1.9,0),Vector3(.16,3.8,11),INK)
	for i in 3:
		var col:=-5.-4.*i
		var gap:=0. if i==0 else float((variant/(1 if i==1 else 3))%3-1)*2.65
		for side in [-1,1]:
			var edge:float=gap+side*1.1
			var len_z:=5.42-absf(edge) if signf(edge)==side else 5.42+absf(edge)
			room.wall(w,Vector3(col,1.9,(edge+side*5.42)*.5),Vector3(.15,3.8,len_z),tint)
			w.block(Vector3(col,1.42,edge),Vector3(.26,2.84,.12),GOLD)
		w.block(Vector3(col,3.28,gap),Vector3(.2,.94,2.33),INK)
		w.block(Vector3(col,2.83,gap),Vector3(.27,.083,2.22),TEAL)
		route.append(Vector3(col,0,gap))
		var mid:=col-2.
		w.block(Vector3(mid,3.6,0),Vector3(1.64,.08,.52),LIGHT)
		for s in [-1,1]:
			var loc:=Vector3(mid,0,4.59*s)
			# Keep both aisles and all crossing points free for the rig.
			room.wall(w,loc+Vector3.UP*.43,Vector3(2.84,.86,1.19),INK)
			w.block(loc+Vector3.UP*.9,Vector3(2.94,.09,1.24),hue)
			exhibit(w,loc+Vector3.UP*.96,(theme+3*i+int(s>0))%9,tint,s)
		for j in 9:
			w.block(Vector3(mid,.007,(j-4)*.79),Vector3(3.84,.012,.021),INK)
		# A wall island in one of the rooms divides a pair of circulation loops.
		if variant/9==i:
			room.wall(w,Vector3(mid,1.24,0),Vector3(.67,2.48,2.1),tint)
			for s in [-1,1]:
				w.block(Vector3(mid+s*.35,1.56,0),Vector3(.05,1.08,1.5),INK)
				for k in 6:
					w.block(Vector3(mid+s*.39,1.56,k*.19-.48),Vector3(.05,.28+.13*((k+theme)%5),.084),TEAL if k%2 else GOLD)
	var side:=1 if (x+z)%2 else -1
	switch_at=Vector3(-7.,0,3.42*side)
	box_at=Vector3(-15.,0,-3.42*side)
	for p in [switch_at,box_at,OUT]:
		w.block(p+Vector3.UP*.018,Vector3(1.06,.029,1.06),TEAL if p==OUT else GOLD,"pole")
	w.block(Vector3(-16.88,1.22,0),Vector3(.08,2.44,1.86),hue)
	w.block(Vector3(-16.81,2.58,0),Vector3(.14,.16,2.18),TEAL)
	for s in [-1,1]: w.block(Vector3(-16.76,1.22,s*.91),Vector3(.11,2.44,.09),TEAL)
	latch=w.ink.shape(w,switch_at+Vector3.UP*1.17,Vector3(.36,.6,.36),TEAL,"gem")
	cache=w.ink.shape(w,box_at+Vector3.UP*1.04,Vector3(.76,.46,.54),GOLD)
	latch.visible=not looted
	cache.visible=not looted

func exhibit(w,p:Vector3,id:int,tint:String,side:int):
	match id:
		0: # Model boats
			for i in 2:
				var b:=p+Vector3.RIGHT*(i-.5)*1.3
				w.block(b+Vector3.UP*.14,Vector3(1.13,.28,.59),"b57348","gem")
				w.block(b+Vector3.UP*.77,Vector3(.04,1.54,.04),GOLD)
				w.block(b+Vector3(.24,.89,0),Vector3(.4,.83,.09),LIGHT,"box",Vector3(0,0,.19))
		1: # Stacked freight
			for i in 5: w.block(p+Vector3((i%3-1)*.86,.38+(i/3)*.74,0),Vector3(.77,.71,.83),GOLD if i%2 else tint)
		2: # Neon noodle bar
			for i in 4:
				var v:=p+Vector3.RIGHT*(i-1.5)*.62
				w.block(v+Vector3.UP*1.92,Vector3(.44,.77,.44),"fb90c4" if i%2 else GOLD,"gem")
				w.block(v+Vector3.UP*.15,Vector3(.46,.29,.46),LIGHT,"pole")
		3: # Valve bank
			for i in 6:
				var b:=p+Vector3.RIGHT*(i-2.5)*.42
				w.block(b+Vector3.UP*.95,Vector3(.25,1.9,.25),"b57348","pole")
				w.block(b+Vector3(0,.84+.5*(i%2),-.19*side),Vector3(.34,.08,.34),"ff6162","pole",Vector3(PI*.5,0,0))
		4: # Security consoles
			for i in 4:
				var q:=p+Vector3((i%2-.5)*1.18,.49+.82*(i/2),0)
				w.block(q,Vector3(1.12,.79,.64),INK)
				w.block(q+Vector3.FORWARD*.33*side,Vector3(.94,.58,.035),TEAL if i==2 else "4188bc")
		5: # Votive lights
			for i in 12:
				var b:=p+Vector3((i%6-2.5)*.34,0,(i/6-.5)*.45)
				var h:=.22+(i*7%5)*.16
				w.block(b+Vector3.UP*.5*h,Vector3(.18,h,.18),LIGHT,"pole")
				w.block(b+Vector3.UP*(h+.16),Vector3(.11,.29,.11),GOLD,"gem")
		6: # Diving helmets
			for i in 3:
				var b:=p+Vector3((i-1)*.91,.54,0)
				w.block(b,Vector3(.83,.95,.83),"c57947","gem")
				w.block(b+Vector3.FORWARD*.38*side,Vector3(.46,.18,.46),TEAL,"pole",Vector3(PI*.5,0,0))
		7: # Book stacks
			for j in 3:
				w.block(p+Vector3.UP*.6*j,Vector3(2.7,.06,.74),"905038")
				for k in 10: w.block(p+Vector3((k-4.5)*.24,.27+.6*j,0),Vector3(.19,.42+.03*(k%4),.52),[tint,GOLD,TEAL,"b54d37"][(j+k)%4])
		8: # Conservatory
			for i in 3:
				var b:=p+Vector3.RIGHT*(i-1)*.82
				w.block(b+Vector3.UP*.35,Vector3(.63,.67,.63),tint,"pole")
				for k in 5: w.block(b+Vector3(.24*sin(k*1.27),1.04,.24*cos(k*1.27)),Vector3(.34,1.3,.33),"55ad76","gem",Vector3(.38,k*1.27,.28))

func pulse_open()->bool:
	return fmod(clock,2.4)<1.12

func tick(pos:Vector3,dt:float):
	if unlocked or not latch.visible: return
	clock+=dt
	if method==1:
		dwell=dwell+dt if pos.distance_to(switch_at)<1.15 else 0.
		if dwell>=1.5: unlock()
	elif method==3:
		latch.scale=Vector3.ONE*(1.28 if pulse_open() else .54)
		latch.rotation.y=clock*2.

func unlock():
	unlocked=true
	latch.hide()

func press():
	if not latch.visible or method==1: return
	if method==2 and not relay:
		relay=true
		switch_at=Vector3(-11,0,-switch_at.z)
		latch.position=switch_at+Vector3.UP*1.17
	elif method!=3 or pulse_open():
		unlock()

func prompt(app)->String:
	match method:
		1: return app.line("Stań przy krysztale","Stand by the crystal")+"  %.1f/1.5"%dwell
		2: return app.line("Połącz przekaźniki","Link relays")+("  2/2" if relay else "  1/2")
		3: return app.line("Naciśnij przy dużym krysztale","Press on the large pulse")+("  ✓" if pulse_open() else "  …")
	return app.line("Włącz zasilanie","Restore power")

func waypoint(at:Vector3,goal:Vector3)->Vector3:
	# Point at the next doorway until the player reaches its opening.
	var closest:=goal
	for gate in route:
		if (gate.x-at.x)*(gate.x-goal.x)>=0.: continue
		if absf(at.x-gate.x)<.53 and absf(at.z-gate.z)<.67: continue
		if absf(at.x-gate.x)<absf(at.x-closest.x): closest=gate
	return closest
