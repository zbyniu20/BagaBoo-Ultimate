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
var from_rear:=false
var wing
var cellar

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
	if not hideout:
		wing=preload("res://scripts/wing33.gd").new()
		wing.setup(self,w,address,hue)
		if contract_room(app):
			wing.latch.show()
			wing.cache.show()
	for s in [-1,1]:
		if s==1 or hideout: w.solid(Vector3(5*s,1.9,0),Vector3(.16,3.8,11),hue)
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
			if s<0 and wing and absi(j-4)<=1: continue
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
	preload("res://scripts/skyline.gd").trim(w,hue,wing!=null)
	w.block(DIAL+Vector3.UP*.52,Vector3(.44,1,.44),DARK,"pole")
	dial=w.ink.shape(w,DIAL+Vector3.UP*1.12,Vector3(.68,.16,.68),GOLD,"pole")
	w.ink.shape(dial,Vector3(0,.69,-.23),Vector3(.28,.65,.63),BLUE,"gem")
	if hideout:
		w.block(Vector3(0,1.84,-5.27),Vector3(4.66,1.78,.11),DARK)
		for i in 10:
			var loc:=Vector3((i%5-2)*.82,1.44+floori(i/5.)*.81,-5.12)
			w.block(loc,Vector3(.51,.68,.18),GOLD if journal.has("undertow"+str(i)) else "263046","gem")
		w.block(Vector3(4.22,1.67,1.73),Vector3(.06,3.34,1.67),BLUE)
	if wing:
		app.street.life.blocks.decorate(w,journal,address)
		if address in app.street.life.blocks.homes:
			cellar=preload("res://scripts/cellar35.gd").new()
			cellar.build(w,district,hue,journal)
	w.bake()
	w.light("ffdeae")
	souvenir=w.ink.shape(w,STAMP+Vector3.UP*1.27,Vector3(.54,.87,.54),GOLD,"gem")
	souvenir.visible=not journal.has(key)
	if style in [0,3,5] and souvenir.visible:
		lens27=w.ink.shape(w,socket27()+Vector3.UP*.055,Vector3(1.32,.08,1.32),BLUE,"pole")
		lens27.visible=style!=5
	pos=Vector3(-16.1,0,1.88) if from_rear and wing else Vector3(0,0,3.2)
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
	if cellar and cellar.inside: return cellar.can(p)
	if wing and p.y<3 and p.x< -4.65:
		if p.x< -16.64 or absf(p.z)>5.08: return false
		for box in walls:
			if box.has_point(p+Vector3.UP): return false
		return true
	if absf(p.x)>4.65 or absf(p.z)>5.08: return false
	if p.y>3:
		if p.distance_squared_to(DIAL)<.59*.59: return false
		return p.z> -3.92 or absf(p.x)>1.52
	if p.x>4.35 and absf(p.z)<.87: return false
	if p.z>4.98 and absf(p.x)<1.07: return false
	if hideout and absf(p.x-4.22)<.28 and absf(p.z-1.73)<1.08: return false
	return super.can(p)

func locate():
	pass

func update_scene(dt:float):
	message-=dt
	clock+=dt
	if cellar and cellar.inside:
		cellar.tick(pos,dt)
		return
	if wing: wing.tick(pos,dt)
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

func contract_room(app)->bool:
	var board=app.street.board
	return wing and board.step==board.SEARCH and board.address==wing.address

func action(app):
	if cellar and cellar.inside:
		cellar.use(self,app)
		return
	if cellar and pos.distance_to(cellar.LIFT)<.95:
		cellar.transfer(self,app)
		return
	if wing and pos.x< -4.7:
		if pos.distance_to(wing.OUT)<1.32:
			app.city.pos=wing.address+Vector3.FORWARD*3.35
			app.city.yaw=0.
			leave(app)
		elif pos.distance_to(wing.switch_at)<1.25:
			wing.press()
		elif pos.distance_to(wing.box_at)<1.25 and wing.unlocked and contract_room(app):
			wing.cache.hide()
			wing.looted=true
			app.street.board.advance(app)
			app.notice("Odzyskano dokumenty • wyjdź na ulicę","Files secured • return to the street")
		elif pos.distance_to(wing.box_at)<1.25 and wing.unlocked and not wing.looted:
			var before=journal.snapshot(app.city)
			app.city.coins=mini(100000000,app.city.coins+12)
			journal.data.marks[wing.key]=true
			if journal.commit(before,app.city):
				wing.looted=true
				wing.cache.hide()
				app.notice("Skrytka  +12","Cache  +12")
		return
	if not ready27() and not journal.has(key) and pos.distance_to(socket27())<.78:
		if style==0 or (style==5 and imprint==1):
			imprint+=1
			app.sound.ring(1,pos)
			return
	match focus():
		74:
			if from_rear and wing:
				app.city.pos=wing.address+Vector3.BACK*3.35
				app.city.yaw=PI
			leave(app)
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
			if not can(pos): pos=LIFT+Vector3.UP*pos.y
			palms.fill(null)
			app.rig.position=pos+Vector3.UP*app.offset

func info(app)->Array:
	if cellar and cellar.inside: return cellar.info(pos)
	var f:=focus()
	var hint:=Txt.t(76)+" ←    ↑ "+Txt.t(77) if roof else "↑ "+Txt.t(75)+"    → "+Txt.t(78)
	if f>=0: hint="A • "+Txt.t(f)
	if f==75: hint+=" ✓" if journal.has(key) else " +15"
	if not journal.has(key) and f not in [74,77,78] and not ready27(): hint=seal_hint()
	if wing and not roof and pos.x< -4.7:
		var complete:bool=wing.looted and not contract_room(app)
		var goal:Vector3=wing.OUT if complete else wing.box_at if wing.unlocked else wing.switch_at
		var d:Vector3=app.rig.basis.inverse()*(wing.waypoint(pos,goal)-pos)
		var arrow=("→" if d.x>0 else "←") if absf(d.x)>absf(d.z) else ("↑" if d.z<0 else "↓")
		hint=Txt.t(74) if complete else app.line("Otwórz skrytkę","Open cache") if wing.unlocked else wing.prompt(app)
		if goal.distance_to(pos)<1.25 and (wing.method!=1 or wing.unlocked or complete):
			hint+="  A / SPACE"
		else: hint+="  %s  %.1f m"%[arrow,d.length()]
		if pos.distance_to(wing.OUT)<1.32: hint="A / SPACE   "+Txt.t(74)
	elif wing and not roof and f<0: hint+="   ←  "+app.line("Zaplecze","Back rooms")
	if contract_room(app) and not roof and pos.x>=-4.7 and f!=74:
		hint="←  "+app.line("Zaplecze • włącz zasilanie i odzyskaj dokumenty","Back rooms • restore power and recover the files")
	var title:=Txt.t(73) if roof else Txt.t(67+style)
	if hideout and not roof: title=app.street.night.T.t("base")+"   %d / 10"%journal.total("undertow")
	if cellar and not roof and pos.distance_to(cellar.LIFT)<.95: hint="A / SPACE   ↓   "+cellar.TRAVEL.t(cellar.NAMES[district])
	var line:String=Coast.NAMES[stop if roof else district][int(app.english)]
	return [title,Txt.Book.word(line),"$%d    ◆ %d/54"%[app.city.coins,journal.total("seal")],hint,"A / SPACE    •    B / ESC"]
