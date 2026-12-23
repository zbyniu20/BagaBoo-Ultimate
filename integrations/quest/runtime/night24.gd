extends Node3D
# A figure behind the party. No camera movement, flashes or light sources.
var eyes:Node3D
var cage:Node3D
var lamps:=[]
var stage:Node3D
var power:Node3D
var light:MeshInstance3D
var next:=0
func build(ink):
	stage=Node3D.new()
	add_child(stage)
	# Ribbed station shutter and a low-lit electrical panel, all rigid.
	ink.shape(stage,Vector3(0,1.9,-3.74),Vector3(9.,4.7,.1),"0c1327")
	for k in range(-6,7):
		var x=k*.64
		ink.shape(stage,Vector3(x,1.9,-3.67),Vector3(.58,4.35,.04),"141c31" if k%2 else "1a213b")
		ink.shape(stage,Vector3(x,2.77,-3.61),Vector3(.044,1.1,.05),"374868")
		for j in 3:
			var slat=ink.shape(stage,Vector3(x,3.54+j*.09,-3.61),Vector3(.4,.033,.05),"388592")
			slat.rotation.z=.25 if k%2 else -.25
	for k in [0,1]:
		ink.shape(stage,Vector3(0,.35+3.03*k,-3.59),Vector3(8.7,.06,.04),"4ed8c4")
	ink.combine(stage,"night24shutter")
	power=Node3D.new()
	add_child(power)
	for i in range(-3,4):
		ink.shape(power,Vector3(i*.99,2.7,-3.55),Vector3(.84,.9,.09),"213555")
		for j in 4:
			ink.shape(power,Vector3(i*.99-.3+j*.20,2.70,-3.49),Vector3(.075,.12+.17*((j+i+8)%4),.065),"39d9ce")
	ink.combine(power,"night24grid")
	light=ink.shape(self,Vector3(0,3.22,-3.52),Vector3(7,.034,.05),"ffbf57")
	eyes=Node3D.new()
	add_child(eyes)
	ink.shape(eyes,Vector3.ZERO,Vector3(.88,.9,.55),"19132c","gem")
	for side in [-1,1]:
		var horn=ink.shape(eyes,Vector3(side*.31,.33,0),Vector3(.20,.42,.18),"39334b","roof")
		horn.rotation.z=side*-.25
		var brow=ink.shape(eyes,Vector3(side*.164,.05,.255),Vector3(.18,.075,.05),"ff7040","gem")
		brow.rotation.z=side*.22
		ink.shape(eyes,Vector3(side*.17,.052,.281),Vector3(.045,.065,.016),"feeac6","gem")
		ink.shape(eyes,Vector3(side*.9,-.35,.2),Vector3(.29,.38,.28),"262039","gem")
		for claw in 3:
			var nail=ink.shape(eyes,Vector3(side*(.78+claw*.11),-.54,.32),Vector3(.07,.22,.07),"ecd3ba","roof")
			nail.rotation.z=PI
	for i in 7:
		var fang=ink.shape(eyes,Vector3((i-3)*.06,-.15-absf(i-3)*.01,.26),Vector3(.049,.1,.049),"efd8cb","roof")
		fang.rotation.z=PI
	ink.combine(eyes,"night24hunter")
	cage=Node3D.new()
	add_child(cage)
	for i in 2:
		ink.shape(cage,Vector3(0,i*.7,0),Vector3(.9,.026,.026),"feb54b")
		ink.shape(cage,Vector3((i-.5)*.88,.35,0),Vector3(.026,.72,.026),"feb54b")
	ink.combine(cage,"night24rescue")
	for i in 6:
		lamps.append(ink.shape(self,Vector3((i-2.5)*.20,1.08,-2.2),Vector3(.14,.04,.04),"39ffdf"))
func update(p,actors,t:int,gentle:bool):
	if t<next: return
	next=t+50
	var step=1. if gentle else sin(t*.002)
	eyes.visible=p.job in [p.Job.ESCAPE,p.Job.HIDE]
	power.visible=p.job==p.Job.BLACKOUT
	light.scale.x=7.*maxf(.015,clampf((p.until-t)/30000.,0.,1.))
	light.position.x=(light.scale.x-7.)*.5
	var side=1 if p.leader()%2 else -1
	eyes.position=Vector3(side*1.52,2.51+step*.04,-3.05+p.strikes*.2)
	eyes.rotation.y=-side*.33
	eyes.rotation.z=.085*step
	cage.visible=p.job==p.Job.RESCUE and actors.has(p.leader())
	if cage.visible: cage.global_position=actors[p.leader()].head.global_position+Vector3(0,-.44,.42)
	for i in 6:
		lamps[i].visible=i<p.count and p.job==p.Job.BLACKOUT
		lamps[i].scale.y=.15 if p.done(i+1) else .028
