extends "../continuity.gd"

const Vault=preload("res://scripts/vault30.gd")
class Transport:
	var active:=-1
	var tag:="one".sha256_text()
	var online:=true
	var data:=""
	var writes:=0
	var events:=[]
	var fail_ack:=false
	func cloud_begin(n):
		if not online or active>0: return false
		active=n
		events=["entitlement","proof","invalid_user","created"]
		return true
	func step(n):
		if n!=active: return "denied"
		return events.pop_front() if events else ""
	func cloud_tag(n): return tag if n==active else ""
	func cloud_transfer(n,b):
		if n!=active or not online: return false
		if b.is_empty(): events.append("empty30" if data=="" else "read30")
		else:
			data=b.get_string_from_utf8()
			writes+=1
			events.append("error30" if fail_ack else "wrote30")
		return true
	func cloud_result(n):
		return data.to_utf8_buffer() if n==active else PackedByteArray()
	func stop_session(): active=-1

var net:=Transport.new()
var clock30:=0

func cycle():
	clock30=maxi(Time.get_ticks_msec(),app.vault30.next)
	for i in 12:
		app.cloud_tick30(clock30+i)
		if net.active<0: break

func activate(key,repeat:=false):
	var v=app.vault30
	var i=v.options(app).keys().find(key)
	check(i>=0,"action "+key)
	if i<0: return
	app.cursor=i
	app.select()
	if repeat:
		check(v.confirm==key,"confirm "+key)
		app.select()

func run():
	boot()
	app.set_process(false)
	app.blocked=false
	app.enter(-1)
	app.bridge_ab=net
	app.vault30.available=true
	var j=app.journal
	var v=app.vault30
	j.data.xp=110
	j.data.language="pl"
	j.data.private_play=true
	j.data.fake_token="local only"
	j.data.locker28={"2-1":true}
	j.data.garage=[90,7]
	j.data.training28=6
	j.data.marks.level0=true
	check(j.save(),"seed")
	app.group=5
	app.go("section",app.GROUPS[5].find(49))
	app.select()
	check(app.panel=="saves30","menu")
	cycle()
	check(net.active<0 and net.writes==0,"default local")
	activate("on")
	check(not v.enabled,"opt-in requires confirmation")
	app.parent_menu()
	app.select()
	check(v.confirm=="","cancel")
	activate("on",true)
	check(v.enabled,"opt in")
	net.online=false
	cycle()
	check(net.writes==0 and v.status=="retry","offline")
	for i in 5:
		j.data.brass=i*10
		check(j.save() and v.capture(j),"offline save")
	check(v.slots.size()==4 and v.slots[1].id!=v.slots[0].id,"three backups")
	var before_purchase=app.shop.balance(j)
	app.shop.slot=2
	check(app.shop.apply(app,2,true) and app.shop.balance(j)==before_purchase-30,"purchase through shop")
	v.flush_at=0
	v.tick(j,false)
	check(v.seen!=j.revision,"no extra history I/O during level")
	v.tick(j,true)
	check(v.seen==j.revision and v.status=="queued","purchase queued at station")
	var original=j.data.duplicate(true)
	var balance=app.shop.balance(j)
	# Reopen the files after an offline shutdown.
	app.journal=Journal.new(fn)
	j=app.journal
	app.vault30=Vault.new()
	v=app.vault30
	v.attach(j)
	v.available=true
	net.online=true
	cycle()
	check(net.writes==1 and v.status=="ok" and v.base==v.slots[0].id,"durable queue + read back")
	check(not net.data.contains("local only") and not net.data.contains("private_play") and not net.data.contains("language") and not net.data.contains(net.tag),"allowlist")
	var first=net.data
	var other=Journal.new(fn+"-other")
	var b=Vault.new()
	b.attach(other)
	check(b.link_to("","",true) and b.start(other,net.tag),"other headset")
	check(b.received(other,first)=="stop" and b.status=="conflict","never upload blank journal")
	b.expected=b.slots[0].id+b.conflict[0].id
	b.choice="cloud"
	check(b.received(other,first)=="reload" and app.shop.balance(other)==balance and other.data.brass==40,"adopt entire wallet")
	check(other.data.training28==6 and other.data.locker28["2-1"] and other.data.locker28["2-2"] and other.data.garage[0]==90,"gear and tutorial")
	other.data.xp=500
	other.data.brass=7
	other.save()
	check(b.received(other,first)=="write","known ancestor")
	net.data=Vault.pack(b.pending)
	var second=net.data
	j.data.brass=66
	j.save()
	v.capture(j)
	cycle()
	check(v.status=="conflict" and j.data.brass==66 and net.writes==1,"diverged")
	activate("local",true)
	# A second device has committed since the prompt was shown.
	other.data.brass=11
	other.save()
	b.capture(other)
	net.data=Vault.pack(b.slots)
	cycle()
	check(v.status=="conflict" and net.writes==1 and v.conflict[0].id==b.slots[0].id,"stale confirmation")
	activate("local",true)
	cycle()
	check(net.writes==2 and v.status=="ok" and v.slots[1].id==b.slots[0].id,"keep both")
	net.data=second
	activate("sync")
	cycle()
	activate("cloud",true)
	cycle()
	check(v.status=="restored" and j.data.brass==7 and j.data.xp==500 and j.data.private_play,"cloud choice + preserve local settings")
	check(j.data.fake_token=="local only" and app.panel=="saves30","local fields")
	var previous=v.slots[1].id
	activate(previous,true)
	check(j.data.brass==66 and j.data.xp==110 and app.shop.balance(j)==balance,"restore not additive")
	net.fail_ack=true
	cycle()
	check(v.status=="retry","lost write acknowledgement")
	net.fail_ack=false
	cycle()
	check(net.writes==3 and v.status=="ok" and j.data.brass==66,"idempotent retry")
	var good=net.data
	for bad in ["{","{}",good.replace("brass","xxxx"),""]:
		net.data=bad
		activate("sync")
		cycle()
		check(v.status=="invalid" and net.writes==3 and j.data.brass==66,"invalid or vanished remote")
	net.data=good
	net.tag="two".sha256_text()
	activate("sync")
	cycle()
	check(v.status=="account" and net.writes==3,"owner mismatch")
	net.tag="one".sha256_text()
	activate("off")
	check(not v.enabled,"disable")
	activate("on",true)
	app.room.access.category="CHILD"
	cycle()
	check(net.active<0,"age denial")
	app.room.access.category="UNKNOWN"
	app.cloud_tick30(0)
	check(net.active>0,"begin")
	app.cloud_tick30(50000)
	check(net.active<0 and v.status=="retry","timeout")
	app.cloud_tick30(v.next)
	app.go("network")
	app.cloud_tick30(v.next+1)
	check(net.active<0 and app.ticket_ab<0,"yield to multiplayer")
	app.go("saves30")
	var name=fn+"-reinstall"
	check(Vault.put(name+".timeline",good),"simulate Meta restore")
	var reinstall=Journal.new(name)
	var backup=Vault.new()
	backup.attach(reinstall)
	check(reinstall.data.brass==66 and reinstall.data.xp==110 and not backup.enabled and backup.owner=="","reinstall without identity")
	check(not reinstall.data.has("fake_token") and not reinstall.data.has("private_play"),"no credentials restored")
	check(Vault.decode(Vault.pack(v.slots+[v.slots[0]])).is_empty(),"history cap")
	check(not Vault.put(fn+"/impossible","data"),"disk failure")
	var broken=Vault.new()
	var path=fn+"-broken"
	Vault.put(path,"{")
	var damaged=Journal.new(path)
	broken.attach(damaged)
	check(damaged.damaged and not broken.capture(damaged) and Vault.read(path)=="{","protect corrupt original")
	check(original.brass==40 and original.xp==110,"old snapshot remained independent")
	var late=Journal.new(fn+"-late")
	var race=Vault.new()
	race.attach(late)
	race.link_to(net.tag,"",true)
	check(race.received(late,good)=="stop","initial conflict")
	race.choice="cloud"
	race.expected=race.slots[0].id+race.conflict[0].id
	check(race.received(late,"",true)=="stop" and race.status=="invalid","remote vanished after confirmation")
	var inflight=Journal.new(fn+"-flight")
	var queue=Vault.new()
	queue.attach(inflight)
	queue.link_to(net.tag,"",true)
	check(queue.received(inflight,"",true)=="write","upload starts")
	var old=Vault.pack(queue.pending)
	inflight.data.xp=717
	inflight.save()
	check(queue.received(inflight,old)=="stop" and queue.status=="queued","dirty during upload")
	check(queue.received(inflight,old)=="write" and queue.pending[0].id==queue.slots[0].id,"send most recent")
	check(queue.received(inflight,Vault.pack(queue.pending))=="stop" and queue.status=="ok","verified new state")
	var bad_link=Vault.new()
	Vault.put(inflight.path+".link","{")
	bad_link.attach(inflight)
	check(not bad_link.link_to("", "",true) and bad_link.link_error,"corrupt owner link fails closed")
	for code in app.Lang.CODES:
		app.Lang.select(code)
		app.english=code!="pl"
		v.conflict=Vault.decode(first)
		for state in ["invalid","account","disk","restored","local","ok","queued"]:
			v.status=state
			v.hint(app)
		v.options(app)
		check(app.Lang.missing.is_empty(),"language "+code)
	app.free()
	for suffix in ["","-other","-reinstall","-broken","-late","-flight"]:
		for ext in ["",".cfg",".bak",".new",".reserve",".link",".timeline"]:
			var file=fn+suffix+ext
			if FileAccess.file_exists(file): DirAccess.remove_absolute(file)
	print("Cloud30 ",passed,"/",passed+failed)
	quit(int(failed>0))
