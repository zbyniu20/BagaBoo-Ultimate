extends RefCounted

# A short local loop, sampled independently of the display rate. Only game
# coordinates live here. Leaving the trail destroys the whole recording.
const COUNT:=60
const INTERVAL:=.04
var loop:=[]
var head:=0
var accumulator:=0.
var past:=[]
var armed:=false
var opened:=false
var resonating:=false
var trap_time:=0.
var trap_at:=Vector3.ZERO
var scout:Node3D
var echo_body:Node3D
var gloves:=[]
var bridge:Node3D
var secret:Node3D
var sockets:=[]
var snare:Node3D
var side:=1.
var alternate:=Vector3.ZERO
var rare:=false
var rare_pickup:Node3D

func _init(w):
	side=-1. if w.points[2].x>0 else 1.
	alternate=Vector3(3.2*side,0,-4)

func build(scene,w,visit:int):
	var ink=scene.ink
	rare=visit>1 and (visit+w.stage_id)%3==0
	bridge=Node3D.new()
	scene.add_child(bridge)
	bridge.visible=false
	for i in 12:
		var x:float=side*(1.44+.18*i)
		ink.shape(bridge,Vector3(x,-.1,-4),Vector3(.17,.18,2.1),"20747b" if i%2 else "293849")
	for z in [-5.,-3.]:
		ink.shape(bridge,Vector3(2.55*side,.02,z),Vector3(2.2,.06,.05),"37eed1")
	secret=ink.shape(bridge,alternate+Vector3.UP*1.1,Vector3.ONE*.39,"ce9bff","gem")
	rare_pickup=ink.shape(bridge,alternate+Vector3.UP*1.58,Vector3(.31,.38,.31),"ffbf57","roof")
	rare_pickup.visible=rare
	for i in 2:
		var target=ink.shape(scene,Vector3((i*2-1)*.34,1.12,-2.0),Vector3(.19,.12,.19),"72bdff" if i==0 else "ffbf57","gem")
		sockets.append(target)
	scout=Node3D.new()
	scene.add_child(scout)
	ink.shape(scout,Vector3.ZERO,Vector3(.34,.32,.28),"11162b","gem")
	ink.shape(scout,Vector3(0,0,.14),Vector3(.19,.11,.08),"ff6162","gem")
	for s in [-1,1]:
		ink.shape(scout,Vector3(.24*s,0,0),Vector3(.26,.06,.15),"c57947","roof")
	scout.hide()
	var refuge:Vector3=w.points[w.points.size()/2-1]
	ink.shape(scene,refuge+Vector3.UP*.012,Vector3(1.54,.02,1.54),"20747b","pole")
	echo_body=Node3D.new()
	scene.add_child(echo_body)
	echo_body.hide()
	ink.shape(echo_body,Vector3(0,1.47,0),Vector3(.29,.31,.29),"20747b","gem")
	ink.shape(echo_body,Vector3(0,1.15,0),Vector3(.32,.44,.2),"20747b","roof")
	for i in 2:
		var hand=ink.shape(scene,Vector3.ZERO,Vector3(.13,.1,.16),"72bdff","gem")
		gloves.append(hand)
		hand.hide()
	snare=ink.shape(scene,Vector3.ZERO,Vector3(1.3,.04,1.3),"ce9bff","pole")
	snare.hide()

func clear_history():
	loop.clear()
	head=0
	accumulator=0.
	past=[]
	armed=false
	resonating=false
	trap_time=0.
	if echo_body:
		echo_body.hide()
		for hand in gloves: hand.hide()
		snare.hide()

func cast():
	if past.is_empty(): return
	trap_at=past[0]
	trap_time=6.

func step(w,dt:float,hands:Array,calm:bool)->String:
	scout.visible=w.hunter.scout_active
	if scout.visible:
		scout.position=w.hunter.scout
		scout.rotation.y=atan2(w.pos.x-scout.position.x,w.pos.z-scout.position.z)
		scout.rotation.z=0. if calm else sin(w.time*4.)*.18
	var event:=""
	accumulator+=dt
	if accumulator>=INTERVAL:
		accumulator=fmod(accumulator,INTERVAL)
		var frame:=[w.pos]
		for hand in hands: frame.append(w.pos+hand if hand is Vector3 else null)
		if loop.size()<COUNT: loop.append(frame)
		else:
			past=loop[head]
			loop[head]=frame
			head=(head+1)%COUNT
	if not past.is_empty():
		var dist:float=w.pos.distance_to(past[0])
		echo_body.visible=dist>1.3 and dist<10. and not calm
		echo_body.position=past[0]
		for i in 2:
			gloves[i].visible=past[i+1]!=null and (dist>.68 or w.pos.distance_to(sockets[0].position)<2.)
			if gloves[i].visible: gloves[i].position=past[i+1]
	if not opened:
		if hands[0]!=null and (w.pos+hands[0]).distance_to(sockets[0].position)<.31: armed=true
		resonating=not past.is_empty() and past[1]!=null and past[1].distance_to(sockets[0].position)<.31
		sockets[0].scale=Vector3.ONE*(.28 if resonating else (.21 if armed else .14))
		if resonating and hands[0]!=null and (w.pos+hands[0]).distance_to(sockets[0].position)>.35 and hands[1]!=null and (w.pos+hands[1]).distance_to(sockets[1].position)<.31:
			opened=true
			bridge.show()
			for s in sockets: s.hide()
			event="bridge"
	elif w.pos.distance_to(alternate)<.83:
		for hand in hands:
			if hand!=null and (w.pos+hand).distance_to(alternate+Vector3.UP*1.1)<.47:
				if not w.branch_taken:
					w.branch_taken=true
					secret.hide()
					rare_pickup.hide()
					w.shield=maxf(8.,w.shield)
					# Bypass one node. The transmission at number three is mandatory.
					if w.goal==2 and not w.returning:
						w.goal=3
						w.count+=1
					match w.sector:
						0: w.decoy=6.
						1: w.shield=16.
						2: w.trap=false
						3: w.scene_lock.boosted=true
						4: w.echo.clear()
						5: w.hunter.alarm=0.
					event="rare" if rare else "passage"
	trap_time=maxf(0.,trap_time-dt)
	snare.visible=trap_time>0
	snare.position=trap_at+Vector3.UP*.05
	if trap_time>0 and w.sentry().distance_to(trap_at)<1.15:
		trap_time=0.
		w.shield=maxf(4.,w.shield)
		w.trap=false
		event="trap"
	return event
