extends RefCounted

const Lab=preload("res://scripts/monster_lab.gd")
const Lang=preload("res://scripts/locale_book.gd")
const TEXT:=[
	["Grzebień","Crest"],["Losuj zestaw","Randomise build"],["Pościg za manekinami","Dummy chase"],
	["Moja galeria","My gallery"],["Powtórz próbę","Run again"],["Wróć","Back"],
	["Dołącz do wystawy w ekipie","Join the crew exhibition"],["Złapane","Caught"],["Laboratorium potworów","Monster lab"]]
const COLORS:=["e69a54","53eec6","e275ca"]
const TARGETS:=[Vector3(-1.6,0,-.8),Vector3(1.7,0,-1.45),Vector3(.1,0,1.3)]
var stage:Node3D
var beast:Node3D
var dummies:=[]
var caught:=0
var seconds:=0.
var sample_id:=-1
var design:=[]
var active:=false

static func t(i:int)->String: return TEXT[i][int(Lang.index!=1)]
static func valid_crest(n)->bool:
	return typeof(n) in [TYPE_INT,TYPE_FLOAT] and n>=0 and n<=2 and n==int(n)
static func crest(j)->int:
	var n=j.data.get("crest29_"+str(Lab.slot(j)),0)
	return int(n) if valid_crest(n) else 0
static func pack(a:Array,colour:int)->int:
	if not Lab.legal(a) or colour<0 or colour>2: return -1
	var code:=colour
	for n in a: code=code*3+int(n)
	return code
static func unpack(code:int)->Array:
	if code<0 or code>=729: return []
	var a:=[]
	for i in 5:
		a.push_front(code%3)
		code/=3
	if not Lab.legal(a): return []
	return a+[code]
static func current(j)->int: return pack(Lab.design(j,false),crest(j))

static func model(ink,parent,code:int)->Node3D:
	var a:=unpack(code)
	if a.is_empty(): return null
	var root:=Node3D.new()
	parent.add_child(root)
	var tint:String=["552943","255661","69607a"][a[0]]
	var accent:String=COLORS[a[5]]
	ink.shape(root,Vector3.UP*.94,Vector3(.93,1.69,.61),tint,["gem","pole","box"][a[0]])
	ink.shape(root,Vector3(0,1.62,0),Vector3(.79,.65,.59),"182438","gem")
	for s in [-1,1]:
		ink.shape(root,Vector3(.54*s,1.04,0),Vector3(.17,1.06+a[1]*.19,.18),tint,"pole").rotation.z=.15*s
		ink.shape(root,Vector3(.61*s,.47,0),Vector3(.19,.27,.25+a[3]*.14),accent,"gem")
		ink.shape(root,Vector3(s*.14,1.66,.25),Vector3(.15,.06+.05*a[2],.1),accent,"gem")
		for i in 1+a[5]:
			ink.shape(root,Vector3(s*(.16+.135*i),2.,0),Vector3(.1,.55-.09*i,.16),accent,"gem").rotation.z=-.49*s
	for j in 1+a[4]:
		ink.shape(root,Vector3(0,1.24-.14*j,.32),Vector3(.32,.048,.045),accent)
	ink.combine(root,"lab29-"+str(code))
	return root

func close():
	if is_instance_valid(stage): stage.free()
	stage=null
	active=false
	dummies.clear()

func start(app,gallery:bool):
	close()
	stage=Node3D.new()
	app.rig.add_child(stage)
	stage.position=app.cam.position+Vector3(.76,-.28,-2.16)
	stage.scale=Vector3.ONE*.32
	var light:=OmniLight3D.new()
	stage.add_child(light)
	light.position=Vector3(0,3,2)
	light.omni_range=3.
	app.island.shape(stage,Vector3(0,-.14,0),Vector3(5.,.22,4.),"233851")
	var j=app.journal
	if gallery:
		for i in 3:
			var a=j.data.get("creature22_"+str(i))
			var c=j.data.get("crest29_"+str(i),0)
			var code:=current(j) if i==Lab.slot(j) else pack(a,int(c)) if Lab.legal(a) and valid_crest(c) else -1
			app.island.shape(stage,Vector3((i-1)*1.57,0,0),Vector3(1.41,.2,1.41),COLORS[i],"pole")
			if code>=0:
				var fig=model(app.island,stage,code)
				fig.position=Vector3((i-1)*1.57,.1,0)
				fig.scale=Vector3.ONE*.81
		return
	sample_id=current(j)
	design=unpack(sample_id)
	beast=model(app.island,stage,sample_id)
	beast.scale=Vector3.ONE*.56
	beast.position=Vector3(-1.2,0,1.2)
	for dest in TARGETS:
		var dummy:=Node3D.new()
		stage.add_child(dummy)
		dummy.position=dest
		app.island.shape(dummy,Vector3.UP*.36,Vector3(.25,.68,.26),"e9cab1","pole")
		app.island.shape(dummy,Vector3.UP*.85,Vector3.ONE*.36,"d06d4d","gem")
		dummies.append(dummy)
	caught=0
	seconds=0.
	active=true

func tick(app,dt:float):
	if not active: return
	seconds+=dt
	var dest:Vector3=TARGETS[caught]
	var v:Vector3=dest-beast.position
	var speed:float=1.05+.28*design[1]-.08*design[0]
	if v.length()<1.: speed+=.24*design[3]
	if fmod(seconds,3.)<.26 and design[4]==2: speed*=.34
	if v.length()>1.5: speed+=design[2]*.115
	beast.rotation.y=atan2(v.x,v.z)
	beast.position=beast.position.move_toward(dest,speed*dt)
	if beast.position.distance_to(dest)>.2+.048*design[3]: return
	dummies[caught].hide()
	caught+=1
	if caught==3:
		active=false
		var j=app.journal
		var key:="dummy29_"+str(sample_id)
		var prev=j.data.get(key)
		if typeof(prev) not in [TYPE_INT,TYPE_FLOAT] or seconds<prev:
			var old=j.snapshot()
			j.data[key]=seconds
			j.commit(old)
