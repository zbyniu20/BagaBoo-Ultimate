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
static func scenery(l,k):
	var c=HUE[k]
	var base=["183247","322038","1c2136"][k]
	l.part(Vector3(0,-.32,0),Vector3(44,.62,44),base)
	for j in 17:
		var z=16.-j*2.
		if k==0:
			l.part(Vector3(0,.01,z),Vector3(4,.03,1.94),"293954" if j%2 else "364465")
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
					l.part(Vector3(s*5.7,.015,z),Vector3(7,.034,1.99),"165271")
					for n in 5:
						l.part(Vector3(s*(4.7+sin(j*3+n*5)*2),.045,z+n*.35-.86),Vector3(.7+.43*cos(j*n),.01,.04),"399cab",4,.07*n)
					if j%4==0 and s==1:
						l.part(Vector3(0,8.5,z),Vector3(.09,6.,.09),"2b2640")
						l.part(Vector3(0,5.6,z),Vector3(1.71,1.73,1.71),"cc8d36",1)
						l.part(Vector3(0,4.84,z),Vector3(1.86,.14,1.86),"ffd579",2)
						l.part(Vector3(0,4.65,z),Vector3(.38,.47,.38),"ffe694",3)
					l.part(p+Vector3.UP*4,Vector3(1.44,8.,1.44),"293652",2)
					for y in [.3,1.,6.,7.5]:
						l.part(p+Vector3.UP*y,Vector3(1.7,.16,1.7),c if y==1. else "69779a",2)
					if j%2==0:
						l.part(p+Vector3(-s*5,10,0),Vector3(11.9,.8,.82),"41516a",0,0,s*.42)
						l.part(p+Vector3(-s*5,9.5,0),Vector3(11.9,.06,.12),c,4,0,s*.42)
					else:
						l.part(p+Vector3(s*1,3.8,0),Vector3(.14,6,1.91),"287289",4)
				1:
					var height=3.2+sin(j*3.2+s)*1.6
					for leaf in 7:
						var x=4.2+sin(leaf*4.6+j*.619+s)*2.8
						var y=.15+.11*sin(j+leaf)
						l.part(Vector3(x*s,y,z+leaf*.25-.75),Vector3(.14,y*2,.15),["d14865","a3335f","922f74"][leaf%3],1,0,s*.42)
					for n in 5:
						var h=6.9+cos(n*.673+j*1.35)
						l.part(Vector3((9.-n*1.67)*s,h,z),Vector3(2.21,.17,.22),"45192d",0,0,.35*sin(n+j))
						if (j+n)%4==1:
							var b=Vector3((9.-n*1.67)*s,h-1.42,z)
							l.part(b+Vector3.UP*.73,Vector3(.038,1.52,.038),"934461")
							l.part(b,Vector3(.28,.44,.28),"ff5f4e",3)
					l.part(p+Vector3.UP*height*.5,Vector3(.85,height,.89),"2c1729",2,0,s*.16)
					for f in 3:
						l.part(p+Vector3(s*(f-1)*1.4,height,.45*f),Vector3(2.4,2.4+sin(j),2.6),["64234d","922e54","402244"][f],3)
					l.part(p+Vector3(-s*2.4,height,0),Vector3(.6,.81,1.08),"ffb087",3)
					l.part(p+Vector3(-s*2.7,height,0),Vector3(.13,.5,.5),base,3)
					l.part(p+Vector3(-s*2.8,height,.1),Vector3(.054,.26,.12),c,4)
				2:
					l.part(p+Vector3.UP*1.9,Vector3(1.6,3.5,1.96),"433859")
					l.part(p+Vector3(-s*.83,2.29,0),Vector3(.06,1.14,1.6),c if j%4 else "493c51",4)
					l.part(p+Vector3(-s*.86,1.46,0),Vector3(.09,.17,2.),"e04f43")
					l.part(p+Vector3(0,5.1,0),Vector3(1.4,.21,2.1),"363e55")
					if j%3==0:
						l.part(Vector3(0,5,z),Vector3(15,.36,.33),"3b4766")
						l.part(Vector3(0,4.75,z),Vector3(3.2,.08,.19),c,4)
						l.part(Vector3(s*5,4.12,z),Vector3(2.9,.86,.27),"1a2234")
						for a in 5:
							l.part(Vector3(s*(4.48+.17*a),4.12+.14*(2-absf(a-2)),z+.16),Vector3(.19,.13,.06),c,4)
							l.part(Vector3(s*(4.48+.17*a),4.12-.14*(2-absf(a-2)),z+.16),Vector3(.19,.13,.06),c,4)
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
	ink.combine(watcher,"watch96"+str(id))
	v.goal=GOALS[id][0]
	v.land.target.show()
	v.land.target.position=v.goal
	v.toast(INTRO[id])
func tick(a,v,dt,axis,p,hit):
	if not v.active: return
	var next=v.pos+Basis(Vector3.UP,v.yaw+a.cam.rotation.y)*Vector3(axis.x,0,-axis.y).limit_length()*dt*4.4
	if absf(next.x)<[9.,8.65,5.85][id] and absf(next.z)<17.1: v.pos=next
	a.rig.transform=Transform3D(Basis(Vector3.UP,v.yaw),v.pos+Vector3.UP*a.offset)
	rest=maxf(0.,rest-dt)
	var delta=v.pos-watcher.position
	var observed=(-a.cam.global_basis.z).dot(delta.normalized())<-.73
	if rest<=0 and not [observed,axis.length()<.1,fmod(v.time,4.)>2.][id]:
		watcher.position=watcher.position.move_toward(v.pos,dt*(1.15+v.step*.23))
	if not v.land.quiet:
		watcher.position.y=.045*sin(v.time*3.4)
		relic.rotation.y=v.time*1.3
	watcher.rotation.y=atan2(delta.x,delta.z)
	if delta.length()<1.25:
		rest=5.
		watcher.position=home if v.pos.distance_to(home)>6 else Vector3(0,0,14)
		pattern=0
		held=0.
		v.remaining-=10.
		v.toast("Caught • −10s|Schwytany • −10s")
	v.remaining-=dt
	if v.remaining<=0:
		v.leave(a)
		v.toast("Time up|Koniec czasu")
		return
	if not found and v.pos.distance_to(RELICS[id])<1.6:
		v.desc="Gold relic • A|Złota relikwia • A"
		if hit&4:
			found=true
			relic.hide()
			v.toast("Third ending unlocked • A|Trzeci finał odblokowany • A")
		return
	var near=v.pos.distance_to(v.goal)<1.9
	var rel=a.cam.global_basis.inverse()*(v.goal-v.pos)
	var arrow=("→" if rel.x>0 else "←") if absf(rel.x)>absf(rel.z) else ("↑" if rel.z<0 else "↓")
	var hint="L / R / A" if found else "L / R"
	var done=false
	if v.step<3:
		match id:
			0:
				var seq=[[1,2,4],[2,4,1],[4,2,1]][v.step]
				if near and hit:
					pattern=pattern+1 if hit==seq[pattern] else 0
					done=pattern==3
				hint="L → R → A" if v.step==0 else ("R → A → L" if v.step==1 else "A → R → L")
				hint+="  %d/3"%pattern
			1:
				held=held+dt if near and axis.length()<.1 and p==[1,2,3][v.step] else 0.
				done=held>=1.8
				hint=["L","R","L+R"][v.step]+"  %.1f / 1.8s"%held
			2:
				var green=fmod(v.time,3.)<1.1
				v.land.halo.material_override=a.island.paint("43ffcd" if green else "ff5363")
				if near and hit&4: pattern=pattern+1 if green and int(v.time/3.)!=previous else 0; previous=int(v.time/3.)
				done=pattern>=v.step+1
				hint="A   "+("●" if green else "×")+"  %d/%d"%[pattern,v.step+1]
	elif near and hit in [1,2,4] and (hit!=4 or found):
		ending=[1,2,4].find(hit)
		var key="end97_%d_%d"%[id,ending]
		v.bonus=150 if not a.journal.has(key) else 0
		if v.award(a):
			v.active=false
			v.land.target.hide()
			v.desc=ENDINGS[id][ending]
		return
	v.desc="%s  %dm  •  %ds    %s"%[arrow,v.pos.distance_to(v.goal),v.remaining,hint]
	v.land.signpost.text="%d / 4"%(v.step+1)
	if done:
		pattern=0
		held=0.
		v.step+=1
		v.goal=GOALS[id][v.step]
		v.land.target.position=v.goal
		a.sound.ring(2,v.goal+Vector3.UP)
