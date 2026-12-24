extends RefCounted

const Coast=preload("res://scripts/coast.gd")
const ORDER:=[7,8,5,2,1,0,3,6,4]
const CUPS:=[["Nadmorski sprint","Harbour Sprint"],["Ognisty łuk","Ember Arc"],["Północna korona","Northern Crown"]]
# Start and finish under the garage roof. The turns deliberately avoid the basin.
const LAPS:=[
	[Vector3(96,0,0),Vector3(96,0,36),Vector3(-96,0,36),Vector3(-96,0,0),Vector3.ZERO],
	[Vector3(-180,0,0),Vector3(-180,0,-180),Vector3(180,0,-180),Vector3(180,0,0),Vector3.ZERO],
	[Vector3(-336,0,0),Vector3(-336,0,-408),Vector3(0,0,-408),Vector3(336,0,-408),Vector3(336,0,0),Vector3.ZERO]]
var pace=preload("res://scripts/ghost_lap.gd").new()
var mode:=-1
var next:=0
var count:=0
var time:=0.
var hold:=0.
var dot:Node3D
var flag:Node3D
var in_range:=false
var guide:=Vector3.ZERO
var last:=Vector3.ZERO

func build(w,j):
	pace.build(w)
	while count<9 and j.has("wave"+str(ORDER[count])): count+=1
	for i in 9:
		if j.has("wave"+str(i)): light(w,i)
	dot=w.ink.shape(w.port_view.pointer.get_parent(),Vector3.ZERO,Vector3(.026,.026,.008),"37eed1","gem")
	flag=Node3D.new()
	w.add_child(flag)
	for i in 16:
		var a:=TAU*i/16
		w.ink.shape(flag,Vector3(sin(a)*1.78,1.98+cos(a)*1.78,0),Vector3(.53,.13,.17),"ffbf57" if i%2 else "37eed1").rotation.z=-a
	w.ink.combine(flag,"cup-gate")
	end()

func light(w,id:int):
	w.coast.lamps[id].material_override=w.ink.paint("37eed1")
	w.coast.markers[id].material_override=w.ink.paint("37eed1")

func end():
	pace.clear()
	mode=-1
	flag.hide()
	dot.hide()
	hold=0.
	in_range=false

func start(id:int,c)->bool:
	var series:=id==5
	if series: id=1
	if id==4 or (id==mode and not series):
		end()
		return true
	if id<0 or id>3 or c.job or (id==0 and count>=9): return false
	if id>0 and (c.foot or c.pos.length()>2. or absf(c.speed)>.3 or c.load_mask): return false
	end()
	mode=id
	pace.cup=series
	next=0
	time=0.
	hold=0.
	last=c.pos
	return true

func target()->Vector3:
	if mode>0: return LAPS[mode-1][next]
	if mode==0 and count<9: return Coast.SPOTS[ORDER[count]]
	return Vector3.ZERO

func tick(w,j,c,passenger:bool,dt:float,palms:Array,valid:Array)->String:
	if mode<0: return ""
	if passenger or c.job or (mode>0 and (c.foot or last.distance_to(c.pos)>maxf(2.,dt*16.))):
		end()
		return "cancel"
	time+=dt
	last=c.pos
	var p:=target()
	guide=p
	dot.show()
	if mode>0:
		pace.frame(j,mode,c,time)
		flag.visible=c.pos.distance_to(p)<87.
		flag.position=p
		var d:Vector3=p-(Vector3.ZERO if next==0 else LAPS[mode-1][next-1])
		flag.rotation.y=atan2(d.x,d.z)
		var close:bool=c.pos.distance_to(p)<2.95
		# Ember gates need a rolling car. Northern checkpoints alternate
		# between an inspection stop and a normal drive-through.
		if mode==2: close=close and absf(c.speed)>=2.
		if mode==3 and next%2==0:
			hold=hold+dt if close and absf(c.speed)<.35 else 0.
			close=hold>=.6
		if close:
			hold=0.
			next+=1
			if next==LAPS[mode-1].size():
				if not pace.finish(j,mode,time):
					next-=1
					return "cancel"
				if pace.cup and mode<3:
					mode+=1
					next=0
					time=0.
					return "gate"
				if pace.cup: time=pace.series
				end()
				return "finish"
			return "gate"
	else:
		var q:Vector3=c.pos-p
		var relay:=p+Vector3(0,1.58,-1.92)
		if not c.foot or q.z< -2.25 or absf(q.x)>2.24: guide=p+Vector3.BACK*6
		else: guide=p+Vector3.FORWARD*1.52
		in_range=c.foot and q.z<2.25 and absf(q.x)<2.12 and q.z> -2.04
		var contact:=false
		for i in 2:
			if in_range and valid[i] and (c.pos+palms[i]).distance_to(relay)<.46: contact=true
		hold=hold+dt if contact else 0.
		w.coast.lamps[ORDER[count]].scale=Vector3(.38,.57,.29)*(1.+hold*.5)
		if hold>=.36:
			j.mark("wave"+str(ORDER[count]))
			light(w,ORDER[count])
			count+=1
			hold=0.
			in_range=false
			if count==9:
				end()
				return "restored"
			return "wave"
	dot.position=w.port_view.chart(guide)+Vector3.BACK*.034
	return ""
