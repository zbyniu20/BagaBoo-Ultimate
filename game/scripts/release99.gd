extends Node
const APP="com.zbyniu20.bagabooultimate.itch"
const CODE=200
var status="Channel offline|Kanał nieaktywny"
var link=""
var endpoint=""
var key=""
var req
var due=0.
func _ready():
	if endpoint.begins_with("https://") and key.begins_with("-----BEGIN PUBLIC KEY-----"):
		status="Check updates|Sprawdź aktualizacje"
		due=float(ProjectSettings.get_setting("release99/delay",12.))
		set_process(true)
func _process(dt):
	if endpoint=="" or key=="" or due<=0: set_process(false); return
	due-=dt
	if due<=0: check()
func check():
	if req or endpoint=="" or not endpoint.begins_with("https://") or not key.begins_with("-----BEGIN PUBLIC KEY-----"): return
	due=21600.
	set_process(true)
	status="Checking…|Sprawdzam…"
	req=HTTPRequest.new()
	add_child(req)
	req.body_size_limit=8192
	req.max_redirects=0
	req.timeout=8.
	req.request_completed.connect(finish)
	if req.request(endpoint)!=OK: finish(-1,0,[],PackedByteArray())
func finish(result,http,_headers,body):
	req.queue_free()
	req=null
	link=""
	status="No verified update|Brak potwierdzonej wersji"
	if result==HTTPRequest.RESULT_SUCCESS and http==200:
		accept(body.get_string_from_utf8())
func accept(raw):
	var payload=raw.split("\n")
	if payload.size()!=2 or payload[0].length()>4096: return false
	var pub=CryptoKey.new()
	if pub.load_from_string(key,true)!=OK: return false
	var digest=payload[0].sha256_buffer()
	if not Crypto.new().verify(HashingContext.HASH_SHA256,digest,Marshalls.base64_to_raw(payload[1]),pub): return false
	var row=JSON.parse_string(payload[0])
	if not row is Dictionary or row.get("app")!=APP or not row.get("code") is float or not row.get("page") is String: return false
	if row.code!=floor(row.code) or row.code<CODE or row.code>2100000000: return false
	var re=RegEx.new()
	re.compile("^https://[a-z0-9-]+[.]itch[.]io/[a-z0-9-]+$")
	if not re.search(row.page): return false
	link=row.page if row.code>CODE else ""
	status="Current|Aktualna" if link=="" else ("New • %d|Nowa • %d"%[row.code,row.code])
	return true
