extends RefCounted

const BLACK:="0b1020"
const BONE:="eedbc2"
const BRASS:="cc823b"
const JADE:="37eed1"
const RED:="ff6162"
var ink
var root:Node3D
var torso:Node3D
var face:Node3D
var hands:=[]
var eyes:=[]
var wheel:Node3D
var jaw:Node3D
var cuffs:=[]
var sector:int
var kind:int
var next:=0.

func pivot(parent:Node3D,at:Vector3)->Node3D:
	var part:=Node3D.new()
	parent.add_child(part)
	part.position=at
	return part

func part(parent:Node3D,at:Vector3,size:Vector3,color:String,shape:="box",rot:=0.):
	var node=ink.shape(parent,at,size,color,shape)
	node.rotation.z=rot
	return node

var variant32:=0

func ornaments(coat:String,accent:String):
	# Attach only to existing fused meshes. Keep the attack origin unchanged.
	for s in [-1,1]:
		match kind:
			0,9: # directional listening horns
				part(face,Vector3(.58*s,.18,0),Vector3(.58,.68,.39),BRASS,"roof",PI*.5*s)
				part(face,Vector3(.89*s,.18,0),Vector3(.14,.46,.39),BLACK,"gem")
			1,10: # forked resonators
				for j in 3: part(torso,Vector3(s*(.55+j*.14),.7+j*.14,-.12),Vector3(.07,.87+j*.25,.09),accent if j==2 else BRASS,"box",-.4*s)
			2,14: # orbiting dial
				for j in 9:
					var a:=PI*j/9
					part(torso,Vector3(s*.86*sin(a),.78+.93*cos(a),-.38),Vector3(.16,.29,.12),BONE if j%3==0 else BRASS,"box",-s*a)
			3,5: # mantle of scale leaves
				for j in 5: part(torso,Vector3(s*(.42+.075*j),.49-.13*j,.13),Vector3(.29,.64,.26),["46715a","28513f","985039"][j%3],"gem",s*.88)
			4: # spindly, folded spider legs
				for j in 3:
					part(torso,Vector3(s*.7,.4-.27*j,-.08),Vector3(.115,1.14,.12),coat,"box",-1.02*s)
					part(torso,Vector3(s*1.29,.21-.27*j,-.08),Vector3(.12,1.09,.12),BONE,"roof",s*2.88)
			6,12:
				part(torso,Vector3(.54*s,.53,0),Vector3(.67,.29,.68),BRASS,"pole")
				for j in 4: part(torso,Vector3((.47+.12*j)*s,.42-.09*j,.09),Vector3(.15,.55,.18),coat if j%2 else BONE,"roof",s*2.61)
			7,13:
				part(face,Vector3(.48*s,.04,0),Vector3(.42,.91,.39),TINT32[variant32],"gem",s*.52)
				part(face,Vector3(.56*s,-.31,.11),Vector3(.14,.36,.19),accent,"pole")
			8:
				part(face,Vector3(.36*s,.65,-.13),Vector3(.43,.92,.35),coat,"gem",-.33*s)
				part(face,Vector3(.36*s,.65,.02),Vector3(.24,.57,.11),BONE,"gem",-.33*s)
			11:
				part(torso,Vector3(.59*s,.74,.07),Vector3(.45,.7,.42),BONE,"gem",-.43*s)
				part(torso,Vector3(.59*s,.78,.28),Vector3(.29,.083,.045),BLACK)
			15:
				part(torso,Vector3(.51*s,.12,-.17),Vector3(.52,1.08,.72),coat,"box",.26*s)
				part(torso,Vector3(.53*s,.52,.23),Vector3(.41,.19,.08),BONE)
		for j in variant32:
			part(torso,Vector3((.36+j*.065)*s,-.28-j*.08,.05),Vector3(.087,.45,.12),TINT32[variant32],"roof",s*2.27)
const TINT32:=["a4cdee","c95d43","ffe1ae","37eed1","ce9bff","ffbf57","fb90c4"]

func build(w,region:int,style:int,stage:=0):
	variant32=stage%7
	ink=w.ink
	sector=region
	kind=style
	root=pivot(w,Vector3.ZERO)
	torso=pivot(root,Vector3.UP*.95)
	face=pivot(torso,Vector3.UP*.91)
	var coat:String=["26354c","343225","852749","213e5c","471631","483130"][sector]
	var accent:String=[JADE,"ffbf57","ff6162","72bdff","fb90c4","ffbf57"][sector]
	var tag:="apparition"+str(kind)+"_"+str(sector)+"_"+str(stage)
	ornaments(coat,accent)
	match sector:
		0: # A receiver carried by two long, suspended antennae.
			part(torso,Vector3.ZERO,Vector3(.65,1.55,.47),coat,"roof")
			part(face,Vector3.ZERO,Vector3(.84,.59,.48),BLACK)
			part(face,Vector3(0,0,.25),Vector3(.73,.38,.04),coat)
			for i in 8: part(face,Vector3(i*.077-.27,-.11,.28),Vector3(.041,.08,.04),BRASS)
			for s in [-1,1]:
				part(face,Vector3(s*.47,.52,0),Vector3(.039,.87,.039),BONE,"pole",-.45*s)
				part(face,Vector3(s*.66,.913,0),Vector3.ONE*.09,accent,"gem")
		1: # Stag skull with asymmetric fruit-bearing branches.
			part(torso,Vector3.ZERO,Vector3(.98,1.54,.6),coat,"gem")
			part(face,Vector3(0,-.17,.07),Vector3(.48,.98,.44),BONE,"roof",PI)
			for s in [-1,1]:
				for i in 3:
					part(face,Vector3(s*(.29+i*.28),.41+i*.24,0),Vector3(.102,.58,.1),coat,"pole",-s*.86)
					part(face,Vector3(s*(.38+i*.28),.74+i*.24,0),Vector3(.067,.41,.067),BRASS,"pole")
				part(face,Vector3(.73*s,.37,0),Vector3(.18,.24,.18),RED,"gem")
		2: # Bell-shaped parade costume with a paper crown.
			part(torso,Vector3(0,-.08,0),Vector3(1.46,1.57,.96),coat,"roof")
			for i in 5: part(torso,Vector3(0,.27-i*.18,.18+i*.06),Vector3.ONE*.105,BRASS,"gem")
			part(face,Vector3.ZERO,Vector3(.65,.74,.58),BONE,"gem")
			part(face,Vector3(0,-.105,.305),Vector3.ONE*.165,RED,"gem")
			for i in 7: part(face,Vector3((i-3)*.10,.39+absf(i-3)*.045,0),Vector3(.15,.43,.12),BRASS if i%2 else coat,"roof",(3-i)*.25)
		3: # A cabinet of storm records with a staircase of displaced drawers.
			for i in 6:
				var p:=Vector3(.11*sin(i*1.6),-.75+i*.26,.08*cos(i*1.7))
				part(torso,p,Vector3(.8,.235,.52),coat if i%2 else BLACK)
				part(torso,p+Vector3.BACK*.279,Vector3(.22,.047,.05),BRASS)
			for i in 4: part(face,Vector3(0,(i-1)*.19,0),Vector3(.7,.16,.51),"2b4d79" if i%2 else BLACK,"box",.082*(i-1))
		4: # Twin porcelain masks. The back mask faces the player when it bows.
			part(torso,Vector3(0,-.06,0),Vector3(1.15,1.69,.55),coat,"roof")
			for s in [-1,1]:
				part(face,Vector3(s*.21,0,0),Vector3(.47,.79,.51),BONE if s==1 else "92748d","gem",s*.31)
				for k in 4: part(torso,Vector3(s*(.15+k*.12),.51,.13),Vector3(.24,.56,.11),BRASS if k==1 else BONE,"gem",s*k*.36)
			part(face,Vector3(0,.51,0),Vector3(.94,.11,.61),BLACK,"pole")
			part(face,Vector3(0,.76,0),Vector3(.51,.46,.48),coat,"pole")
		5: # Brass escapement with an independent moving hand.
			part(torso,Vector3.ZERO,Vector3(.61,1.45,.42),BLACK,"pole")
			part(face,Vector3.ZERO,Vector3(.91,.91,.35),coat,"gem")
			for i in 12:
				var angle:=i*TAU/12
				part(face,Vector3(-sin(angle),cos(angle),0)*.51,Vector3(.123,.22,.21),BRASS if i%3 else BONE,"box",angle)
			wheel=pivot(face,Vector3(0,0,.32))
			part(wheel,Vector3.UP*.21,Vector3(.044,.54,.055),accent)
			part(wheel,Vector3.ZERO,Vector3.ONE*.12,BONE,"gem")
	# Asymmetric torn hems and brass clasps. The jaws open independently.
	jaw=pivot(face,Vector3(0,-.19,.259))
	# A second row of teeth, ribs and hanging signal wires follow the jaw and chest.
	for side in [-1,1]:
		for j in 4:
			part(torso,Vector3(side*(.226-j*.016),.32-j*.144,.256),Vector3(.34-j*.016,.049,.079),BRASS if j==0 else BONE,"box",-side*(.18+.09*j))
		part(face,Vector3(.34*side,-.036,.14),Vector3(.065,.29,.094),BRASS,"pole",side*.2)
		for j in 5:
			part(face,Vector3(side*(.35+.026*sin(j+kind)),-.24-.064*j,.14),Vector3.ONE*(.105 if j==4 else .06),accent if j==4 else coat,"gem")
	part(torso,Vector3(0,.1,.325),Vector3(.127,.35,.095),BLACK,"gem")
	part(torso,Vector3(0,.1,.36),Vector3(.051,.26,.06),accent,"gem")
	var mouth_width:float=[.61,.24,.34,.45,.34,.38][sector]
	part(jaw,Vector3.ZERO,Vector3(mouth_width,.088,.1),BLACK)
	for j in 7:
		var len_tooth:=.054+.024*sin(j*3.84+kind)
		part(jaw,Vector3((j-3)*mouth_width*.124,.052,.059),Vector3(mouth_width*.11,len_tooth,.034),BONE,"roof")
	for j in 6:
		part(jaw,Vector3((j-2.5)*mouth_width*.124,-.026,.061),Vector3(mouth_width*.094,.066,.029),BONE,"roof",PI)
	ink.combine(jaw,tag+"jaw")
	for k in range(-3,4):
		var length:=.24+.15*sin(kind*.71+k*7.)
		part(torso,Vector3(k*.118,-.747,.13),Vector3(.16,length,.27),coat if k%2 else BLACK,"roof",PI-.06*k)
	for s in [-1,1]:
		part(face,Vector3(s*.16,.033,.282),Vector3(.228,.16,.086),BLACK,"gem",s*.13)
		part(face,Vector3(s*.17,.114,.28),Vector3(.194,.041,.046),BRASS,"box",s*.32)
		part(torso,Vector3(s*.377,.52,0),Vector3(.325,.247,.327),coat,"gem")
		part(torso,Vector3(s*.298,.449,.163),Vector3(.095,.092,.073),BRASS,"gem")
		var arm=pivot(torso,Vector3(s*.4,.47,0))
		hands.append(arm)
		part(arm,Vector3(0,-.302,0),Vector3(.21,.71,.22),coat,"pole")
		part(arm,Vector3(0,-.57,0),Vector3(.24,.083,.24),BRASS,"pole")
		var cuff=pivot(arm,Vector3(0,-.612,0))
		cuffs.append(cuff)
		part(cuff,Vector3.ZERO,Vector3(.218,.215,.209),BLACK,"gem")
		part(cuff,Vector3(0,-.24,0),Vector3(.127,.45,.152),coat,"pole")
		part(cuff,Vector3(0,-.436,0),Vector3(.25,.21,.157),coat,"gem")
		for j in 3:
			part(cuff,Vector3((j-1)*.08,-.66,.02),Vector3(.055,.36,.065),BONE,"roof",PI+(j-1)*.14)
		ink.combine(cuff,tag+"forearm")
		ink.combine(arm,tag+"arm")
		for i in 1+kind%3: part(torso,Vector3(s*.2,-.41+i*.13,.275),Vector3(.21,.045,.042),accent,"box",s*.42)
	# Sector silhouette at the shoulder, fused into the original torso mesh.
	for s in [-1,1]:
		for n in 3:
			var q=Vector3(s*(.381+.097*n),.615-.046*n,-.09)
			match sector:
				0: part(torso,q,Vector3(.136,.35+.105*n,.14),BONE,"pole",-.29*s)
				1: part(torso,q-Vector3.UP*.24,Vector3(.101,.59+.14*n,.136),coat,"roof",PI+.22*s)
				2: part(torso,q,Vector3(.25,.33,.32),BRASS if n==1 else coat,"gem")
				3: part(torso,q,Vector3(.175,.46,.062),BONE if n==1 else coat,"box",-.47*s)
				4: part(torso,q,Vector3(.14,.55-.11*n,.21),BRASS if n==1 else coat,"roof",-.51*s)
				5: part(torso,q,Vector3(.134,.28,.198),BRASS,"box",-.46*s*n)
	# A broken enamel ribcage frames the heart, with an open silhouette below.
	for s in [-1,1]:
		for n in 4:
			part(torso,Vector3(s*.173,.173-n*.091,.317),Vector3(.29-.024*n,.036,.053),BRASS,"box",s*(.343+.065*n))
		for j in 2:
			part(torso,Vector3(s*(.29+.113*j),-.46,.08),Vector3(.144,.585,.19),coat,"roof",PI+s*(.16+.1*j))
	part(torso,Vector3(0,.07,.35),Vector3(.137,.246,.089),accent,"gem")
	ink.combine(torso,tag+"coat")
	ink.combine(face,tag+"head")
	for s in [-1,1]:
		eyes.append(part(face,Vector3(s*.158,.033,.334),Vector3(.085,.085,.044),accent,"gem"))
	return root

func animate(stamp:float,chase:bool,calm:bool):
	if stamp<next: return
	next=stamp+1./40
	var phase:=stamp*(5. if chase else 1.65)+kind*.81
	var beat:=sin(phase*(1.+.037*kind))
	var amount:=.25 if calm else 1.
	torso.rotation.z=amount*beat*(.045 if chase else .085)
	torso.rotation.x=amount*(.19 if chase else .032*cos(phase))
	torso.rotation.y=.17*amount*cos(phase)
	torso.position.y=.95+amount*.074*sin(phase)
	torso.scale.x=1.+amount*.041*sin(phase*1.76)
	torso.scale.z=1.+amount*.055*sin(phase*1.76)
	torso.position.x=amount*.068*beat
	face.rotation.x=amount*(.054*sin(phase*1.8)-(.15 if chase else 0.))
	face.rotation.z=sin(phase*.47)*(.062 if calm else .29)
	if chase:
		torso.scale.x+=.125
		face.position.z=.087*amount
	else:
		face.position.z=0.
	face.rotation.y=amount*(.065 if chase else .27)*sin(phase*.73)
	jaw.position.y=-.19-(.104 if chase else .016)*(.5+.5*sin(phase*1.82))
	for i in 2:
		cuffs[i].rotation.x=-.26-.26*cos(phase+i*PI)-(.38 if chase else 0.)
		hands[i].rotation.x=-.3+sin(phase+PI*i)*.36-(.93 if chase else 0.)
		hands[i].rotation.z=(i*2-1)*(.26+amount*absf(sin(phase))*.20+(.32 if chase else 0.))
		eyes[i].scale.y=.022 if fmod(stamp+kind*.1,5.3)>.15 and fmod(stamp+kind*.1,5.3)<.32 else (.115 if chase else .068)
	# Body language distinguishes a crawling weaver, ticking dial and hovering listener.
	var stride:=phase*(.8+variant32*.067)
	match kind:
		4,8:
			torso.position.y=.69+.13*amount*absf(sin(stride*1.8))
			torso.scale.y=.74
			torso.rotation.x+=.37
			for i in 2: hands[i].rotation.z+=(i*2-1)*(.57+.16*amount*cos(stride*2.))
		2,14,15:
			face.rotation.z=amount*snappedf(sin(stride),.33)*.45
			torso.rotation.y+=amount*.24*snappedf(cos(stride),.5)
		0,1,9,10:
			torso.position.y+=amount*.15*(1.+cos(stride))
			face.rotation.y+=amount*.37*sin(stride*1.62)
		3,5,11:
			torso.scale.x*=1.23
			face.rotation.x+=amount*.22*cos(stride)
		_:
			for i in 2: hands[i].rotation.z+=(i*2-1)*(.26+.41*amount*cos(stride+i*PI))
	if wheel: wheel.rotation.z=-floorf(stamp*3.)*PI/6
