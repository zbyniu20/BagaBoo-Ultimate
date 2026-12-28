extends RefCounted
signal vacated101(seat)
# Direct, private, host-led rooms. No Steam, Meta, EOS or web-account tickets on this wire.
const RTC=preload("res://itch/signal82.gd")
const VERSION=100
# Four missed pulses and no valid inbound traffic. A long local pause
# must not be mistaken for a host crash before polling the queued packets.
const SILENCE84=4400
const PULSE84=1000
const PORT=28482
const HELLO=11
const ROSTER=12
const DATA=13
const DENY=14
const HEART=15
const VOTE=16
const MOVE=17
const MAX=30
const CHALLENGE=18
const TICKET=19
const LABEL=20
const Account=preload("res://itch/account.gd")
const Verify=preload("res://itch/proof.gd")
var challenges={}
var challenge=""
var published=""
var names={}
var limits={}
var reissues={}
var coordinator=1
var self_id=0
var members={}
var head=Vector3.UP*1.6
var yaw=0.
var poses={}
var next_slot=2
var hidden={}
var zone=-1
var generation=0
var seats={}
var pending={}
var voted={}
var status=""
var code=""
var address=""
var net:MultiplayerPeer
var rtc
var speech
var conflicts=0
var ready=false
var open=false
var server=false
var pulse=0
var deadline=0
var last={}
var inbox=[]
var vote_until=0
var destination=-2
var retry={}
var counts={}
var count_at=0
func allows(i,g):
	return ready and g==generation and members.has(i) and not hidden.has(i)
static func random_code():
	return "%08d"%(Crypto.new().generate_random_bytes(4).decode_u32(0)%100000000)
static func valid(c):
	return c.length()==8 and c.is_valid_int() and c.find("-")==-1 and c.find("+")==-1
static func local_ip(ip):
	if not ip.is_valid_ip_address() or ip.count(".")!=3: return false
	var x=ip.split(".")
	return int(x[0])==10 or (int(x[0])==192 and int(x[1])==168) or (int(x[0])==172 and int(x[1]) in range(16,32)) or ip=="127.0.0.1"
static func my_address():
	for ip in IP.get_local_addresses():
		if local_ip(ip) and ip!="127.0.0.1": return ip
	return "127.0.0.1"
func launch(host,internet,room_code="",ip="",port=PORT,resume=false):
	close()
	conflicts=0
	port84=port
	server=host
	code=random_code() if host and not resume else room_code
	if not valid(code) or (not internet and not host and not local_ip(ip)):
		close("Check address or code|Sprawdź adres lub kod")
		return false
	address=my_address() if host else ip
	if internet:
		rtc=RTC.new()
		net=rtc.start(host,code)
		if not net:
			close("WebRTC unavailable|WebRTC niedostępne")
			return false
	else:
		net=ENetMultiplayerPeer.new()
		var result=net.create_server(port,MAX-1) if host else net.create_client(ip,port)
		if result!=OK:
			close("Wi-Fi unavailable|Brak sieci Wi-Fi")
			return false
	net.peer_connected.connect(connected)
	net.peer_disconnected.connect(departed)
	open=true
	var t=Time.get_ticks_msec()
	deadline=t+(23000 if internet else 8500)
	status="Connecting…|Łączenie…"
	if host:
		seats[1]=1
		self_id=1
		generation=1+int(Crypto.new().generate_random_bytes(4).decode_u32(0)%2000000000)
		members[1]=true
		ready=not internet
		if ready: status="Room open|Pokój otwarty"
	else: retry={"internet":internet,"code":code,"ip":ip,"port":port}
	return true
func close(reason=""):
	for table in [incoming90,outgoing90,blocked90,friends90,sent90,mail90]: table.clear()
	driver92=0
	rider92=0
	if speech: speech.reset()
	open=false
	ready=false
	detach()
	coordinator=1
	successor=0
	backups.clear()
	quorum89=0
	retry89=0
	fallback=""
	next_ip=""
	passes.clear()
	returning.clear()
	bundles.clear()
	recovering=false
	until84=0
	migrations=0
	trusted84=false
	leaving84=false
	roster_due=0
	vacancies101.clear()
	self_id=0
	zone=-1
	destination=-2
	generation=0
	code=""
	address=""
	last.clear()
	challenges.clear()
	limits.clear()
	reissues.clear()
	challenge=""
	published=""
	names.clear()
	counts.clear()
	pending.clear()
	excluded84.clear()
	voted.clear()
	members.clear()
	poses.clear()
	next_slot=2
	seats.clear()
	inbox.clear()
	hidden.clear()
	pulse=0
	vote_until=0
	if reason=="": retry.clear()
	status=reason
func send_wire(id,bytes,reliable=true):
	if not open or net.get_connection_status()!=MultiplayerPeer.CONNECTION_CONNECTED: return false
	if rtc and not rtc.writable(id,reliable):
		skipped84+=1
		return false
	sent84+=1
	net.set_target_peer(id)
	net.transfer_mode=MultiplayerPeer.TRANSFER_MODE_RELIABLE if reliable else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE
	return net.put_packet(bytes)==OK
func connected(id):
	if server:
		pending[id]=Time.get_ticks_msec()+6000
	elif id==1:
		if recovering:
			var r=PackedByteArray([RETURN84,VERSION,self_id])
			r.resize(7)
			r.encode_u32(3,generation)
			r.append_array(returning[self_id].slice(0,16))
			send_wire(1,r)
			return
		var b=PackedByteArray([HELLO,VERSION])
		b.append_array(code.to_ascii_buffer())
		send_wire(1,b)
func remove84(id):
	if not server or not ready or id==1 or not seats.has(id): return
	send_wire(id,PackedByteArray([DENY,VERSION]))
	departed(id)
	# Give the reliable removal a chance to arrive before closing the channel.
	pending[id]=Time.get_ticks_msec()+500
	excluded84[id]=true
var excluded84={}
func forget_seat101(place):
	# Remove queued arrivals as well as the visible avatar. A vacated seat can
	# be assigned again without a new room generation.
	vacated101.emit(place)
	if speech: speech.departed(place)
	clear90(place)
	for table in [names,poses,counts]: table.erase(place)
	for queue in [inbox,mail90]:
		for i in range(queue.size()-1,-1,-1):
			if queue[i][0]==place: queue.remove_at(i)

func departed(id):
	excluded84.erase(id)
	if server:
		pending.erase(id)
		last.erase(id)
		if not seats.has(id): return
		var place=seats[id]
		forget_seat101(place)
		members.erase(place)
		challenges.erase(place)
		limits.erase(place)
		reissues.erase(place)
		voted.erase(place)
		seats.erase(id)
		passes.erase(place)
		bundles.erase(id)
		purge_bundles101(place)
		vacancies101[place]=true
		if not roster_due: roster_due=Time.get_ticks_msec()+120
	elif id==1: deadline=1
var roster_due=0
var vacancies101={}
func broadcast():
	roster_due=0
	vacancies101.clear()
	if not ready: return
	nominate()
	var bits=0
	for i in members: bits|=1<<(i-1)
	for id in seats:
		if id==1: continue
		var b=PackedByteArray([ROSTER,VERSION,seats[id],zone+1])
		b.resize(12)
		b.encode_u32(4,generation)
		b.encode_u32(8,bits)
		plan(b,seats[id])
		send_wire(id,b)
	reserve89(bits)
func accept_peer(id,b,t):
	if not pending.has(id) or pending[id]<t: return
	if recovering or b.size()!=10 or b[1]!=VERSION or b.slice(2).get_string_from_ascii()!=code or members.size()+returning.size()>=MAX or zone!=-1:
		send_wire(id,PackedByteArray([DENY,VERSION]))
		pending[id]=t-1
		return
	pending.erase(id)
	var slot=next_slot
	while members.has(slot) or returning.has(slot): slot=1+slot%MAX
	next_slot=1+slot%MAX
	# A fast rejoin may reuse a seat before the deferred roster was sent.
	# Send the removal first, on the same ordered channel as the new roster.
	if vacancies101.has(slot): broadcast()
	seats[id]=slot
	members[slot]=true
	last[id]=t
	broadcast()
	issue(id)
	for i in names: send_wire(id,label_frame(i))
func apply_roster(b,t):
	if b.size()<40 or b[1]!=VERSION or b[2]<1 or b[2]>MAX or b[3]!=zone+1: return
	var gen=b.decode_u32(4)
	var bits=b.decode_u32(8)
	if not gen or bits>=(1<<MAX) or not bits&(1<<(b[2]-1)): return
	if (ready or recovering) and (self_id!=b[2] or gen!=generation): return
	if not read_plan(b,bits): return
	backups.clear()
	quorum89=1+int((bits_count89(bits)-1)/2)
	recovering=false
	returning.clear()
	self_id=b[2]
	generation=gen
	for i in members:
		if not bits&(1<<(i-1)): forget_seat101(i)
	members.clear()
	for i in MAX:
		if bits&(1<<i): members[i+1]=true
	for i in names.keys():
		if not members.has(i): names.erase(i)
	ready=true
	deadline=t+SILENCE84
	status="Connected|Połączono"
func vote():
	if not ready or members.size()<2: return
	vote_until=Time.get_ticks_msec()+15000
	if server: voted[self_id]=vote_until
	else: send_wire(1,PackedByteArray([VOTE,zone+1]))
	status="Wait for the crew|Czekaj na ekipę"
func change(t):
	if not server or not vote_until or members.size()<2: return
	for i in members:
		if voted.get(i,0)<=t+500: return
	var b=PackedByteArray([MOVE,zone+1])
	b.resize(6)
	b.encode_u32(2,generation)
	for id in seats:
		if id!=1: send_wire(id,b)
	move()
func move():
	zone=36 if zone==-1 else -1
	generation+=1
	destination=zone
	voted.clear()
	vote_until=0
	inbox.clear()
	status="Connected|Połączono"
func envelope(source,raw,pose):
	var frame=PackedByteArray([DATA,source,zone+1])
	frame.resize(11)
	for j in 3: frame.encode_s16(3+2*j,roundi(clampf(pose[0][j],-3.,3.)*100.))
	frame.encode_s16(9,roundi(wrapf(pose[1],-PI,PI)*10000.))
	frame.append_array(raw)
	return frame
func transmit(id,raw):
	if not ready or not allows(id,generation) or self_id==id: return
	if not server and id!=coordinator: return
	var frame=envelope(self_id,raw,[head,yaw])
	send_wire(seats.find_key(id) if server else 1,frame,false)
func relay(source,raw):
	if not server or not members.has(source) or raw[0]!=180: return
	var frame=envelope(source,raw,poses.get(source,[Vector3.UP*1.6,0.]))
	for id in seats:
		if id!=1 and seats[id]!=source: queue84(id,frame)
func handle(id,b,t):
	if b.is_empty() or excluded84.has(id) or (not server and id!=1): return
	if leaving84: return
	if b[0]==LEAVING84 and b.size()==5 and ready and b.decode_u32(1)==generation:
		if server:
			if seats.has(id): departed(id)
		else:
			leaving84=true
			deadline=1
		return
	if b[0]==BUNDLE84:
		unpack84(b,t)
		return
	if b[0] in [21,22]:
		if speech and ready and (not server or seats.has(id)):
			speech.handle(seats[id] if server else 1,b,t)
		return
	if recovering and not server:
		if b[0]==CONFIRM84 and b.size()==17 and returning[self_id].slice(16)==b.slice(1):
			trusted84=true
		if not trusted84: return
	if not server and b[0]==27:
		if ready: accept89(b)
		return
	if not server and b[0]==ROSTER:
		apply_roster(b,t)
		return
	if b.size()>315 and (b[0]!=TICKET or b.size()>4001): return
	if server and not seats.has(id):
		if b[0]==HELLO: accept_peer(id,b,t)
		elif b[0]==RETURN84: resume_peer(id,b,t)
		return
	if not server:
		if b[0]==DENY: close("Check code, version or capacity|Sprawdź kod, wersję lub limit"); return
	if not ready: return
	if server: last[id]=t
	else: deadline=t+SILENCE84
	if b[0]==28 and b.size()==8:
		route90(seats[id] if server else b[1],b,t)
		return
	if b[0]==HEART: return
	if b[0] in [CHALLENGE,TICKET,LABEL]:
		identity_frame(id,b,t)
		return
	if b[0]==VOTE and server and b.size()==2 and b[1]==zone+1: voted[seats[id]]=t+15000
	if b[0]==MOVE and not server and b.size()==6 and b[1]==zone+1 and b.decode_u32(2)==generation:
		if vote_until>t: move()
		else: close("Travel expired|Zgoda wygasła")
		return
	if b[0]!=DATA or b.size()<75 or b[2]!=zone+1 or inbox.size()>=128: return
	var from=seats[id] if server else b[1]
	if from==self_id or not members.has(from) or b[1]!=from: return
	if b[11]!=180 and not (b[11]==181 and from==coordinator and zone==36): return
	if counts.get(from,0)>=32: return
	counts[from]=counts.get(from,0)+1
	var eye=Vector3(b.decode_s16(3),b.decode_s16(5),b.decode_s16(7))*.01
	if eye.length_squared()>10.: return
	inbox.append([from,b.slice(11),[eye,b.decode_s16(9)*.0001]])
func tick(t):
	if not open: return
	if recovering and not server and not trusted84 and backups and t>=retry89:
		advance89(t)
		return
	if rtc:
		rtc.tick(t)
		if rtc.failure!="":
			if recovering and not server and not trusted84 and backups: advance89(t)
			elif ready and not server: takeover(t)
			else: close(rtc.failure)
			return
		if server and rtc.occupied:
			if recovering: close("Code busy|Kod zajęty"); return
			conflicts+=1
			if conflicts>3: close("Code busy|Kod zajęty"); return
			code=random_code()
			rtc.mine="bbu82-"+code
			rtc.occupied=false
			rtc.dial()
		if server and not ready and not recovering and rtc.ready:
			ready=true
			status="Room open|Pokój otwarty"
		if server and not ready and t>=deadline: close("Room offline|Pokój offline"); return
	net.poll()
	if t>=count_at:
		count_at=t+1000
		counts.clear()
	for k in 192:
		if not open or not net.get_available_packet_count(): break
		var id=net.get_packet_peer()
		var b=net.get_packet()
		handle(id,b,t)
	if not open: return
	if not server and (leaving84 or (t>=deadline and (not ready or not net.get_available_packet_count()))):
		if recovering and not trusted84 and backups: advance89(t)
		else: takeover(t)
		return
	if server:
		for id in pending.keys():
			if pending[id]<t:
				pending.erase(id)
				excluded84.erase(id)
				net.disconnect_peer(id,true)
		resume_room(t)
		if not open or recovering: return
		if roster_due and t>=roster_due: broadcast()
		if t>until84: returning.clear()
		for id in last.keys():
			if t-last[id]>7500:
				departed(id)
				net.disconnect_peer(id,true)
		change(t)
	if vote_until>0 and t>=vote_until:
		vote_until=0
		status="Travel expired|Zgoda wygasła"
	if speech: speech.tick(t)
	flush84()
	if ready and t>=pulse:
		pulse=t+PULSE84
		if server:
			for id in seats:
				if id!=1: send_wire(id,PackedByteArray([HEART]),false)
		else: send_wire(1,PackedByteArray([HEART]),false)
# Names are display-only. The host checks a fresh server proof for the peer's seat.
func issue(id):
	var value=Crypto.new().generate_random_bytes(16)
	challenges[seats[id]]=value.hex_encode()
	var b=PackedByteArray([CHALLENGE])
	b.append_array(value)
	send_wire(id,b)
func label_frame(i):
	var b=PackedByteArray([LABEL,i])
	b.append_array(names.get(i,"").to_ascii_buffer())
	return b
func display_name(i,value):
	if value=="": names.erase(i)
	else: names[i]=value
	if server:
		for id in seats:
			if id!=1: send_wire(id,label_frame(i))
func send_ticket(proof):
	var b=PackedByteArray([TICKET])
	b.append_array(proof.to_ascii_buffer())
	send_wire(1,b)
func identity_frame(id,b,t):
	if not server:
		if b[0]==CHALLENGE and b.size()==17 and not challenge:
			challenge=b.slice(1).hex_encode()
		if b[0]==LABEL and b.size() in range(2,19) and members.has(b[1]):
			var label=b.slice(2).get_string_from_ascii()
			if b.size()==2 or Account.valid_name(label): display_name(b[1],label)
		return
	if b[0]!=TICKET: return
	var seat=seats[id]
	if b.size()==1:
		if t<reissues.get(seat,0) and not names.has(seat): return
		reissues[seat]=t+1000
		if names.has(seat) or not challenges.has(seat):
			display_name(seat,"")
			issue(id)
		else:
			var resend=PackedByteArray([CHALLENGE])
			resend.append_array(challenges[seat].hex_decode())
			send_wire(id,resend)
		return
	if not challenges.has(seat) or t<limits.get(seat,0): return
	limits[seat]=t+2000
	var n=challenges[seat]
	var label=Verify.identity(Verify.claims(b.slice(1).get_string_from_ascii()),Account.ROOM_AUD,n,Time.get_unix_time_from_system())
	if Account.valid_name(label):
		challenges.erase(seat)
		display_name(seat,label)
func sync_name(profile):
	if published!="" and profile.nick!=published:
		profile.cancel_ticket()
		if server: display_name(self_id,"")
		else:
			challenge=""
			send_ticket("")
		published=""
	if not profile.nick or published: return
	if server:
		published=profile.nick
		display_name(self_id,published)
	elif challenge:
		published=profile.nick
		profile.prove_in_room(self,challenge)

# Only the elected candidate for each plan receives the other seats' one-use return passes.
# No account credential is carried over. The next rendezvous has its own PIN.
const RETURN84=23
const BUNDLE84=24
const CONFIRM84=25
const LEAVING84=26
var leaving84=false
var trusted84=false
var successor=0
var fallback=""
var next_ip=""
var passes={}
var returning={}
var recovering=false
var threshold=0
var until84=0
var port84=PORT
var migrations=0
var bundles={}
var backups=[]
var quorum89=0
var retry89=0
var sent84=0
var skipped84=0
# Voluntary exit only. Stop gameplay immediately and give WebRTC time to
# deliver a final reliable notice before closing the underlying SCTP channels.
func retire84(tree):
	if not rtc or not open or not ready or not tree: return
	var bye=PackedByteArray([LEAVING84])
	bye.resize(5)
	bye.encode_u32(1,generation)
	if server:
		for id in seats:
			if id!=1: send_wire(id,bye)
	else: send_wire(1,bye)
	net.peer_connected.disconnect(connected)
	net.peer_disconnected.disconnect(departed)
	var old=rtc
	tree.create_timer(.24,true,false,true).timeout.connect(func():old.finish84(),CONNECT_ONE_SHOT)
	net=null
	rtc=null
func detach():
	if net:
		if net.peer_connected.is_connected(connected): net.peer_connected.disconnect(connected)
		if net.peer_disconnected.is_connected(departed): net.peer_disconnected.disconnect(departed)
		net.close()
	net=null
	if rtc: rtc.stop()
	rtc=null
func nominate():
	var elected=0
	for slot in members:
		if slot!=self_id and (not elected or slot<elected): elected=slot
	if elected!=successor:
		passes.clear()
		successor=elected
		fallback=random_code()
		while fallback==code: fallback=random_code()
		next_ip=""
		if elected and not rtc:
			next_ip=net.get_peer(seats.find_key(elected)).get_remote_address()
			if next_ip.begins_with("::ffff:"): next_ip=next_ip.substr(7)
	for i in members:
		if i!=self_id and not passes.has(i): passes[i]=Crypto.new().generate_random_bytes(32)
func plan(b,slot):
	b.append(self_id)
	b.append(successor)
	b.append_array(fallback.to_ascii_buffer())
	b.append(next_ip.length())
	b.append_array(next_ip.to_ascii_buffer())
	for i in passes:
		if slot==successor or slot==i:
			b.append(i)
			b.append_array(passes[i])
func read_plan(b,bits):
	if b.size()<56 or b.size()>1000: return false
	var host=b[12]
	var elected=b[13]
	if host<1 or host>MAX or elected<1 or elected>MAX or elected==host or host==b[2]: return false
	if not bits&(1<<(host-1)) or not bits&(1<<(elected-1)): return false
	if (ready or recovering) and coordinator!=host: return false
	var pin=b.slice(14,22).get_string_from_ascii()
	var pos=23+b[22]
	if not valid(pin) or pin==code or pos>38 or pos>b.size() or (b.size()-pos)%33: return false
	var ip=b.slice(23,pos).get_string_from_ascii()
	if not rtc and not local_ip(ip): return false
	var tickets={}
	while pos<b.size():
		var i=b[pos]
		if i<1 or i>MAX or i==host or tickets.has(i) or not bits&(1<<(i-1)): return false
		tickets[i]=b.slice(pos+1,pos+33)
		pos+=33
	if not tickets.has(b[2]): return false
	if elected==b[2]:
		for i in MAX:
			if i+1!=host and bits&(1<<i) and not tickets.has(i+1): return false
	elif tickets.size()!=1: return false
	passes=tickets
	coordinator=host
	successor=elected
	next_ip=ip
	fallback=pin
	return true
func bits_count89(bits):
	var n=0
	for k in MAX:
		if bits&(1<<k): n+=1
	return n
# Each backup has independent per-seat tickets. An authenticated peer stays with
# its elected host. Promotion still needs a majority of the original survivors.
func reserve89(bits):
	if not net or members.size()<4: return
	var ids=members.keys()
	ids.sort()
	ids.erase(self_id)
	ids.erase(successor)
	var original=[successor,fallback,next_ip,passes]
	var used=[code,fallback]
	for candidate in ids.slice(0,2):
		successor=candidate
		fallback=random_code()
		while fallback in used: fallback=random_code()
		used.append(fallback)
		if not rtc:
			next_ip=net.get_peer(seats.find_key(candidate)).get_remote_address().trim_prefix("::ffff:")
		passes={}
		for i in members:
			if i!=self_id: passes[i]=Crypto.new().generate_random_bytes(32)
		for id in seats:
			if id==1: continue
			var b=PackedByteArray([27,VERSION,seats[id],zone+1])
			b.resize(12)
			b.encode_u32(4,generation)
			b.encode_u32(8,bits)
			plan(b,seats[id])
			send_wire(id,b)
	successor=original[0]
	fallback=original[1]
	next_ip=original[2]
	passes=original[3]
func accept89(b):
	if b.size()<56 or b[1]!=VERSION or b[2]!=self_id or b[3]!=zone+1 or b.decode_u32(4)!=generation or backups.size()>=2: return
	var bits=0
	for i in members: bits|=1<<(i-1)
	if b.decode_u32(8)!=bits or b[13]==successor: return
	for plan89 in backups:
		if b[13]==plan89[0]: return
	var original=[successor,fallback,next_ip,passes]
	if not read_plan(b,bits): return
	backups.append([successor,fallback,next_ip,passes])
	successor=original[0]
	fallback=original[1]
	next_ip=original[2]
	passes=original[3]
func advance89(t):
	var reserve=backups.pop_front()
	successor=reserve[0]
	fallback=reserve[1]
	next_ip=reserve[2]
	passes=reserve[3]
	ready=true
	migrations-=1
	takeover(t)
func takeover(t):
	if not ready or not successor or not passes.has(self_id):
		close("Host unavailable|Brak gospodarza")
		return
	var reserves=backups.duplicate()
	var minimum=quorum89
	var slot=self_id
	var leader=successor
	var pin=fallback
	var ip=next_ip
	var online=rtc!=null
	var saved_zone=zone
	var previous=generation
	var keep=hidden.duplicate()
	var blocks=blocked90.duplicate()
	var tokens=passes.duplicate()
	var audio=speech
	var rounds=migrations+1
	if audio: audio.suspend84()
	speech=null
	if not launch(slot==leader,online,pin,ip,port84,true):
		speech=audio
		if audio: audio.reset()
		return
	speech=audio
	migrations=rounds
	backups=reserves
	quorum89=minimum
	retry89=t+8500
	coordinator=leader
	self_id=slot
	hidden=keep
	blocked90=blocks
	zone=saved_zone
	generation=previous+1
	ready=false
	recovering=true
	returning=tokens
	until84=t+22000
	deadline=until84
	if server:
		seats[1]=slot
		members={slot:true}
		returning.erase(slot)
		threshold=maxi(minimum,1+int(tokens.size()/2))
	status="Restoring crew…|Przywracanie ekipy…"
func resume_peer(id,b,t):
	if not pending.has(id) or t>pending[id] or t>until84 or b.size()!=23 or b[1]!=VERSION or generation!=b.decode_u32(3): return
	var slot=b[2]
	if not returning.has(slot) or returning[slot].slice(0,16)!=b.slice(7): return
	var confirmation=PackedByteArray([CONFIRM84])
	confirmation.append_array(returning[slot].slice(16))
	if not send_wire(id,confirmation): return
	returning.erase(slot)
	pending.erase(id)
	seats[id]=slot
	members[slot]=true
	last[id]=t
	if ready:
		broadcast()
		issue(id)
		for i in names: send_wire(id,label_frame(i))
func resume_room(t):
	if not recovering: return
	if (rtc and not rtc.ready) or members.size()<threshold:
		if t>=until84: close("Crew unreachable|Brak połączenia z ekipą")
		return
	if returning and t<until84-9000: return
	ready=true
	recovering=false
	status="You host now|Jesteś gospodarzem"
	for id in seats:
		if id!=1: last[id]=t
	broadcast()
	for id in seats:
		if id!=1: issue(id)
func queue84(id,b):
	if members.size()<=6: return send_wire(id,b,false)
	var packet=bundles.get(id,PackedByteArray([BUNDLE84]))
	if packet.size()+2+b.size()>1100:
		send_wire(id,packet,false)
		packet=PackedByteArray([BUNDLE84])
	var pos=packet.size()
	packet.resize(pos+2)
	packet.encode_u16(pos,b.size())
	packet.append_array(b)
	bundles[id]=packet
	return true
func purge_bundles101(place):
	# Both DATA and AUDIO store their seat at byte 1. Keep the other players'
	# frames in each locally assembled packet when a sender disconnects.
	for id in bundles.keys():
		var packet=bundles[id]
		var kept=PackedByteArray([BUNDLE84])
		var pos=1
		while pos+3<packet.size():
			var end=pos+2+packet.decode_u16(pos)
			if end>packet.size() or end<pos+4: break
			if packet[pos+3]!=place: kept.append_array(packet.slice(pos,end))
			pos=end
		if kept.size()==1: bundles.erase(id)
		else: bundles[id]=kept

func flush84():
	for id in bundles:
		if seats.has(id): send_wire(id,bundles[id],false)
	bundles.clear()
func unpack84(b,t):
	if server or not ready or b.size()>1100: return
	var pos=1
	while pos+2<b.size():
		var n=b.decode_u16(pos)
		pos+=2
		if n<75 or n>330 or pos+n>b.size() or b[pos] not in [DATA,21]: return
		handle(1,b.slice(pos,pos+n),t)
		pos+=n
# Targeted presets are forwarded only to the intended seat via the host.
const NOTES90=["Pair up?|Gramy razem?","Joined|Dołączam","Declined|Odrzucono","Meet here|Zbiórka tutaj","Need help|Pomocy","Ready|Gotów","Thanks|Dzięki","Passenger?|Mogę wsiąść?","Hop in|Wsiadaj","Leave car|Koniec jazdy"]
var mail90=[]
var blocked90={}
var incoming90={}
var outgoing90={}
var sent90={}
var friends90={}
var driver92=0
var rider92=0
func clear90(i):
	for table in [incoming90,outgoing90,blocked90,friends90,sent90]: table.erase(i)
	if rider92==i: rider92=0
	if driver92==i: driver92=0
func expire90(t):
	for table in [incoming90,outgoing90]:
		for i in table.keys():
			if table[i][1]<=t: table.erase(i)
func send90(to,kind):
	var t=Time.get_ticks_msec()
	expire90(t)
	if not allows(to,generation) or to==self_id or blocked90.has(to) or kind<0 or kind>=NOTES90.size(): return false
	if kind in [0,7] and (outgoing90.size()>=3 or outgoing90.has(to)): return false
	if kind in [1,8,2] and (not incoming90.has(to) or (kind!=2 and incoming90[to][0]+1!=kind)): return false
	if kind==8 and (rider92 or driver92 or zone!=36): return false
	var packet=PackedByteArray([28,self_id,to,kind])
	packet.resize(8)
	packet.encode_u32(4,generation)
	if not route90(self_id,packet,t): return false
	if kind in [0,7]: outgoing90[to]=[kind,t+10000]
	if kind in [1,8,2]: incoming90.erase(to)
	if kind==1: friends90[to]=true
	if kind==8: rider92=to
	if kind==9: driver92=0; rider92=0
	return true
func route90(from,b,t):
	if b.size()!=8 or b[1]!=from or b.decode_u32(4)!=generation or not allows(from,generation) or not allows(b[2],generation) or b[2]==from or b[3]>=NOTES90.size(): return false
	var to=b[2]
	var k=b[3]
	if t<sent90.get(from,0) and k not in [1,2,8,9]: return false
	if k==9 and to==self_id and from!=driver92 and from!=rider92: return false
	sent90[from]=t+360
	if to!=self_id:
		if server:
			var id=seats.find_key(to)
			return id!=null and send_wire(id,b)
		return from==self_id and send_wire(1,b)
	if blocked90.has(from): return false
	expire90(t)
	if k in [0,7]:
		if incoming90.size()>=3 or incoming90.has(from): return false
		incoming90[from]=[k,t+10000]
	if k in [1,2,8]:
		if not outgoing90.has(from) or (k!=2 and outgoing90[from][0]+1!=k): return false
		outgoing90.erase(from)
		if k==1: friends90[from]=true
		if k==8:
			if driver92 or rider92 or zone!=36: return false
			driver92=from
	if k==9:
		if driver92==from: driver92=0
		if rider92==from: rider92=0
	if mail90.size()>=12: mail90.pop_front()
	mail90.append([from,k])
	return true
