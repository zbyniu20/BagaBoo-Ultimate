extends RefCounted

const Coast=preload("res://scripts/coast.gd")
const Route=preload("res://scripts/harbor_map.gd")
const Car=preload("res://scripts/tide.gd")
const Words=preload("res://scripts/words34.gd")
var cars:=[]
var drone:Node3D
var level:=0
var search:=0.
var last:=Vector3.ZERO
var contact:=0.
var seen:=false
var cooldown:=0.
var elapsed:=0.
var sprint:=0.
var witness:=-1
var flash:=0.

func build(w,app):
	for i in 2:
		var car=app.crew.vehicle(w,true,2 if i==0 else 1)
		var trim:=Node3D.new()
		car.add_child(trim)
		var bar:=[]
		for s in [-1,1]:
			var light:String="ff4348" if s==1 else "419cff"
			bar.append(w.ink.shape(car,Vector3(.34*s,1.62,0),Vector3(.64,.21,.35),light))
			w.ink.shape(trim,Vector3(.86*s,.61,0),Vector3(.03,.39,1.42),"e4f7ff")
			w.ink.shape(trim,Vector3(.88*s,.61,0),Vector3(.035,.31,.32),"36528b","gem")
			w.ink.shape(trim,Vector3(.31*s,.71,-1.546),Vector3(.22,.12,.07),light)
			w.ink.shape(trim,Vector3(.44*s,.48,-1.59),Vector3(.063,.51,.08),"a8bed4")
			w.ink.shape(trim,Vector3(.48*s,.96,-1.21),Vector3(.32,.021,.5),"e4f7ff").rotation.y=.53*s
			w.ink.shape(trim,Vector3(.47*s,1.34,-.92),Vector3(.49,.072,.089),light)
		w.ink.shape(trim,Vector3(0,.39,-1.59),Vector3(1.27,.1,.079),"a8bed4")
		w.ink.shape(trim,Vector3(0,.63,-1.58),Vector3(.22,.24,.086),"ffbf57","gem")
		w.ink.combine(trim,"patrol34")
		cars.append({"body":car,"nav":Route.new(),"rig":Car.new(),"bar":bar})
	drone=Node3D.new()
	w.add_child(drone)
	w.ink.shape(drone,Vector3.ZERO,Vector3(1.3,.5,.75),"203551","gem")
	w.ink.shape(drone,Vector3.DOWN*.31,Vector3.ONE*.28,"ff6162","gem")
	for s in [-1,1]:
		w.ink.shape(drone,Vector3.RIGHT*.7*s,Vector3(.91,.18,.91),"5883bb","pole")
	w.ink.combine(drone,"overwatch34")
	clear()

func clear():
	level=0
	search=0.
	contact=0.
	elapsed=0.
	sprint=0.
	seen=false
	witness=-1
	flash=0.
	for unit in cars: unit.body.hide()
	drone.hide()

func eyewitness(app)->int:
	var pos:Vector3=app.city.pos
	for a in app.street.traffic.crowd:
		if a.body.visible and a.body.position.distance_squared_to(pos)<100. and Coast.sight(pos,a.body.position):
			return a.i
	var port=app.street.harbor
	for i in port.group.size():
		var person=port.group[i]
		if person.visible and person.position.distance_squared_to(pos)<81. and Coast.sight(pos,person.position):
			return i+12
	return -1

func report(app,amount:int,subject=null):
	var c=app.city
	var old:=level
	level=mini(3,level+amount)
	last=c.pos if subject==null else subject
	seen=true
	search=0.
	cooldown=5.
	flash=2.2
	if subject==null:
		c.busy34=true
		app.street.night.pin(-1)
	var cross:=Route.point(Route.tile(last))
	for i in range(mini(2,old),mini(2,level)):
		var n=cars[i].body
		var dir:=1. if last.x<0 else -1.
		var at:=cross+Vector3.RIGHT*dir*(12. if i==0 else -24.)
		if absf(at.x)>348 or Coast.basin(at): at=cross+Vector3.RIGHT*dir*(36.+12*i)
		if Coast.basin(at): at.z=-12
		# Prefer a legal approach behind the camera when starting a local call.
		if subject==null and app.cam and app.cam.is_inside_tree():
			for axis in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
				var candidate=cross+axis*(24.+12*i)
				if app.cam.global_basis.z.dot(axis)<.4: continue
				if Coast.passage(candidate,false,c.flooded) and not Coast.sight(candidate,last):
					at=candidate
					break
		n.position=at
		n.show()
	if level>=3: drone.show()

func finish(app,pay:bool):
	var c=app.city
	if pay:
		var fee:=mini(c.coins,20*level)
		var before=app.journal.snapshot(c)
		c.coins-=fee
		if app.journal.commit(before,c):
			var msg:=Words.t("fine")+"  −$%d"%fee
			app.notice(msg,msg)
		c.speed=0.
	else: app.notice(Words.t("clear"),Words.t("clear"))
	clear()
	cooldown=8.
	c.busy34=false

func tick(app,dt:float):
	var c=app.city
	var p:Vector3=c.pos
	cooldown=maxf(0.,cooldown-dt)
	flash=maxf(0.,flash-dt)
	# Only witnessed dangerous driving is reported. Missions handle their
	# own rules and do not enter this simulation.
	if not c.foot and cooldown<=0.:
		sprint=sprint+dt if absf(c.speed)>8.35 else 0.
		if c.impact>4.5 or sprint>1.8:
			sprint=0.
			witness=eyewitness(app)
			if witness>=0 or (level>0 and seen): report(app,1)
	if level==0: return
	var outcome=pursue81(app,c,dt)
	if outcome: finish(app,outcome==1)

func pursue81(app,c,dt:float)->int:
	var p:Vector3=c.pos
	elapsed+=dt
	seen=false
	var near:=false
	for i in mini(2,level):
		var n=cars[i].body
		var dist:=p.distance_to(n.position)
		if dist<(18. if not app.phone.storm else 10.) and Coast.sight(n.position,p):
			seen=true
			if dist<3.: near=true
	if level==3:
		drone.position=last+Vector3(5.*cos(elapsed),4.6,5.*sin(elapsed))
		# A drone can track the last intersection, but not through walls.
		var below:=drone.position*Vector3(1,0,1)
		if p.distance_to(below)<9. and Coast.sight(below,p): seen=true
	if seen:
		last=p
		search=0.
	else: search+=dt
	for i in mini(2,level):
		var unit=cars[i]
		var n=unit.body
		for k in 2:
			var pulse:=0. if app.setting("quiet_effects") else .05*sin(elapsed*5.+k*PI)
			unit.bar[k].scale.y=.21+pulse
		unit.rig.pos=n.position
		unit.rig.flooded=app.city.flooded
		var goal:=last
		if i==1 and seen and not c.foot and absf(c.speed)>1.:
			var predicted:=Route.point(Route.tile(p+Vector3.FORWARD.rotated(Vector3.UP,c.yaw)*c.speed*1.65))
			if Coast.passage(predicted,false,app.city.flooded): goal=predicted
		if not Coast.sight(n.position,goal): goal=unit.nav.next(unit.rig,goal)
		var next:Vector3=n.position.move_toward(goal,(3.8+level*.69+i*.5)*dt)
		if p.distance_to(next)<2. and n.position.distance_to(p)<2.2: continue
		if unit.rig.clearance(next,n.rotation.y) and Coast.passage(next,false,app.city.flooded):
			n.rotation.y=atan2(n.position.x-next.x,n.position.z-next.z)
			n.position=next
		else:
			var center:=Route.point(Route.tile(n.position))
			var retreat:Vector3=n.position.move_toward(center,dt*3.)
			if unit.rig.clearance(retreat,n.rotation.y): n.position=retreat
	contact=contact+dt if near else 0.
	if contact>=2.6: return 1
	if search>=4.+level*2.: return 2
	return 0

func hint()->String:
	var stars:="★".repeat(level)+"  "
	if contact>0: return stars+Words.t("stop")+"  %.1f s"%maxf(0.,2.6-contact)
	if seen: return stars+Words.t("escape")
	return stars+Words.t("lost")+"  %.1f s"%maxf(0.,4.+level*2.-search)
