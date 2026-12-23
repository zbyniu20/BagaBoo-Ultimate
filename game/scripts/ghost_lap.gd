extends RefCounted
# Compact 5 Hz samples in decimetres. Playback updates a visual only.
var samples:=[]
var replay:=[]
var key:=""
var ghost:Node3D
var cup:=false
var series:=0.

func build(w):
	ghost=Node3D.new()
	w.add_child(ghost)
	for s in [-1,1]:
		for i in 4: w.ink.shape(ghost,Vector3(s*.7,.54,i*.75-.95),Vector3(.06,.08,.54),"78cfdf")
		w.ink.shape(ghost,Vector3(s*.48,.86,.24),Vector3(.07,.08,1.26),"78cfdf")
		w.ink.shape(ghost,Vector3(s*.47,.52,1.42),Vector3(.4,.1,.15),"ff9ed2")
	w.ink.combine(ghost,"pace22")
	ghost.hide()

func clear():
	cup=false
	series=0.
	reset()

func reset():
	samples=[]
	replay=[]
	key=""
	if ghost: ghost.hide()

func valid(a)->bool:
	if not a is Array or a.size()>3000: return false
	for row in a:
		if not row is Array or row.size()!=3: return false
		for n in row:
			if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(n) or absf(n)>4400: return false
	return true

func mark_at(row:Array)->Vector3:
	return Vector3(row[0]*.1,0.,row[1]*.1)

func frame(j,mode:int,c,time:float):
	if key=="":
		key="pace22_"+str(mode)
		var data=j.data.get(key,[])
		if valid(data): replay=data
		if ghost: ghost.visible=replay.size()>1
	var index:=floori(time*5.)
	if index>=samples.size() and samples.size()<3000:
		samples.append([roundi(c.pos.x*10),roundi(c.pos.z*10),roundi(wrapf(c.yaw,-PI,PI)*100)])
	if not ghost: return
	if index+1>=replay.size():
		ghost.hide()
		return
	var a=replay[index]
	var b=replay[index+1]
	ghost.position=mark_at(a).lerp(mark_at(b),fposmod(time*5,1.))
	ghost.rotation.y=lerp_angle(a[2]*.01,b[2]*.01,fposmod(time*5,1.))
	ghost.visible=ghost.position.distance_to(c.pos)>1.85

func finish(j,mode:int,time:float)->bool:
	var before=j.snapshot()
	var id:="circuit"+str(mode)
	var ms:=maxi(1,roundi(time*1000))
	if ms<int(j.data.best.get(id,2147483647)):
		j.data.best[id]=ms
		if samples.size()<3000: j.data[key]=samples.duplicate(true)
		else: j.data.erase(key)
	j.data.marks[id]=true
	if cup and mode==3:
		j.data.best.series22=mini(int(j.data.best.get("series22",2147483647)),roundi((series+time)*1000))
		j.data.marks.series22=true
	if not j.commit(before): return false
	series+=time
	reset()
	return true
