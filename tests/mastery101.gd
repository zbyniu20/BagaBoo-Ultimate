extends "continuity.gd"
# Exercise the race itself with bounded stick and brake input. The existing
# routes35 suite covers driving into the start ring and back into free roam.
const Drive=preload("res://scripts/drive35.gd")
const Book101=preload("res://scripts/locale_book.gd")
var d
var c

func play(i:int,master:bool,hz:int,miss:bool=false,gentle:bool=false):
	app.go("routes35",i+1)
	app.select()
	check(d.id==i and c.road35,"route selected "+str(i))
	if d.id!=i: return
	check(d.replay_goal==master and d.hint(c).contains("☆")==master,"unlock timing")
	# Production lift placement, never write vehicle coordinates or the score.
	d.launch(c,gentle)
	var dt=1./hz
	var stopping:=false
	var max_input:=0.
	var captured:=false
	for frame in range(hz*80):
		if not d.running: break
		var k:int=mini(d.gate,4)
		var lane:float=d.LANES[i][k]
		if miss and i==0: lane=lane*.54
		var error:float=lane-d.lateral
		var steer:=clampf(1.17*error-.32*d.slide,-1.,1.)
		var gas:=.55 if d.RULE[i]==2 else 1.
		if i==4 and k%2==0: gas=.43
		if i==8: gas=.45
		var remain:float=d.GATES[k]-d.along
		var brake:bool=i==1 and is_zero_approx(remain)
		if d.gate<5 and i==6 and remain<.85: gas=0.
		if master and not miss and d.SKILL[i]==Drive.Skill.GLIDE and d.gate<5 and k+1 in d.GLIDE_GATES[i]:
			if remain<c.speed*.23: gas=0.
		if master and not miss and d.SKILL[i]==Drive.Skill.STOP and d.gate==5:
			var cue=d.hint(c)
			if cue.contains(d.t(d.BRAKE_TXT)): stopping=true
			if cue.contains("☆ ✓"): stopping=false
			brake=stopping
		# Director scales the whole stick for gentle drive, including lateral input.
		var scale:=.65 if gentle else 1.
		var axis=Vector2(steer,minf(gas,scale)).limit_length(scale)
		max_input=maxf(max_input,axis.length())
		if not captured and master and not gentle and not miss and OS.get_cmdline_user_args() and ((i==1 and stopping) or (i==0 and d.gate==1 and remain<9.) or (i==3 and d.gate==2 and remain<9.)):
			# One regular city update puts the actual rig and HUD in the car.
			app.city_tick(dt,axis,brake)
			await shoot("mastery"+str(i))
			captured=true
		else: d.drive(app,dt,axis,brake)
		if frame%hz==0 and d.running: check(d.hint(c)!="","live instructions")
	check(not d.running and d.along>=d.Road.LENGTH and max_input<1.00001,"complete bounded drive "+str(i))
	if d.running:
		d.choose(app,0)
		return
	check(d.hits>=4 and (d.RULE[i]!=3 or d.elapsed<=d.deadline),"base result "+str(i))
	print("Drive101 ",i," @",hz," ",d.hits,"/5, %.2fs"%d.elapsed," ",app.flash)

func run():
	boot()
	# This suite starts at the city unlock. No route or badge is pre-filled.
	app.journal.mark("lock6")
	app.enter(36)
	c=app.city
	d=app.street.drive
	for lang in Book101.CODES:
		Book101.select(lang)
		for text in [d.CENTER_TXT,d.STOP_TXT,d.GLIDE_TXT,d.BRAKE_TXT,d.EARN_TXT,d.RETRY_TXT,d.SAVE_TXT]:
			check(text.split("|").size()==8 and not d.t(text).is_empty(),"language "+lang)
		for i in 9: check(d.challenge(i)!="","rule "+lang)
	Book101.select("en")
	for i in 9:
		var old=c.coins
		var key=d.badge(i)
		check(not app.journal.has(key) and not d.detail(app.journal,i).contains("☆"),"optional hidden")
		await play(i,false,72)
		check(c.coins==old+120 and not app.journal.has(key),"original payout")
		check(d.detail(app.journal,i).contains("☆") and d.detail(app.journal,i).contains(d.challenge(i)),"replay preview")
		if i in [0,2,3]:
			await play(i,true,72,true)
			check(not app.journal.has(key) and app.flash.contains(d.t(d.RETRY_TXT)),"optional loss preserves base")
		await play(i,true,90)
		check(app.journal.has(key) and app.flash.contains(d.t(d.EARN_TXT)),"medal "+str(i))
		var saved=Journal.new(fn)
		check(saved.has(key) and d.rows(saved)[i+1].begins_with("★"),"durable star "+str(i))
		check(c.coins==old+120 and saved.data.garage[3]==c.coins,"no extra money")
		await process_frame
	var balance=c.coins
	for i in 9:
		await play(i,true,72,false,true)
		check(app.flash.contains("★ ✓") and not app.flash.contains(d.t(d.EARN_TXT)),"gentle replay "+str(i))
	await play(8,true,72)
	check(c.coins==balance and not app.flash.contains(d.t(d.EARN_TXT)),"no duplicate")
	check(app.journal.total("road35_")==9 and app.journal.total("mastery101_")==9,"independent totals")
	print("Mastery101 ",passed,"/",passed+failed)
	app.queue_free()
	await create_timer(.4).timeout
	quit(int(failed>0))
