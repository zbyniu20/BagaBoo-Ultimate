extends RefCounted
const Lang=preload("res://scripts/locale_book.gd")

# A moving trio of optional waymarks in the player's own version of each trail.
# Sensor coordinates and the visible housing share the same transform.
const NIGHT:="11162b"
const COPPER:="c57947"
const BONE:="ffe1ae"
const AQUA:="37eed1"
const FIRE:="ffbf57"
const COLOURS:=["72bdff","37eed1","ff6162","ce9bff","fb90c4","ffbf57"]
const MIST:=["253854","133934","552642","223151","471c39","48283a"]
const HIGH:=["070d21","051519","210e27","0e1233","1a0918","1a112b"]
var lights:=[]
var roots:=[]
var sides:=[]
var lit:=0
var sector:=0
var mark:Node3D
var finished:=false
var reach:=0.
var ring:Node3D
var ink
var quiet:=false

func build(w,walk,seed_id:int,calm:bool,done:bool):
	ink=w.ink
	quiet=calm
	finished=done
	sector=walk.sector
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_id+104729*walk.stage_id
	var length:int=walk.points.size()-1
	# Different bridges even for the shortest player-authored path.
	for i in [2,maxi(3,length/2),length-1]:
		var d:Vector3=(walk.points[i]-walk.points[i-1]).normalized()
		var s:=1 if rng.randi_range(0,1) else -1
		sides.append(s)
		roots.append(walk.points[i]-d*2.+d.cross(Vector3.UP)*s*.92+Vector3.UP*1.14)
		lights.append(i)
	mark=Node3D.new()
	w.add_child(mark)
	mark.visible=not done
	mark.position=roots[0]
	ring=Node3D.new()
	mark.add_child(ring)
	for i in 12:
		var a:=i*TAU/12
		var point:=Vector3(-sin(a),cos(a),0)*.20
		ink.shape(ring,point,Vector3(.108,.025,.039),COPPER if i%3 else BONE).rotation.z=a
		if i%3==0:
			ink.shape(ring,point*1.19,Vector3(.035,.081,.037),COLOURS[sector],"roof").rotation.z=a
	ink.combine(ring,"compass"+str(sector))
	for s in [-1,1]:
		var tip=ink.shape(mark,Vector3.UP*s*.055,Vector3(.18,.115,.18),AQUA,"roof")
		if s<0: tip.rotation.x=PI
	if done: lit=3

func step(w,dt:float,hands:Array)->bool:
	if finished: return false
	var t:float=w.time
	var p:Vector3=roots[lit]
	var focus:Vector3=w.points[lights[lit]-1]-w.points[lights[lit]]
	mark.rotation.y=atan2(focus.x,focus.z)
	var wave:=sin(t*1.85+lit)
	if not quiet:
		match sector:
			0: p.y+=.16*wave
			1: p+=focus.normalized()*.27*wave
			2: p+=focus.normalized()*.18*wave+Vector3.UP*.15*cos(t*1.85+lit)
			3: p.y+=.13*snappedf(wave,.5)
			4: p.y+=.2*absf(wave)
			5: p.y+=.17*cos(t*2.7)
	mark.position=p
	ring.rotation.z=t*(.34 if quiet else .9)+reach*4
	if w.scene_lock.active or w.goal<lights[lit] or w.returning:
		reach=0.
		return false
	var hand=hands[0 if sides[lit]<0 else 1]
	var near:bool=hand is Vector3 and (w.pos+hand).distance_to(p)<.33
	reach=minf(.16,reach+dt) if near else 0.
	mark.scale=Vector3.ONE*(1.+reach*1.5)
	if reach<.1599: return false
	reach=0.
	lit+=1
	finished=lit==3
	mark.visible=not finished
	if not finished: mark.position=roots[lit]
	return true

func prompt(w,en:int)->String:
	if finished or w.returning or w.goal<lights[lit] or w.pos.distance_to(roots[lit]-Vector3.UP*1.14)>1.75: return ""
	var hand:String=[["Lewa","Left"],["Prawa","Right"]][int(sides[lit]>0)][en]
	return Lang.word(hand)+Lang.word([" • dotknij turkusowego światła   %d/3"," • touch the teal light   %d/3"][en])%lit

static func trophies(w,journal):
	for world in 6:
		var n:=0
		for id in range(1,36):
			if preload("res://scripts/atlas.gd").world(id)==world and journal.has("light"+str(id)): n+=1
		var p:=Vector3((world-2.5)*.49,2.77,-4.13)
		w.block(p,Vector3(.36,.055,.36),COPPER,"pole")
		w.block(p+Vector3.UP*.135,Vector3(.19,.24,.19),COLOURS[world] if n else NIGHT,"gem")
		for i in n: w.block(p+Vector3.UP*(.33+.072*i),Vector3(.19,.036,.19),FIRE,"pole")
