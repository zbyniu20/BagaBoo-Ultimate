extends RefCounted
# Six finales. Read the player's previous posture only for the mirror round.
const TITLES:=["Vox","Pomona","Carillon","Fulmen","Persona","Chronos"]
const SEQUENCES:=[[0,1,0,2],[3,2,3,2],[1,0,1,2,3],[2,0,3,1],[0,1,2,3],[1,2,0,3]]
const Gate=preload("res://scripts/transmission.gd")
var sector:int
var index:=0
var time:=0.
var hold:=0.
var done:=false
var active:=false
var pattern:Array
var release:=false
var figure
var root:Node3D
var gems:=[]
var cool:=false
var strength:=0.
var choice:=-1

func _init(id:int):
	sector=id
	pattern=SEQUENCES[id].duplicate()

func build(scene,w):
	figure=preload("res://scripts/apparition.gd").new()
	root=figure.build(scene,sector,[2,4,6,9,11,15][sector])
	var dir:Vector3=(w.points[-2]-w.points[-3]).normalized()
	root.position=w.points[-2]+dir*3.48+Vector3.UP*.1
	root.rotation.y=atan2(-dir.x,-dir.z)
	root.scale=Vector3.ONE*1.08
	for j in pattern.size():
		var a:float=(float(j)/(pattern.size()-1)-.5)*1.8
		gems.append(scene.ink.shape(root,Vector3(1.48*sin(a),1.6+1.48*cos(a),0),Vector3(.18,.42,.18),"ffbf57","roof"))
	root.hide()

func animate(stamp:float,calm:bool):
	root.visible=active
	if not active: return
	figure.animate(stamp,true,calm)
	for i in gems.size():
		gems[i].visible=i>=index
		gems[i].scale.y=.42+(.48*strength if i==index else 0.)

func step(dt:float,palms:Array)->bool:
	if not active: return false
	time+=dt
	if palms.has(null):
		hold=0.
		return false
	var l:bool=palms[0].y>1.31
	var r:bool=palms[1].y>1.31
	var gesture:=2 if l and r else (0 if l else (1 if r else 3))
	var target:int=pattern[index]
	# Radio alternates a pulse, orchard charges, fair plays on the beat,
	# archive avoids surges, theatre echoes the opening, clock ends in silence.
	cool=(sector==2 and fmod(time,1.5)>1.05) or (sector==3 and fmod(time,2.2)>1.45)
	var duration:float=[.32,.82,.29,.45,.48,.56][sector]
	if sector==5 and index==3: duration=1.6
	if sector==0 and release:
		if gesture==3: release=false
		return false
	if sector==4 and index==0 and gesture in [0,1] and choice<0:
		choice=gesture
		pattern[0]=gesture
		pattern[1]=1-gesture
		target=gesture
	if gesture!=target: hold=0.
	elif not cool: hold+=dt
	strength=minf(1.,hold/duration)
	if hold<duration: return false
	if sector==4 and index==0:
		pattern[2]=gesture
		pattern[3]=pattern[1]
	index+=1
	hold=0.
	strength=0.
	release=sector==0
	done=index==pattern.size()
	active=not done
	return done

func prompt(en:int)->String:
	var pose:int=3 if release else pattern[index]
	var cue:String=preload("res://scripts/locale_book.gd").word(Gate.PROMPT[pose][en])
	return "%s   %d/%d   •   %s"%[TITLES[sector],index+1,pattern.size(),"Ⅱ" if cool else cue]

static func messages()->Array:
	return [
		["Vox milknie. Pod szumem słychać kroki dziecka.","Vox falls silent. A child walks through the static."],
		["Pomona oddaje pestkę. W środku bije zegar.","Pomona gives back a seed. A clock ticks inside."],
		["Carillon liczy bilety. Brakuje twojego.","Carillon counts the tickets. Yours is missing."],
		["Fulmen odsłania list. Napiszesz go jutro.","Fulmen reveals a letter. You write it tomorrow."],
		["Persona zdejmuje maskę. Pod nią jest następna.","Persona takes off a mask. Another lies beneath."],
		["Chronos oddaje sekundę. Prom odpowiada syreną.","Chronos returns the second. A ferry horn answers."]]
