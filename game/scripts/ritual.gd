extends RefCounted
# Optional encounters placed in the actual spans of each generated campaign route.
# L/R single, U/D both, F still, E echo, A alternate, W follow, G/B timed,
# X retreat, O gaze, H avert, S silence, C catch. No microphone or eye tracking.
const Txt=preload("res://scripts/phrases.gd")
const VERBS:="LRUDFEAWGBXOHSC"
const SCORE:=["",
	"LAR","XOE","EGF","GEL", # aerial
	"WUX","CDR","ALW","FSB","CGU",
	"SHX","WAG","LCR","HEO","FSW",
	"GLB","SFD","ARL","CUB","XCG",
	"OLA","HFS","OEX","WXR","HUD",
	"XHW","UDU","BSG","AEA","FGF",
	"HXO","DWC","GAB","SUC","OHX","ECF"]
var code:=""
var step:=0
var enabled:=false
var done:=false
var charge:=0.
var age:=0.
var tapped:=0
var armed:=false
var eye:Node3D
var ring:Node3D
var origin:=Vector3.ZERO
var across:=Vector3.ZERO
var aim:=Vector3.ZERO
var gold:=false
var height:=1.1
var near:=false

func build(w,walk,journal):
	code=SCORE[walk.stage_id]
	done=journal.has("rite"+str(walk.stage_id))
	enabled=not done and journal.data.get("night_ritual",false)==true
	eye=Node3D.new()
	w.add_child(eye)
	w.ink.shape(eye,Vector3.ZERO,Vector3(.34,.32,.24),"ffbf57","gem")
	w.ink.shape(eye,Vector3(0,0,.115),Vector3(.145,.2,.08),"12243a","gem")
	for s in [-1,1]:
		w.ink.shape(eye,Vector3(.19*s,.08,0),Vector3(.28,.11,.09),"ffe1ae","gem").rotation.z=.62*s
	ring=Node3D.new()
	w.add_child(ring)
	for i in 12:
		var a:=TAU*i/12
		w.ink.shape(ring,Vector3(.75*sin(a),.045,.75*cos(a)),Vector3(.29,.042,.08),"37eed1" if i%3 else "ffbf57").rotation.y=a
	w.ink.combine(ring,"rite-halo")
	place(walk)
	show_nodes(enabled)

func show_nodes(state:bool):
	ring.visible=state
	eye.visible=state

func place(walk):
	var edge:=1+floori((walk.points.size()-2)*step/3.)
	var a:Vector3=walk.points[edge-1]
	var b:Vector3=walk.points[edge]
	origin=a.lerp(b,.5)
	across=Vector3.UP.cross(b-a).normalized()
	charge=0.
	tapped=0
	age=0.
	armed=false
	near=false
	aim=origin
	ring.position=aim
	eye.position=origin+Vector3.UP*1.16

func toggle(app):
	enabled=not enabled
	app.journal.data.night_ritual=enabled
	app.journal.save()
	show_nodes(enabled)

func animate(app,dt:float):
	var cmd:=code[step]
	age+=dt
	var beat:=fmod(age,2.8)
	var gentle:bool=app.setting("quiet_effects")
	gold=beat<1.4
	height=1.1 if gentle else 1.14+.068*cos(3*age)
	if cmd=="C": height=1.96-1.09*(beat/2.8)
	aim=origin
	if cmd=="W": aim+=across*.68*sin(age*1.75)
	ring.position=aim
	eye.position=aim+Vector3.UP*height
	var d:Vector3=app.cam.global_position-eye.position
	if d.x*d.x+d.z*d.z>.0001: eye.rotation.y=atan2(d.x,d.z)
	var tint:="ffbf57" if cmd not in ["G","B"] or gold else "37eed1"
	eye.get_child(0).material_override=app.island.paint(tint)

func perform(dt:float,w,hands:Array,speed:float,dot_view:float)->bool:
	var cmd:=code[step]
	var dist:float=w.pos.distance_to(aim)
	near=dist<1.1
	if not near and not (cmd=="X" and armed and dist<1.85):
		armed=false
		tapped=0
		charge=0
		return false
	var low:=[false,false]
	var high:=[false,false]
	for i in 2:
		if hands[i] is Vector3:
			low[i]=hands[i].y<1.36
			high[i]=hands[i].y>1.49
	var ok:=false
	var duration:=.42
	match cmd:
		"L": ok=low[0] and high[1]
		"R": ok=low[1] and high[0]
		"U": ok=high[0] and high[1]
		"D": ok=low[0] and low[1]
		"F":
			duration=1.28
			ok=speed<.09
		"E": return w.decoy>0.
		"A":
			if low[tapped%2] and high[1-tapped%2]: tapped+=1
			return tapped>=3
		"W":
			duration=1.5
			ok=dist<.51
		"G": ok=gold and high[0] and high[1]
		"B": ok=not gold and low[0] and low[1]
		"X":
			if dist<.48: armed=true
			return armed and dist>1.03 and dot_view>.48
		"O": ok=dot_view>.77
		"H": ok=dot_view<-.32
		"S":
			duration=.65
			ok=w.decoy<=0 and w.noise<.05 and speed<.65
		"C":
			for h in hands:
				if h is Vector3 and (w.pos+h).distance_to(aim+Vector3.UP*height)<.39 and height<1.32: return true
	charge=charge+dt if ok else 0.
	return charge>=duration

func tick(app,dt:float,hands:Array,travel:float):
	var w=app.walk
	if not enabled or done: return
	var blocked:bool=w.scene_lock.active or (w.boss and w.boss.active) or app.room.active
	show_nodes(not blocked)
	if blocked: return
	animate(app,dt)
	var look:Vector3=-app.cam.global_basis.z
	var facing:=look.dot((eye.global_position-app.cam.global_position).normalized())
	if not perform(dt,w,hands,travel/maxf(.001,dt),facing): return
	step+=1
	app.sound.ring(step,eye.position)
	if step==3:
		done=true
		enabled=false
		show_nodes(false)
		app.journal.mark("rite"+str(w.stage_id))
		w.shield=maxf(5.,w.shield)
		app.notice(Txt.t(36),Txt.t(36))
	else: place(w)

func hint(app)->String:
	var d:Vector3=app.rig.basis.inverse()*(aim-app.walk.pos)
	var verb:=code[step]
	var suffix:=""
	if verb=="A": suffix=[" L"," R"," L"][mini(tapped,2)]
	if verb in ["B","G"]: suffix=" ◆" if gold else " ◇"
	var guide:="%s %s %.1fm"%["←" if d.x<-.55 else "→" if d.x>.55 else "","↑" if d.z<0 else "↓",d.length()]
	return "◈ %d/3    %s    %s%s"%[step,guide,Txt.t(94+VERBS.find(verb)),suffix]
