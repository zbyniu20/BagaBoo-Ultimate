extends "res://scripts/director.gd"
# This scene is installed only in the distinct itch.io staging directory.
const Direct=preload("res://itch/room.gd")
const Profile=preload("res://itch/account.gd")
const LAYOUT=["abcdefghijklmnopqrstuvwxyz0123456789","ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789","!@#$%^&*()-_=+[]{};:',.<>/?~\u0060|\\\""]
var direct=Direct.new()
var speech=preload("res://itch/speech83.gd").new()
var updates99=preload("res://scripts/release99.gd").new()
var audio83=false
var profile=Profile.new()
var people=preload("res://scripts/crew.gd").new()
var view=preload("res://scripts/room.gd").new()
var login_name=""
var keep83=false
var auto83=true
var reveal_until=0
var consent_action=""
var edit82=""
var field82=""
var keyboard82=0
var host82=""
var menu82=[]
var reason82=""
var next82=0
var admitted82=false
func _ready():
	super._ready()
	audio83=ProjectSettings.get_setting("audio/driver/enable_input",false)
	add_child(updates99)
	add_child(speech)
	speech.direct=direct
	if audio83: direct.speech=speech
	add_child(profile)
	profile.changed.connect(account_changed)
	add_child(people)
	people.ink=island
	people.voice=speech
	direct.vacated101.connect(drop_seat101)
	view.quiet=true
func drop_seat101(id):
	# A departure and a rejoin may both arrive during one network poll.
	var n=waves.net
	for table in [n.peers,n.received,n.lag89]: table.erase(id)
	if people.actors.has(id): people.drop(id)

func direct_menu82(): return true
func account_changed():
	reason82=profile.status
	if panel=="network":
		cursor=0
		redraw()
func words82(pair):
	var p=pair.split("|")
	return p[1] if not english and p.size()==2 else p[0]
func add82(id,caption,items):
	menu82.append(id)
	items.append(words82(caption))
func network_choices()->Array:
	var items=[]
	menu82=[]
	if profile.req or profile.restoring:
		add82("logout","Cancel sign-in|Anuluj logowanie",items)
	elif not profile.nick:
		if profile.vault.has_session():
			add82("resume","Restore account|Przywróć konto",items)
			add82("logout","Forget account|Usuń zapamiętanie",items)
		add82("login","Sign in • BagaBoo|Zaloguj • BagaBoo",items)
		if profile.vault.available(): add82("remember","Sign in + remember 7d|Zaloguj i zapamiętaj 7 dni",items)
	else: add82("logout","Sign out|Wyloguj",items)
	if not direct.open and zone==-1:
		if audio83 and not speech.permitted(): add82("permission","Grant mic permission|Zezwól na mikrofon",items)
		if direct.retry: add82("retry","Reconnect|Połącz ponownie",items)
		add82("lan","Create Wi-Fi room|Utwórz pokój Wi-Fi",items)
		add82("join","Join Wi-Fi room|Dołącz przez Wi-Fi",items)
		if FileAccess.file_exists("res://addons/webrtc/webrtc.gdextension"):
			add82("net","Create internet room|Utwórz pokój online",items)
			add82("code","Join with code|Dołącz kodem",items)
	elif direct.open:
		if direct.recovering and audio83 and (speech.live or speech.pending):
			add82("mic","Mute microphone|Wyłącz mikrofon",items)
		if direct.ready and audio83:
			add82("space","Voice • 3D|Głos • 3D" if speech.spatial else "Voice • Party|Głos • Grupa",items)
			add82("listen","Voice off|Wyłącz głos" if speech.hear else "Hear players|Słuchaj graczy",items)
			add82("mic","Mute microphone|Wyłącz mikrofon" if speech.live or speech.pending else "Enable microphone|Włącz mikrofon",items)
			if speech.hear:
				for i in direct.members:
					if i!=direct.self_id:
						var title=direct.names.get(i,"#"+str(i))
						add82("silence"+str(i),words82("Unmute |Włącz " if speech.muted.has(i) else "Mute |Wycisz ")+title,items)
		if direct.ready and direct.members.size()>1:
			add82("move","Vote • Scary GTA|Głosuj • Scary GTA" if zone==-1 else "Vote • station|Głosuj • stacja",items)
		if direct.ready and direct.server and zone==-1:
			for i in direct.members:
				if i!=direct.self_id: add82("kick"+str(i),"Remove #"+str(i)+"|Usuń #"+str(i),items)
		add82("leave","Leave room|Opuść pokój",items)
	add82("back","Back|Wróć",items)
	return items
func menu_list()->Array:
	if panel=="type" and field82!="":
		var keys=[]
		if field82 in ["ip","wifi","online"]:
			for ch in "1234567890": keys.append(ch)
			keys.append("." if field82=="ip" else "×")
			keys.append("⌫")
			return keys+["×","×","×","OK"]
		for ch in LAYOUT[keyboard82]: keys.append(ch)
		if keyboard82==2 and field82=="secret":
			var visible=Time.get_ticks_msec()<reveal_until
			keys.append(words82("Hide|Ukryj" if visible else "Show|Pokaż"))
			keys.append("Nick")
		while keys.size()<36: keys.append("×")
		return keys+["⇧","␣","⌫","OK"]
	return super.menu_list()
func key_columns()->int:
	if panel=="type" and field82!="": return 4 if field82 in ["ip","wifi","online"] else 8
	return super.key_columns()
func erase82():
	reveal_until=0
	edit82=""
	field82=""
	login_name=""
	keyboard82=0
func go(menu:String,at:=0):
	if menu!="network": consent_action=""
	if menu!="type" and field82!="": erase82()
	super.go(menu,at)
func ask82(kind):
	reveal_until=0
	field82=kind
	edit82=""
	keyboard82=0
	reason82=""
	prompt="room"
	input=""
	go("type")
func accept82():
	var value=edit82
	match field82:
		"nick":
			if not Profile.valid_name(value):
				reason82="3–16 • A–Z  a–z  0–9  _  -"
				return
			login_name=value
			ask82("secret")
		"secret":
			if value.length()<8:
				reason82="8–100 characters|8–100 znaków"
				return
			var user=login_name
			erase82()
			profile.begin(user,value,keep83)
			value=""
			reason82=profile.status
			go("network")
		"ip":
			if not Direct.local_ip(value):
				reason82="Private IPv4 required|Wpisz lokalny IPv4"
				return
			host82=value
			ask82("wifi")
		"wifi","online":
			if not Direct.valid(value):
				reason82="8 digits|8 cyfr"
				return
			direct.launch(false,field82=="online",value,host82)
			go("network")
func type82(k):
	reason82=""
	match k:
		"OK": accept82()
		"⌫": edit82=edit82.left(-1)
		"⇧": keyboard82=(keyboard82+1)%3
		"Show","Pokaż": reveal_until=Time.get_ticks_msec()+4000
		"Hide","Ukryj": reveal_until=0
		"Nick":
			ask82("nick")
			edit82=login_name
		"×": pass
		_:
			var ch=" " if k=="␣" else k
			var cap={"nick":16,"secret":100,"ip":15,"wifi":8,"online":8}[field82]
			if edit82.length()<cap and ch.length()==1 and ch.unicode_at(0)>=32: edit82+=ch
	redraw()
func _unhandled_key_input(e:InputEvent):
	if field82!="" and panel=="type" and sim and e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE,KEY_TAB]: go("network")
		elif e.keycode in [KEY_ENTER,KEY_KP_ENTER]: type82("OK")
		elif e.keycode==KEY_BACKSPACE: type82("⌫")
		elif e.unicode>=32: type82(String.chr(e.unicode))
		return
	super._unhandled_key_input(e)
func allowed82():
	return not blocked and not room.access.suspended and room.access.category not in ["CHILD","EARLY_TEEN","LATE_TEEN","TEEN"] and (not xr or (xr_focused and not checkin.locked))
func select():
	if panel=="type" and field82!="":
		var keys=menu_list()
		type82(keys[posmod(cursor,keys.size())])
		return
	if panel!="network":
		super.select()
		return
	var items=network_choices()
	var action=menu82[posmod(cursor,items.size())]
	reason82=""
	if action=="back":
		parent_menu()
		return
	if action=="logout":
		profile.logout()
		redraw()
		return
	if action=="leave":
		leave82()
		cursor=0
		redraw()
		return
	if not allowed82():
		reason82="Unavailable|Niedostępne"
	elif not admitted82 and consent_action!=action:
		consent_action=action
		reason82="I am 18+ • confirm again|Mam 18+ • potwierdź ponownie"
		redraw()
		return
	else:
		admitted82=true
		consent_action=""
		match action:
			"resume":
				if not profile.restore(): reason82="Try again later|Spróbuj później"
			"login","remember":
				keep83=action=="remember"
				if Time.get_ticks_msec()<profile.cooldown: reason82="Try again later|Spróbuj później"
				else: ask82("nick"); return
			"space":
				speech.spatial=not speech.spatial
				for key in speech.voices.keys(): speech.drop(key)
			"listen": speech.listen(not speech.hear)
			"permission": OS.request_permission("RECORD_AUDIO")
			"mic":
				if not speech.permitted():
					speech.status="Allow mic before joining|Zezwól na mikrofon przed grą"
				else: speech.toggle()
			"lan","net": direct.launch(true,action=="net")
			"join": ask82("ip"); return
			"code": ask82("online"); return
			"retry":
				var r=direct.retry
				direct.launch(false,r.internet,r.code,r.ip,r.port)
			"move":
				if (zone==-1 and not journal.has("lock6")) or waves.v.active or waves.v.land or (zone==36 and not waves.v.safe(self)):
					reason82="Unlock the port and finish your activity|Odblokuj port i zakończ zadanie"
				else: direct.vote()
			_:
				if action.begins_with("silence") and not direct.blocked90.has(int(action.substr(7))): speech.mute(int(action.substr(7)))
				if action.begins_with("kick") and direct.server:
					var id=direct.seats.find_key(int(action.substr(4)))
					if id!=null and id!=1:
						direct.remove84(id)
	cursor=0
	redraw()
func redraw():
	if panel=="type" and field82!="":
		var header={"nick":"BagaBoo  /  Nick","secret":words82("BagaBoo  /  Password|BagaBoo  /  Hasło"),"ip":"Wi-Fi  /  IPv4","wifi":"Wi-Fi  /  PIN","online":"Internet  /  PIN"}[field82]
		var masked="●".repeat(mini(16,edit82.length()))+"  "+str(edit82.length()) if field82=="secret" else edit82+"_"
		if field82=="secret":
			header=login_name+"   /   "+words82("Password|Hasło")
			if reveal_until>Time.get_ticks_msec(): masked=edit82.right(26)+"_"
		var keys=menu_list()
		cursor=posmod(cursor,keys.size())
		hud.categories([],0)
		var hint82="A • select    B • cancel|A • wybór    B • anuluj"
		if field82=="secret": hint82="⇧ • symbols / show    B • cancel|⇧ • znaki / pokaż    B • anuluj"
		if field82=="nick": hint82="3–16    •    A–Z    0–9    _    -"
		hud.show_text([header,"","",masked,words82(reason82 if reason82!="" else hint82)],true,false,true)
		hud.show_keys(keys,cursor,key_columns())
		return
	if panel!="network":
		super.redraw()
		return
	var items=network_choices()
	cursor=posmod(cursor,items.size())
	var head="ITCH   /   166    •    "+(profile.nick if profile.nick else words82("Guest|Gość"))
	var extra=words82(reason82 if reason82 else direct.status)
	var detail=words82("Private rooms • adults only|Pokoje prywatne • tylko dorośli")
	if direct.open:
		detail=("PIN "+direct.code+"    " if direct.server and direct.ready else "")+str(direct.members.size())+" / 30"
		if direct.recovering: extra=words82(direct.status)
		elif direct.server and direct.rtc and direct.ready and not direct.rtc.ready: extra=words82("Restoring room code…|Przywracanie kodu…")
		elif speech.status: extra=words82(speech.status)
		elif speech.live: extra=words82("MIC ON • party voice|MIKROFON WŁ. • ekipa")
		elif speech.hear: extra=words82("Listening • microphone off|Słuchasz • mikrofon wył.")
		if direct.server and not direct.rtc: detail=direct.address+"    "+detail
	elif zone!=-1: detail=words82("Start at Station 59|Zacznij na Stacji 59")
	elif menu82[cursor]=="remember": extra=words82("Private headset only|Tylko na własnych goglach")
	elif menu82[cursor]=="login" and not extra: extra=words82("Existing web account • optional|Konto webowe • opcjonalne")
	if not extra:
		if menu82[cursor]=="permission": extra=words82("Mic stays off until you enable it|Mikrofon włączysz ręcznie")
		if menu82[cursor] in ["net","code"]: extra="PeerJS  •  STUN  •  P2P"
		if menu82[cursor]=="lan": extra=words82("Share your IPv4 and PIN privately|Podaj znajomym IPv4 i PIN prywatnie")
		if menu82[cursor]=="join": extra=words82("Same Wi-Fi • enter IPv4 and PIN|Ta sama sieć • wpisz IPv4 i PIN")
	hud.categories([],0)
	hud.show_text([head,"‹   "+items[cursor]+"   ›",detail,extra,"%d / %d     A   •   B"%[cursor+1,items.size()]],true)
func leave82(why=""):
	profile.cancel_ticket()
	if not why and is_inside_tree(): direct.retire84(get_tree())
	direct.close(why)
	waves.net.reset()
	if street and street.shared.live:
		street.shared.stop(self)
		street.night.paired=false
		street.life.blocks.refresh(self)
	for id in people.actors.keys(): people.drop(id)
	if waves.v.game: waves.v.leave(self)
func end_session():
	erase82()
	profile.suspend()
	auto83=true
	consent_action=""
	reason82=""
	leave82()
	admitted82=false
	if panel=="type" and prompt=="room": go("network")
	super.end_session()
func _exit_tree():
	direct.close()
func _physics_process(dt:float):
	if reveal_until>0 and Time.get_ticks_msec()>=reveal_until:
		reveal_until=0
		if field82=="secret": redraw()
	if auto83 and allowed82() and not room.access.pending and field82=="" and (sim or xr):
		auto83=false
		if profile.vault.has_session(): profile.restore()
	if direct.open: tick82(dt)
	super._physics_process(dt)
func tick82(dt):
	if not allowed82():
		leave82()
		return
	var now=Time.get_ticks_msec()
	direct.tick(now)
	if not direct.open:
		var why=direct.status
		leave82(why)
		notice(words82(why),words82(why))
		return
	if direct.destination!=-2:
		var dest=direct.destination
		direct.destination=-2
		if waves.v.active or waves.v.land or (dest==36 and not journal.has("lock6")) or (dest==-1 and (not city or not waves.v.safe(self))):
			leave82()
			return
		if street and street.shared.live: street.shared.stop(self)
		enter(dest)
		if dest==36:
			street.night.paired=true
			street.shared.bind(self,direct)
		else: go("network")
	if not direct.ready:
		if direct.recovering and profile.ticket: profile.cancel_ticket()
		if direct.recovering and zone==36: street.night.team_status=words82(direct.status)
		if panel=="network" and now>=next82:
			next82=now+350
			redraw()
		return
	if zone!=direct.zone or hunt:
		leave82()
		return
	direct.sync_name(profile)
	var n=waves.net
	if direct.migrations and n.host!=direct.coordinator and n.me==direct.self_id and n.zone==zone:
		# Keep neutral poses while the first new packets arrive. Never repeat a grab,
		# vote, arena board or a city action from the old coordinator.
		var poses=n.peers.duplicate()
		n.bind_session(direct,now)
		for id in poses:
			if not direct.allows(id,direct.generation): continue
			var q=poses[id]
			q.merge({"t":now,"trigger":false,"press":0,"ticket":0,"board":null,"vote":-1,"travel":-1,"ready":false,"impact":0.},true)
			n.peers[id]=q
		if waves.v.game and direct.server: waves.v.game.handover84(waves.v,n)
	else: n.bind_session(direct,now)
	if zone==36 and street.shared.live and street.shared.gen!=direct.generation:
		street.shared.handover84(direct,now)
	for id in n.received.keys():
		if not direct.members.has(id): n.received.erase(id)
	for row in direct.inbox:
		var b=row[1]
		if b[0]==180:
			if n.read(direct,row[0],b,now):
				direct.poses[row[0]]=row[2]
				if direct.server: direct.relay(row[0],b)
		elif zone==36: street.shared.read_frame(self,direct,row[0],b,now)
	direct.inbox.clear()
	direct.expire90(now)
	if direct.mail90:
		var message=direct.mail90.pop_front()
		var title="#%d   "%message[0]+words82(direct.NOTES90[message[1]])
		notice(title,title)
		waves.temp=title
		if waves.page=="person90": waves.fill(self)
	if direct.rider92 and (zone!=36 or not city or city.foot or not n.peers.has(direct.rider92) or city.pos.distance_to(n.peers[direct.rider92].pos)>6.):
		direct.send90(direct.rider92,9)
		direct.rider92=0
	direct.flush84()
	if not waves.v.land: n.local=waves.position(self)
	direct.head=(cam.global_position-waves.position(self)).limit_length(2.8)
	direct.yaw=cam.global_rotation.y
	n.send(self,direct,now)
	if zone==36:
		street.shared.advance(self,direct,dt,now)
		street.shared.broadcast(self,direct,now)
		street.night.team_status="ITCH   •   "+str(direct.members.size())+" / 30"
	actors82(dt)
	if speech.spatial:
		for key in speech.voices:
			var source=cam.global_position
			var peer=n.peers.get(key)
			if peer and n.same(waves.v,peer):
				source=peer.pos+direct.poses.get(key,[Vector3.UP*1.6])[0]
				if not waves.v.land and people.actors.has(key): source=people.actors[key].head.global_position
			speech.sources[key]=cam.to_local(source)
	if now>=next82 and panel=="network":
		next82=now+350
		redraw()
func actors82(dt):
	people.visible=not waves.v.land
	if not people.visible: return
	view.guest=direct.self_id
	view.team=[]
	var stamp89=Time.get_ticks_msec()
	for id in waves.net.peers:
		var q=waves.net.peers[id]
		if q.land: continue
		var p=waves.net.predicted89(id,stamp89)
		var left=q.hands[0]-q.pos
		var right=q.hands[1]-q.pos
		var pose82=direct.poses.get(id,[Vector3.UP*1.62,0.])
		var eye=pose82[0]
		var pose=[eye.x,eye.y,eye.z,left.x,left.y,left.z,right.x,right.y,right.z,pose82[1]]
		if zone==-1 and p.distance_squared_to(waves.position(self))<.8:
			var seat=posmod(id-view.guest,30)
			var ring=int((seat-1)/8)
			p=waves.position(self)+Vector3((2.+ring)*sin(seat*PI/4.),0,-(2.+ring)*cos(seat*PI/4.))
		view.team.append([id,zone,[p.x,p.y,p.z],pose,false,false,0,0,[],q.get("yaw",0.),0,q.get("look",0),q.vehicle,q.get("foot",false) or id==direct.driver92,0,-1,-1,-1,q.get("paint",0)])
	view.quiet=not speech.hear
	people.update(view,zone,rig.position,dt)
	for id in people.actors:
		var actor=people.actors[id]
		var nickname=direct.names.get(id,"")
		if nickname or actor.get("nickname",""):
			actor.tag.text=nickname if nickname else "#%d"%id
			actor.nickname=nickname
		var peer=waves.net.peers.get(id,{})
		# At the edge of town float relative equality can leave ~4 mm of
		# interpolation drift. Finish settling on the actual decoded point.
		if zone==36 and peer.get("foot",false) and peer.speed==0. and actor.root.position.distance_squared_to(peer.pos)<.0001 and waves.net.local.distance_squared_to(peer.pos)>=64.:
			actor.root.position=peer.pos
		people.flex80(actor,peer.get("curls",0),actor.root.global_position.distance_squared_to(cam.global_position) if peer else INF)
func riding_direct()->bool:
	return direct.driver92!=0

func passenger92(dt,brake):
	if not direct.driver92: return false
	var id=direct.driver92
	var q=waves.net.peers.get(id)
	var valid=not brake and direct.ready and city.foot and q and not q.get("foot",true)
	if valid:
		var now=Time.get_ticks_msec()
		valid=now-int(q.get("t",now))<=400 and q.get("pos") is Vector3 and q.get("yaw") is float
	if not valid or not city.follow_seat(q.pos,q.yaw,dt,.69,xr):
		direct.send90(id,9)
		direct.driver92=0
		city.speed=0.
		city.stride=Vector3.ZERO
		return false
	city.time+=dt
	city.flooded=city.remaining()<24
	return true
