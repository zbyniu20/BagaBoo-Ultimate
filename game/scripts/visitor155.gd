extends RefCounted

var mask
var hands=[]
var aura
var phase=0.
var wait=4.
var serial=0
var echo=0.
var last=-1
var variant=0
const EDGE=["f9c661","b8ef97","f14d6d","61daff","b69aff","ff9846"]
const COAT=["26223b","224446","69233f","2b3972","453366","593742"]

func mount(r,ink):
	var k=r.hunter.species
	var c=EDGE[k]
	var coat=COAT[k]
	var body=r.guard
	mask=Node3D.new()
	body.add_child(mask)
	mask.position.y=1.98
	ink.shape(body,Vector3.UP*.96,Vector3([.87,1.21,.69,.97,.81,1.12][k],1.86,.66),coat,"roof" if k%2==0 else "pole")
	ink.shape(body,Vector3.UP*1.56,Vector3(.92,.44,.49),coat,"gem")
	ink.shape(mask,Vector3.ZERO,Vector3(.52,.67,.47),"100f21","gem")
	for s in [-1,1]:
		var arm=Node3D.new()
		body.add_child(arm)
		hands.append(arm)
		arm.position=Vector3(s*.43,1.63,0)
		ink.shape(arm,Vector3.DOWN*.43,Vector3(.17,.95,.18),coat,"pole")
		for f in 3:
			ink.shape(arm,Vector3((f-1)*.067,-.98,.058),Vector3(.044,.36-.04*f,.056),c,"roof").rotation.x=2.83
		ink.combine(arm,"talon155"+str(k))
		ink.shape(mask,Vector3(s*.092,.025,.222),Vector3(.087,.043,.045),"ff6156","gem")
		match k:
			0:
				ink.shape(mask,Vector3(0,.29,0),Vector3(.86,.12,.76),c,"pole")
				ink.shape(mask,Vector3(0,.45,0),Vector3(.69,.24,.63),coat,"pole")
				ink.shape(body,Vector3(.13*s,1.1,.232),Vector3(.07,.87,.1),c).rotation.z=.15*s
			1:
				for i in 4:
					ink.shape(mask,Vector3(s*(.19+i*.116),.29+i*.11,0),Vector3(.097,.41,.122),c,"roof").rotation.z=s*(-.54 if i%2 else -1.14)
					ink.shape(body,Vector3(.27*s,.49+i*.28,.23),Vector3(.13,.41,.19),c,"gem").rotation.z=s*.74
			2:
				ink.shape(mask,Vector3(s*.3,.39,0),Vector3(.38,.93,.35),c,"roof").rotation.z=-s*.48
				for i in 4: ink.shape(mask,Vector3(.102*s*(i+.3),-.29,.17),Vector3(.16,.18,.27),c,"gem")
			3:
				for i in 6:
					ink.shape(body,Vector3(s*(.55+i*.071),1.5-i*.1,0),Vector3(.17,1.16,.11),c if i%2 else coat).rotation.z=-s*(.21+i*.13)
				ink.shape(mask,Vector3(.27*s,.03,0),Vector3(.11,.84,.42),c)
			4:
				ink.shape(mask,Vector3(.34*s,.09,-.09),Vector3(.39,.55,.44),coat,"gem")
				ink.shape(mask,Vector3(.36*s,.12,.117),Vector3(.19,.035,.038),c)
				ink.shape(body,Vector3(.19*s,.88,.15),Vector3(.041,1.6,.062),c).rotation.z=.24*s
			5:
				for j in 6:
					var f=j*PI/6
					ink.shape(mask,Vector3(s*sin(f),s*cos(f),0)*.46,Vector3(.076,.19,.15),c).rotation.z=-f
				ink.shape(mask,Vector3(.084*s,-.104,.25),Vector3(.031,.28,.044),c).rotation.z=.8*s
	ink.combine(body,"coat155"+str(k))
	ink.combine(mask,"mask155"+str(k))
	aura=Node3D.new()
	r.rack.add_child(aura)
	for i in 13:
		ink.shape(aura,Vector3(sin(i*2.4)*.52,i*.165,cos(i*2.4)*.42),Vector3(.065,.21,.057),c,"gem")
	ink.combine(aura,"motes155"+str(k))
	aura.hide()

func tick(a,r,dt):
	var h=r.hunter
	var soft=a.setting("quiet_effects")
	var audible=not soft and not a.setting("low_sound")
	phase+=dt
	wait-=dt
	echo=maxf(0.,echo-dt)
	if wait<=0. and not h.active():
		serial+=1
		variant=posmod(h.seed_id+serial*7+r.errors+h.previous,3)
		wait=6.+variant*2.+(3. if h.help else 0.)
		echo=1.62
		aura.position=Vector3((-1 if serial%2 else 1)*1.78,-1.18,-2.36)
		if audible: a.sound.fx((h.species+variant)%6,aura.global_position+Vector3.UP*1.3)
	aura.visible=not soft and echo>0.
	if aura.visible:
		aura.rotation.y=phase*(variant+1)
		aura.position.y=-1.18+(1.62-echo)*.41
		aura.scale=Vector3.ONE*maxf(.01,sin(PI*echo/1.62))
	if h.state!=last and audible and h.state in [h.SUSPECT,h.CHASE,h.SEARCH]:
		a.sound.fx(h.species,r.guard.global_position+Vector3.UP*1.52)
	last=h.state
	if soft: return
	mask.rotation.z=.23*sin(phase*(1.+h.species*.33))
	mask.rotation.y=clampf(-h.position.x*.34,-.6,.6)
	for i in 2:
		hands[i].rotation.z=(2*i-1)*(.36+.24*sin(phase*3.+i))
		hands[i].rotation.x=-1.4 if h.active() else -.32
