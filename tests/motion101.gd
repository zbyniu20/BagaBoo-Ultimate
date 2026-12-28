extends SceneTree
# Run against the itch staging tree. All inputs are synthetic, no Quest required.
const Grab=preload("res://scripts/grab.gd")
const Walk=preload("res://scripts/walk.gd")
const City=preload("res://scripts/tide.gd")
const Motion=preload("res://scripts/palm_motion.gd")
const HEAD=Vector3(0,1.58,0)
var total:=0
var failed:=0
func check(ok:bool,label:String):
	total+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)

func strokes(hz:int):
	var dt:=1./hz
	var g=Grab.new()
	var hands:=[Vector3(-.49,1.04,-.42),Vector3(.49,1.04,-.42)]
	var both:=[true,true]
	g.step(hands,[1.,1.],both,dt)
	hands[0].z+=dt
	hands[1].z+=dt
	check(absf(g.step(hands,[1.,1.],both,dt)+dt)<.00001,"two rails")
	hands[0].z+=dt
	check(g.step(hands,[NAN,0.],both,dt)==0. and not g.held[0],"invalid squeeze")
	g.step(hands,[1.,0.],both,dt)
	hands[0].z+=.1
	check(g.step(hands,[1.,0.],both,.2)==0. and not g.held[0],"late sample")
	var w=Walk.new("NN",0,1)
	for i in hz: w.move(dt,Vector3(.6,0,-1.21)*dt,[null,null])
	hands=[Vector3(.34,1.58,-.24),Vector3.LEFT]
	w.pull(hands,[.65,0.],both,dt)
	check(w.gear.hanging,"rope reached on foot")
	for i in hz/4:
		hands[0].y-=dt
		w.pull(hands,[.435,0.],both,dt)
		w.move(dt,Vector3.ZERO,[null,null])
	check(w.gear.hanging and w.lift>.22,"stable grip under jitter")
	w.pull(hands,[.7,0.],both,dt)
	hands[0].y-=dt
	w.pull(hands,[.7,0.],both,dt)
	w.pull(hands,[NAN,0.],both,dt)
	check(not w.gear.hanging and w.flight==0.,"invalid grip is not a launch")
	w.pull(hands,[.7,0.],both,dt)
	hands[0].y-=dt
	w.pull(hands,[.7,0.],both,dt)
	w.pull(hands,[.1,0.],[true,false],dt)
	check(w.flight>.85,"deliberate one-handed throw")
	var m=Motion.new()
	hands=[Vector3(-.23,.54,-.27),Vector3(.23,.54,-.27)]
	m.sample(hands,both,dt,HEAD,Basis.IDENTITY,Vector3.ZERO,0.)
	hands[0].z+=dt*2.
	m.sample(hands,both,dt,HEAD,Basis.IDENTITY,Vector3.ZERO,0.)
	hands[1].z-=dt
	m.sample(hands,[false,true],dt,HEAD,Basis.IDENTITY,Vector3.ZERO,0.)
	hands[1].y+=.07
	var d=m.sample(hands,[false,true],dt,HEAD,Basis.IDENTITY,Vector3.ZERO,0.)
	check(d.z>0,"surviving hand owns its momentum")
	var c=City.new()
	c.tick(dt,1.,NAN,false)
	check(c.pos.is_finite() and c.speed==0. and c.yaw==0.,"bad steering")
	c.tick(dt,1.,0.,false)
	check(c.speed>0. and c.pos.z<0.,"drive again")

func _initialize(): call_deferred("run")
func run():
	for hz in [45,72,90,120]: strokes(hz)
	var a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://motion101-"+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	a.go("")
	var v=a.waves.v
	a.waves.mount(a)
	check(v.start(a,9,0),"arena")
	var ar=v.game
	ar.players[2]=ar.person(2,v.pos+Vector3.RIGHT)
	var at=a.rig.position
	if ar.has_method("spectate"):
		ar.spectate(a,v,.013,false)
		check(a.rig.position==at,"no automatic spectator")
		ar.spectate(a,v,.013,true)
		var changed=a.rig.position
		check(changed.distance_to(at)<=.03641 and changed!=at,"hold to follow")
		ar.spectate(a,v,.013,false)
		check(a.rig.position==changed,"release to stop")
	else: check(false,"spectator control missing")
	v.leave(a)
	a.journal.mark("lock6")
	a.enter(36)
	a.go("")
	a.city.foot=true
	a.xr=true
	var start=a.city.pos
	var heading=a.city.yaw
	if a.has_method("passenger92"):
		a.direct.ready=true
		a.direct.driver92=2
		var peer={"pos":start+Vector3.FORWARD*5.,"yaw":2.,"foot":false}
		a.waves.net.peers[2]=peer
		check(a.passenger92(.01,false),"ride")
		check(start.distance_to(a.city.pos)<=.1801 and a.city.yaw==heading,"bounded motion and independent gaze")
		var safe=a.city.pos
		peer.t=Time.get_ticks_msec()-500
		check(not a.passenger92(.01,false) and a.city.pos==safe and not a.direct.driver92,"stale driver stops")
		a.direct.driver92=2
		peer.t=Time.get_ticks_msec()
		peer.pos=safe+Vector3.UP
		check(not a.passenger92(.01,false) and a.city.pos==safe,"reject vertical movement")
		a.direct.driver92=2
		peer.pos=safe+Vector3.FORWARD
		check(not a.passenger92(.01,true) and not a.direct.driver92,"brake exits ride")
		a.direct.ready=false
	else:
		a.room.seat=2
		a.room.team=[[2,36,[start.x,start.y,start.z-5.],[0,0,0,0,0,0,0,0,0,0],false,false,0,0,[],2.,0,0,0,false,0,-1,-1,-1,0]]
		a.city_tick(.01,Vector2.ZERO,false)
		check(a.city.pos!=start and a.ride_moving,"shared ride")
		check(start.distance_to(a.city.pos)<=.1801 and a.city.yaw==heading,"bounded motion and independent gaze")
		var safe=a.city.pos
		a.room.team[0][2][1]=start.y+1.
		a.city_tick(.01,Vector2.ZERO,false)
		check(a.city.pos==safe,"reject vertical movement")
		a.room.team[0][2][1]=start.y
		a.city_tick(.01,Vector2.ZERO,true)
		check(a.city.pos==safe,"brake stops following")
		a.room.team.clear()
		a.city_tick(.01,Vector2.ZERO,false)
		check(a.city.pos==safe,"missing driver stops motion")
		a.room.seat=0
	if a.has_method("shade_motion"):
		a.hud.hide()
		a.shade_motion(true)
		check(a.hud.shade.is_visible_in_tree(),"hidden HUD retains protection")
		a.shade_motion(false)
		check(not a.hud.shade.is_visible_in_tree(),"clear protection")
	else: check(false,"missing vignette")
	a.xr=false
	a.sim=true
	a._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	a._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	var t=a.stamp
	for i in 72: a._physics_process(1./72.)
	check(a.stamp==t,"focus alone cannot resume a paused app")
	a._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	a._physics_process(1./72.)
	check(a.stamp>t,"resume solo")
	a.queue_free()
	await create_timer(.35).timeout
	print("MOTION101 ",total-failed,"/",total)
	quit(int(failed>0))
