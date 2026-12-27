extends RefCounted
# WebRTC signalling only. Account, avatar and game data never go to the rendezvous service.
const URL="wss://0.peerjs.com/peerjs"
const ICE=[{"urls":["stun:stun.l.google.com:19302","stun:global.stun.twilio.com:3478"]}]
var socket=WebSocketPeer.new()
var peer
var host=false
var mine=""
var target=""
var ready=false
var failure=""
var pending={}
var beat=0
var expires=0
var local_id=0
var announced=false
var reconnect_at=0
var retries=0
var occupied=false
var channels={}
var links84={}
var offer_at=0
func writable(id,reliable):
	if not peer.has_peer(id): return false
	if not channels.has(id): channels[id]=peer.get_peer(id).channels
	if not links84.has(id) or links84[id].get_connection_state()!=WebRTCPeerConnection.STATE_CONNECTED: return false
	var buffered=0
	for ch in channels[id]:
		if ch.get_ready_state()!=WebRTCDataChannel.STATE_OPEN: return false
		if not reliable: buffered+=ch.get_buffered_amount()
	return reliable or buffered<12288
func start(server,code):
	if not ClassDB.class_exists("WebRTCPeerConnectionExtension") or not FileAccess.file_exists("res://addons/webrtc/webrtc.gdextension"): return null
	host=server
	target="bbu82-"+code
	mine=target if host else "bbu82-guest-"+Crypto.new().generate_random_bytes(12).hex_encode()
	local_id=1 if host else 2+int(Crypto.new().generate_random_bytes(4).decode_u32(0)%2000000000)
	peer=WebRTCMultiplayerPeer.new()
	var result=peer.create_server() if host else peer.create_client(local_id)
	if result!=OK: return null
	if not dial(): return null
	return peer
func dial():
	socket=WebSocketPeer.new()
	ready=false
	reconnect_at=0
	var token=Crypto.new().generate_random_bytes(18).hex_encode()
	socket.inbound_buffer_size=262144
	socket.outbound_buffer_size=262144
	socket.max_queued_packets=128
	expires=Time.get_ticks_msec()+12000
	return socket.connect_to_url(URL+"?key=peerjs&id="+mine+"&token="+token+"&version=1.5.4")==OK
func finish84():
	if peer: peer.close()
	stop()
func stop():
	if socket.get_ready_state()==WebSocketPeer.STATE_OPEN: socket.close()
	for p in pending.values(): p.pc.close()
	pending.clear()
	channels.clear()
	links84.clear()
	peer=null
func send(kind,remote,payload):
	if not ready or socket.get_ready_state()!=WebSocketPeer.STATE_OPEN: return
	payload["type"]="data"
	payload["connectionId"]=pending[remote].key
	if socket.send_text(JSON.stringify({"type":kind,"dst":remote,"payload":payload}))!=OK: socket.close()
func offer(src,id,key):
	if pending.size()>=29 or pending.has(src) or peer.has_peer(id): return false
	var pc=WebRTCPeerConnection.new()
	if pc==null or pc.initialize({"iceServers":ICE})!=OK: return false
	pending[src]={"pc":pc,"id":id,"key":key,"early":[],"ice":[],"description":{},"sent":false,"remote":false,"until":Time.get_ticks_msec()+19000}
	pc.session_description_created.connect(description.bind(src))
	pc.ice_candidate_created.connect(candidate.bind(src))
	if peer.add_peer(pc,id,100)!=OK:
		pending.erase(src)
		pc.close()
		return false
	links84[id]=pc
	return true
func description(kind,sdp,src):
	if not pending.has(src): return
	var row=pending[src]
	if row.pc.set_local_description(kind,sdp)!=OK: return
	row.description={"sdp":{"type":kind,"sdp":sdp}}
	if kind=="offer":
		row.description.merge({"label":row.key,"reliable":true,"serialization":"binary","metadata":{"id":local_id,"g":0}})
		offer_at=Time.get_ticks_msec()+2500
	send(kind.to_upper(),src,row.description)
	row.sent=true
	if not row.remote: return
	for pkt in row.ice: send("CANDIDATE",src,pkt)
	row.ice.clear()
func candidate(mid,num,line,src):
	if not pending.has(src): return
	var row=pending[src]
	var data={"candidate":{"sdpMid":mid,"sdpMLineIndex":num,"candidate":line}}
	if row.sent and row.remote: send("CANDIDATE",src,data)
	elif row.ice.size()<48: row.ice.append(data)
func incoming(m):
	if not m is Dictionary: return
	var kind=m.get("type","")
	if kind=="OPEN" and not ready:
		ready=true
		announced=true
		retries=0
		if not host and not pending.has(target):
			var id="dc_"+Crypto.new().generate_random_bytes(9).hex_encode()
			if not offer(target,1,id) or pending[target].pc.create_offer()!=OK: failure="WebRTC unavailable|WebRTC niedostępne"
		return
	if kind=="ID-TAKEN" and host:
		if not announced: occupied=true
		socket.close()
		return
	if kind=="EXPIRE": return
	if kind in ["ID-TAKEN","ERROR","INVALID-KEY","EXPIRE"]:
		failure="Room unavailable|Pokój niedostępny"
		return
	if not ready or kind not in ["OFFER","ANSWER","CANDIDATE"]: return
	var src=m.get("src")
	var data=m.get("payload")
	if not src is String or src.length()>64 or not data is Dictionary: return
	if (host and not src.begins_with("bbu82-guest-")) or (not host and src!=target): return
	var key=data.get("connectionId")
	if not key is String or key.length()>64: return
	if kind=="CANDIDATE":
		if not pending.has(src) or pending[src].key!=key: return
		var c=data.get("candidate")
		if not c is Dictionary or not c.get("sdpMid") is String or not c.get("candidate") is String or not c.get("sdpMLineIndex") is float: return
		if c.candidate.length()>2048 or c.sdpMid.length()>32 or c.sdpMLineIndex<0 or c.sdpMLineIndex>16: return
		if pending[src].remote: pending[src].pc.add_ice_candidate(c.sdpMid,int(c.sdpMLineIndex),c.candidate)
		elif pending[src].early.size()<48: pending[src].early.append(c)
		return
	var desc=data.get("sdp")
	if not desc is Dictionary or not desc.get("sdp") is String or desc.sdp.length()>32768 or desc.get("type")!=kind.to_lower(): return
	if host and kind=="OFFER":
		var info=data.get("metadata")
		if not info is Dictionary: return
		var remote_id=info.get("id",info.get("seat"))
		if not remote_id is float or not is_finite(remote_id) or remote_id!=floor(remote_id) or remote_id<2 or remote_id>2000000001: return
		if pending.has(src):
			var old=pending[src]
			if old.key==key and not old.description.is_empty() and old.pc.get_connection_state()!=WebRTCPeerConnection.STATE_CONNECTED:
				send("ANSWER",src,old.description)
			return
		if not offer(src,int(remote_id),key): return
	elif host or kind!="ANSWER" or not pending.has(src) or pending[src].key!=key: return
	var row=pending[src]
	if not row.remote:
		row.remote=row.pc.set_remote_description(desc.type,desc.sdp)==OK
		if row.remote:
			for c in row.early: row.pc.add_ice_candidate(c.sdpMid,int(c.sdpMLineIndex),c.candidate)
			row.early.clear()
			if row.sent:
				for pkt in row.ice: send("CANDIDATE",src,pkt)
				row.ice.clear()
func tick(t):
	socket.poll()
	var connected=false
	for src in pending.keys():
		var row=pending[src]
		var state=row.pc.get_connection_state()
		if state==WebRTCPeerConnection.STATE_CONNECTED:
			connected=true
			row.until=t+12000
		elif t>row.until or state in [WebRTCPeerConnection.STATE_FAILED,WebRTCPeerConnection.STATE_CLOSED]:
			if peer.has_peer(row.id): peer.remove_peer(row.id)
			row.pc.close()
			channels.erase(row.id)
			links84.erase(row.id)
			pending.erase(src)
	if socket.get_ready_state()==WebSocketPeer.STATE_CLOSED or (not ready and t>expires):
		ready=false
		if connected and not host: return
		if not connected and retries>=2:
			failure="Signalling offline • try Wi-Fi|Brak sygnału • spróbuj Wi-Fi"
		elif not reconnect_at: reconnect_at=t+mini(12000,1500*(1+retries))
		elif t>=reconnect_at:
			retries+=1
			dial()
		return
	for k in 32:
		if not socket.get_available_packet_count(): break
		var b=socket.get_packet()
		if b.size()>49152: continue
		var parse=JSON.new()
		if parse.parse(b.get_string_from_utf8())==OK: incoming(parse.data)
	if ready and not host and t>=offer_at and pending.has(target):
		var f=pending[target]
		if not f.remote and f.sent:
			send("OFFER",target,f.description)
			offer_at=t+2500
	if ready and t>=beat:
		beat=t+4800
		socket.send_text('{"type":"HEARTBEAT"}')
