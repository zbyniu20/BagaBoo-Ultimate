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
		if i==3:
			t.pos=City.SITES[3][0]
			check(t.tick(.05,0,0,false)=="" and not t.seals,"heist order")
		for index in ([2,0,1] if i==3 else range(City.SITES[i].size())):
			var p=City.SITES[i][index]
			check(t.road(p),"site accessible")
			t.pos=p
			check(t.tick(.05,0,0,false)=="cargo","trigger")
		if i==2:
			t.pos=Vector3.ZERO
			check(t.tick(.05,0,0,false)!="deliver" and t.chasing,"no police in garage")
			t.pos=Vector3(120,0,0)
			for k in 45: t.tick(.1,0,0,false)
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
	t.home()
	t.time=0
	t.action("mission",4)
	check(t.deadline==90 and t.hint(0).contains("0/3"),"sirens")
	for site in City.SITES[4]:
		t.pos=site
		check(t.tick(.1,0,0,false)=="cargo","siren")
	t.pos=Vector3.ZERO
	check(t.tick(.1,0,0,false)=="deliver" and t.paid==11,"black tide")
	t.action("mission",5)
	var lie=t.target()
	for i in 130: t.tick(1./60,0,0,true)
	var real=t.target()
	check(real!=lie and t.deciphered,"radio reveal")
	t.pos=lie
	check(t.tick(.1,0,0,false)=="decoy" and t.chasing,"false fare")
	t.pos=real
	check(t.tick(.1,0,0,false)=="cargo" and not t.chasing,"true fare")
	t.pos=Vector3.ZERO
	check(t.tick(.1,0,0,false)=="deliver" and t.paid==12,"passenger")
	t.action("mission",6)
	for i in 2:
		t.pos=City.SITES[6][2]
		check(t.tick(.1,0,0,false)=="cargo" and t.target()==Vector3.ZERO,"convoy cargo")
		t.pos=Vector3.ZERO
		check(t.tick(.1,0,0,false)==("banked" if i==0 else "deliver"),"points")
	check(t.last_score==[0,6,0] and t.missions==63,"match")
	copy.restore(t.config())
	check(copy.missions==63,"six medals")
	t.action("mission",6)
	t.deadline=18
	check(t.tick(.01,0,0,false)=="lost","clock")
	print("Six vehicles, garage, six contracts, failures ",failures)
	quit(int(failures>0))
