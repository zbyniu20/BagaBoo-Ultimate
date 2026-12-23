extends RefCounted

# A shore excursion. The ferryman answers signal flags only on foot.
# Personal progress stays local, including when a room is connected.
const SPOTS:=[Vector3(12,0,-12),Vector3(-12,0,-24),Vector3(24,0,-36)]
const CALLS:=[[0,1],[1,2,0],[2,3,1,0]]
const COLORS:=["37eed1","ce9bff","ffbf57"]
var enabled:=false
var step:=0
var beat:=0
var hold:=0.
var close:=false
var actor:Node3D
var flags:=[]
var dot:Node3D

func build(w,journal):
	while step<3 and journal.has("castaway"+str(step)): step+=1
	actor=Node3D.new()
	w.add_child(actor)
	actor.hide()
	var ink=w.ink
	var suit:=Node3D.new()
	actor.add_child(suit)
	# Ribbed oilskin, diving helmet and a brass porthole.
	ink.shape(suit,Vector3.UP*1.02,Vector3(.74,1.03,.54),"17415c","roof")
	ink.shape(suit,Vector3.UP*1.29,Vector3(.66,.62,.48),"20747b","gem")
	for i in 4:
		ink.shape(suit,Vector3(0,1.25-i*.11,.211),Vector3(.49-i*.03,.042,.08),"37eed1")
	ink.shape(suit,Vector3.UP*1.48,Vector3(.64,.12,.64),"c57947","pole")
	ink.shape(suit,Vector3.UP*1.74,Vector3.ONE*.62,"905038","gem")
	ink.shape(suit,Vector3(0,1.75,.245),Vector3(.48,.1,.48),"ffbf57","pole").rotation.x=PI/2
	ink.shape(suit,Vector3(0,1.75,.29),Vector3(.40,.39,.09),"11162b","gem")
	for i in 2:
		var s:=2*i-1
		ink.shape(suit,Vector3(.08*s,1.75,.343),Vector3(.053,.102,.018),"37eed1","gem")
		ink.shape(suit,Vector3(.298*s,1.72,0),Vector3(.16,.095,.16),"ffbf57","pole").rotation.z=PI/2
		var flag:=Node3D.new()
		actor.add_child(flag)
		flag.position=Vector3(s*.27,1.33,0)
		ink.shape(flag,Vector3(.32*s,0,0),Vector3(.67,.098,.098),"c57947")
		ink.shape(flag,Vector3(.64*s,0,0),Vector3(.18,.23,.18),"fff6ac","gem")
		ink.shape(flag,Vector3(.86*s,0,0),Vector3(.23,.32,.052),COLORS[i],"roof")
		ink.combine(flag,"signal"+str(i))
		flags.append(flag)
	for i in 12:
		var a:=i*TAU/12
		ink.shape(suit,Vector3(.48*sin(a),.28,.48*cos(a)),Vector3(.14,.04,.14),"37eed1","gem")
	ink.combine(suit,"castaway")
	dot=ink.shape(w.port_view.pointer.get_parent(),Vector3.ZERO,Vector3(.016,.03,.008),"fb90c4","roof")
	dot.hide()

func reset():
	hold=0.
	beat=0
	close=false
	actor.hide()
	dot.hide()

func target()->Vector3:
	return SPOTS[mini(step,2)]

func request()->int:
	return CALLS[step][beat] if step<3 else -1

func active(c,passenger:bool)->bool:
	return enabled and step<3 and not passenger and not c.job and not c.load_mask

func tick(c,port,passenger:bool,palms:Array,valid:Array,dt:float,t:float,calm:bool)->bool:
	if not active(c,passenger):
		reset()
		return false
	var d:Vector3=c.pos-target()
	var distance:=d.length()
	dot.visible=not c.foot
	dot.position=port.chart(target())+Vector3.BACK*.024
	actor.visible=distance<12.
	actor.position=target()+Vector3.UP*(0. if calm else sin(t*1.85)*.065)
	actor.rotation.y=atan2(d.x,d.z)
	close=c.foot and distance>=1.15 and distance<=4.2
	var ask:=request()
	for i in 2:
		flags[i].rotation.z=(1 if i else -1)*(.87 if ask in [i,2] else -.87)
	if not close or absf(c.speed)>.15 or not valid[0] or not valid[1]:
		hold=0.
		if distance>6.: beat=0
		return false
	var left:bool=palms[0].y>1.31
	var right:bool=palms[1].y>1.31
	var gesture:=2 if left and right else (0 if left else (1 if right else 3))
	hold=hold+dt if gesture==ask else 0.
	if hold<.58: return false
	hold=0.
	beat+=1
	if beat<CALLS[step].size(): return false
	step+=1
	reset()
	if step==3: enabled=false
	return true
