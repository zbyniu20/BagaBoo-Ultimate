extends RefCounted
# No identity, chat, input traces or raw voice samples in the local report.
var weak:=false
var recovered:=0
var drops:=0
var samples:=0
var worst:=0
var last_probe:=0
var incoming:=0
var last_stamp:=""
var ui_next:=0
var level:=0
var probe_until:=0
var mic_id:=0
var travel_id:=0
var job_id:=0
var recover_id:=0
var info_id:=0

func stored(j)->Array:
	var row=j.data.get("shift24",[])
	if not row is Array or row.size()!=3: return []
	for v in row:
		if typeof(v) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(v) or v!=floor(v): return []
	var age=Time.get_unix_time_from_system()-row[2]
	if age<0 or age>3600 or row[0]<0 or row[0]>4 or int(row[1]) not in [6,12,18]: return []
	return [int(row[0]),int(row[1])]

func persist(p,j):
	if p.mode==p.Mode.WAIT: return
	var step=mini(18,(p.beat/6)*6)
	var stamp="%d.%d.%d.%d"%[p.job,p.round_id,p.mode,step]
	if stamp==last_stamp: return
	last_stamp=stamp
	if p.mode==p.Mode.LIVE and step==0: return
	var old=j.snapshot()
	if p.mode==p.Mode.LIVE:
		j.data.shift24=[p.job,step,int(Time.get_unix_time_from_system())]
	elif stored(j).size() and int(j.data.shift24[0])==p.job:
		j.data.erase("shift24")
	else: return
	if not j.commit(old): last_stamp=""

func monitor(p,t:int)->int:
	var gap=0
	for id in p.last_seen:
		if id!=p.me: gap=maxi(gap,t-p.last_seen[id])
	worst=maxi(worst,gap)
	if gap>(12000 if p.mode==p.Mode.LIVE else 30000): return -1
	if gap>2000:
		if not weak: drops+=1
		weak=true
		return 1
	if weak:
		weak=false
		recovered+=1
		return 2
	return 0

func export_summary(p,j,checkin,zone:int,arena:=[])->bool:
	var out=FileAccess.open("user://beta26.json",FileAccess.WRITE)
	if not out: return false
	var report={"schema":2,"arena":arena,"candidate":121,"players":p.count,"activity":p.job,"zone":zone,
		"round":p.round_id,"stage":p.beat,"interruptions":drops,"resumed":recovered,
		"longest_gap_ms":worst,"frames":checkin.frames,"p95_ms":checkin.percentile(95),
		"p99_ms":checkin.percentile(99),"slow":checkin.over72,"tracking_losses":checkin.losses,
		"save_error":j.failed,"recovered_save":j.restored_from!="","reserve_error":j.reserve_failed,
		"engine_bytes":OS.get_static_memory_usage()}
	out.store_string(JSON.stringify(report))
	out.flush()
	var ok=out.get_error()==OK
	out.close()
	return ok
