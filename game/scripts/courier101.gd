extends RefCounted
# Optional challenges along the second leg. A missed sector never blocks
# the basic delivery. No scene nodes or extra network messages.
const Lang=preload("res://scripts/locale_book.gd")
const TASKS=[
	["Tap","Naciśnij","Tippen","Pulsa","Appuie","Druk","Premi","Prima"],
	["Stop 0.6s","Stój 0,6 s","Stopp 0,6s","Para 0,6s","Arrêt 0,6s","Stop 0,6s","Fermo 0,6s","Pare 0,6s"],
	["A twice","Dwa razy A","2× A","A dos veces","Deux fois A","Tweemaal A","Due volte A","Duas vezes A"],
	["Weave","Slalom","Slalom","Eslalon","Slalom","Slalom","Slalom","Slalom"],
	["Stay on line","Trzymaj kurs","Auf Kurs","En línea","Garde le cap","Op koers","In linea","Em linha"]]
var origin:Vector3
var forward:Vector3
var span:float
var mode:int
var earned:=0
var visited:=-1
var dwell:=0.
var taps:=0
var pad:=0.
var lateral:=0.
var side:=1

func launch(n:int,at:Vector3,target:Vector3):
	earned=0
	visited=-1
	dwell=0.
	taps=0
	lateral=0.
	pad=0.
	origin=at
	forward=at.direction_to(target)
	span=at.distance_to(target)
	mode=n/12
	side=1 if n%2==0 else -1

func observe(dt:float,at:Vector3,hit:int,axis:Vector2,valid:bool):
	var along=(at-origin).dot(forward)
	lateral=(at-origin).dot(Vector3.UP.cross(forward))
	# Three windows separated by a buffer. No credit for rushing through
	# all gates, returning to a completed one, or losing tracking.
	var part=clampi(floori(3.*along/span),0,2)
	pad=along-span*part/3.
	if part>visited:
		visited=part
		dwell=0.
		taps=0
	if not valid or part!=visited or part!=earned or pad<.7 or pad>span/3.-.6:
		dwell=0.
		taps=0
		return
	var good=false
	match mode:
		0: good=(hit&3)==(1 if part%2==0 else 2)
		1:
			dwell=dwell+dt if axis.length()<.05 else 0.
			good=dwell>=.6
		2:
			if hit&4: taps+=1
			good=taps>=2
		3: good=lateral*side>=1.8
		4:
			dwell=dwell+dt if absf(lateral)<1.5 else 0.
			good=dwell>=.85
	if good:
		earned+=1
		side=-side
		taps=0
		dwell=0.

func hint()->String:
	if earned==3: return "★ 3/3"
	if visited>earned: return "☆ %d/3"%earned
	var guide=TASKS[mode][Lang.index]
	match mode:
		0: guide+=" L" if earned%2==0 else " R"
		2: guide+=" %d/2"%taps
		3: guide+=" ← 2m" if side==1 else " → 2m"
		4: guide+=" %.1fm"%absf(lateral)
	if visited<earned or pad<.7:
		guide="%.0fm • "%maxf(0.,span*earned/3.+.7-pad-span*maxi(visited,0)/3.)+guide
	return "☆ %d/3   "%earned+guide
