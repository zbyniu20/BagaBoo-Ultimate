extends RefCounted

# Guest achievements only. No account IDs or device identifiers.
var path: String
var data := {}
var failed := false

func _init(filename := "user://station59.json"):
	path = filename
	for suffix in ["", ".bak", ".new"]:
		var state := read_file(path+suffix)
		if not state.is_empty():
			data = state
			return
	data = {"schema":1,"seed":randi_range(1,2147483646),"marks":{},"best":{},"home":0,"pet":0}
	save()

func read_file(filename: String) -> Dictionary:
	if not FileAccess.file_exists(filename): return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(filename))!=OK: return {}
	var parsed = parser.data
	if not parsed is Dictionary or parsed.get("schema") != 1: return {}
	if not parsed.get("marks") is Dictionary or not parsed.get("best") is Dictionary: return {}
	for key in ["seed","home","pet"]:
		if typeof(parsed.get(key)) not in [TYPE_INT, TYPE_FLOAT]: return {}
		parsed[key] = int(parsed[key])
	if parsed.seed < 1 or parsed.home not in range(6) or parsed.pet not in range(4): return {}
	if typeof(parsed.get("equipped",0)) not in [TYPE_INT,TYPE_FLOAT]: return {}
	for value in parsed.best.values():
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(value) or value<0: return {}
	return parsed

func save() -> bool:
	failed = true
	var tmp := path+".new"
	var f := FileAccess.open(tmp,FileAccess.WRITE)
	if not f: return false
	f.store_string(JSON.stringify(data))
	f.close()
	if read_file(tmp).is_empty(): return false
	if not read_file(path).is_empty() and DirAccess.rename_absolute(path,path+".bak") != OK: return false
	failed = DirAccess.rename_absolute(tmp,path) != OK
	return not failed

func has(id: String) -> bool:
	return data.marks.get(id,false) == true

func mark(id: String) -> bool:
	if has(id): return false
	data.marks[id] = true
	save()
	return true

func finish(id: String, seconds: float, clean: bool, found: bool) -> void:
	var ms := maxi(1,roundi(seconds*1000))
	data.marks[id] = true
	if clean: data.marks[id+"/clean"] = true
	if found: data.marks[id+"/find"] = true
	data.best[id] = mini(ms,int(data.best.get(id,ms)))
	save()

func stars() -> int:
	return data.marks.size()

func best(id: String) -> String:
	return "%.2f s" % (float(data.best[id])*.001) if data.best.has(id) else "—"
