extends RefCounted

# A checkpoint stores logical progress only. Reconstruct the position from
# the current atlas and reject snapshots after a layout or rules change.
const Atlas=preload("res://scripts/atlas.gd")
const VERSION:=2

static func gates(n:int,end:int)->int:
	return int(n>=4) | (int(n>=end/2+1)<<1)

static func snapshot(w,lit:int)->Dictionary:
	if w.completed or w.stage_id<1 or w.stage_id>35 or w.count<1 or w.count!=w.checkpoint[2]: return {}
	if w.trials_done!=gates(w.count,w.layout.length()): return {}
	return {"v":VERSION,"gates":w.trials_done,"id":w.stage_id,"path":w.layout,"mode":w.mode,"count":w.count,
		"ms":maxi(1,roundi(w.time*1000)),"falls":w.falls,"found":w.found,"hidden":w.hidden,
		"lit":lit,"pieces":w.pieces,"lens":w.gear.installed,"bridge":w.replay.opened,"taken":w.branch_taken}

static func valid(b,id:int)->bool:
	if not b is Dictionary or id<1 or id>35: return false
	for k in ["v","id","mode","count","ms","falls","lit","pieces"]:
		var x=b.get(k)
		if typeof(x) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(x) or x<0 or x>1e9 or int(x)!=x: return false
	for k in ["found","hidden","lens","bridge","taken"]:
		if not b.get(k) is bool: return false
	if int(b.v) not in [1,VERSION] or b.id!=id or b.lit>3 or b.pieces>3 or b.ms<1 or (b.taken and not b.bridge): return false
	var path:String=Atlas.campaign(id)
	if not b.get("path") is String or b.path not in [path,Atlas.campaign31(id)] or b.mode!=Atlas.PATHS[id][3]: return false
	var end:=path.length()
	var n:=int(b.count)
	if n<1 or n>=end*(2 if b.mode==1 else 1): return false
	if b.v==VERSION and (typeof(b.get("gates")) not in [TYPE_INT,TYPE_FLOAT] or b.gates!=gates(n,end)): return false
	var spot:=n if n<end else end*2-n
	return spot!=(end+1)/2

static func restore(b,w,lights)->bool:
	if not valid(b,w.stage_id) or w.layout!=Atlas.campaign(w.stage_id) or not w.replay: return false
	var end:int=w.points.size()-1
	w.resumed=true
	w.time=b.ms*.001
	w.beat_clock=w.time
	w.count=int(b.count)
	# v1 predates the physical trials and allowed an echo to skip node two.
	if b.v==1: w.count=mini(w.count,1 if b.taken else 3)
	w.trials_done=gates(w.count,end)
	w.crossed=false
	w.returning=w.count>=end
	var spot:int=end*2-w.count if w.returning else w.count
	w.goal=spot+(-1 if w.returning else 1)
	w.last_safe=w.points[spot]
	w.pos=w.last_safe
	w.checkpoint=[w.goal,w.returning,w.count]
	w.scene_lock.done=w.count>=3
	if w.boss: w.boss.done=w.count>=end-1
	w.falls=int(b.falls)
	w.found=b.found
	w.hidden=b.hidden
	w.pieces=int(b.pieces)
	w.chamber=w.pieces==3
	w.gear.installed=b.lens
	w.shield=4.
	w.branch_taken=b.taken
	w.replay.opened=b.bridge
	w.replay.bridge.visible=b.bridge
	for socket in w.replay.sockets: socket.visible=not b.bridge
	w.replay.secret.visible=not b.taken
	w.replay.rare_pickup.visible=w.replay.rare and not b.taken
	if b.taken and w.sector==3: w.scene_lock.boosted=true
	if not lights.finished:
		lights.lit=int(b.lit)
		lights.finished=lights.lit==3
		lights.mark.visible=not lights.finished
		if not lights.finished: lights.mark.position=lights.roots[lights.lit]
	return true
