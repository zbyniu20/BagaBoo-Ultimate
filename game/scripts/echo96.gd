extends RefCounted
const TITLES=["The drowned nave|Zatopiona nawa","Orchard of eyes|Sad oczu","Platform Zero|Peron Zero"]
const INTRO=["The bell trapped nine voices. Find its clapper.|Dzwon uwięził dziewięć głosów. Znajdź serce dzwonu.","The orchard remembers your steps. Steal its seed.|Sad pamięta twoje kroki. Wykradnij nasiono.","The last train has no driver. Recover the ticket.|Ostatni pociąg jedzie sam. Odzyskaj bilet."]
const ENDINGS=[
["Nine voices go quiet. The sea keeps their names.|Dziewięć głosów milknie. Morze zabiera ich imiona.","The bell calls another ship onto the reef.|Dzwon zwabia kolejny statek na rafę.","The lost choir guides the fleet home.|Zaginiony chór prowadzi flotę do domu."],
["The eyes close. Something crawls under the roots.|Oczy się zamykają. Coś pełznie pod korzeniami.","The seeds follow you back to the station.|Nasiona jadą z tobą na stację.","The first living tree takes root at dawn.|O świcie zapuszcza korzenie pierwsze żywe drzewo."],
["The train vanishes with the last passenger.|Pociąg znika z ostatnim pasażerem.","You are the new conductor of the midnight train.|Zostajesz konduktorem nocnego pociągu.","The passengers step out into daylight.|Pasażerowie wychodzą na światło dnia."]]
const HUE=["5ff4ed","ff7366","ffbf53"]
const GOALS=[[Vector3(-6,0,4),Vector3(6,0,-3),Vector3(-5,0,-11),Vector3(0,0,-16)],[Vector3(6,0,6),Vector3(-7,0,-1),Vector3(5,0,-9),Vector3(0,0,-16)],[Vector3(-4,0,7),Vector3(4,0,0),Vector3(-4,0,-8),Vector3(0,0,-16)]]
const RELICS=[Vector3(7,0,10),Vector3(-8,0,-12),Vector3(5,0,-14)]
const WIDTH=[9.,8.65,5.85]
const COVES=[
	[Vector3(-2,0,10),Vector3(1,0,0),Vector3(-1,0,-8)],
	[Vector3(4,0,11),Vector3(1,0,3),Vector3(-3,0,-6),Vector3(2,0,-13)],
	[Vector3(-4,0,11),Vector3(4,0,4),Vector3(-4,0,-4),Vector3(4,0,-12)]]
const DEFENCE=["Look at the warden|Patrz na strażnika","Stop or step on moss|Stań lub wejdź na mech","Cross on ●|Przejdź na ●"]
const ACTION=["Pull down|Pociągnij w dół","Lift the seed|Unieś ziarno","Punch down|Skasuj ruchem w dół"]
const FINAL=[["Silence","Call","Guide","Ucisz","Wezwij","Prowadź"],["Bury","Scatter","Plant","Zakop","Rozsiej","Zasadź"],["Depart","Drive","Free","Odjedź","Prowadź","Uwolnij"]]
var pulse=preload("res://scripts/pulse101.gd").new()
var spark
var warning
var alert=0.
var immunity=0.
var safe_mark=-1
var next_tone=0.
var second_beat=false
var warn_after=0.
var cue=""
var strokes=[null,null]
var low=false
var muted=false
var short=false
var speed=4.4
const WINDUP=.85
var id=0
var relic
var watcher
var found=false
var ending=-1
var rest=0.
var pattern=0
var held=0.
var previous=-1
var home=Vector3(0,0,-10)
static func light(l,k):
	# Floor reflections and edge light use the existing unshaded box layer.
	# Nothing here creates a light, shadow map, alpha surface or new draw pass.
	if k==0:
		for i in 12:
			var r=TAU*i/12.
			l.part(Vector3(1.84*sin(r),3.2+1.84*cos(r),-17.97),Vector3(.32,1.63,.18),"378ea3" if i%2 else "b78962",4,0,r)
		for s in [-1,1]:
			for i in 8:
				var p=Vector3(s*9.15,0,14.-4.*i)
				l.part(p+Vector3.UP*3.47,Vector3(.055,5.51,1.36),"185475",4)
				l.part(p+Vector3(-s*.04,3.55,0),Vector3(.052,4.14,.18),"65d4da",4)
				l.part(p+Vector3(-s*.04,4.27,0),Vector3(.056,.2,1.02),"a2e3bf",4)
				for n in 3:
					l.part(p+Vector3(-s*(1.15+n*1.65),.038,.36*n),Vector3(1.5,.008,1.16-.24*n),["267ea2","206284","1e4c70"][n],4,.18*s)
		for p in COVES[0]:
			for s in [-1,1]:
				l.part(p+Vector3(s*1.52,2.52,0),Vector3(.31,.44,.31),"fff5b5",4)
				for i in 3:
					l.part(p+Vector3(s*(1.37-i*.25),.073+i*.003,-.31+i*.41),Vector3(1.3-.22*i,.003,.18),"98745e" if i%2 else "bf9962",4,s*.15)
	elif k==1:
		for i in 26:
			var r=TAU*i/26.
			l.part(Vector3(4.48*sin(r),4+2.42*cos(r),-17.64),Vector3(.11,.57,.07),"ed5362",4,0,r)
		for s in [-1,1]:
			for n in 17:
				var z=15.-1.93*n
				var x=s*(4.73+1.4*cos(n*2.7+s))
				var p=Vector3(x,.26+.36*(1.+cos(n*1.15)),z)
				l.part(p,Vector3(.07,.14,.07),"ffcc7c",4,0,.4*s)
				l.part(p+Vector3(s*.23,.11,.08),Vector3(.047,.06,.044),"ffc66e",4)
				l.part(p+Vector3(0,4.67,.11),Vector3(.13,.21,.03),"f2764c",4,0,.75)
				l.part(Vector3(x,.054,z),Vector3(.1,.04,.47),"c65850",4,.3*s)
	else:
		# Station clock approaching midnight.
		for i in 36:
			var r=TAU*i/36.
			l.part(Vector3(1.83*sin(r),2.52+1.83*cos(r),-17.8),Vector3(.21,.39 if i%3==0 else .13,.09),"ffe7ac" if i%3==0 else "ac7042",4,0,r)
		l.part(Vector3(0,3.17,-17.8),Vector3(.14,1.4,.11),"ffdc84",4)
		l.part(Vector3(-.2,2.92,-17.8),Vector3(.09,.86,.12),"eb8b46",4,0,-.48)
		for s in [-1,1]:
			for n in 8:
				var z=14.-4.*n
				l.part(Vector3(s*5.,.065,z),Vector3(1.94,.008,1.54),"735357" if n%2 else "645062",4)
				l.part(Vector3(s*4.45,.071,z),Vector3(.95,.004,.076),"d69758",4)
				l.part(Vector3(s*5.61,4.81,z),Vector3(.14,.08,1.67),"ffcb76",4)
				if n%3==1:
					# One unlit passenger behind selected carriage windows.
					l.part(Vector3(s*6.14,2.31,z+2.),Vector3(.07,.43,.39),"191934")
					l.part(Vector3(s*6.14,1.91,z+2.),Vector3(.08,.51,.71),"191934")

static func scenery(l,k):
	light(l,k)
	var c=HUE[k]
	var base=["0f213a","21182e","101828"][k]
	l.part(Vector3(0,-.32,0),Vector3(44,.62,44),base)
	for j in 17:
		var z=16.-j*2.
		if k==0:
			l.part(Vector3(0,.01,z),Vector3(4,.03,1.94),"1d2b45" if j%2 else "293852")
		elif k==1:
			l.part(Vector3(2*sin(j*.7),.015,z),Vector3(4.4,.05,2.7),"57293d" if j%2 else "4a2139",2)
		else:
			l.part(Vector3(0,.04,z),Vector3(2.86,.09,.3),"5b4a57")
			for x in [-1,1]:
				l.part(Vector3(x*.92,.096,z),Vector3(.09,.1,2.),"8e969f")
				l.part(Vector3(x*4.4,.03,z),Vector3(5.,.06,1.95),"404259")
				for n in 4: l.part(Vector3(x*2.34,.075,z+n*.42-.66),Vector3(.22,.03,.24),"efa64f")
		for s in [-1,1]:
			if k!=1: l.part(Vector3(s*2.08,.11,z),Vector3(.06,.06,1.93),c,4)
			var p=Vector3(s*(10 if k!=2 else 7),0,z)
			match k:
				0:
					l.part(Vector3(s*5.7,.015,z),Vector3(7,.034,1.99),"113751")
					for n in 5:
						l.part(Vector3(s*(4.7+sin(j*3+n*5)*2),.045,z+n*.35-.86),Vector3(.7+.43*cos(j*n),.01,.04),"399cab",4,.07*n)
					if j%4==0 and s==1:
						l.part(Vector3(0,8.5,z),Vector3(.09,6.,.09),"2b2640")
						l.part(Vector3(0,5.6,z),Vector3(1.71,1.73,1.71),"cc8d36",1)
						l.part(Vector3(0,4.84,z),Vector3(1.86,.14,1.86),"ffd579",2)
						l.part(Vector3(0,4.65,z),Vector3(.38,.47,.38),"ffe694",3)
					l.part(p+Vector3.UP*4,Vector3(1.44,8.,1.44),"293652",2)
					for y in [.3,1.,6.,7.5]:
						l.part(p+Vector3.UP*y,Vector3(1.57,.14,1.57),c if y==1. else "69779a",0)
					if j%2==0:
						l.part(p+Vector3(-s*5,10,0),Vector3(11.9,.8,.82),"41516a",0,0,s*.42)
						l.part(p+Vector3(-s*5,9.5,0),Vector3(11.9,.06,.12),c,4,0,s*.42)
					else:
						l.part(p+Vector3(s*1,3.8,0),Vector3(.14,6,1.91),"17485a",4)
				1:
					var height=3.2+sin(j*3.2+s)*1.6
					for leaf in 5:
						var x=4.2+sin(leaf*4.6+j*.619+s)*2.8
						var y=.15+.11*sin(j+leaf)
						l.part(Vector3(x*s,y,z+leaf*.25-.75),Vector3(.14,y*2,.15),["b83661","8f205d","672568"][leaf%3],0,0,s*.55)
					for n in 5:
						var h=6.9+cos(n*.673+j*1.35)
						l.part(Vector3((9.-n*1.67)*s,h,z),Vector3(2.21,.17,.22),"45192d",0,0,.35*sin(n+j))
						if (j+n)%4==1:
							var b=Vector3((9.-n*1.67)*s,h-1.42,z)
							l.part(b+Vector3.UP*.73,Vector3(.038,1.52,.038),"934461")
							l.part(b,Vector3(.28,.44,.28),"ff5f4e",3)
					l.part(p+Vector3.UP*height*.5,Vector3(.85,height,.89),"2c1729",2,0,s*.16)
					for f in (2 if j%2 else 3):
						l.part(p+Vector3(s*(f-1)*1.4,height,.45*f),Vector3(2.4,2.4+sin(j),2.6),["48183d","812149","321533"][f],3)
					if j%2 and j%5: continue
					l.part(p+Vector3(-s*2.4,height,0),Vector3(.81,1.18,1.44),"ffd49a",3)
					l.part(p+Vector3(-s*2.81,height,.21),Vector3(.16,.83,.5),base,3)
					l.part(p+Vector3(-s*2.9,height+.17,.29),Vector3(.065,.19,.132),"fff4d8",4)
				2:
					l.part(p+Vector3.UP*1.9,Vector3(1.6,3.5,1.96),"433859")
					l.part(p+Vector3(-s*.83,2.29,0),Vector3(.06,1.14,1.6),["493c51","ec9f4b","b5733b","fbb456"][j%4],4)
					l.part(p+Vector3(-s*.86,1.46,0),Vector3(.09,.17,2.),"e04f43")
					l.part(p+Vector3(0,5.1,0),Vector3(1.4,.21,2.1),"363e55")
					if j%3==0:
						l.part(Vector3(0,5,z),Vector3(15,.36,.33),"3b4766")
						l.part(Vector3(0,4.75,z),Vector3(3.2,.08,.19),c,4)
						l.part(Vector3(s*5,4.12,z),Vector3(2.9,.86,.27),"1a2234")
						for a in 4:
							l.part(Vector3(s*(4.59+.19*a),4.12+.14*(1.5-absf(a-1.5)),z+.16),Vector3(.21,.13,.06),c,4)
							l.part(Vector3(s*(4.59+.19*a),4.12-.14*(1.5-absf(a-1.5)),z+.16),Vector3(.21,.13,.06),c,4)
					for line in [-1,1]:
						l.part(p+Vector3(-s*.88,2.25,line*.82),Vector3(.07,1.33,.056),"0f1422")
					if j%4==2:
						l.part(p+Vector3(-s*.9,1.44,.05),Vector3(.08,2.81,1.65),"252038")
						for x in [-1,1]: l.part(p+Vector3(-s*.97,1.94,.39*x),Vector3(.1,1.03,.59),"607390")
	for i in 3:
		var point=GOALS[k][i]
		l.part(point,Vector3(2.1,.14,2.1),c,2)
		for j in 8:
			var r=j*PI/4.
			l.part(point+Vector3(sin(r),.17,cos(r)),Vector3(.14,.36,.14),"ffe6bd",4)
	if k==1:
		l.part(Vector3(0,4,-18.54),Vector3(12,7,.6),"6f133b",3)
		l.part(Vector3(0,4,-17.9),Vector3(8,4,.65),"ffa051",3)
		l.part(Vector3(0,4,-17.55),Vector3(1.6,3.8,.52),"111124",3)
		l.part(Vector3(.5,4.89,-17.23),Vector3(.47,.67,.2),"fffec4",3)
	for j in (30 if k==0 else 0):
		var angle=TAU*j/30.
		l.part(Vector3(sin(angle)*3.,3.2+cos(angle)*3.,-17.8),Vector3(.54,.54,.32),c if j%3 else "efffff",4,0,angle)
	l.part(Vector3(0,3,-19),Vector3(45,28,.55),base)
	l.part(Vector3(0,3,19),Vector3(45,28,.55),base)
	for s in [-1,1]: l.part(Vector3(13*s,3,0),Vector3(.5,26,44),base)
	# The protective marks are part of the room's existing multimeshes.
	for p in COVES[k]:
		match k:
			0:
				for side in [-1,1]:
					var post=p+Vector3(side*1.52,0,0)
					l.part(post+Vector3.UP*1.72,Vector3(.12,3.44,.12),"704966",2)
					l.part(post+Vector3.UP*2.52,Vector3(.32,.68,.32),"ffdc92",3)
					l.part(post+Vector3.UP*2.92,Vector3(.51,.42,.51),"ef9043",1)
					l.part(post+Vector3(-side*.76,3.78,0),Vector3(1.86,.19,.3),"e09e56",0,0,side*.48)
			1:
				l.part(p+Vector3.UP*.085,Vector3(3.35,.05,3.35),"35735c",2)
				for i in 12:
					var f=p+Vector3(1.21,.19,0).rotated(Vector3.UP,i*TAU/12.)
					l.part(f,Vector3(.28,.39,.2),"72d791",3,i*.8,.58)
			2:
				for side in [-1,1]:
					l.part(p+Vector3(side*1.38,.75,0),Vector3(.16,1.5,.16),"d38d5e",2)
					for y in [1.32,1.16]:
						l.part(p+Vector3(side*1.38,y,0),Vector3(.18,.07,.18),"fff59d",2)
		for j in 16:
			var r=j*TAU/16.
			l.part(p+Vector3(1.5,.15,0).rotated(Vector3.UP,r),Vector3(.1,.04,.48),["ffdc92","92ffb9","ffdc92"][k],4,r)

func ritual(ink,land):
	spark=Node3D.new()
	land.add_child(spark)
	for s in [-1,1]:
		ink.shape(spark,Vector3(s*.105,.087,0),Vector3(.289,.265,.255),"ff6389","gem")
		ink.shape(spark,Vector3(s*.112,.157,.102),Vector3(.093,.062,.025),"ffceae","gem")
	ink.shape(spark,Vector3(0,-.076,0),Vector3(.317,.317,.196),"fc4970").rotation.z=PI*.25
	ink.combine(spark,"pulse101")
	spark.hide()
	var frame=Node3D.new()
	land.target.add_child(frame)
	land.halo.hide()
	match id:
		0:
			ink.shape(frame,Vector3(0,1.52,0),Vector3(.49,.54,.49),"ffbf57","gem")
			ink.shape(frame,Vector3(0,1.33,0),Vector3(.84,.72,.84),"f9ad33","roof")
			ink.shape(frame,Vector3(0,1.,0),Vector3(.89,.092,.89),"ffe1a3","pole")
			ink.shape(frame,Vector3(0,.902,0),Vector3(.21,.22,.21),"e88943","gem")
			ink.shape(frame,Vector3(0,.589,0),Vector3(.037,.57,.037),"f9ab6a","pole")
			ink.shape(frame,Vector3(0,.303,0),Vector3(.086,.13,.086),"ffdf9a","gem")
		1:
			ink.shape(frame,Vector3(0,.735,0),Vector3(.084,1.32,.084),"508753","pole")
			ink.shape(frame,Vector3(0,1.48,0),Vector3(.43,.64,.43),"ffbf57","gem")
			for i in 7:
				var p=Vector3(.24,1.188,0).rotated(Vector3.UP,i*TAU/7.)
				ink.shape(frame,p,Vector3(.39,.315,.39),"82deaa","gem")
			for s in [-1,1]:
				ink.shape(frame,Vector3(s*.17,.65+s*.1,0),Vector3(.497,.18,.21),"449987","gem").rotation.z=s*.48
		2:
			land.halo.show()
			land.halo.scale=Vector3.ONE*.39
			ink.shape(frame,Vector3(0,.74,0),Vector3(.146,1.43,.146),"e7a458","pole")
			ink.shape(frame,Vector3(0,1.5,0),Vector3(.72,.72,.22),"1b2438")
			ink.shape(frame,Vector3(0,1.93,0),Vector3(.89,.069,.68),"f6ab49")
			for s in [-1,1]:
				ink.shape(frame,Vector3(s*.313,1.5,0),Vector3(.049,.72,.26),"ffbf57")
	ink.combine(frame,"ritual101_"+str(id))

func setup(a,v):
	id=v.id
	v.pos=Vector3(0,0,14)
	a.rig.position=v.pos+Vector3.UP*a.offset
	a.env.fog_density=.039
	var ink=a.island
	relic=ink.shape(v.land,RELICS[id]+Vector3.UP*1.1,Vector3(.36,.57,.36),"fff39e","gem")
	watcher=Node3D.new()
	v.land.add_child(watcher)
	watcher.position=home
	ink.shape(watcher,Vector3.UP*1.13,Vector3(1.15,2.6,1.1),"110d23","roof")
	ink.shape(watcher,Vector3.UP*2.05,Vector3(.83,.91,.77),"151129","gem")
	for s in [-1,1]:
		ink.shape(watcher,Vector3(s*.14,2.1,.35),Vector3(.143,.056,.1),HUE[id],"gem")
		ink.shape(watcher,Vector3(s*.48,1.21,.12),Vector3(.19,1.7,.17),"261631","pole").rotation.z=s*.32
	match id:
		0:
			for n in 7:
				var yaw=TAU*n/7.
				ink.shape(watcher,Vector3(.36*sin(yaw),2.48,.29*cos(yaw)),Vector3(.13,.41,.13),"ceab62","roof")
			for n in 4: ink.shape(watcher,Vector3(0,1.75-n*.21,0),Vector3(.8+.055*n,.081,.8+.055*n),"367487","pole")
		1:
			ink.shape(watcher,Vector3(0,2.1,.36),Vector3(.66,.52,.33),"f59836","gem")
			ink.shape(watcher,Vector3(0,2.1,.52),Vector3(.16,.47,.13),"281124","gem")
			for s in [-1,1]:
				for n in 5: ink.shape(watcher,Vector3(s*(.55+n*.084),1.6+.232*n,0),Vector3(.086,.46,.085),"872d51","pole").rotation.z=-s*.42
		2:
			ink.shape(watcher,Vector3(0,2.42,0),Vector3(1.12,.25,1.05),"29364c","pole")
			ink.shape(watcher,Vector3(0,2.31,.1),Vector3(.92,.052,.99),"ffbf53","pole")
			for side in [-1,1]:
				ink.shape(watcher,Vector3(side*.2,1.55,.19),Vector3(.071,.49,.11),"f4cb83").rotation.z=side*-.39
	for s in [-1,1]:
		ink.shape(watcher,Vector3(s*.32,1.38,.26),Vector3(.046,.76,.072),HUE[id]).rotation.z=-s*.18
		ink.shape(watcher,Vector3(s*.66,.53,.18),Vector3(.18,.067,.24),HUE[id])
	ink.combine(watcher,"watch96"+str(id))
	v.goal=GOALS[id][0]
	v.land.target.show()
	v.land.target.position=v.goal
	muted=a.setting("low_sound")
	low=muted or v.land.quiet
	short=a.setting("short_reach")
	if a.setting("slow_walk"): speed=2.8
	ritual(ink,v.land)
	warning=Label3D.new()
	watcher.add_child(warning)
	warning.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	warning.position.y=3.05
	warning.modulate=Color("ffdc92")
	readability(a,v)
	v.toast(INTRO[id])

func readability(a,v):
	var large=a.setting("large_captions101")
	warning.font_size=92 if large else 80
	warning.pixel_size=.007
	warning.outline_size=18
	warning.outline_modulate=Color("080d1a")
	var label=v.land.signpost
	label.font_size=58 if large else 48
	label.pixel_size=.0068
	label.outline_size=15
	label.outline_modulate=Color("080d1a")
	label.modulate=Color("fff3cf")
	label.position.y=2.52 if large else 2.4
	label.position.z=.09

func text(a,s):
	return s.get_slice("|",0 if a.english else 1)

func sound(a,index,where):
	if muted: return
	if low: a.sound.melody(index,where+Vector3.UP,true)
	else: a.sound.ring(index,where+Vector3.UP)

func mark_at(pos):
	for i in COVES[id].size():
		if pos.distance_squared_to(COVES[id][i])<=2.25: return i
	return -1

# Gesture displacement is measured from the instant the grip closes. No
# absolute reach requirement, no derivative across tracking loss or a menu.
func stroke(i,y,down,threshold):
	if y==null:
		strokes[i]=null
		return false
	if strokes[i]==null:
		strokes[i]=y
		return false
	if (strokes[i]-y)*(1 if down else -1)<threshold: return false
	strokes[i]=y
	return true

func gestures(a,p,enabled):
	var mask=0
	for i in 2:
		var y=null
		if enabled and (p&(1<<i)) and a.hands[i].visible:
			y=a.hands[i].position.y
		if stroke(i,y,id!=1,.08 if short else .16): mask|=1<<i
	return mask

func bait(a,v,dt,p,allow):
	var ready=pulse.charge>=pulse.CHARGE
	# A disappearing controller must never be treated as a release.
	if a.xr:
		if pulse.grip==4: allow=allow and a.hands[1].visible
		elif pulse.grip!=0: allow=allow and a.hands[0].visible and a.hands[1].visible
	var launched=pulse.tick(dt,p,allow,v.pos,v.yaw+a.cam.rotation.y,WIDTH[id]-.25)
	if launched:
		next_tone=0.
		second_beat=false
		v.delay=0.
	if pulse.active>0:
		if v.time>=next_tone:
			if low:
				if not second_beat: sound(a,0,pulse.point)
			else: a.sound.fx(6,pulse.point+Vector3.UP*1.2)
			next_tone=v.time+(.8 if second_beat else .2)
			second_beat=not second_beat
		cue=("Pulse " if a.english else "Puls ")+"%ds"%ceili(pulse.active)
	elif pulse.charge>=pulse.CHARGE:
		if not ready:
			sound(a,1,v.pos)
			v.delay=0.
		cue=text(a,"Keep L or R|Zostaw L lub R") if pulse.grip==3 else text(a,"Release to lure|Puść, by zwabić")
	elif pulse.charge>0:
		cue=("Pulse " if a.english else "Puls ")+"%d%%"%int(100.*pulse.charge/pulse.CHARGE)
	spark.visible=pulse.active>0 or pulse.charge>=pulse.CHARGE
	if spark.visible:
		spark.position=pulse.point+Vector3.UP*1.2
		var view=a.cam.global_position-spark.position
		spark.rotation.y=atan2(view.x,view.z)
		if not v.land.quiet: spark.position.y+=.05*sin(v.time*TAU)

func guard(a,v,dt,axis):
	rest=maxf(0.,rest-dt)
	immunity=maxf(0.,immunity-dt)
	var mark=mark_at(v.pos)
	if id==0 and mark>=0 and mark!=safe_mark:
		immunity=2.
		sound(a,1,v.pos)
	safe_mark=mark
	var seen=(-a.cam.global_basis.z).dot((watcher.position+Vector3.UP*1.9-a.cam.global_position).normalized())>.73
	var green=fmod(v.time,3.)<1.1
	var hidden=[seen or immunity>0.,mark>=0 or axis.length()<.1,green or mark>=0][id]
	var lured=pulse.active>0.
	var hunting=not hidden and not lured and rest<=0.
	var last=alert
	if hunting: alert=minf(WINDUP,alert+dt)
	elif id==1 and not lured and rest<=0. and mark<0: alert=maxf(0.,alert-dt*1.5)
	else: alert=0.
	var target=pulse.point if lured else v.pos
	var chasing=hunting and alert>=WINDUP
	if hunting and last==0. and v.time>=warn_after:
		if low: sound(a,0,watcher.position+Vector3.UP*.8)
		else: a.sound.fx([1,0,5][id],watcher.position+Vector3.UP*1.8)
		warn_after=v.time+2.5
	if lured or chasing:
		var rate=4.6 if lured else (1.45+v.step*.22)
		if chasing and id==2 and absf(v.pos.x)<2.: rate=4.2
		watcher.position=watcher.position.move_toward(target,dt*rate)
	if not v.land.quiet:
		watcher.position.y=.045*sin(v.time*3.4)
		relic.rotation.y=v.time*1.3
	var look=target-watcher.position
	if look.length_squared()>.01: watcher.rotation.y=atan2(look.x,look.z)
	var status="♪" if lured else ("!" if chasing else ("…" if hunting else "◇"))
	if warning.text!=status:
		warning.text=status
		warning.modulate=Color("ff9370" if hunting else ("ff92c4" if lured else "8cebd9"))
	if cue.is_empty():
		if rest>0.: cue=text(a,"Recovering|Odpoczywa")
		elif hidden:
			if id==0 and immunity>0.: cue=text(a,"Shelter|Osłona")+" %.1fs"%immunity
			else: cue="◇ "+text(a,DEFENCE[id])
		else:
			var r=a.cam.global_basis.inverse()*(watcher.position-v.pos)
			var side="→" if r.x>0 else "←"
			if absf(r.z)>absf(r.x): side="↓" if r.z>0 else "↑"
			var tell="%dm"%ceili(r.length()) if chasing else "%.1fs"%(WINDUP-alert)
			cue=status+" "+text(a,DEFENCE[id])+"  "+side+" "+tell
	if chasing and watcher.position.distance_squared_to(v.pos)<1.56:
		rest=5.
		alert=0.
		watcher.position=home if v.pos.distance_to(home)>6 else Vector3(0,0,14)
		pattern=0
		held=0.
		v.remaining-=10.
		v.toast("Caught • −10s|Schwytany • −10s")

func tick(a,v,dt,axis,p,hit):
	if not v.active: return
	var next=v.pos+Basis(Vector3.UP,v.yaw+a.cam.rotation.y)*Vector3(axis.x,0,-axis.y).limit_length()*dt*speed
	v.pos=Vector3(clampf(next.x,-WIDTH[id],WIDTH[id]),0,clampf(next.z,-17.1,17.1))
	a.rig.transform=Transform3D(Basis(Vector3.UP,v.yaw),v.pos+Vector3.UP*a.offset)
	var near=v.pos.distance_to(v.goal)<1.9
	var at_relic=not found and v.pos.distance_to(RELICS[id])<1.6
	var motion=gestures(a,p,a.xr and near and v.step<3)
	cue=""
	bait(a,v,dt,p,not near and not at_relic)
	guard(a,v,dt,axis)
	v.remaining-=dt
	if v.remaining<=0:
		v.leave(a)
		v.toast("Time up|Koniec czasu")
		return
	if at_relic:
		v.desc="Gold relic • A|Złota relikwia • A"
		if hit&4:
			found=true
			relic.hide()
			v.toast("Third ending unlocked • A|Trzeci finał odblokowany • A")
		return
	var rel=a.cam.global_basis.inverse()*(v.goal-v.pos)
	var arrow=("→" if rel.x>0 else "←") if absf(rel.x)>absf(rel.z) else ("↑" if rel.z<0 else "↓")
	var hint="L / R / A" if found else "L / R"
	var done=false
	var display="%d / 4"%(v.step+1)
	if v.step<3:
		match id:
			0:
				var seq=[[1,2,4],[2,4,1],[4,2,1]][v.step]
				if a.xr and seq[pattern]==4:
					# Accept the grip first, then the downward bell pull.
					hit=4 if motion or hit&4 else 0
				if near and hit:
					pattern=pattern+1 if hit==seq[pattern] else 0
					done=pattern==3
					sound(a,pattern,v.goal)
				hint="L → R → A" if v.step==0 else ("R → A → L" if v.step==1 else "A → R → L")
				hint+="  %d/3"%pattern
			1:
				var need=[1,2,3][v.step]
				held=held+dt if near and axis.length()<.1 and p==need else 0.
				if motion and held>0.: held=1.8
				done=held>=1.8
				hint=["L","R","L+R"][v.step]+"  %.1f / 1.8s"%held
			2:
				var green=fmod(v.time,3.)<1.1
				v.land.halo.material_override=a.island.paint("43ffcd" if green else "ff5363")
				if near and (hit&4 or motion):
					var cycle=int(v.time/3.)
					if not green: pattern=0
					elif cycle!=previous:
						pattern+=1
						previous=cycle
						sound(a,1,v.goal)
				done=pattern>=v.step+1
				var until=(1.1 if green else 3.)-fmod(v.time,3.)
				hint="A "+("●" if green else "×")+" %.1fs  %d/%d"%[until,pattern,v.step+1]
		display+="   "+hint
	elif near and hit in [1,2,4] and (hit!=4 or found):
		ending=[1,2,4].find(hit)
		var key="end97_%d_%d"%[id,ending]
		v.bonus=150 if not a.journal.has(key) else 0
		if v.award(a):
			v.active=false
			v.land.target.hide()
			v.desc=ENDINGS[id][ending]
		return
	if v.step==3:
		var base=0 if a.english else 3
		var names=FINAL[id]
		hint="L "+names[base]+"  R "+names[base+1]
		if found: hint+="  A "+names[base+2]
	elif near and a.xr:
		hint+=" • "+text(a,ACTION[id])
	elif not near and pulse.charge<=0. and pulse.cooldown<=0. and int(v.time/4.)%2==1:
		hint=text(a,"Lure • hold L+R or A|Wabik • trzymaj L+R lub A")
	v.desc="%s  %dm  •  %ds    %s\n%s"%[arrow,v.pos.distance_to(v.goal),v.remaining,hint,cue]
	if v.step<3 and not v.land.quiet:
		var point=v.land.target.position
		var eye=a.cam.global_position-point
		v.land.target.rotation.y=atan2(eye.x,eye.z)
	if v.land.signpost.text!=display: v.land.signpost.text=display
	if done:
		if a.xr and not v.land.quiet:
			for i in 2:
				if a.hands[i].visible:
					a.input_hand(i).trigger_haptic_pulse("haptic",0.,.16,.045,0.)
		pattern=0
		held=0.
		v.step+=1
		v.goal=GOALS[id][v.step]
		v.land.target.position=v.goal
		sound(a,2,v.goal)
