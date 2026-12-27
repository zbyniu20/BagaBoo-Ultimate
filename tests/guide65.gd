extends SceneTree
var passed:=0
var failed:=0
func check(ok:bool,what:String):
	if ok: passed+=1
	else:
		failed+=1
		printerr("FAIL "+what)

func _initialize(): call_deferred("run")
func run():
	var a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://guide65-"+str(OS.get_process_id())+"-"+str(Time.get_unix_time_from_system())
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	await process_frame
	a.enter(-1)
	a.journal.mark("lock6")
	a.enter(36)
	a.go("")
	a.city.foot=false
	a.city.pos=Vector3(0,0,-12.)
	a.city_tick(.015,Vector2.ZERO,true)
	a.redraw()
	await process_frame
	var row=a.hud.labels[4]
	var tip=a.hud.labels[3]
	check(row.text!="" and tip.text!="","controls on arrival")
	a.room.access.category="ADULT"
	a.journal.data.quiet_effects=false
	check(a.guide65.alpha(5.65,5.32,true)==1. and a.guide65.alpha(5.65,6.,true)==0.,"gentle mode")
	a.stamp+=5.32
	a.redraw()
	check(row.modulate.a>0 and row.modulate.a<1 and a.hud.strips[4].visible,"short fade")
	a.city.pos.x+=1.3
	a.stamp+=.6
	a.redraw()
	check(row.text=="" and tip.text=="" and not a.hud.strips[4].visible and not a.hud.strips[3].visible,"distance does not restart timer")
	check(a.hud.labels[2].text.contains("km/h"),"keep speed")
	a.notice("Uwaga","Alert")
	a.redraw()
	check(tip.text==a.flash and tip.modulate.a==1.,"notice priority")
	a.flash_time=0.
	a.wrist.show()
	a.redraw()
	check(row.text!="" and row.modulate.a==1.,"recall")
	a.wrist.hide()
	a.stamp+=10
	a.redraw()
	check(row.text=="","expire again")
	a.city.foot=true
	a.redraw()
	check(row.text!="","switch to walking")
	a.stamp+=10
	a.redraw()
	a.room.invites.append(99)
	a.redraw()
	check(tip.text.contains("99") and tip.modulate.a==1.,"ride")
	a.room.invites.clear()
	a.go("break")
	a.redraw()
	check(row.text!="" and row.modulate.a==1.,"menu")
	a.go("")
	a.redraw()
	check(row.text!="","resume recalls")
	for lang in 8:
		a.apply_language(lang)
		a.go("academy",12)
		a.redraw()
		await process_frame
		check(a.menu_list().size()==14 and tip.text!="" and a.menu_list()[12]!="","localized help")
	a.select()
	var saved=preload("res://scripts/journal.gd").new(fn)
	check(saved.data.get("controls_always65",false)==true,"persist")
	a.enter(1)
	a.go("")
	a.redraw()
	a.stamp+=55.
	a.redraw()
	check(row.text!="" and row.modulate.a==1.,"always")
	a.journal.data.controls_always65=false
	a.redraw()
	a.stamp+=7.
	a.redraw()
	check(row.text=="","automatic on trail")
	a.guide65.glance(.2,true)
	a.guide65.glance(.1,false)
	a.redraw()
	check(row.text=="","brief glance ignored")
	for i in 35: a.guide65.glance(.014,true)
	a.redraw()
	check(row.text!="","left hand recall on trail")
	a.guide65.glance(.01,false)
	a.stamp+=7.
	a.redraw()
	check(row.text=="","release expires")
	a.walk.goal+=1
	a.redraw()
	check(row.text!="","new objective")
	a.coach.message="TEST"
	a.redraw()
	check(row.text!="" and a.hud.labels[0].text.contains("TEST"),"stuck")
	a.coach.reset()
	a.enter(-1)
	await process_frame
	a.sound.ambience(-1)
	a.queue_free()
	await create_timer(.4).timeout
	print("Guide65 ",passed,"/",passed+failed)
	quit(int(failed>0))
