extends "view145.gd"
func pictures():
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var f=app.street.ferry
	c.foot=false
	c.pos=f.DOCK[0]
	c.yaw=0.
	for i in 145: app.city_tick(.05,Vector2.ZERO,true)
	assert(f.crossing)
	app.cam.global_position=c.pos+Vector3(1.,2.,3.)
	app.cam.look_at(c.pos+Vector3(0,0,-1.))
	await pic("ferry160")
	app.enter(36)
	c=app.city
	c.foot=true
	c.pos=app.street.harbor.post(0)
	for i in 6: app.city_tick(.05,Vector2.ZERO,false)
	var pos=app.street.harbor.group[2].position
	app.cam.global_position=pos+Vector3(2.,1.62,3.8)
	app.cam.look_at(pos+Vector3.UP*1.35)
	await pic("jobs160")
