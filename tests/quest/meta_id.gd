extends SceneTree
# Android owns the numeric ID. Only control events cross into the scene.
class Adapter:
	var events:=[]
	var logins:=0
	var reads:=0
	var closed:=0
	func inspect_account(_t):
		reads+=1
		events=["entitlement","account"]
		return true
	func begin(_t):
		logins+=1
		events=["entitlement","proof","login"]
		return true
	func step(_t): return events.pop_front() if events else ""
	func stop_session(): closed+=1
	func private_session(_t): return true
	func pull(_t,_a): return PackedByteArray()
	func command(_t,_op,_peer,_data): return false
	func probe_mic(_t): return false
var failed:=0
var checks:=0
func check(ok,msg):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",msg)
func _initialize(): call_deferred("run")
func run():
	var app=preload("res://scenes/station.tscn").instantiate()
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	var adapter=Adapter.new()
	app.bridge_ab=adapter
	app.room.quiet=false
	app.go("network")
	for lang in [0,1]:
		app.apply_language(lang)
		app.go("network")
		check("Meta ID" in app.network_choices()[0],"first choice")
		app.select()
		app._physics_process(.01)
		app._physics_process(.01)
		check(app.account_shown and app.inspect23 and adapter.logins==0,"read only")
		adapter.events.append("account_closed")
		app._physics_process(.01)
		check(not app.inspect23 and app.ticket_ab<0 and app.panel=="network" and app.cursor==0,"dismiss")
	for event in ["denied","login","account","timeout","cancel"]:
		app.select()
		adapter.events=[event]
		if event=="timeout": app.link_ab.session.deadline=1
		if event=="cancel": app.select()
		app._physics_process(.01)
		check(app.ticket_ab<0 and not app.account_shown and adapter.logins==0,event)
	check(adapter.closed==7 and adapter.reads==7,"clean sessions")
	app.cursor=1
	app.select()
	for i in 3: app._physics_process(.01)
	check(adapter.logins==1 and app.eligible_ab(),"explicit login after inspection")
	app.stop_ab()
	app.queue_free()
	await process_frame
	print("META-ID ",checks-failed,"/",checks)
	quit(int(failed>0))
