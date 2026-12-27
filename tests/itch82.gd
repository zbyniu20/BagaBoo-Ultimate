extends SceneTree
const Fixture="-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEUvZjM681M7B+J1BvDFMT+d13LftA\nBQ1jytcWuehwE8+fZ0hLMuokRA7/AHvAlvI1DGOvFFbAaGGUzeBYSfwahQ==\n-----END PUBLIC KEY-----\n"
const Message="eyJhbGciOiJFUzI1NiJ9.eyJ0eXAiOiJqb2luIiwiYXVkIjoiZml4dHVyZSIsIm5vbmNlIjoiYWJjZCIsImV4cCI6MjAwMDAwMDAwMCwibmljayI6IlBsYXllcl80MiJ9.btjVMxqBbtiaNxQkCWZLsUMrpKgsJpaT8DXWMuhesFKCls_whntR84mkctzIViZPMrQUXRIZ82MpVsmAXqb99w"
const Proof=preload("res://itch/proof.gd")
class Recorder extends "res://itch/account.gd":
	var requests=[]
	func post(path,data,token):
		requests.append([path,data.keys(),token!=""])
		return true
var games=[]
var checks=0
var bad=0
func check(ok,label):
	checks+=1
	if not ok:
		bad+=1
		printerr("FAIL ",label)
func _initialize(): call_deferred("run")
func pump(test,ms=5500):
	var end=Time.get_ticks_msec()+ms
	while Time.get_ticks_msec()<end:
		for g in games: g._physics_process(.02)
		if test.call(): return true
		await process_frame
	return false
func player(i):
	var g=preload("res://scenes/station.tscn").instantiate()
	var fn="user://itch-%d-%d.json"%[i,randi()]
	g.journal=preload("res://scripts/journal.gd").new(fn)
	g.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.journal.mark("lock6")
	g.enter(-1)
	g.go("network")
	games.append(g)
	return g
func press(g,menu):
	g.network_choices()
	var index=g.menu82.find(menu)
	check(index>=0,"button "+menu)
	if index<0: return
	g.cursor=index
	g.select()
func run():
	var a=player(0)
	var b=player(1)
	var c=player(2)
	for g in games:
		press(g,"login")
		check(not g.admitted82 and g.field82=="","age notice")
		press(g,"login")
		for ch in "Player_42": g.type82(ch)
		g.type82("OK")
		check(g.field82=="secret" and g.edit82=="","separate fields")
		for ch in "Test !Aa99": g.type82(ch)
		for label in g.hud.labels: check(not "Test" in label.text,"mask")
		g.type82("⇧")
		g.type82("⇧")
		check("Show" in g.menu_list(),"explicit reveal control")
		g.type82("Show")
		check(g.reveal_until>0,"timed reveal")
		g.type82("Hide")
		check(not g.reveal_until,"hidden again")
		g.parent_menu()
		check(g.field82=="" and g.edit82=="" and g.login_name=="" and g.panel=="network","no retained text")
	var p=a.profile
	check(not p.valid_name("~") and p.valid_name("User_01") and not p.valid_name("Tester 1"),"web nickname")
	check(not p.begin("x","short") and p.req==null,"invalid input never sent")
	var body=JSON.stringify({"ok":true,"account":{"id":12,"nick":"Player_42"},"token":"synthetic"}).to_utf8_buffer()
	for response in [401,403,302,500,429]:
		p.pending="Player_42"
		p.finish(0,response,[],body,p.epoch)
		check(p.nick=="","reject "+str(response))
	check(p.cooldown>Time.get_ticks_msec(),"rate limited")
	p.pending="Another"
	p.finish(0,200,[],body,p.epoch)
	check(not p.nick,"different nick")
	var mock=Recorder.new()
	check(mock.begin("Player_42","sample-only"),"simulated sign in")
	mock.finish(0,200,[],body,mock.epoch)
	check(mock.requests==[["/login",["nick","password"],false],["/vouch",["aud","nonce"],true]],"contract")
	check(mock.nonce.length()==32 and not mock.nick,"pending challenge")
	mock.finish(0,200,[],JSON.stringify({"proof":Message}).to_utf8_buffer(),mock.epoch)
	check(not mock.nick and not a.room.admin,"untrusted document not accepted")
	check(mock.session_token=="","drop unconfirmed token")
	mock.free()
	var claims=Proof.claims(Message,Fixture)
	check(Proof.identity(claims,"fixture","abcd",1900000000)=="Player_42","signed fixture")
	check(not Proof.identity(claims,"wrong","abcd",1900000000),"audience")
	check(not Proof.identity(claims,"fixture","abcd",2000000001),"expired")
	check(not Proof.identity(claims,"fixture","wrong",1900000000),"nonce")
	check(not "synthetic" in JSON.stringify(a.journal.data),"no token in save")
	var prev=p.epoch
	p.logout()
	p.finish(0,200,[],body,prev)
	check(p.nick=="","late answer")
	var probe=preload("res://itch/signal82.gd").new()
	for msg in [[],null,{"type":"ANSWER","payload":{}},{"type":"CANDIDATE","src":3}]: probe.incoming(msg)
	check(probe.pending.is_empty(),"discard malformed signalling")
	press(a,"lan")
	check(a.direct.ready,"created")
	for g in [b,c]:
		press(g,"join")
		g.edit82="127.0.0.1"
		g.type82("OK")
		g.edit82=a.direct.code
		g.type82("OK")
	check(await pump(func():return games.all(func(g):return g.direct.members.size()==3 and g.people.actors.size()==2)),"three peers and avatars")
	if bad==0:
		check(await pump(func():return b.direct.challenge.length()==32 and c.direct.challenge.length()==32 and b.direct.challenge!=c.direct.challenge),"separate challenges")
		b.direct.send_ticket(Message)
		p.nick="Player_42"
		p.expires=Time.get_ticks_msec()+60000
		check(await pump(func():return c.people.actors.has(1) and c.people.actors[1].tag.text=="Player_42"),"host label")
		check(not a.direct.names.has(b.direct.self_id) and not c.direct.names.has(b.direct.self_id),"invalid ticket keeps guest")
		p.expires=Time.get_ticks_msec()-1
		p._process(.01)
		check(await pump(func():return c.people.actors[1].tag.text.contains("#1") and not b.direct.names.has(1)),"expiration removes name")
		check(not p.nick and not p.session_token and not p.ticket,"expiry clears state")
		for g in games: press(g,"move")
		check(await pump(func():return games.all(func(g):return g.city and g.street.shared.live and (g.street.shared.seq>=6 or g.street.shared.received>=6))),"shared port")
		if b.city:
			b.city.foot=true
			b.city.vehicle=27
			b.city.parking=Vector3(12,0,-12)
			b.city.paint34=4
			check(await pump(func():return a.street.shared.parking.has(b.direct.self_id) and c.street.shared.parking.has(b.direct.self_id)),"parked replicated")
			for g in games:
				g.go("network")
				press(g,"move")
			check(await pump(func():return games.all(func(g):return g.zone==-1 and g.direct.ready)),"return station")
	if not bad:
		for g in games:
			g.waves.mount(g)
			g.waves.begin(g,9,3)
			g.waves.v.game.joining=1.5
		check(await pump(func():return games.all(func(g):return g.waves.v.game and g.waves.v.game.selected and g.waves.v.game.players.size()==3),7000),"monster over ENet")
		if b.waves.v.game: check(b.waves.v.game.players.has(1),"host in arena")
		if not bad:
			var leader=a.direct.successor
			var successor=b if b.direct.self_id==leader else c
			var guest=c if successor==b else b
			var other=guest.direct.self_id
			# Test takeover during the monster round, with the lost host as only monster.
			for g in games:
				g.direct.speech=g.speech
				g.speech.listen(true)
			for r in a.waves.v.game.players.values():
				r.beast=r.id==1
				r.mask=0
				r.score=7
			check(await pump(func():return games.all(func(g):return g.waves.v.game.players.has(other) and g.waves.v.game.players[other].score==7 and g.waves.v.game.players[1].beast)),"scores replicated before outage")
			guest.speech.mute(leader)
			successor.speech.listen(false)
			a.leave82()
			check(await pump(func():return successor.direct.ready and successor.direct.server and guest.direct.ready and guest.direct.coordinator==leader and guest.waves.net.peers.has(leader) and guest.waves.net.peers[leader].board!=null,13000),"arena handover")
			check(guest.speech.muted.has(leader) and guest.speech.hear and not successor.speech.hear and not guest.speech.live,"voice privacy")
			check(successor.waves.v.game and successor.waves.v.game.players.has(other) and successor.waves.v.game.players[other].score==7,"score kept")
			check(guest.waves.v.game and guest.waves.v.game.players.has(leader) and guest.waves.v.game.players[leader].beast and not guest.waves.v.game.outcome,"monster retained")
	for g in games:
		g.leave82()
		g.profile.logout()
		for node in g.find_children("*","",true,false):
			if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
				node.stop()
				node.stream=null
	await create_timer(.3).timeout
	for g in games: g.free()
	await create_timer(.25).timeout
	print("ITCH82 ",checks-bad,"/",checks)
	quit(int(bad>0))
