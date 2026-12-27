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
var signals:=[]
var selected53:=-1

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
		preload("res://scripts/scenography53.gd").new(w,p,theta).booth(i,col)
		var signal53=w.ink.shape(w,p-forward*.33+Vector3.UP*2.39,Vector3(.228,.18,.144),"ffbf57","gem")
		signal53.hide()
		signals.append(signal53)
		w.solid(p-forward*.3+Vector3.UP*.43,Vector3(1.86,.86,.54),"1b2334","box",rot)
		w.block(p-forward*.30+Vector3.UP*.89,Vector3(1.86,.045,.58),"b57348","box",rot)
		for j in 11:
			var q: Vector3 = p*.22+forward*.238*j
			w.block(q+Vector3.UP*.012,Vector3(.049,.012,.107),col if j==10 else "b57348","box",rot)
		var tag := Label3D.new()
		w.add_child(tag)
		tag.position=p-forward*.22+Vector3.UP*2.12
		tag.rotation=rot
		tag.font_size=42
		tag.pixel_size=.0047
		tag.text=preload("res://scripts/atelier.gd").t(8) if i==2 else Lang.word(STOPS[i][en])
		tag.modulate=Color("f2dfb6")
		labels.append(tag)
	pulse=w.ink.shape(w,Vector3(0,4.27,-5.24),Vector3(.039,1.14,.046),"ffbf57")
	for k in 60:
		var a:=k*TAU/60
		w.block(Vector3(1.362*sin(a),3.7+1.362*cos(a),-5.3),Vector3(.074 if k%5==0 else .024,.209 if k%5==0 else .071,.048),"ffe1ae" if k%5==0 else "b57348","box",Vector3(0,0,-a))
	var hand_angle:=-.114
	w.block(Vector3(-.003,4.07,-5.27),Vector3(.11,.76,.046),"b57348")
	w.block(Vector3(.433*sin(hand_angle),3.7+.433*cos(hand_angle),-5.274),Vector3(.074,.93,.068),"ffe1ae","box",Vector3(0,0,-hand_angle))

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

	if selected53!=near:
		if selected53>=0:
			signals[selected53].hide()
			labels[selected53].modulate=Color("f2dfb6")
		selected53=near
		if near>=0:
			signals[near].show()
			labels[near].modulate=Color(NEON[near])
