extends SceneTree
const City=preload("res://scripts/tide.gd")
var failures:=0
func check(ok,label):
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func _initialize():
	var t:=City.new()
	check(t.action("vehicle",2)=="funds","unaffordable")
	t.coins=5000
	for i in 6:
		check(t.action("vehicle",i)=="ok" and t.vehicle==i,"purchase")
		var cash:=t.coins
		t.action("vehicle",i)
		check(t.coins==cash,"duplicate")
		t.tick(.1,1,0,false)
		check(t.speed>0,"acceleration")
		t.home()
	for i in 3: check(t.action("tune",i)=="ok","upgrade")
	var copy:=City.new()
	copy.restore(JSON.parse_string(JSON.stringify(t.config())))
	check(t.config()==copy.config(),"restore")
	check(t.action("park",0)=="ok" and t.foot,"park")
	t.pos=Vector3.BACK*3
	check(t.action("park",0)=="walk","range")
	t.home()
	for i in range(1,4):
		t.action("mission",i)
		for p in City.SITES[i]:
			check(t.road(p),"site accessible")
			t.pos=p
			check(t.tick(.05,0,0,false)=="cargo","trigger")
		t.pos=Vector3.ZERO
		check(t.tick(.05,0,0,false)=="deliver","bank")
	check(t.missions==7 and t.wins==3,"all jobs")
	t.action("mission",2)
	t.pos=City.SITES[2][0]
	for k in 600: t.tick(.01,0,0,false)
	check(t.loss==1 and t.job==0,"interception")
	t.home()
	t.pos=Vector3(0,0,-36)
	t.time=70
	check(t.tick(.01,0,0,false)!="water","amphibian")
	print("Six vehicles, garage, 3 contracts, failures ",failures)
	quit(int(failures>0))
