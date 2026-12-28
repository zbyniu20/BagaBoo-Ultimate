extends RefCounted

# A separate, portable timeline. The local journal remains the commit point.
# Only this allowlist crosses devices. No account, consent or network settings.
const Journal=preload("res://scripts/journal.gd")
const FIELDS:=[
	"signal120","last_train","signals52","cargo52","tool52","look52_0","look52_1","look52_2","look52_3","look52_4","look52_5",
	"schema","seed","marks","best","home","pet","equipped","badges","hat","xp","shelter",
	"routes31","style28","locker28","garage","story","last_trail","gloves","cycles","checkpoint",
	"kit","draft","training28","course_active28","no_tips28","guided_pad","brass","duty",
	"night_ritual","blocks","host_course29","gates29","old_mask22","old_phone22","design22",
	"wire_identity","wire_silent","wire_shell","wire_stride","wire_instinct","wire_attack","wire_weak"]
const PREFIXES:=["power135_","shift135","relay125_","baton111_","grid109_","outcome109_","visits","set28_","signal22_","wire_due","crest29_","dummy29_","course29_",
	"mask","mail23_","creature22_","pier","rep","supply","pace22_"]
const LIMIT:=8388608
var slots:=[]
var conflict:=[]
var owner:=""
var base:=""
var enabled:=false
var available:=false
var status:="local"
var seen:=-1
var next:=0
var choice:=""
var expected:=""
var pending:=[]
var path:=""
var confirm:=""
var busy:=false
var link_error:=false

static func portable(k:String)->bool:
	if k in FIELDS: return true
	for prefix in PREFIXES:
		if k.begins_with(prefix) and k.trim_prefix(prefix).is_valid_int(): return true
	return false

static func body(data:Dictionary)->String:
	var result:={}
	for k in data:
		if portable(k): result[k]=data[k]
	return JSON.stringify(result)

static func read(pathname:String)->String:
	if not FileAccess.file_exists(pathname): return ""
	var f=FileAccess.open(pathname,FileAccess.READ)
	if not f or f.get_length()>LIMIT: return ""
	return f.get_as_text()

static func put(pathname:String,raw:String)->bool:
	if raw.is_empty() or raw.to_utf8_buffer().size()>LIMIT: return false
	var tmp:=pathname+".part"
	var f=FileAccess.open(tmp,FileAccess.WRITE)
	if not f: return false
	f.store_string(raw)
	f.flush()
	var ok:=f.get_error()==OK
	f.close()
	if ok and read(tmp)==raw and DirAccess.rename_absolute(tmp,pathname)==OK: return true
	DirAccess.remove_absolute(tmp)
	return false

static func parse(raw:String):
	var p:=JSON.new()
	if raw.is_empty() or p.parse(raw)!=OK: return null
	return p.data

static func decode(raw:String)->Array:
	if raw.to_utf8_buffer().size()>LIMIT: return []
	var doc=parse(raw)
	if not doc is Dictionary or doc.get("v")!=1 or not doc.get("slots") is Array: return []
	if doc.slots.size() not in range(1,5): return []
	for s in doc.slots:
		if not s is Dictionary or s.size()!=3 or not s.get("body") is String: return []
		if typeof(s.get("at")) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(s.at) or s.at<0 or s.at>32503680000: return []
		if s.get("id")!=s.body.sha256_text() or s.body.to_utf8_buffer().size()>4194304: return []
		var state=Journal.decode(s.body)
		if state.is_empty() or body(state)!=s.body: return []
		if not state.get("cycles",{}) is Dictionary or not state.get("draft","") is String: return []
		for key in ["day","week","daily"]:
			if typeof(state.get("cycles",{}).get(key,0)) not in [TYPE_INT,TYPE_FLOAT]: return []
		for key in ["training28","brass","duty"]:
			if typeof(state.get(key,0)) not in [TYPE_INT,TYPE_FLOAT]: return []
	return doc.slots

static func pack(rows:Array)->String:
	return JSON.stringify({"v":1,"slots":rows})

static func combine(rows:Array)->Array:
	var result:=[]
	var ids:={}
	for row in rows:
		if ids.has(row.id): continue
		result.append(row)
		ids[row.id]=true
		if result.size()==4: break
	while result.size()>1 and pack(result).to_utf8_buffer().size()>LIMIT: result.pop_back()
	return result

func attach(j):
	path=j.path
	slots=decode(read(path+".timeline"))
	var link=parse(read(path+".link"))
	if FileAccess.file_exists(path+".link"):
		if not link is Dictionary or not fingerprint(link.get("owner")) or not fingerprint(link.get("base")) or not link.get("enabled") is bool or (link.owner=="" and link.base!=""):
			link_error=true
			status="blocked"
		else:
			owner=link.owner
			base=link.base
			enabled=link.enabled
	if j.fresh and not slots.is_empty():
		# Meta may have restored just the timeline, without credentials or opt-in.
		if replace(j,slots):
			status="restored"
			j.fresh=false
		else: status="disk"
	else: capture(j)

static func fingerprint(value)->bool:
	return value is String and (value=="" or (value.length()==64 and value.is_valid_hex_number(false)))

func link_to(tag:String,id:String,on:bool)->bool:
	if link_error or not put(path+".link",JSON.stringify({"owner":tag,"base":id,"enabled":on})):
		status="blocked"
		return false
	owner=tag
	base=id
	enabled=on
	return true

func capture(j)->bool:
	if j.path!=path or j.failed or j.damaged: return false
	if seen==j.revision: return true
	# Never publish in-memory edits from an uncommitted transaction.
	var saved=j.read_file(path)
	if saved.is_empty():
		status="disk"
		return false
	var raw:=body(saved)
	var id:=raw.sha256_text()
	if slots.is_empty() or slots[0].id!=id:
		var rows:=combine([{"id":id,"at":int(Time.get_unix_time_from_system()),"body":raw}]+slots)
		if not put(path+".timeline",pack(rows)):
			status="disk"
			return false
		slots=rows
		confirm=""
		if enabled:
			status="queued"
			next=Time.get_ticks_msec()+2500
	seen=j.revision
	return true

func replace(j,rows:Array)->bool:
	if j.path!=path or j.damaged or rows.is_empty(): return false
	var state:=Journal.decode(rows[0].body)
	if state.is_empty(): return false
	for k in j.data:
		if not portable(k): state[k]=j.data[k]
	var before=j.snapshot()
	j.data=state
	if not j.commit(before): return false
	slots=rows
	seen=-1
	if put(path+".timeline",pack(rows)): seen=j.revision
	else: status="disk"
	return true

func restore(j,id:String)->bool:
	if busy or not capture(j): return false
	for s in slots.slice(1):
		if s.id==id:
			if not replace(j,combine([s]+slots)): return false
			choice=""
			next=0
			return true
	return false

func abort(reason:="retry"):
	busy=false
	pending=[]
	choice=""
	expected=""
	next=Time.get_ticks_msec()+60000
	status=reason

func start(j,tag:String)->bool:
	if not enabled or not fingerprint(tag) or tag.is_empty() or (owner!="" and owner!=tag):
		abort("account")
		return false
	if not capture(j) or (owner=="" and not link_to(tag,base,true)):
		abort("disk")
		return false
	return true

# Read before every upload, including a confirmed conflict resolution.
# The transfer layer reports an explicit missing file separately from errors.
func received(j,raw:String,missing:=false)->String:
	if not capture(j):
		abort("disk")
		return "stop"
	var remote:=[] if missing else decode(raw)
	if not missing and remote.is_empty():
		abort("invalid")
		return "stop"
	var here=slots[0].id
	var there="" if missing else remote[0].id
	if not pending.is_empty():
		if there!=pending[0].id:
			abort()
			return "stop"
		if not link_to(owner,there,true):
			abort("disk")
			return "stop"
		conflict=[]
		abort("ok" if here==there else "queued")
		if here!=there: next=0
		return "stop"
	if there==here:
		if slots.size()==1 and remote.size()>1 and put(path+".timeline",pack(remote)):
			slots=remote
		conflict=[]
		abort("ok" if link_to(owner,here,true) else "disk")
		return "stop"
	if missing and (base!="" or choice!="" or not conflict.is_empty()):
		abort("invalid")
		return "stop"
	if not missing and (there!=base or choice!=""):
		if expected!=here+there or choice not in ["local","cloud"]:
			conflict=remote
			confirm=""
			abort("conflict")
			return "stop"
		if choice=="cloud":
			var merged:=combine([remote[0]]+slots+remote.slice(1))
			if merged.size()<2 or not replace(j,merged):
				abort("disk")
				return "stop"
			conflict=[]
			abort("restored" if link_to(owner,there,true) and seen>=0 else "disk")
			return "reload"
		# Retain the alternative on disk before overwriting the cloud.
		var merged:=combine([slots[0]]+remote+slots.slice(1))
		if merged.size()<2 or not put(path+".timeline",pack(merged)):
			abort("disk")
			return "stop"
		slots=merged
	pending=slots.duplicate()
	return "write"

func summary(s:Dictionary)->String:
	var d=Journal.decode(s.body)
	return "%s   ★ %d   %d XP"%[Time.get_datetime_string_from_unix_time(int(s.at),true).left(16),d.marks.size(),int(d.get("xp",0))+10*d.marks.size()]

func hint(a)->String:
	if busy: return a.line("Synchronizacja…","Syncing…")
	if link_error: return a.line("Sprawdź profil • dostęp zablokowany","Check profile • access blocked")
	if confirm!="": return a.line("A ponownie • potwierdź   B • anuluj","A again • confirm   B • cancel")
	match status:
		"invalid": return a.line("Brak lub błąd kopii • zapis wstrzymany","Missing or invalid cloud save • paused")
		"blocked","account": return a.line("Sprawdź profil • dostęp zablokowany","Check profile • access blocked")
		"disk": return a.line("Błąd zapisu lokalnego","Local save failed")
		"restored": return a.line("Przywrócono zapis","Save restored")
	if not conflict.is_empty(): return a.line("Konflikt • wybierz wersję","Conflict • choose a save")
	if not available: return a.line("Lokalnie • brak konfiguracji chmury","Local • cloud not configured")
	if not enabled: return a.line("Opcjonalnie • postęp na koncie Epic EOS","Optional • progress to Epic EOS")
	if status=="ok": return a.line("Zsynchronizowano","Up to date")
	return a.line("W kolejce • ponowienie w stacji","Pending • retry at station")

func options(a)->Dictionary:
	var actions:={}
	if busy: return {"wait":hint(a)}
	if available and not link_error:
		if enabled:
			if not conflict.is_empty() and not slots.is_empty():
				actions.local=a.line("Gogle","Device")+"   "+summary(slots[0])
				actions.cloud=a.line("Chmura","Cloud")+"   "+summary(conflict[0])
			actions.sync=a.line("Synchronizuj teraz","Sync now")
			actions.off=a.line("Wyłącz synchronizację","Turn sync off")
		else: actions.on=a.line("Włącz synchronizację EOS","Enable EOS sync")
	for i in range(1,slots.size()):
		actions[slots[i].id]=a.line("Przywróć","Restore")+" %d   "%i+summary(slots[i])
	actions.back=a.line("Wróć","Back")
	return actions

func select(a):
	if busy or a.zone!=-1 or a.room.active or a.room.guest: return
	if not capture(a.journal):
		status="disk"
		a.redraw()
		return
	var actions=options(a).keys()
	var action=actions[a.cursor%actions.size()]
	if action=="back":
		a.parent_menu()
		return
	if action!=confirm and action not in ["sync","off"]:
		confirm=action
		a.redraw()
		return
	confirm=""
	match action:
		"on","off":
			if link_to(owner,base,action=="on"):
				conflict=[]
				status="queued" if enabled else "local"
				next=0
		"sync":
			status="queued"
			next=0
		"local","cloud":
			choice=action
			expected=slots[0].id+conflict[0].id
			next=0
		_:
			if restore(a.journal,action):
				status="restored" if seen>=0 else "disk"
				a.reload30()
			else: status="disk"
	a.go("saves30")

func tick(j,hub:bool):
	# The journal already holds the latest durable progress. Keep the extra
	# serialization, history rotation and networking out of active VR levels.
	if not hub or j.revision==seen or j.path!=path or j.failed or j.damaged: return
	var t=Time.get_ticks_msec()
	if t<flush_at: return
	flush_at=t+1500
	capture(j)

var flush_at:=0
