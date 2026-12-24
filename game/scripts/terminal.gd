extends RefCounted
const Lang=preload("res://scripts/locale_book.gd")

const STOPS := [
	["Reżyserka","Control room","music"],["Szyb antenowy","Radio mast","world"],
	["Charakteryzatornia","Dressing room","shop"],["Dyspozytornia","Dispatch","world"],
	["Mój schron","Shelter","home"],["Montażownia","Cutting room","post"],
	["Archiwum","Archive","rumors"]]
const NEON := ["ff6162","72bdff","fb90c4","ffbf57","37eed1","ce9bff","fff6ac"]
var motion:=preload("res://scripts/palm_motion.gd").new()
var pos := Vector3.ZERO
var near := -1
var points := []
var pulse: Node3D
var labels := []

func build(w,en: int):
	motion=w.motion
	# A curved concourse, seven interactable booths and an illuminated station dial.
	for i in 7:
		var theta := (i-3)*.51
		var forward := Vector3.FORWARD.rotated(Vector3.UP,theta)
		var side := forward.cross(Vector3.UP)
		var p := forward*4.32
		var col: String = NEON[i]
		var rot := Vector3(0,theta,0)
		points.append(p)
		w.solid(p+Vector3.UP*1.15,Vector3(1.95,2.4,.15),"0b1020","box",rot)
		for s in [-1,1]:
			for j in 3:
				w.block(p+side*s*(.9-j*.068)-forward*.13+Vector3.UP*1.21,Vector3(.044,2.48,.06),col if j==0 else "374054","box",rot)
			w.block(p+side*s*.77+Vector3.UP*2.52,Vector3(.16,.29,.16),col,"roof")
		for j in 9:
			var size := .3+absf(sin(i+j*.73))*.7
			w.block(p+side*(j-4)*.13-forward*.12+Vector3.UP*1.33,Vector3(.065,size,.1),col if j%3 else "374054","box",rot)
		w.solid(p-forward*.3+Vector3.UP*.43,Vector3(1.86,.86,.54),"1b2334","box",rot)
		w.block(p-forward*.30+Vector3.UP*.89,Vector3(1.86,.045,.58),col,"box",rot)
		for j in 16:
			var q: Vector3 = p*.22+forward*.155*j
			w.block(q+Vector3.UP*.012,Vector3(.036,.012,.09),col,"box",rot)
		var tag := Label3D.new()
		w.add_child(tag)
		tag.position=p-forward*.22+Vector3.UP*2.12
		tag.rotation=rot
		tag.font_size=42
		tag.pixel_size=.0047
		tag.text=preload("res://scripts/atelier.gd").t(8) if i==2 else Lang.word(STOPS[i][en])
		tag.modulate=Color(col)
		labels.append(tag)
	pulse=w.ink.shape(w,Vector3(0,4.35,-5.24),Vector3(.09,1.3,.09),"ff6162")
	for k in 64:
		var a:=k*TAU/64
		w.block(Vector3(1.43*sin(a),3.7+1.43*cos(a),-5.3),Vector3(.055,.13 if k%4 else .27,.058),"ffbf57","box",Vector3(0,0,-a))
	for i in 2:
		w.block(Vector3(0,3.7,-5.3)+Vector3(-.2+i*.73,.28,0),Vector3(.09,1,.09),"37eed1","box",Vector3(0,0,.68-i*1.86))

func localize(en:int):
	for i in labels.size(): labels[i].text=preload("res://scripts/atelier.gd").t(8) if i==2 else Lang.word(STOPS[i][en])

func step(rig, palms: Array,_grips: Array,tracking: Array,axis: Vector2,dt: float,offset: float,head:=Vector3(0,1.58,0)):
	var move := Vector3(axis.x,0,-axis.y)*2.5*dt
	if axis.length()<=.2:
		move=rig.basis.inverse()*motion.sample(palms,tracking,dt,head,rig.basis,pos,motion.height)
	else: motion.reset()
	motion.bounce(dt)
	pos=(pos+rig.basis*move.limit_length(3*dt)).limit_length(3.43)
	pos.z=minf(pos.z,2.4)
	rig.position=pos+Vector3.UP*(offset+motion.height)
	near=-1
	var closest:=1.85
	for i in points.size():
		var dist:=pos.distance_to(points[i])
		if dist<closest:
			near=i
			closest=dist
