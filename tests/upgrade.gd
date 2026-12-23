extends "continuity.gd"
# Run both versions with the same isolated XDG_DATA_HOME. Never use a real save.
func run():
	var args=OS.get_cmdline_user_args()
	if args.size()!=2 or OS.get_environment("BBU_UPGRADE_QA")!="temporary":
		quit(2)
		return
	fn="user://upgrade-qa.json"
	check(ProjectSettings.get_setting("application/config/version")==args[1],"expected build")
	boot()
	if args[0]=="seed":
		check(app.zone==0 and not app.journal.has("level0"),"clean sandbox")
		app.apply_language(1)
		app.journal.data.gentle_drive=true
		app.journal.data.garage=[63,4,5,1210,7,2]
		app.journal.mark("level0")
		app.journal.mark("lock6")
		if args[1].begins_with("13."):
			app.journal.data.brass=24
			app.journal.data.mask1=2
			app.journal.mark("quay2")
		if args[1].begins_with("7.") or args[1].begins_with("13."):
			app.journal.data.blocks={"10":2,"11":3}
			app.journal.mark("film7")
			app.journal.mark("whisper1")
		if not args[1].begins_with("2."):
			app.journal.mark("wave7")
			app.journal.finish("circuit1",57.38,false,false)
		app.enter(1)
		touch()
		touch()
		check(app.journal.data.has("checkpoint") and app.journal.save(),"saved checkpoint")
	elif args[0]=="check":
		check(app.zone==-1 and app.journal.has("lock6"),"unlock survives")
		check(not app.english and app.setting("gentle_drive"),"settings survive")
		check(not app.voice.live and not app.room.guest,"no implicit connection")
		choose(20)
		check(app.walk.resumed and app.walk.goal==3 and app.walk.pos==app.walk.points[2],"resume after upgrade")
		app.enter(36)
		check(app.city.coins==1210 and app.city.vehicle==4 and app.city.owned==63,"garage")
		if OS.get_environment("BBU_WAVE_QA")=="1":
			check(app.world.tour.count==1 and app.journal.best("circuit1")!="—","beacon and lap")
		if OS.get_environment("BBU_PREVIOUS").begins_with("13."):
			check(app.journal.has("quay2") and app.journal.data.brass==24 and app.journal.data.mask1==2,"district and design")
		if OS.get_environment("BBU_PREVIOUS").begins_with("7.") or OS.get_environment("BBU_PREVIOUS").begins_with("13."):
			check(app.phone.album==1 and app.journal.has("whisper1"),"album and passage")
			app.enter(42)
			check(app.hunt.tiles.get(10)==2 and app.hunt.tiles.get(11)==3,"solo board")
		check(app.journal.save(),"can resave")
	else: check(false,"unexpected mode")
	app.queue_free()
	await create_timer(.36).timeout
	print("Upgrade ",args," ",passed,"/",passed+failed)
	quit(int(failed>0))
