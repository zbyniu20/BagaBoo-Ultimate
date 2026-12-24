extends RefCounted
# Ground coordinates stay planar for the atlas, checkpoints and route validation.
# Only the two sloped spans and their landing have elevation.
const Beam=preload("res://scripts/scenery.gd")
const LIGHT="37eed1"
const GOLD="ffbf57"
const DARK="182537"
var side:int
var run:float
var rise:float
var width:float
var depth:float
var gap:float
var start:Vector3
var level:int
var prize
var taken:=false
var apron:float
var extent:float

func _init(w,b):
	level=w.stage_id
	var left:float=b.low.x
	var right:float=b.high.x
	for p in w.points:
		left=minf(left,p.x-3.1)
		right=maxf(right,p.x+3.1)
	side=1 if right-b.high.x<b.low.x-left else -1
	if is_equal_approx(right-b.high.x,b.low.x-left): side=1 if level%2 else -1
	run=[9.,11.,10.,12.,8.5][(level-1)%5]
	rise=[2.6,3.2,3.6,2.95,2.75,3.3,3.5][(level-1)/5]
	gap=2.1+.23*(level%3)
	depth=3.8+.65*(level%4)
	width=3.85+.45*(level%6)
	apron=2.+.47*(level%7)
	start=Vector3(right if side>0 else left,0,b.centre.z)+Vector3.RIGHT*side*apron
	if side>0: b.high.x=start.x
	else: b.low.x=start.x
	b.low.z=minf(b.low.z,start.z-gap-1.6)
	b.high.z=maxf(b.high.z,start.z+gap+1.6)
	extent=3.5+.65*(level%5)

func foot(x:float,z:float)->Vector3:
	return start+Vector3(x*side,0,z)

func along(p:Vector3)->float:
	return (p.x-start.x)*side

func contains(p:Vector3,margin:=0.)->bool:
	var x:=along(p)
	var z:=absf(p.z-start.z)
	if x< -margin or x>run+depth+margin: return false
	if x>=run-margin: return z<=width+margin
	return absf(z-gap)<=1.05+margin

func elevation(p:Vector3)->float:
	return clampf(along(p)/run,0.,1.)*rise if contains(p) else 0.

func entrance(p:Vector3)->bool:
	return p.z>=-2.73 and p.z<=.93 and absf(p.x)<extent

func build_entrance(w):
	var tint:String=["29445c","604035","873845","354a70","57273a","59392d"][w.region]
	w.block(Vector3(0,-.157,-.9),Vector3(extent*2+.32,.26,3.96),tint)
	for s in [-1,1]:
		var edge:=Vector3(s*(extent+.1),0,-.9)
		w.block(edge,Vector3(.09,.06,3.94),LIGHT)
		for j in 3:
			w.block(edge+Vector3(0,.35,j*1.82-1.82),Vector3(.15,.83,.15),DARK)
			w.block(edge+Vector3(0,.81,j*1.82-1.82),Vector3(.18,.12,.18),GOLD)
		for k in 4:
			w.block(Vector3(s*(1.68+k*.44),-.012,-.88),Vector3(.055,.014,3.68),"b57348")

func build(w,tone:String):
	var deck:=foot(run+depth*.5,0)+Vector3.UP*rise
	w.block(deck-Vector3.UP*.13,Vector3(depth,.26,width*2+.32),"384651")
	for z in [-1,1]:
		var a:=foot(0,z*gap)
		var b:=foot(run,z*gap)+Vector3.UP*rise
		var slope:=Vector3(0,0,atan(rise/run)*side)
		w.block((a+b)*.5-Vector3.UP*.111,Vector3(a.distance_to(b),.21,2.38),"603f34","box",slope)
		for rail in [-1,1]:
			var v:=Vector3(0,.07,rail*1.14)
			Beam.beam(w,a+v,b+v,.082,LIGHT)
			Beam.beam(w,a+v+Vector3.UP*.72,b+v+Vector3.UP*.72,.073,"b57348")
			for k in 5:
				var p:=a.lerp(b,k*.25)+v
				w.block(p+Vector3.UP*.35,Vector3(.09,.87,.09),DARK)
		for j in range(1,9):
			w.block(a.lerp(b,j*.1),Vector3(.073,.025,1.56),tone,"box",slope)
		for x in [run+.22,run+depth-.16]:
			var p:=foot(x,z*(width+.08))
			w.block(p+Vector3.UP*(rise-2.)*.5,Vector3(.28,rise+4.,.28),DARK)
			w.block(p+Vector3.UP*(rise+1.1),Vector3(.32,.23,.32),tone)
		w.block(deck+Vector3(0,.83,z*(width+.08)),Vector3(depth,.13,.13),LIGHT)
	var back:=foot(run+depth,0)+Vector3.UP*rise
	w.block(back+Vector3.UP*.88,Vector3(.14,.11,width*2+.1),"b57348")
	w.block(back+Vector3.UP*.18,Vector3(.11,.35,width*2+.1),DARK)
	w.block(deck,Vector3(1.58,.08,1.58),tone,"pole")
	prize=w.ink.shape(w,deck+Vector3.UP*1.16,Vector3(.42,.85,.42),GOLD,"gem")

func collect(w):
	if not taken and w.pos.distance_to(foot(run+depth*.5,0))<.96:
		taken=true
		w.shield=maxf(w.shield,12.)
		if prize: prize.hide()
