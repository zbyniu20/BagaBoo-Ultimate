extends RefCounted

# Guest achievements only. No account IDs or device identifiers.
var fresh:=false
var revision:=0
var path: String
var data := {}
var failed := false
var damaged := false
var restored_from := ""
var reserve_failed := false
const GENERATIONS = ["", ".new", ".bak", ".reserve", ".reserve.tmp"]

# A second known-good generation, replaced only after validation.
func reserve(source:String):
	var next=path+".reserve.tmp"
	reserve_failed=true
	if DirAccess.copy_absolute(source,next)!=OK: return
	if not read_file(next).is_empty() and DirAccess.rename_absolute(next,path+".reserve")==OK:
		reserve_failed=false
	elif FileAccess.file_exists(next): DirAccess.remove_absolute(next)

# Snapshot both sides before changing the wallet. Never store a live object
# in a save or carry a pending transaction into a different profile.
func snapshot(city=null)->Array:
	return [data.duplicate(true),city.config() if city else [],path]

func commit(before:Array,city=null)->bool:
	if path!=before[2]: return false
	if city: data.garage=city.config()
	if save(): return true
	data=before[0]
	if city: city.restore(before[1])
	return false

func _init(filename := "user://station59.json"):
	path = filename
	# A fully written .new is newer than .bak if the rename was interrupted.
	for suffix in GENERATIONS:
		if FileAccess.file_exists(path+suffix): damaged=true
		var state := read_file(path+suffix)
		if not state.is_empty():
			damaged=false
			data = state
			restored_from=suffix
			if suffix==".new":
				failed=DirAccess.rename_absolute(path+".new",path)!=OK
			return
	# Do not overwrite the only copy when none of the candidates parse.
	fresh=not damaged
	data = {"schema":1,"seed":randi_range(1,2147483646),"marks":{},"best":{},"home":0,"pet":0}
	save()

func read_file(filename: String) -> Dictionary:
	if not FileAccess.file_exists(filename): return {}
	var f=FileAccess.open(filename,FileAccess.READ)
	if not f or f.get_length()>4194304: return {}
	var raw=f.get_as_text()
	f.close()
	return decode(raw)

static func decode(raw:String)->Dictionary:
	var parser:=JSON.new()
	if parser.parse(raw)!=OK: return {}
	var parsed = parser.data
	if not parsed is Dictionary or parsed.get("schema") != 1: return {}
	if not parsed.get("marks") is Dictionary or not parsed.get("best") is Dictionary: return {}
	for key in ["seed","home","pet"]:
		if typeof(parsed.get(key)) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(parsed[key]) or parsed[key]!=floor(parsed[key]): return {}
		parsed[key] = int(parsed[key])
	if parsed.seed < 1 or parsed.home not in range(6) or parsed.pet not in range(4): return {}
	for key in ["equipped","badges","hat","xp","shelter"]:
		if typeof(parsed.get(key,0)) not in [TYPE_INT,TYPE_FLOAT] or parsed.get(key,0)<0 or parsed.get(key,0)>1000000000: return {}
	if typeof(parsed.get("style28",0)) not in [TYPE_INT,TYPE_FLOAT] or parsed.get("style28",0)<0 or parsed.get("style28",0)>=preload("res://scripts/atelier.gd").LIMIT: parsed.erase("style28")
	if not parsed.get("locker28",{}) is Dictionary: parsed.erase("locker28")
	var garage=parsed.get("garage",[])
	if not garage is Array: return {}
	# Keep legacy slots that predate the six-field garage. The current
	# wallet reads all six fields, so damaged values must trigger recovery.
	if garage.size()==6:
		for i in 6:
			var value=garage[i]
			if typeof(value) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(value) or value<0 or value>(1073741823 if i==0 else 100000000): return {}
	if typeof(parsed.get("story",0)) not in [TYPE_FLOAT,TYPE_INT]: parsed.erase("story")
	for k in parsed:
		if k=="shift135" or k.begins_with("power135_"):
			if typeof(parsed[k]) not in [TYPE_INT,TYPE_FLOAT] or parsed[k]!=floor(parsed[k]) or parsed[k]<0 or parsed[k]>(239 if k=="shift135" else 600): return {}
		if k.begins_with("relay125_") and (typeof(parsed[k]) not in [TYPE_INT,TYPE_FLOAT] or parsed[k]!=floor(parsed[k]) or parsed[k]<1 or parsed[k]>5): return {}
		if k=="signal120" and (typeof(parsed[k]) not in [TYPE_INT,TYPE_FLOAT] or parsed[k]!=floor(parsed[k]) or parsed[k]<0 or parsed[k]>=72): return {}
		if k.begins_with("baton111_") and (typeof(parsed[k]) not in [TYPE_FLOAT,TYPE_INT] or (parsed[k]!=1 and parsed[k]!=2)): return {}
		if k in ["last_train","grid109_0","grid109_1","grid109_2","outcome109_0","outcome109_1","outcome109_2"]:
			if typeof(parsed[k]) not in [TYPE_INT,TYPE_FLOAT] or parsed[k]!=floor(parsed[k]): return {}
			var low=3 if k.begins_with("outcome") else 0
			if parsed[k]<low or parsed[k]>(2 if k=="last_train" else 6): return {}
		if k in ["last_trail","gloves"] or k.begins_with("visits"):
			if typeof(parsed[k]) not in [TYPE_INT,TYPE_FLOAT] or parsed[k]<0 or parsed[k]>1000000000: return {}
	for k in parsed.marks:
		if not parsed.marks[k] is bool: return {}
	for value in parsed.best.values():
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(value) or value<0: return {}
	return parsed

func save() -> bool:
	failed = true
	if damaged: return false
	var tmp := path+".new"
	# A failed promotion can leave .new as the only surviving copy.
	# Never truncate that file until it is safely promoted.
	if restored_from==".new" and read_file(path).is_empty() and not read_file(tmp).is_empty():
		if DirAccess.rename_absolute(tmp,path)!=OK: return false
	var f := FileAccess.open(tmp,FileAccess.WRITE)
	if not f: return false
	f.store_string(JSON.stringify(data))
	f.flush()
	var written:=f.get_error()==OK
	f.close()
	if not written or read_file(tmp).is_empty():
		DirAccess.remove_absolute(tmp)
		return false
	var moved:=not read_file(path).is_empty()
	if moved and not read_file(path+".bak").is_empty():
		reserve(path+".bak")
	if moved and DirAccess.rename_absolute(path,path+".bak") != OK:
		DirAccess.remove_absolute(tmp)
		return false
	failed = DirAccess.rename_absolute(tmp,path) != OK
	if failed:
		DirAccess.remove_absolute(tmp)
		if moved: DirAccess.rename_absolute(path+".bak",path)
	if not failed: revision+=1
	return not failed

func flags52()->Dictionary:
	if not data.get("signals52") is Dictionary: data.signals52={}
	return data.signals52

func has52(id:String)->bool: return flags52().get(id,false)==true

func mark52(id:String)->bool:
	if has52(id): return false
	var before=snapshot()
	flags52()[id]=true
	return commit(before)

func total52(prefix:String)->int:
	var count=0
	for key in flags52():
		if key is String and key.begins_with(prefix) and has52(key): count+=1
	return count

func has(id: String) -> bool:
	return data.marks.get(id,false) == true

func mark(id: String) -> bool:
	if has(id): return false
	data.marks[id] = true
	if save(): return true
	data.marks.erase(id)
	return false

func complete(category:int,id:String,seconds:float,clean:bool,found:bool,ranked:=true)->Array:
	var before:=xp()
	var count:=stars()
	var record:bool=ranked and (not data.best.has(id) or roundi(seconds*1000)<int(data.best[id]))
	award(category,id,-1,false)
	finish(id,seconds,clean,found,ranked)
	return [xp()-before,stars()-count,record]

func finish(id: String, seconds: float, clean: bool, found: bool, ranked:=true) -> void:
	var ms := maxi(1,roundi(seconds*1000))
	data.marks[id] = true
	if clean and ranked: data.marks[id+"/clean"] = true
	if found: data.marks[id+"/find"] = true
	if ranked: data.best[id] = mini(ms,int(data.best.get(id,ms)))
	save()

func stars() -> int:
	return data.marks.size()

func best(id: String) -> String:
	return "%.2f s" % (float(data.best[id])*.001) if data.best.has(id) else "—"

# Local progression. UTC days, weeks starting Monday. Never use local XP as currency on the server.
func rotate(day:=-1):
	if day<0: day=floori(Time.get_unix_time_from_system()/86400.)
	var week:=floori((day+3)/7.)
	if not data.get("cycles") is Dictionary: data.cycles={}
	if data.cycles.get("day",-1)!=day:
		data.cycles.day=day
		data.cycles.daily=0
	if data.cycles.get("week",-1)!=week:
		data.cycles.week=week
		data.cycles.played=[]
	if not data.cycles.get("played") is Array: data.cycles.played=[]
	if typeof(data.cycles.get("daily")) not in [TYPE_INT,TYPE_FLOAT]: data.cycles.daily=0

func daily()->int:
	return (int(data.cycles.day)+int(data.seed))%3

func award(category:int, key:String, day:=-1, persist:=true):
	rotate(day)
	var bonus:=0
	var fresh:bool=not key in data.cycles.played
	if category==daily() and data.cycles.daily<3:
		data.cycles.daily+=1
		if data.cycles.daily==3:
			bonus+=100
			data.badges=int(data.get("badges",0))+1
	if fresh and data.cycles.played.size()<7:
		data.cycles.played.append(key)
		if data.cycles.played.size()==7:
			bonus+=280
			data.badges=int(data.get("badges",0))+3
	data.xp=int(data.get("xp",0))+[35,20,45][category]+bonus
	if persist: save()

func xp()->int:
	return int(data.get("xp",0))+stars()*10

func rank()->int:
	return 1+xp()/120

func progress()->int:
	return stars()+int(data.get("badges",0))*2+rank()-1

func total(prefix:String)->int:
	var n:=0
	for key in data.marks:
		if has(key) and key.begins_with(prefix) and "/" not in key: n+=1
	return n

# Only fixed, offline objectives count. Repeated wins, custom cards, XP and
# temporary events never change the denominator or unlock a false 100%.
const GOALS:=[["level",0,36,1],["boss",4,30,5],["arcade",0,16,1],["motion",0,5,1],
	["light",1,36,1],["trace",1,36,1],["lens",1,36,1],["vault",1,36,1],["bridge",1,36,1]]

func collection()->Array:
	var earned:=0
	var all:=0
	var counts:=[]
	for row in GOALS:
		var n:=0
		for i in range(row[1],row[2],row[3]):
			all+=1
			if has(row[0]+str(i)): n+=1
		counts.append(n)
		earned+=n
	return [earned,all,counts]

func ending()->int:
	if not has("level29"): return 0
	if total("level")==36 and total("vault")>=6 and has("heist"): return 3
	if total("trace")>=3 or total("lens")>=3: return 2
	return 1
