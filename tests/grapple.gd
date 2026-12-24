extends SceneTree
const Walk=preload("res://scripts/walk.gd")
var errors:=0
func verify(condition: bool, message: String):
	if not condition:
		printerr("FAIL "+message)
		errors+=1

func _initialize():
	for hz in [45,72,90,120]:
		var w=Walk.new("NN",0,1)
		w.pos=Vector3(.6,0,-1.21)
		var dt: float=1./hz
		var g=w.gear
		var hands:=[Vector3(.34,1.58,-.24),Vector3.ZERO]
		for i in hz+1:
			hands[0].y=1.58-i*dt
			w.pull(hands,[1.,0.],[true,true],dt)
			w.move(dt,Vector3.ZERO,[null,null])
		verify(absf(w.lift-1)<.01 and g.hanging,"climb")
		hands[1]=Vector3(.34,1.52,-.24)
		w.pull(hands,[1.,1.],[true,true],dt)
		verify(g.carrying==1,"lens")
		w.pull(hands,[1.,1.],[false,true],dt)
		verify(not g.hanging and is_zero_approx(w.flight),"tracking loss")
		for i in hz: w.move(dt,Vector3.ZERO,[null,null])
		verify(w.lift==0,"land")
		w.pos=Vector3(-.51,0,0)
		hands[1]=Vector3(-.33,1.12,-.32)
		w.pull(hands,[0.,0.],[true,true],dt)
		verify(g.installed,"socket")
		w.pos=Vector3(1.22,0,-2)
		w.lift=.38
		w.move(dt,Vector3.RIGHT*dt*3,[null,null])
		verify(g.bounce.is_zero_approx() and w.pos.x<=1.225,"no invisible rebound with tracked palms")
		w.release()
		w.move(dt,Vector3.RIGHT*dt*3,[null,null])
		verify(g.bounce.x<0 and w.pos.x<=1.225,"rebound")
		w.fail()
		verify(g.bounce.is_zero_approx() and not g.hanging,"reset")
		w.pull([Vector3.UP*.59,Vector3.UP],[1.,0.],[true,false],dt)
		w.pull([Vector3.UP*.59-Vector3.UP*2.7*dt,Vector3.UP],[1.,0.],[true,true],dt)
		verify(w.flight>0,"jump")
	print("Climbing 4 rates, failures ",errors)
	quit(int(errors>0))
