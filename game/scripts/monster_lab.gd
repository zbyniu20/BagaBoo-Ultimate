extends RefCounted
const T=preload("res://scripts/wire_text.gd")
const keys:=["shell","stride","instinct","attack","weak"]
const icons:=[["♠","♣","♦"],["›","››","›››"],["♫","◉","↯"],["◎","➤","⚡"],["◷","◉","↔"]]
const fields:=["body","pace","sense","attack","counter"]
const cap:=8

static func cost(a:Array)->int:
	return 2+int(a[1])+int(a[2])+int(a[3])+int(a[4]!=0)

static func legal(a)->bool:
	if not a is Array or a.size()!=5: return false
	for v in a:
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or v<0 or v>2 or v!=int(v): return false
	return cost(a)<=cap

static func slot(j)->int:
	var n=j.data.get("design22",0)
	return clampi(int(n),0,2) if typeof(n) in [TYPE_INT,TYPE_FLOAT] else 0

static func design(j,port:bool)->Array:
	var saved=j.data.get("creature22_"+str(slot(j)))
	if legal(saved): return saved.map(func(n):return int(n))
	var a:=[]
	for i in 5:
		var n=j.data.get("wire_"+keys[i] if port else "mask"+str(i),0)
		a.append(clampi(int(n),0,2) if typeof(n) in [TYPE_INT,TYPE_FLOAT] and i<3 else 0)
	return a

static func store(j,a)->bool:
	if not legal(a): return false
	var before=j.snapshot()
	if not j.data.has("old_mask22"):
		j.data.old_mask22=design(j,false)
		j.data.old_phone22=design(j,true)
	j.data["creature22_"+str(slot(j))]=a.duplicate()
	for k in 3:
		j.data["mask"+str(k)]=a[k]
		j.data["wire_"+keys[k]]=a[k]
	return j.commit(before)

static func rows(j,port:bool)->Array:
	var a=design(j,port)
	var out:=[]
	for k in 5: out.append(T.t(fields[k])+"   "+icons[k][a[k]]+"   %d/%d"%[cost(a),cap])
	return out+[T.t("slot")+"   %d / 3"%(slot(j)+1),T.t("train"),"59   ↺","Nightwire   ↺"]

static func choose(app,i:int,port:bool):
	var j=app.journal
	if i<5:
		var a=design(j,port)
		a[i]=(a[i]+1)%3
		if not legal(a):
			a[i]=0
			app.sound.ring(0,app.rig.position)
		store(j,a)
	elif i==5:
		var before=j.snapshot()
		j.data.design22=(slot(j)+1)%3
		j.commit(before)
	elif i==6:
		if app.room.active or app.room.guest or (port and (app.street.night.paired or not app.street.night.idle(app))): return
		if port:
			app.street.night.venue=2
			app.street.night.dive(app,2,true)
		else:
			app.undertow_site=2
			app.training22=true
			app.enter(53)
		return
	else: store(j,j.data.get("old_mask22" if i==7 else "old_phone22",design(j,i==8)))
	app.go("handset" if port else "creature",i)
