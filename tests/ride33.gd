extends "continuity.gd"
# Drive away from the garage at walking speed, pick up a witness, then
# reverse along the quay. Never change the position, speed or heading directly.
var bumps:=0
func drive(reverse:bool):
	var c=app.city
	var b=app.street.board
	for i in 1200:
		if b.job<0: break
		var distance=c.pos.distance_to(b.target)
		var heading=Vector3.FORWARD.rotated(Vector3.UP,c.yaw)
		var sign_dir=-1. if reverse else 1.
		var turn=heading.signed_angle_to(c.pos.direction_to(b.target)*sign_dir,Vector3.UP)
		var brake=distance<.92
		app.city_tick(1./30.,Vector2(clampf(-turn*3.*sign_dir,-1.,1.),sign_dir*.23),brake)
		if c.impact>0.: bumps+=1
		if brake and absf(c.speed)<.04: break
	check(c.pos.distance_to(b.target)<2.6,"arrival "+str(c.pos))
func run():
	boot()
	app.journal.mark("lock6")
	app.enter(36)
	var b=app.street.board
	var c=app.city
	var initial=c.coins
	b.choose(app,4)
	drive(false)
	app.city_action("park")
	check(c.foot,"park at witness")
	app.street.use(app)
	check(b.passenger,"pick up")
	app.city_action("park")
	check(not c.foot,"return to vehicle")
	drive(true)
	check(c.driven>53. and bumps==0,"continuous collision-free journey")
	check(b.job<0 and c.coins==initial+b.PAY[5],"paid on stopping")
	print("Ride33 ",passed,"/",passed+failed," distance ",c.driven," bumps ",bumps)
	app.queue_free()
	await create_timer(.4).timeout
	quit(int(failed>0))
