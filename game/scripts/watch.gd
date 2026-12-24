extends RefCounted
# Optional, on-foot jobs in the current district. All targets lie at intersections.
const Coast=preload("res://scripts/coast.gd")
const Txt=preload("res://scripts/phrases.gd")
var mode:=-1
var phase:=0
var contact27:=false
var sample27:=0.
var scan27:=Vector3.ZERO
var goals:=[]
var left:=0.
var caught:=0.
var hidden:=0.
var pursuit:=false
var seen:=false
var pin:Node3D
var scout:Node3D
var patrol:Node3D
var last_seen:=Vector3.ZERO
var waypoint:=Vector3.ZERO
var alarm:=0.
var witness:=false
const Words=preload("res://scripts/wire_text.gd")
var price:=0
var pay:=0
var changed:=false

func rank()->int:
	return mini(5,1+int(mode==3)+int(alarm/12.)) if pursuit else 0

var zone:=0

func build(w,app):
	pin=w.ink.shape(w,Vector3.ZERO,Vector3(.58,.93,.58),"ffbf57","gem")
	w.ink.shape(pin,Vector3.DOWN*1.35,Vector3(3.2,.1,2.1),"37eed1","pole")
	patrol=app.crew.vehicle(w,false,2)
	w.ink.shape(patrol,Vector3.UP*1.43,Vector3(.92,.17,.24),"55afff")
	scout=w.ink.shape(w,Vector3.ZERO,Vector3(.94,.38,.94),"9e343e","gem")
	for s in [-1,1]:
		w.ink.shape(scout,Vector3(.57*s,.22,0),Vector3(.62,.08,.62),"23213d","pole")
	w.ink.shape(scout,Vector3.DOWN*.43,Vector3(.35,.47,.35),"ffbf57","gem")
	clear()

func clear():
	mode=-1
	pursuit=false
	pin.hide()
	scout.hide()
	patrol.hide()

func number(app,k:String)->int:
	var n=app.journal.data.get(k,0)
	return clampi(int(n),0,99) if typeof(n) in [TYPE_INT,TYPE_FLOAT] else 0

func quote(app,i:int)->Array:
	var d:=Coast.district(app.city.pos)
	var season:=floori(app.city.time/60.)
	var trade:=number(app,"supply"+str(d))
	var cost:=30+posmod(d*13+season*7,31)+mini(30,trade*3)
	var margin:=maxi(12,65-5*trade+posmod(d*9-season,23))
	if i==1: return [cost,cost+margin]
	if i==0: return [0,70+mini(30,number(app,"duty")*5)]
	return [0,110+mini(80,10*number(app,"rep"+str(i)))]

func options(app)->Array:
	if mode>=0: return [Txt.t(91)]
	var menu:=[]
	for i in 4:
		var q:=quote(app,i)
		menu.append(Txt.t([83,84,28,29][i])+("  −%d"%q[0] if q[0] else "")+"   +%d"%q[1])
	return menu

func choose(app,i:int):
	if mode>=0:
		clear()
		app.go("")
		return
	var c=app.city
	if not app.street.available(app) or app.street.traffic.guest>=0:
		app.notice(Txt.t(88),Txt.t(88))
		return
	var q:=quote(app,i)
	if c.coins<q[0]:
		app.city_message("funds")
		return
	zone=Coast.district(c.pos)
	var base:Vector3=c.pos.snapped(Vector3(12,1,12))
	base.x=clampf(base.x,-324,324)
	base.z=clampf(base.z,-396,12)
	# Keep jobs clear of the flood channel, even after a tide change.
	if absf(base.x)<66 and base.z>=-96: base.z=0
	var u:=Vector3.RIGHT*(1. if base.x<=0 else -1.)
	var v:=Vector3.BACK*(1. if base.z< -120 else -1.)
	if i==3: u=-u
	goals=[base+12*u,base+12*u+v*12,base+v*12]
	if i==1: goals=[base+u*24,base+u*24+v*12,base+u*24]
	if i==2: goals=[base+u*12,base-u*24+v*12]
	if i==3: goals=[base+v*12,base-u*12-v*12]
	mode=i
	phase=0
	contact27=false
	sample27=0.
	alarm=0.
	changed=false
	seen=false
	caught=0.
	hidden=0.
	left=145.
	price=q[0]
	pay=q[1]
	if price:
		var before=app.journal.snapshot(c)
		c.coins-=price
		if not app.journal.commit(before,c):
			clear()
			return
	pin.show()
	pin.position=goals[0]+Vector3.UP*1.32
	app.go("")

func confirm27(app):
	if mode<0 or pursuit or not app.street.available(app): return
	if app.city.pos.distance_to(goals[phase])<1.55: contact27=true

func finish(app,success:bool):
	if mode<0 or (success and (phase!=goals.size() or pursuit)): return
	var c=app.city
	var before=app.journal.snapshot(c)
	var id:="supply"+str(zone)
	var result:=0
	if success:
		result=pay
		app.street.night.yield_income()
		if mode>=2:
			var side:="rep"+str(mode)
			var other:="rep"+str(5-mode)
			app.journal.data[side]=mini(99,number(app,side)+1)
			app.journal.data[other]=maxi(0,number(app,other)-1)
		else:
			if mode==0: app.journal.data.duty=mini(99,number(app,"duty")+1)
			app.journal.data[id]=clampi(number(app,id)+(1 if mode==1 else -1),0,12)
		app.journal.data.marks["district%d_%d"%[zone,mode]]=true
	elif pursuit: result=-mini(c.coins,25+5*int(alarm/12.))
	c.coins=clampi(c.coins+result,0,100000000)
	var msg:=Txt.t(36 if success else (87 if pursuit else 39))+"  $%d"%result
	if not app.journal.commit(before,c):
		phase=clampi(phase,0,goals.size()-1)
		app.notice(Txt.t(65),Txt.t(65))
		return
	app.notice(msg,msg)
	clear()

func visible_from(a:Vector3,b:Vector3)->bool:
	if a.distance_to(b)>17: return false
	return Coast.sight(a,b)

func chase(app,dt:float):
	var p:Vector3=app.city.pos
	alarm+=dt
	var distance:=patrol.position.distance_to(p)
	seen=visible_from(patrol.position,p) and (not app.phone.storm or distance<9.)
	witness=false
	if not seen and not changed and hidden<1. and not app.phone.storm:
		for passer in app.street.traffic.crowd:
			var at:Vector3=passer.body.position
			if at.distance_to(p)<6. and visible_from(at,p):
				witness=true
				break
	if witness:
		last_seen=p
		alarm+=dt
		hidden=minf(1.,hidden+dt*.65)
	scout.visible=mode==3 or rank()>=3
	if scout.visible:
		scout.position=Vector3(last_seen.x+5*sin(alarm),3.7,last_seen.z+5*cos(alarm))
		if scout.position.distance_to(p)<5.35: seen=true
	if seen:
		last_seen=p
		hidden=0.
	elif not witness: hidden+=dt*(1.5 if app.phone.storm else 1.)
	if patrol.position.distance_to(waypoint)<.1:
		var dst:=last_seen.snapped(Vector3(12,1,12))
		var delta:=dst-waypoint
		if absf(delta.x)>absf(delta.z): waypoint.x+=12*signf(delta.x)
		else: waypoint.z+=12*signf(delta.z)
	var destination:=p if seen else waypoint
	var step:=destination-patrol.position
	if step.length()>.05: patrol.rotation.y=atan2(-step.x,-step.z)
	var next:=patrol.position.move_toward(destination,dt*minf(3.15,1.64+.32*(rank()-1)))
	if Coast.passage(next,false,app.city.flooded): patrol.position=next
	else: waypoint=patrol.position.snapped(Vector3(12,1,12))+Vector3.RIGHT*12
	caught=caught+dt if distance<3 and seen else 0.
	if caught>=2.2:
		finish(app,false)
	elif hidden>=4.:
		pursuit=false
		patrol.hide()
		scout.hide()

func tick(app,dt:float):
	if mode<0: return
	if not app.street.available(app):
		clear()
		return
	left-=dt
	if left<=0:
		finish(app,false)
		return
	if pursuit:
		chase(app,dt)
		if mode<0 or pursuit: return
	var c=app.city
	if c.pos.distance_to(goals[phase])>=1.55:
		contact27=false
		sample27=0.
		return
	# Evidence needs a steady scan. The trader collects a receipt back at
	# the stall. The mist courier hides the cipher on one side of the pin.
	if mode==0:
		if sample27==0. or scan27.distance_to(c.pos)>.12:
			scan27=c.pos
			sample27=0.
		sample27+=minf(dt,.1)
		if sample27<.7: return
	if mode==1 and phase!=1 and not contact27: return
	if mode==3 and phase==1:
		var offset:float=(c.pos.x-goals[phase].x)*(1 if zone%2 else -1)
		if offset<.55 or not contact27:
			contact27=false
			return
	sample27=0.
	contact27=false
	phase+=1
	app.sound.ring(phase,c.pos)
	if phase==goals.size():
		finish(app,true)
		return
	pin.position=goals[phase]+Vector3.UP*1.32
	if mode>=2:
		pursuit=true
		seen=true
		patrol.show()
		scout.visible=mode==3
		patrol.position=goals[0]+Vector3.RIGHT*(12 if goals[0].x<0 else -12)
		waypoint=patrol.position
		last_seen=goals[0]

func hint(app)->String:
	if pursuit: return Words.t("witness" if witness else "patrol")+" "+"★".repeat(rank())+"  "+Txt.t(92 if seen else 85)+"   ⚠ %.1f   %.1fs"%[caught,4-hidden]
	var d:Vector3=app.rig.basis.inverse()*(goals[phase]-app.city.pos)
	var label:=Txt.t(89 if phase else (90 if mode>=2 else 83 if mode==0 else 89))
	if mode==0: label+="   ■ %.1f/0.7s"%sample27
	if mode==1 and phase!=1: label+="   A ✓"
	if mode==3 and phase==1: label+="   A "+("E →" if zone%2 else "W ←")
	return "%s   %d/%d   %s %s %dm   %ds"%[label,phase,goals.size(),"←" if d.x< -1 else ("→" if d.x>1 else ""),"↑" if d.z<0 else "↓",ceili(d.length()),ceili(left)]
