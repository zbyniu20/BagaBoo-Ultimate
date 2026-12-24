extends RefCounted

# A continuous floor replaces the ordered spans between trial two and the
# last radio platform. Progress inside a basin is local to this attempt.
enum { SALVAGE, RELAY, TIDE, VIGIL, MIRROR, ORBIT, HUNT }
const TASKS:=[
	["Zbierz boje w dowolnej kolejności","Recover buoys in any order"],
	["Zanieś każdy bezpiecznik do środka","Bring each fuse to the centre"],
	["Schroń się na tratwie przed falą","Reach a raft before the surge"],
	["Stań cicho przy kolejnych odbiornikach","Stand quietly at each receiver"],
	["Przy znaku podnieś wskazaną dłoń","Raise the shown hand at the mark"],
	["Obejdź latarnię zgodnie ze strzałką","Circle the beacon as shown"],
	["Przechwyć ruchomy sygnał","Intercept the moving signal"]]
const RULES:=[
	["Woda • bieg zdradza","Water • running splashes"],
	["Liście • powoli pod korzeniami","Leaves • slow under roots"],
	["Reflektor • stań w cieniu","Spotlight • stay in shade"],
	["Blacha • ląduj poza pasem","Metal • land off the strip"],
	["Kurtyna • skryj się w cieniu","Curtain • hide in shade"],
	["Dzwon • stań przy impulsie","Bell • freeze on pulse"]]
const TONES:=["38bddd","95c766","feb440","a0b7fa","e87593","edd389"]
var act
var gallery
var first:int
var last:int
var kind:int
var region:int
var variant:int
var low:Vector3
var high:Vector3
var centre:Vector3
var radius:float
var pads:Array[Vector3]=[]
var lamps:=[]
var beam
var buoy
var collected:=0
var step:=0
var load_index:=-1
var timer:=0.
var hold:=0.
var still:=0.
var laps:=0.
var angle:=0.
var tracing:=false
var previous_height:=0.
var source:=Vector3.ZERO
var ripple
var assist_time:=0.
var alert:=0.
var hiding:=false
var phase:=0.
var finish:Vector3
var done:=false
var moving:=Vector3.ZERO
var active:=false

func _init(w):
	var end:int=w.points.size()-1
	first=end/2+1
	last=end-2
	region=w.sector
	kind=[0,2,3,6,1,5,4,0,3,1,6,5,2,4,0,3,4,1,2,6,5,3,4,6,0,1,2,5,4,3,6,0,1,2,5][w.stage_id-1]
	variant=(w.stage_id-1)/7
	low=w.points[first]
	high=low
	for i in range(first,last+1):
		low=low.min(w.points[i])
		high=high.max(w.points[i])
	finish=w.points[last]
	centre=(low+high)*.5
	var margin:=Vector3(3.2,0,3.2)
	low-=margin
	high+=margin
	act=preload("res://scripts/acts32.gd").new(w.stage_id) if w.stage_id>7 else null
	gallery=preload("res://scripts/promenade32.gd").new(w,self)
	radius=minf(4.5,minf(minf(centre.x-low.x,high.x-centre.x),minf(centre.z-low.z,high.z-centre.z))-.85)
	if act:
		for command in act.score:
			var anchor:Vector3=act.destination(self,command[0])
			if anchor not in pads: pads.append(anchor)
		moving=pads[0]
		return
	var n:=3+variant%3
	for i in n:
		var theta:=TAU*i/n+variant*.69
		pads.append(centre+Vector3(cos(theta),0,sin(theta))*radius)
	moving=pads[0]

func inside(p:Vector3)->bool:
	return p.x>=low.x and p.x<=high.x and p.z>=low.z and p.z<=high.z

func build(w):
	var mid:=(low+high)*.5
	var dim:=high-low+Vector3(0,.22,0)
	var tone:String=TONES[region]
	gallery.build(w,tone)
	w.block(mid-Vector3.UP*.135,dim,["154963","244332","562537","2b365d","3a1636","40332d"][region])
	# The coloured hazard band has the same width as the detector.
	w.block(mid-Vector3.UP*.012,Vector3(dim.x,.014,2.1),tone)
	for s in [-1,1]:
		for side in [Vector3.RIGHT,Vector3.BACK]:
			if side.x==1 and s==gallery.side: continue
			var edge:Vector3=mid+side*dim*.5*s
			var across:Vector3=Vector3.ONE-side-Vector3.UP
			w.block(edge,across*dim+Vector3(.06,.018,.06),tone)
			var high_edge:=edge+Vector3.UP*3.94
			for corner in [-1,1]:
				var outer:Vector3=high_edge+across*dim*.46*corner
				w.block(outer-Vector3.UP*.69,Vector3(.16,2.23,.16),"33465b")
				w.block(outer,Vector3(.27,.3,.27),tone,"gem")
				preload("res://scripts/scenery.gd").beam(w,outer,high_edge-Vector3.UP*.55,.069,"b57348")
			for k in range(-2,3):
				var p:Vector3=edge+across*dim*.19*k
				match region:
					0: w.block(p+Vector3.UP*2.7,Vector3(.07,1.3,.07),tone,"pole")
					1: w.block(p+Vector3.UP*3.1,Vector3(1.,1.4,1.),"426945","gem")
					2: w.block(p+Vector3.UP*3.,Vector3(.76,.7,.76),tone if k%2 else "ac3049","roof")
					3: w.block(p+Vector3.UP*2.9,Vector3(.3,1.,.3),tone,"gem",Vector3(.38,0,.2))
					4: w.block(p+Vector3.UP*3.,across*dim*.2+Vector3(.09,1,.09),"962549")
					5: w.block(p+Vector3.UP*3.,Vector3(.62,.44,.62),tone,"roof")
	for anchor in pads:
		var p:Vector3=anchor+Vector3.UP*gallery.elevation(anchor)
		w.block(p,Vector3(1.71,.036,1.71),"785344" if kind==TIDE else "17273b","pole")
		lamps.append(w.ink.shape(w,p+Vector3.UP*.16,Vector3(.38,.24,.38),"ffbf57","gem"))
	w.block(centre,Vector3(.94,.05,.94),"081927","pole")
	w.block(centre+Vector3.UP*2.78,Vector3(.7,.82,.7),tone,"gem")
	ripple=w.ink.shape(w,centre,Vector3.ONE,"dd554b","pole")
	beam=w.ink.shape(w,centre,Vector3(.28,.016,dim.z),"ff6347")
	buoy=w.ink.shape(w,centre,Vector3.ONE*.32,"37eed1","gem")
	visible(false)

func visible(on:bool):
	for node in lamps: node.visible=on and (act!=null or kind not in [ORBIT,HUNT])
	if ripple: ripple.visible=on and (kind==TIDE or region==5)
	if beam: beam.visible=on and region==2
	if buoy: buoy.visible=on and (act!=null or kind==HUNT)

func reset():
	if act: act.reset()
	gallery.taken=false
	if gallery.prize: gallery.prize.show()
	active=false
	done=false
	hold=0.
	still=0.
	laps=0.
	tracing=false
	step=0
	load_index=-1
	phase=0.
	timer=0.
	alert=0.
	previous_height=0.
	hiding=false
	collected=0
	moving=pads[0]
	visible(false)

func direction()->int: return 1 if variant%2==0 else -1

func nearest(p:Vector3)->int:
	var index:=-1
	var best:=INF
	for i in pads.size():
		if collected&(1<<i): continue
		var d:=pads[i].distance_squared_to(p)
		if d<best:
			best=d
			index=i
	return index

func target(p:Vector3)->Vector3:
	if done: return finish
	if act: return act.aim(self)
	if kind==HUNT: return moving
	if kind==ORBIT:
		var a:=angle+.61*direction() if tracing else variant*.69
		return centre+Vector3(cos(a),0,sin(a))*radius
	if kind==RELAY and load_index>=0: return centre
	if kind in [SALVAGE,RELAY]: return pads[nearest(p)]
	return pads[step]

func hint(pl:bool)->String:
	var lang:=0 if pl else 1
	if done: return ["Brama otwarta • idź do wyjścia","Gate open • head to the exit"][lang]
	if act:
		var msg:String=act.hint(pl)
		if kind==TIDE: msg+="  %.1f s"%maxf(0.,limit()-phase)
		return msg
	var suffix:="  %d/%d"%[step,pads.size()]
	match kind:
		RELAY:
			if load_index>=0: suffix+="  ◆ → ◎"
		TIDE: suffix+="  %.1f s"%maxf(0.,limit()-phase)
		MIRROR: suffix+="  "+["L","R"][(step+variant)%2]
		ORBIT: suffix="  %s  %d%%"%["↻" if direction()>0 else "↺",mini(100,int(100*laps/TAU))]
		HUNT: suffix="  %d/%d"%[step,2+variant%2]
	return TASKS[kind][lang]+suffix

func limit()->float: return (13. if act and act.top else 9. if act else 8.-variant*.45)+assist_time

func sense(w,dt:float,speed:float):
	alert=maxf(0.,alert-dt)
	var rel:Vector3=w.pos-centre
	var band:bool=absf(rel.z)<=1.05
	var scan:=sin(timer*1.35)
	scan*=high.x-centre.x if scan>0 else centre.x-low.x
	var hit:=false
	hiding=false
	if beam: beam.position=centre+Vector3(scan,.045,0)
	if inside(w.pos):
		match region:
			0: hit=band and speed>1.82 and w.lift<.1
			1: hit=band and speed>1.55
			2: hit=absf(rel.x-scan)<.45 and speed>.15
			3: hit=band and previous_height>.01 and w.lift<=.01
			4: hit=band and speed>1.28
			5: hit=fmod(timer,3.)<.56 and speed>.42
		hiding=not band and speed<.13 and not hit and not w.hunter.heard
	previous_height=w.lift
	if hit:
		source=w.pos
		alert=.85

func tick(w,dt:float,palms:Array,speed:float)->String:
	if not active:
		active=true
		visible(true)
	gallery.collect(w)
	timer+=dt
	assist_time=2. if w.gentle or w.falls>1 else 0.
	phase+=dt
	if ripple and ripple.visible:
		var ratio:=phase/limit() if kind==TIDE else fmod(timer,3.)/3.
		var size:=.55+ratio*radius*1.95
		ripple.position=centre+Vector3.UP*.009
		ripple.scale=Vector3(size,.006,size)
	sense(w,dt,speed)
	if done: return ""
	var p:Vector3=w.pos
	if act:
		if kind==TIDE and phase>limit():
			w.fail()
			return "caught"
		var hit:bool=act.advance(self,w,dt,palms,speed)
		if hit:
			step=act.index
			phase=0.
			done=step==act.score.size()
			if done: visible(false)
		if buoy and not done:
			var point:Vector3=act.aim(self)
			buoy.position=point+Vector3.UP*(.60+gallery.elevation(point))
			buoy.visible=act.cue()!="W" or act.green
			if hit or step==0:
				for i in lamps.size(): lamps[i].visible=pads[i]==act.destination(self,act.score[step][0])
		return "tick27" if hit else ""
	var old:=step
	var dest:=target(p)
	var close:=p.distance_to(dest)<.79
	match kind:
		SALVAGE:
			if close:
				collected|=1<<nearest(p)
				step+=1
		RELAY:
			if close:
				if load_index<0:
					load_index=nearest(p)
					return "tick27"
				collected|=1<<load_index
				load_index=-1
				step+=1
		TIDE:
			if close:
				step+=1
				phase=0.
			elif phase>limit():
				w.fail()
				return "caught"
		VIGIL:
			still=still+dt if close and speed<.18 else 0.
			hold=hold+dt if still>0. and not w.hunter.heard else 0.
			# Ambient microphone noise can slow listening, never prevent it.
			if hold>.6 or still>1.8:
				still=0.
				hold=0.
				step+=1
		MIRROR:
			var hand=palms[(step+variant)%2]
			if close and hand is Vector3 and hand.y-w.lift>1.29:
				step+=1
		ORBIT:
			var v:=p-centre
			var now:=atan2(v.z,v.x)
			if absf(v.length()-radius)<.9:
				if tracing:
					var delta:=angle_difference(angle,now)
					if absf(delta)<.68: laps=maxf(0.,laps+delta*direction())
				tracing=true
				angle=now
			else: tracing=false
			if laps>=TAU-.08: done=true
		HUNT:
			moving=centre+Vector3(cos(phase*.56+step*PI),0,sin(phase*.56+step*PI))*radius*.81
			if buoy: buoy.position=moving+Vector3.UP*.74
			if p.distance_to(moving)<.83:
				step+=1
				phase=0.
				moving=centre-(moving-centre)
				if step>=2+variant%2: done=true
	if kind!=HUNT and step>=pads.size(): done=true
	if done:
		visible(false)
		if region==2 and beam: beam.show()
	elif old!=step:
		for i in lamps.size():
			lamps[i].visible=kind not in [ORBIT,HUNT] and not (bool(collected&(1<<i)) if kind in [RELAY,SALVAGE] else i<step)
	return "tick27" if done or old!=step else ""
