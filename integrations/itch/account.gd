extends Node
# The official BagaBoo player service is the only recipient of credentials.
# Only an opted-in token is sealed by Android Keystore. Restore always asks the server.
const Proof=preload("res://itch/proof.gd")
const API="https://bagaboo-api.bagaboo-api.workers.dev"
const AUDIENCE="bagaboo-ultimate-self"
var vault=preload("res://itch/vault83.gd").new()
var remember=false
var restoring=false
var deadline=0
var nick=""
var status=""
var expires=0
var cooldown=0
var req:HTTPRequest
var pending=""
var epoch=0
var nonce=""
var session_token=""
var ticket:HTTPRequest
const ROOM_AUD="bagaboo-ultimate-room"
signal changed
static func valid_name(value):
	if not value is String or value.length()<3 or value.length()>16: return false
	for ch in value:
		if ch not in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-": return false
	return true
static func valid_token(token):
	if not token is String or token.is_empty() or token.length()>8192: return false
	for ch in token:
		if ch.unicode_at(0)<33 or ch.unicode_at(0)>126: return false
	return true
func restore():
	if nick or req or restoring or Time.get_ticks_msec()<cooldown or not vault.read(): return false
	restoring=true
	status="Restoring account…|Przywracanie konta…"
	changed.emit()
	return true
func resume_record(data):
	var now=Time.get_unix_time_from_system()
	if not data is Array or data.size()!=3 or not valid_name(data[0]) or not valid_token(data[1]) or not (data[2] is float or data[2] is int) or not is_finite(float(data[2])) or data[2]<=now or data[2]>now+604800:
		logout()
		status="Sign in again|Zaloguj ponownie"
		changed.emit()
		return false
	pending=data[0]
	session_token=data[1]
	deadline=int(data[2])
	nonce=Crypto.new().generate_random_bytes(16).hex_encode()
	return post("/vouch",{"aud":AUDIENCE,"nonce":nonce},session_token)
func begin(user,secret,keep=false):
	if req or restoring or Time.get_ticks_msec()<cooldown: return false
	if not valid_name(user) or secret.length()<8 or secret.length()>100:
		status="Check name and password|Sprawdź nick i hasło"
		return false
	logout()
	remember=keep and vault.available()
	pending="BoyIsGamer" if user.to_lower()=="boyisgamer" else user
	status="Signing in…|Logowanie…"
	return post("/login",{"nick":pending,"password":secret},"")
func post(path,data,token):
	req=HTTPRequest.new()
	add_child(req)
	req.max_redirects=0
	req.timeout=12.
	req.body_size_limit=65536
	req.accept_gzip=false
	req.request_completed.connect(finish.bind(epoch),CONNECT_ONE_SHOT)
	var headers=PackedStringArray(["Content-Type: application/json","Accept: application/json"])
	if token!="": headers.append("Authorization: Bearer "+token)
	var result=req.request(API+path,headers,HTTPClient.METHOD_POST,JSON.stringify(data))
	data.clear()
	if result!=OK:
		finish(-1,0,[],PackedByteArray(),epoch)
		return false
	return true
func finish(result,code,_headers,body,attempt):
	if attempt!=epoch or pending=="": return
	epoch+=1
	if req:
		req.queue_free()
		req=null
	status="Server unavailable|Serwer niedostępny"
	var now=Time.get_ticks_msec()
	if result==HTTPRequest.RESULT_SUCCESS and body.size()<=65536:
		var decoder=JSON.new()
		var value=decoder.data if decoder.parse(body.get_string_from_utf8())==OK else null
		if code==429 or (value is Dictionary and value.get("error")=="locked"):
			var seconds=value.get("retryAfterSec",60) if value is Dictionary else 60
			cooldown=now+1000*(clampi(int(seconds),1,86400) if seconds is float or seconds is int else 60)
			status="Try again later|Spróbuj później"
		elif code in [400,401,403] or (value is Dictionary and value.get("error")=="bad_credentials"):
			status="Check name and password|Sprawdź nick i hasło"
			cooldown=now+2000
		elif code>=200 and code<300 and value is Dictionary and value.get("ok",true)==true:
			status="Account not confirmed|Konto niepotwierdzone"
			if nonce=="":
				var token=value.get("token")
				var user=value.get("account",{})
				if user is Dictionary and user.has("nick") and (not valid_name(user.nick) or user.nick.to_lower()!=pending.to_lower()):
					token=null
				if valid_token(token):
					session_token=token
					nonce=Crypto.new().generate_random_bytes(16).hex_encode()
					status="Verifying account…|Potwierdzanie konta…"
					post("/vouch",{"aud":AUDIENCE,"nonce":nonce},token)
					return
			else:
				var record=Proof.claims(value.get("proof"))
				var username=Proof.identity(record,AUDIENCE,nonce,Time.get_unix_time_from_system())
				if valid_name(username) and username.to_lower()==pending.to_lower():
					nick=username
					if not restoring: deadline=int(Time.get_unix_time_from_system())+(604800 if remember else 3600)
					expires=now+maxi(1,deadline-int(Time.get_unix_time_from_system()))*1000
					if remember and not restoring: vault.store(nick,session_token,deadline)
					status="Signed in|Zalogowano"
	pending=""
	nonce=""
	if not nick:
		session_token=""
		if restoring and code in [400,401,403]: vault.erase()
	restoring=false
	remember=false
	changed.emit()
func logout():
	suspend()
	vault.erase()
func suspend():
	vault.cancel()
	restoring=false
	remember=false
	deadline=0
	cancel_ticket()
	session_token=""
	epoch+=1
	pending=""
	nonce=""
	nick=""
	expires=0
	status=""
	if req:
		req.cancel_request()
		req.queue_free()
		req=null
func _process(_dt):
	if vault.op:
		var result=vault.poll(Time.get_ticks_msec())
		if result!=null:
			if result[0]=="open" and restoring:
				if result[1]: resume_record(result[2])
				else:
					suspend()
					status="Unlock or sign in again|Odblokuj lub zaloguj ponownie"
					changed.emit()
			elif result[0]=="seal" and not result[1]:
				status="Signed in • not saved|Zalogowano bez zapisu"
				changed.emit()
	if expires and Time.get_ticks_msec()>=expires:
		logout()
		status="Session expired|Sesja wygasła"
		changed.emit()
func _exit_tree(): suspend()
func cancel_ticket():
	if ticket:
		ticket.cancel_request()
		ticket.queue_free()
		ticket=null
func prove_in_room(room,n):
	if not nick or not session_token or ticket or n.length()!=32 or not n.is_valid_hex_number(): return
	ticket=HTTPRequest.new()
	add_child(ticket)
	ticket.max_redirects=0
	ticket.timeout=10.
	ticket.body_size_limit=65536
	ticket.accept_gzip=false
	ticket.request_completed.connect(ticket_done.bind(room,n,ticket),CONNECT_ONE_SHOT)
	var h=PackedStringArray(["Content-Type: application/json","Authorization: Bearer "+session_token])
	if ticket.request(API+"/vouch",h,HTTPClient.METHOD_POST,JSON.stringify({"aud":ROOM_AUD,"nonce":n}))!=OK: cancel_ticket()
func ticket_done(result,code,_headers,body,room,n,request):
	if ticket!=request: return
	ticket.queue_free()
	ticket=null
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200 or not nick or not room.ready or room.challenge!=n: return
	var j=JSON.new()
	if j.parse(body.get_string_from_utf8())!=OK or not j.data is Dictionary: return
	var proof=j.data.get("proof")
	if Proof.identity(Proof.claims(proof),ROOM_AUD,n,Time.get_unix_time_from_system())==nick:
		room.send_ticket(proof)
