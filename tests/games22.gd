extends "ultimate.gd"
const T=preload("res://scripts/wire_text.gd")
const S=preload("res://scripts/last_run.gd")
func run():
	var fn:="user://games22-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	choose(46)
	var h=app.hunt
	check(h.pursuit and h.keeper,"role")
	for t in 1000:
		h.solo(.08)
		if h.phase==3: break
	check(h.step==3 and h.winner==2,"runner AI")
	for t in 65: h.solo(.08)
	check(not h.pursuit and h.phase==2,"swap")
	app.enter(42)
	h=app.hunt
	var blocks:={}
	for i in 20: blocks[200+i]=1
	h.apply_blocks(app.world,blocks,h.revision+1)
	check(not h.test_track(),"wall")
	h.apply_blocks(app.world,{},h.revision+1)
	check(h.test_track(),"valid test")
	for t in 260:
		h.tick(app,.08,Vector2(0,-1 if h.split else 1),[],OPEN,[false,false])
		if not h.trial: break
	check(h.split and not h.trial and h.lap>9,"finish")
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var races=app.world.tour
	var j=app.journal
	c.pos=Vector3.ZERO
	check(races.start(5,c),"cup")
	for tick in 6000:
		c.pos=c.pos.move_toward(races.target(),1.)
		c.speed=4. if races.mode==2 else 0.
		var event=races.tick(app.world,j,c,false,.1,[],[false,false])
		if event=="finish": break
	check(j.has("series22") and j.best("series22")!="—","series")
	check(j.total("circuit")==3,"all races")
	var earned=j.stars()
	c.pos=Vector3.ZERO
	races.start(1,c)
	for tick in 40: races.tick(app.world,j,c,false,.1,[],[false,false])
	check(races.pace.ghost.visible and j.stars()==earned,"ghost")
	races.end()
	check(not races.pace.valid([[1,2,"bad"]]),"bad ghost")
	var os=app.street.night
	for id in T.BOOK:
		var words=T.BOOK[id].split("|")
		check(words.size()==8 and not words.has(""),id)
	for locale in 8:
		app.apply_language(locale)
		for page in os.APPS.size():
			os.page=page
			for i in os.rows(app).size():
				app.go("handset",i)
				for line in os.screen.lines:
					if line.visible:
						for row in line.text.split("\n"):
							check(os.screen.measure(row,line.font_size)*line.pixel_size<=.777 and "|" not in row,"bounds")
				var label=os.screen.lines[6]
				var height=(ThemeDB.fallback_font.get_height(label.font_size)+label.line_spacing)*label.pixel_size*label.text.split("\n").size()
				check(label.position.y-height*.5>-.749 and label.position.y+height*.5<-.48,"caption card")
	app.go("handset")
	app.notice("Zadanie zostało przerwane. Wróć do portu i odszukaj pojazd.","Activity interrupted. Return to the port and find your vehicle.")
	app.redraw()
	check("\n" in os.screen.lines[6].text,"long caption wraps")
	app.apply_language(0)
	app.enter(-1)
	app.queue_free()
	await create_timer(.35).timeout
	for ext in ["",".cfg",".bak",".new"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Games22 ",passed,"/",passed+failed)
	quit(int(failed>0))
