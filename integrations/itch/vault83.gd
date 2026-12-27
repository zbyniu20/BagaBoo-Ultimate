extends RefCounted
# Optional Android-only persistence. Only encrypted blobs are ever written.
const FILE="user://itch83.session"
var bridge
var op=""
var until=0
var next=0
func _init():
	if OS.has_feature("android") and Engine.has_singleton("JavaClassWrapper"):
		bridge=Engine.get_singleton("JavaClassWrapper").wrap("game.bagaboo.itch.SessionVault")
func available(): return bridge!=null
func has_session(): return available() and FileAccess.file_exists(FILE)
func submit(mode,value):
	if not available(): return false
	op=mode
	until=Time.get_ticks_msec()+10000
	next=0
	bridge.submit(mode,value)
	return true
func store(user,token,expires):
	return submit("seal",JSON.stringify([user,token,expires]))
func read():
	if not has_session(): return false
	var f=FileAccess.open(FILE,FileAccess.READ)
	if not f or f.get_length()<30 or f.get_length()>16384:
		erase()
		return false
	return submit("open",f.get_as_text())
func poll(now):
	if not op or now<next: return null
	next=now+50
	var result=bridge.poll()
	if result=="" and now<until: return null
	var mode=op
	op=""
	if not result is String or not result.begins_with("+"):
		cancel()
		return [mode,false,null]
	var data=result.substr(1)
	if mode=="seal":
		var path=FILE+".tmp"
		var f=FileAccess.open(path,FileAccess.WRITE)
		if not f: return [mode,false,null]
		f.store_string(data)
		f.flush()
		var ok=f.get_error()==OK
		f.close()
		return [mode,ok and DirAccess.rename_absolute(path,FILE)==OK,null]
	var parsed=JSON.new()
	if parsed.parse(data)!=OK: return [mode,false,null]
	return [mode,true,parsed.data]
func erase():
	cancel()
	for path in [FILE,FILE+".tmp"]:
		if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	if available(): bridge.submit("forget","")
func cancel():
	if available(): bridge.cancel()
	op=""
