extends SceneTree
class Fake:
	var shown:=""
	var ticket:=0
	var cleared:=0
	func show_id(t): ticket=t; return true
	func poll_id(t): return shown if ticket==t else "off"
	func hide_id(): ticket=0; cleared+=1
var count:=0
var bad:=0
func check(ok):
	count+=1
	if not ok:
		bad+=1
		printerr("FAIL probe ",count)
func _initialize(): call_deferred("run")
func run():
	var fn:="user://probe-%d"%OS.get_process_id()
	var app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	app.go("network")
	app.select()
	check(not app.active_id and app.status_id==1)
	app.diagnostic=Fake.new()
	for text in ["0","-1","1.5","1234e6","tester@invalid","18446744073709551616","01","denied","changed",""]:
		app.diagnostic.shown=text
		app.select()
		app.refresh_id(Time.get_ticks_msec())
		check(not app.active_id and not app.id_label)
	for text in ["9007199254740993","18446744073709551615"]:
		app.diagnostic.shown=text
		app.select()
		var t=Time.get_ticks_msec()
		app.refresh_id(t)
		check(app.active_id and app.id_label.text==text)
		check(not JSON.stringify(app.journal.data).contains(text))
		app.diagnostic.shown="changed"
		app.refresh_id(t+101)
		check(not app.active_id and not app.id_label)
	app.diagnostic.shown="42"
	app.select()
	app.refresh_id(Time.get_ticks_msec())
	app.refresh_id(app.deadline_id)
	check(not app.active_id and not app.id_label)
	app.select()
	app.refresh_id(Time.get_ticks_msec())
	app.go("top")
	check(not app.active_id and not app.id_label)
	app.go("network")
	app.select()
	app.refresh_id(Time.get_ticks_msec())
	app.end_session()
	check(not app.active_id and not app.id_label and not app.room.guest)
	app.queue_free()
	await create_timer(.2).timeout
	print("PASS probe " if not bad else "FAIL probe ",count-bad,"/",count)
	quit(int(bad>0))
