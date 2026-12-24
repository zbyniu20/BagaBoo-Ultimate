extends "continuity.gd"
const Coast=preload("res://scripts/coast.gd")
const GPS=preload("res://scripts/harbor_map.gd")
var nav=GPS.new()
func run():
	boot()
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var b=app.street.board
	var patterns:={}
	var starts:=[Vector3(-348,0,36),Vector3(348,0,36),Vector3(-348,0,-420),Vector3(348,0,-420),Vector3(-72,0,-48),Vector3(84,0,-36),Vector3.ZERO]
	for i in 9: starts.append(app.street.night.hub(i))
	for start in starts:
		for n in 6:
			app.journal.data.runs33=n
			c.flooded=n%2!=0
			for i in [2,3,4,5]:
				c.foot=false
				c.pos=start
				b.choose(app,i)
				check(b.job==i+1,"side job")
				for phase in b.ORDER[b.job].size():
					b.phase=phase
					b.begin_step(app)
					if b.step==b.DRIVE: patterns[str(b.checkpoints)]=true
					for at in (b.checkpoints if b.step==b.DRIVE else [b.target]):
						c.foot=b.step==b.SEARCH
						var path=nav.path(c,at)
						var desc="%s %d → %s"%[start,b.step,at]
						check(not path.is_empty() and path[-1]==GPS.point(GPS.tile(at)),"GPS "+desc)
						check(c.clearance(at,0.) and Coast.passage(at,c.foot,c.flooded),"target "+desc)
						if b.step==b.HUNT:
							b.gear.begin(at,0)
							for ghost in b.gear.bodies:
								var foot=ghost.position*Vector3(1,0,1)
								check(Coast.passage(foot,true,c.flooded) and Coast.sight(at,foot),"ghost "+desc)
						c.pos=at
				b.cancel(c)
		await process_frame
	check(patterns.size()>=6*9,"different deliveries")
	c.home()
	b.choose(app,5)
	for i in 3:
		c.impact=3.1
		b.tick(app,1.6,false)
	c.impact=0.
	check(b.job==-1 and not c.reserved33,"fragile freight failure")
	b.choose(app,2)
	b.phase=1
	b.begin_step(app)
	c.pos=b.patrol.position
	for i in 58: b.tick(app,.05,false)
	check(b.job==-1 and not c.reserved33,"patrol capture")
	print("District routes ",passed,"/",passed+failed," delivery routes ",patterns.size())
	app.queue_free()
	await create_timer(.4).timeout
	quit(int(failed>0))
