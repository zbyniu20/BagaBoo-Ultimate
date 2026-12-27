extends "res://scripts/loft.gd"
# A walkable ramp links both floors. Height is derived from the same
# footprint as the mesh. No stair or lift teleport.
const Words=preload("res://scripts/wire_text.gd")
const EXIT:=Vector3(0,0,4)
const TOKEN:=Vector3(3.35,3.2,-6.5)
const TONES:=["cd4878","349389","db813f","476984"]
func open(app):
	journal=app.journal
	shell=preload("res://scripts/works.gd").new()
	shell.ink=app.island
	shell.cast_shadows=app.world.cast_shadows
	app.add_child(shell)
	var w=shell
	w.block(Vector3(0,-.12,-1),Vector3(10,.24,14),"3c415a")
	w.block(Vector3(0,3.1,-6.5),Vector3(10,.2,3),"636986")
	w.block(Vector3(-3.48,1.51,-1),Vector3(2.94,.18,sqrt(74.24)),"9b6551","box",Vector3(atan(.4),0,0))
	for k in 17:
		w.block(Vector3(-3.48,k*.2+.026,3-k*.5),Vector3(2.86,.045,.072),"f1ba73")
	for side in [-1,1]:
		w.block(Vector3(5*side,2.,-1),Vector3(.18,4,14),DARK)
		w.block(Vector3(5*side,4.,-6.5),Vector3(.18,1.5,3),GOLD)
		w.block(Vector3(0,1.55,-1+7*side),Vector3(10,3.1,.19),DARK)
		for k in 10:
			var loc:=Vector3(k-4.5,3.1+sin(k*.63)*.36,side*3.6)
			w.block(loc,Vector3(.41,.6,.41),TONES[k%4],"pole")
			w.block(loc+Vector3.UP*.43,Vector3(.045,.6,.045),DARK)
	for i in 4:
		var at:=Vector3(2.74,0,2.4-1.86*i)
		w.block(at+Vector3.UP*.47,Vector3(2.46,.94,1.78),DARK)
		w.block(at+Vector3.UP,Vector3(2.56,.12,1.8),TONES[i])
		w.block(at+Vector3.UP*2.56,Vector3(3.12,.14,1.8),TONES[i],"box",Vector3(0,0,.2))
		for k in 6:
			w.block(at+Vector3(-.84+.37*k,1.28,.32*sin(2*k)),Vector3(.27,.42,.29),GOLD if k%2 else BLUE,"gem")
	for k in 13:
		var h:=2.+(k*7)%6
		w.block(Vector3((k-6)*2.1,h*.5,-12),Vector3(2.,h,3.),"394269")
		w.block(Vector3((k-6)*2.1,h,-12),Vector3(2.1,.11,3.1),TONES[k%4])
	w.block(Vector3(1.5,3.7,-5.),Vector3(7,.94,.13),"5a456c")
	w.block(EXIT+Vector3.UP*.03,Vector3(1.68,.06,1.68),BLUE,"pole")
	preload("res://scripts/districts53.gd").new(w).halls(true)
	w.bake()
	w.light("ffdeae")
	souvenir=w.ink.shape(w,TOKEN+Vector3.UP,Vector3(.72,1.13,.72),GOLD,"gem")
	souvenir.visible=not journal.has("marketRoof22")
	pos=Vector3(0,0,2.2)
	app.rig.rotation.y=0.
	app.rig.position=pos+Vector3.UP*app.offset

func can(p:Vector3)->bool:
	if absf(p.x)>4.65 or p.z>5.34 or p.z< -7.58: return false
	if p.z<=-5.22: return pos.y>2.95
	if p.x< -2.22: return pos.y>2.95 or pos.x< -2.22 or p.z>=2.95
	if pos.y>.1 or p.z< -4.69: return false
	return p.x<1.19 or p.z>3.64

func update_scene(dt:float):
	clock+=dt
	pos.y=3.2 if pos.z<=-5.22 else clampf((3.-pos.z)*.4,0.,3.2) if pos.x< -2.22 else 0.
	souvenir.rotation.y=clock

func action(app):
	if pos.distance_to(EXIT)<1.17: leave(app)
	elif pos.distance_to(TOKEN)<1.32 and journal.mark("marketRoof22"):
		souvenir.hide()
		app.sound.ring(4,pos)

func info(app)->Array:
	var hint:="←   ↑" if pos.x> -2.22 else "↑"
	if pos.z<=-5.22: hint="←   ↓" if journal.has("marketRoof22") else "→"
	if pos.distance_to(EXIT)<1.17: hint="A   "+Words.t("exit")
	elif pos.distance_to(TOKEN)<1.32: hint="✓" if journal.has("marketRoof22") else "A   ◈"
	return ["Nightwire",app.street.night.district(2),"◈   "+str(int(journal.has("marketRoof22")))+" / 1",hint,"B / ESC"]
