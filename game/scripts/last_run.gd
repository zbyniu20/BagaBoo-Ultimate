extends RefCounted
const T=preload("res://scripts/wire_text.gd")
const Route=preload("res://scripts/harbor_map.gd")
const STOPS:=[Vector3(-84,0,-12),Vector3(-48,0,-84),Vector3(240,0,-348)]
var radio:=0
var pairing:=false
var driver:=false
var pending:=0
var confirm:=0
var carrier:=0
var remote_step:=0
var joined:=false
var sharing:=0
var share_until:=0
var incoming:=0

func help(j)->String:
	if not pairing: return describe(j)
	if not joined: return T.t("wait")+"   /   1 ↔ 2"
	if driver: return T.t("driver")+"   /   "+(T.t("confirm")+"   A" if carrier else T.t("wait")+"   ♫")
	if remote_step==progress(j)+1: return T.t("confirm")+"   A"
	return T.t("operator")+"   /   "+describe(j)

static func progress(j)->int:
	for i in 4:
		if not j.has("run22_"+str(i)): return i
	return 4

static func chapter(j)->String:
	var n:=progress(j)
	return T.t("last")+"   "+["I  ♫","II  1/2","II  2/2","III","✓"][n]

static func intro(app):
	var j=app.journal
	if progress(j)>0: return
	var correct:=1+int(j.data.seed)%3
	if app.cursor+1==correct:
		if j.mark("run22_0"): app.sound.ring(4,app.rig.position)
	else: app.sound.ring(0,app.rig.position)
	app.redraw()

func choices(j,paired:bool)->Array:
	var rows=[chapter(j)]
	if paired: rows.append(("✓ " if pairing else "")+("1  "+T.t("driver") if driver else "2  "+T.t("operator")))
	rows.append("♫   "+str(radio+1)+"/3")
	if progress(j)>=3: rows.append("◈    "+T.t("ferry")+" / "+T.t("tower"))
	return rows

func set_channel(i:int):
	radio=posmod(i,3)

func describe(j)->String:
	var n:=progress(j)
	if n==0: return "59   •   ♫"
	if n==4: return T.t("ferry" if j.has("ferry22") else "tower")+"   ✓"
	if n==3: return "1   "+T.t("ferry")+"   /   2   "+T.t("tower")
	return ["","♫    88 → 2","♫    93 → 3"][n]

func sync(trip,remote:Dictionary,now:int,host:bool,j):
	driver=host
	var n:=progress(j)
	joined=false
	remote_step=0
	carrier=0
	trip.case_state=0
	trip.case_call=0
	incoming=0
	if not j.has("lock6"): return
	if not remote.is_empty() and remote.until>now and remote.car.size()==9 and remote.car[7] in range(5,10):
		incoming=int(remote.car[7])-4
	if not pairing or n==0:
		if sharing>0 and now<share_until: trip.case_state=4+sharing
		return
	trip.case_state=n
	trip.case_call=pending if not host else confirm
	if remote.is_empty() or remote.until<=now or remote.car.size()<9: return
	remote_step=remote.car[7]
	carrier=remote.car[8]
	joined=remote_step==n or (not host and remote_step==n+1)
	if host and remote_step==n:
		confirm=0
		trip.case_call=0

func use(app)->bool:
	var j=app.journal
	var n:=progress(j)
	if n<1 or n>3 or not j.has("lock6"): return false
	if app.city.pos.distance_to(STOPS[n-1])>3. or absf(app.city.speed)>=.5: return false
	var channel:=radio+1
	if pairing:
		if not joined: return false
		if driver:
			if carrier<1 or carrier>3: return false
			channel=carrier
		elif remote_step==n:
			pending=channel
			return false
		else:
			if carrier!=pending or pending==0: return false
			channel=pending
	if (n<=2 and channel!=n+1) or (n==3 and channel==3): return false
	var before=j.snapshot(app.city)
	j.data.marks["run22_"+str(n)]=true
	if n==3:
		j.data.marks["ferry22" if channel==1 else "tower22"]=true
		app.city.coins+=120
	if not j.commit(before,app.city): return false
	confirm=channel
	pending=0
	app.sound.ring(3,app.city.pos)
	return true
