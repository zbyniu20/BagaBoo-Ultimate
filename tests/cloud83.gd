extends SceneTree
# OS storage is replaced in this disposable project only. Exercise the real HTTP client.
class FakeKeystore:
	var record=""
	var reply=""
	func submit(op,data):
		if op=="forget": record=""; reply=""
		if op=="seal": record=data; reply="+"+"X".repeat(90)
		if op=="open": reply="+"+record if data=="X".repeat(90) else "-"
	func poll():
		var s=reply
		reply=""
		return s
	func cancel(): reply=""
var checks=0
var bad=0
func check(ok,label):
	checks+=1
	if not ok:
		bad+=1
		printerr("FAIL ",label)
func _initialize(): call_deferred("run")
func pump(test,rooms=[]):
	var end=Time.get_ticks_msec()+6000
	while Time.get_ticks_msec()<end:
		for r in rooms: r.tick(Time.get_ticks_msec())
		if test.call(): return true
		await process_frame
	return false
func run():
	var a=preload("res://itch/account.gd").new()
	root.add_child(a)
	var bridge=FakeKeystore.new()
	a.vault.bridge=bridge
	check(a.begin("Pilot_59","demo-local-83",true),"submit")
	check(await pump(func():return a.nick and a.vault.has_session()),"login/verify/store")
	var end=a.deadline
	check(end>Time.get_unix_time_from_system()+604770,"seven days")
	check(not "demo-local-83" in bridge.record and "Pilot_59" in bridge.record,"no password stored")
	check(FileAccess.get_file_as_string(a.vault.FILE)=="X".repeat(90),"opaque storage")
	a.suspend()
	check(not a.nick and not a.session_token and a.vault.has_session(),"suspend")
	check(a.restore() and not a.nick,"auto pending")
	check(await pump(func():return a.nick=="Pilot_59"),"fresh proof restores session")
	check(a.deadline==end,"no sliding expiration")
	var host=preload("res://itch/room.gd").new()
	var guest=preload("res://itch/room.gd").new()
	var port=randi_range(34000,44000)
	check(host.launch(true,false,"","",port) and guest.launch(false,false,host.code,"127.0.0.1",port),"lan")
	check(await pump(func():return guest.challenge!="",[host,guest]),"challenge")
	guest.sync_name(a)
	check(await pump(func():return host.names.get(guest.self_id)=="Pilot_59",[host,guest]),"host verified name")
	a.suspend()
	guest.sync_name(a)
	check(await pump(func():return not host.names.has(guest.self_id),[host,guest]),"label removed")
	host.close()
	guest.close()
	bridge.record=JSON.stringify(["Pilot_59","invalidated",end])
	check(a.restore(),"revoked token checked")
	check(await pump(func():return not a.restoring and not a.vault.has_session() and not a.nick),"401 erases session")
	check(not a.resume_record(["Pilot_59","expired",1]),"expired")
	check(not a.resume_record(["Pilot_59","broken\r\n",end]),"bad storage")
	a.logout()
	check(not a.vault.has_session() and not a.nick and not bridge.record,"logout")
	a.queue_free()
	await create_timer(.2).timeout
	print("Cloud83 ",checks-bad,"/",checks)
	quit(int(bad>0))
