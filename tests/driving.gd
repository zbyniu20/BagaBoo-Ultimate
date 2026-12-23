extends SceneTree
const City=preload("res://scripts/tide.gd")
var passed:=0
var failed:=0
func check(ok,label):
	if not ok:
		failed+=1
		if failed<8: printerr("FAIL ",label)
	else: passed+=1

func _initialize():
	for hz in [45,72,90,120]:
		var dt:float=1./hz
		for model in 6:
			var c=City.new()
			c.vehicle=model
			c.pos=Vector3(0,0,-6)
			c.yaw=-PI/2
			var contact:=false
			for i in hz*2:
				c.tick(dt,1.,0.,false)
				contact=contact or c.impact>1.
			check(contact and c.pos.x<2.2 and c.speed==0.,"bonnet hits first")
			check(c.clearance(c.pos,c.yaw),"body clear")
			var wall:float=c.pos.x
			for i in hz/2: c.tick(dt,-1.,0.,false)
			check(c.pos.x<wall-.35,"reverse")
			c.home()
			c.pos=Vector3(0,0,-6)
			c.yaw=-PI/2
			c.drive_step(12.,c.yaw)
			check(c.pos.x<2.2,"cannot tunnel to parallel road")
			c.home()
			for i in hz*3:
				c.tick(dt,1.,.51 if i>hz else 0.,false)
				check(c.clearance(c.pos,c.yaw),"turn clearance")
			c.home()
			for i in hz: c.tick(dt,1.,0.,false)
			for i in hz: c.tick(dt,1.,0.,true)
			check(c.speed==0,"braking")
			for sites in City.SITES:
				for p in sites:
					for turn in 8:
						check(c.clearance(p,turn*PI/4.),"mission clearance")
			c.home()
			c.pos=Vector3(0,0,-6)
			c.foot=true
			c.yaw=-PI*.37
			c.drive_step(4.,c.yaw)
			check(c.pos.z< -7.5 and c.pos.x<3.6,"walking slides along block")
	print("Driving ",passed,"/",passed+failed)
	quit(int(failed>0))
