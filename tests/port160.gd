extends "signal120.gd"
func run():
	seed(160)
	fixture()
	a.journal.mark("lock6")
	a.enter(36)
	var c=a.city
	var st=a.street
	var f=st.ferry
	c.foot=false
	c.pos=f.DOCK[0]
	c.yaw=0.
	for direction in 2:
		for i in 12: a.city_tick(.05,Vector2.ZERO,true)
		ck(not f.crossing,"early departure")
		for i in 16: a.city_tick(.05,Vector2.ZERO,true)
		ck(f.crossing,"departure")
		for i in 258:
			var before=c.pos
			a.city_tick(.05,Vector2.ZERO,true)
			ck(c.pos.distance_to(before)<.42,"step")
			ck(c.pos.distance_to(f.deck.position)<.01,"deck")
		ck(not f.crossing and c.pos.is_equal_approx(f.DOCK[1-direction]),"landing")
		a.city_tick(.05,Vector2.ZERO,false)
	c.foot=true
	ck(not f.available(a),"no car")
	c.foot=false
	c.job=1
	ck(not f.available(a),"job")
	c.job=0
	var b=st.life.blocks
	var j=a.journal
	c.damage34=2
	j.data.home34_0=2
	b.district=0
	ck(b.cost(c,j,0)==30 and b.cost(c,j,5)==15,"benefits")
	st.harbor.modes[0]=3
	c.pos=st.harbor.post(0)
	st.harbor.tick(a,.05)
	ck(c.damage34==1 and int(preload("res://scripts/journal.gd").new(j.path).data.get("damage34_0",0))==1,"persist repair")
	for actor in st.traffic.crowd: actor.body.hide()
	st.harbor.group[0].show()
	st.harbor.group[0].position=c.pos+Vector3.RIGHT*2.
	ck(st.life.law.eyewitness(a)==12,"resident")
	await clean()
	print("PORT160 ",checks-failed,"/",checks)
	quit(int(failed>0))
