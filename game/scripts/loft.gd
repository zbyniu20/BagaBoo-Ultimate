extends "res://scripts/quay.gd"
# A compact scene above the paused port. The same Tide object owns the parked car.
const Coast=preload("res://scripts/coast.gd")
const GATE:=Vector3(0,0,4.7)
const LIFT:=Vector3(4,0,0)
const STAMP:=Vector3(0,0,-4)
const DIAL:=Vector3(-3,4,0)
const TRAM:=Vector3(0,4,-3.8)
var dial:Node3D
var shell
var district:=0
var style:=0
var stop:=0
var souvenir:Node3D
var key:=""
var roof:=false
var hideout:=false
var imprint:=0
var sampled:=0.
var lens27:Node3D

func socket27()->Vector3:
	var side:=1 if district%2 else -1
	if style==0 and imprint==1: side*=-1
	if style==3: side*=-1
	return Vector3(1.48*side,0,-1.1)

func ready27()->bool:
	return imprint>=[2,1,2,1,1,2][style]

func seal_hint()->String:
	if ready27(): return "◆   A"
	match style:
		1: return "▲ "+Txt.t(76)+"   %d → %d"%[stop+1,district+1]
		2: return "♫   A "+("✓" if beat27() else "…")+"   %d/2"%imprint
		4: return "◷   A "+("✓" if beat27() else "…")
		5:
			if not imprint: return "◆ A → ○"
	var local:Vector3=socket27()-pos
	return "○ "+("←" if local.x<0 else "→")+"  %.1fm  "%local.length()+("■ %.1f/0.8s"%sampled if style==3 else "A")

func beat27()->bool:
	return fmod(clock,2.4)<.95 if style==2 else fmod(clock,4.)>=2.6


func start(app,address:Vector3,type:int):
	district=Coast.district(address)
	style=type
	stop=(district+1)%9
	journal=app.journal
	key="seal%d_%d"%[district,style]
	shell=preload("res://scripts/works.gd").new()
	shell.ink=app.island
	shell.cast_shadows=app.world.cast_shadows
	app.add_child(shell)
	var w=shell
	var hue:String=Coast.TINT[district]
	w.block(Vector3.DOWN*.1,Vector3(10,.2,11),"55435c")
	w.block(Vector3.UP*3.89,Vector3(10,.22,11),DARK)
	for s in [-1,1]:
		w.solid(Vector3(5*s,1.9,0),Vector3(.16,3.8,11),hue)
		w.solid(Vector3(0,1.9,5.5*s),Vector3(10,3.8,.18),hue)
		w.block(Vector3(5*s,4.45,0),Vector3(.16,.9,11),DARK)
		w.block(Vector3(0,4.45,5.5*s),Vector3(10,.9,.18),DARK)
		for j in 5:
			w.block(Vector3(1.95*(j-2),2.82,5.38*s),Vector3(1.6,1.3,.09),DARK)
			w.block(Vector3(1.95*(j-2),2.8,5.32*s),Vector3(1.45,1.13,.08),"e4b177")
		for j in 3:
			var p:=Vector3(s*(2.9+.3*((district+j)%3)),0,(j-1)*3.)
			if j==1: continue
			wall(w,p+Vector3.UP*.54,Vector3(1.5,1.08,1.57),DARK)
			w.block(p+Vector3.UP*1.1,Vector3(1.62,.08,1.68),GOLD)
			display(w,p+Vector3.UP*1.2,hue)
		for j in 9:
			w.block(Vector3(s*(8+j%3*3),1-j%4,5*(j-4)),Vector3(3,6+j%6,4),hue)
			w.block(Vector3(s*(8+j%3*3),4-j%4+j%6*.5,5*(j-4)),Vector3(3.2,.15,4.2),GOLD)
	for p in [GATE,LIFT,LIFT+Vector3.UP*4,DIAL,TRAM,STAMP]:
		w.block(p+Vector3.UP*.03,Vector3(1.52,.06,1.52),GOLD if p in [DIAL,STAMP] else BLUE,"pole")
		w.block(p+Vector3.UP*.07,Vector3(1.32,.04,1.32),DARK,"pole")
	w.block(GATE+Vector3(0,1.14,.6),Vector3(1.65,2.28,.15),DARK)
	w.block(TRAM+Vector3(0,1.13,-.98),Vector3(2.5,2.25,1.05),RED)
	w.block(TRAM+Vector3(0,1.57,-.42),Vector3(2.33,.75,.1),DARK)
	for s in [-1,1]:
		w.block(TRAM+Vector3(.73*s,2.4,-8),Vector3(.05,.05,16),DARK)
		w.block(LIFT+Vector3(.67,1.85,s*.56),Vector3(.14,3.7,.14),BLUE)
	for i in 10: w.block(LIFT+Vector3(.65,.33*i+.24,0),Vector3(.1,.09,1.18),GOLD)
	preload("res://scripts/skyline.gd").night(w,hue,4.)
	preload("res://scripts/skyline.gd").trim(w,hue)
	w.block(DIAL+Vector3.UP*.52,Vector3(.44,1,.44),DARK,"pole")
	dial=w.ink.shape(w,DIAL+Vector3.UP*1.12,Vector3(.68,.16,.68),GOLD,"pole")
	w.ink.shape(dial,Vector3(0,.69,-.23),Vector3(.28,.65,.63),BLUE,"gem")
	if hideout:
		w.block(Vector3(0,1.84,-5.27),Vector3(4.66,1.78,.11),DARK)
		for i in 10:
			var loc:=Vector3((i%5-2)*.82,1.44+floori(i/5.)*.81,-5.12)
			w.block(loc,Vector3(.51,.68,.18),GOLD if journal.has("undertow"+str(i)) else "263046","gem")
		w.block(Vector3(4.22,1.67,1.73),Vector3(.06,3.34,1.67),BLUE)
	w.bake()
	w.light("ffdeae")
	souvenir=w.ink.shape(w,STAMP+Vector3.UP*1.27,Vector3(.54,.87,.54),GOLD,"gem")
	souvenir.visible=not journal.has(key)
	if style in [0,3,5] and souvenir.visible:
		lens27=w.ink.shape(w,socket27()+Vector3.UP*.055,Vector3(1.32,.08,1.32),BLUE,"pole")
		lens27.visible=style!=5
	pos=Vector3(0,0,3.2)
	app.rig.rotation.y=0
	app.rig.position=pos+Vector3.UP*app.offset

func display(w,p:Vector3,hue:String):
	match style:
		0:
			w.block(p+Vector3.UP*.62,Vector3(.18,1.3,.18),"965553","pole")
			for i in 7:
				var a:=TAU*i/7
				w.block(p+Vector3(.38*sin(a),1.25,.38*cos(a)),Vector3(.42,.4,1.23),BLUE if i%2 else "279d75","gem",Vector3(.36,a,0))
		1:
			for i in 7: w.block(p+Vector3((i-3)*.2,.46,0),Vector3(.16,.68+.11*(i%3),.69),[RED,hue,GOLD][i%3])
		2:
			for i in 2:
				w.block(p+Vector3.UP*(.45+i*.89),Vector3(.92,.86,.75),"31233d")
				w.block(p+Vector3(0,.45+i*.89,.39),Vector3(.7,.12,.7),GOLD,"pole",Vector3(PI*.5,0,0))
		3:
			for i in 6: w.block(p+Vector3.UP*(.15+i*.26),Vector3(1.26-i*.13,.29,1.26-i*.13),hue if i%2 else GOLD,"box",Vector3(0,i*.37,0))
		4:
			w.block(p+Vector3.UP*.8,Vector3(1.53,.32,1.53),GOLD,"pole",Vector3(PI*.5,0,0))
			for i in 12:
				var a:=TAU*i/12
				w.block(p+Vector3(.6*sin(a),.8+.6*cos(a),.18),Vector3(.07,.14,.08),DARK,"box",Vector3(0,0,-a))
			w.block(p+Vector3(.17,.95,.21),Vector3(.55,.08,.08),RED,"box",Vector3(0,0,.7))
		5:
			w.block(p+Vector3.UP*.66,Vector3(1.38,1.35,.86),"147680")
			for i in 5: w.block(p+Vector3(.36*sin(i*4.),.2+i*.23,.45),Vector3(.38,.21,.17),GOLD if i%2 else BLUE,"gem")

func can(p:Vector3)->bool:
	if absf(p.x)>4.65 or absf(p.z)>5.08: return false
	if p.y>3: return p.z> -4.18 or absf(p.x)>1.52
	return super.can(p)

func locate():
	pass

func update_scene(dt:float):
	message-=dt
	clock+=dt
	if not journal.has(key) and not ready27():
		if style==3:
			sampled=sampled+dt if pos.distance_to(socket27())<.68 else 0.
			if sampled>=.8: imprint=1
		if style in [2,4]: souvenir.material_override=shell.ink.paint(BLUE if beat27() else RED)
		if lens27:
			lens27.position=socket27()+Vector3.UP*.055
			lens27.visible=not ready27() and (style!=5 or imprint>0)
	dial.rotation.y=lerp_angle(dial.rotation.y,stop*TAU/9,1. if safe else minf(1,dt*6))
	if not safe:
		souvenir.rotation.y=clock
		souvenir.position.y=1.27+.11*sin(clock*1.7)

func leave(app,travel:=false):
	if travel:
		app.city.pos=Coast.SPOTS[stop]+Vector3.BACK*4.
		app.city.yaw=0.
	shell.free()
	app.hunt=null
	app.world.show()
	app.rig.position=app.city.pos+Vector3.UP*app.offset
	app.rig.rotation.y=app.city.yaw
	app.world.coast.update(app.city.pos)
	app.go("")

func focus()->int:
	if pos.distance_to(LIFT+Vector3.UP*pos.y)<1.45: return 78
	if roof:
		if pos.distance_to(DIAL)<1.45: return 76
		if pos.distance_to(TRAM)<1.45: return 77
	elif pos.distance_to(GATE)<1.28: return 74
	elif pos.distance_to(STAMP)<1.45: return 75
	return -1

func action(app):
	if not ready27() and not journal.has(key) and pos.distance_to(socket27())<.78:
		if style==0 or (style==5 and imprint==1):
			imprint+=1
			app.sound.ring(1,pos)
			return
	match focus():
		74: leave(app)
		75:
			if journal.has(key): return
			if not ready27():
				match style:
					2:
						if not beat27(): imprint=0
						elif imprint==0 or int(clock/2.4)>int(sampled/2.4):
							sampled=clock
							imprint+=1
					4:
						if beat27(): imprint=1
					5: imprint=maxi(1,imprint)
				return
			var before=journal.snapshot(app.city)
			app.city.coins+=15
			journal.data.marks[key]=true
			if not journal.commit(before,app.city): return
			souvenir.hide()
			app.sound.ring(3,pos)
		76:
			stop=(stop+1)%9
			if style==1: imprint=int(stop==district)
		77: leave(app,true)
		78:
			roof=not roof
			pos.y=4. if roof else 0.
			palms.fill(null)
			app.rig.position=pos+Vector3.UP*app.offset

func info(app)->Array:
	var f:=focus()
	var hint:=Txt.t(76)+" ←    ↑ "+Txt.t(77) if roof else "↑ "+Txt.t(75)+"    → "+Txt.t(78)
	if f>=0: hint="A • "+Txt.t(f)
	if f==75: hint+=" ✓" if journal.has(key) else " +15"
	if not journal.has(key) and f not in [74,77,78] and not ready27(): hint=seal_hint()
	var title:=Txt.t(73) if roof else Txt.t(67+style)
	if hideout and not roof: title=app.street.night.T.t("base")+"   %d / 10"%journal.total("undertow")
	var line:String=Coast.NAMES[stop if roof else district][int(app.english)]
	return [title,Txt.Book.word(line),"$%d    ◆ %d/54"%[app.city.coins,journal.total("seal")],hint,"A / SPACE    •    B / ESC"]
