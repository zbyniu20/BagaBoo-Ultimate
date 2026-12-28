extends "heist101.gd"
const Echo=preload("res://scripts/encounters107.gd")
const Grid=preload("res://scripts/blackout109.gd")
const Bonus=preload("res://scripts/pilot110.gd")

func press(e,p=0,x=0.,n=1):
	for t in n: e.simulate(.02,p,x)
func solve_echo(e,k,b):
	press(e)
	press(e,b)
	press(e)
	var sign_x=-1. if b==1 else 1.
	match k:
		0:
			for i in 3:
				press(e,b)
				press(e)
		1: press(e,b,0.,32); press(e)
		2: press(e,b,0.,28); press(e,0,0.,25)
		3:
			for item in [b,3-b,3-b,b]:
				press(e,item)
				press(e)
		4:
			press(e,0,sign_x,33)
			for i in 60:
				press(e,0 if e.warning>0 else b)
				if e.victory: break
		5: press(e,b); press(e,0,0.,100); press(e,3-b)
	ck(e.victory,["victory",k,b,e.step,e.value])
func guards():
	for k in 3:
		for i in 100:
			var e=Echo.new()
			e.world=k
			press(e)
			press(e,1+(i/4)%2)
			# Vary the alert time and the player's reaction independently of the rate.
			e.cooldown=4.75-.012*i
			var dt=1./[60,72,90,120][i%4]
			for f in int(5./dt)+4:
				e.simulate(dt,0,0.)
				if e.warning>0: break
			ck(e.warning>0,"warning")
			for f in int((.013*i)/dt): e.simulate(dt,3 if k!=2 else 0,.3)
			for f in int(.32/dt): e.simulate(dt,3-e.echo if k==2 else 0,0.)
			ck(e.warning==0 and not e.faults,"safe")
			for f in int(7.5/dt): e.simulate(dt,3 if k!=2 else 0,.3)
			ck(e.faults>0,["miss",k,i])
			var before=e.faults
			for f in int(9./dt):
				if e.warning>0: break
				e.simulate(dt,0,0.)
			ck(e.warning>0,"new chance")
			for f in int(.32/dt): e.simulate(dt,3-e.echo if k==2 else 0,0.)
			ck(e.warning==0 and e.faults==before,"recovery")
func islands():
	for i in 12:
		var b=Bonus.new()
		b.n=i
		b.delta=Vector3.RIGHT*30
		for sector in 3:
			var at=b.delta*(.2+.3*sector)
			for j in 17:
				b.update(.02,at,1,[0,2-(i+sector)%2,4][i%3] if j==0 else 0,true)
		ck(b.earned==3,i)
func streets():
	a.journal.mark("lock6")
	for i in 3:
		for j in 4:
			a.enter(36)
			w.open(a,"city")
			choose(10)
			choose(i)
			ck(v.grid109!=null,"blackout entry")
			if not v.grid109: return
			if not a.city.foot: a.city.action("park",0)
			for choice in [1+j/2,1+j%2]:
				ck(walk(v.goal),[i,j,v.goal])
				tap(choice)
				var resume=Grid.new()
				resume.setup(J.new(fn_record),i)
				ck(resume.state==v.grid109.state and resume.spot()==v.goal,"reload")
			ck(walk(v.goal),[i,j,"end",v.goal])
			for t in 14:
				if not v.active: break
				tick([1,4,2,3][j],Vector3.RIGHT if j==2 else Vector3.ZERO)
			ck(not v.active and a.journal.has("outcome109_%d_%d"%[i,j+3]),[i,j,v.desc,a.city.speed])
			if bad: return
			var copy=Grid.new()
			copy.setup(a.journal,i)
			var balance=a.city.coins
			ck(copy.act(a,1+j/2,1+j/2,.02,true),"repeat branch")
			ck(copy.act(a,1+j%2,1+j%2,.02,true),"repeat decision")
			a.city.speed=.25 if j==2 else 0.
			var action=[1,4,2,3][j]
			ck(copy.act(a,action,action,.5,true) and balance==a.city.coins,"no repeat award")
	for i in 3:
		a.enter(36)
		w.open(a,"city")
		choose(11)
		choose(i)
		if not a.city.foot: a.city.action("park",0)
		ck(walk(v.goal),"first")
		tap(4)
		for index in range(1,5):
			ck(walk(v.goal),"street")
			for t in 160:
				if v.step!=index: break
				match i:
					0: tap(([1,2,2,1] if index%2 else [2,1,1,2])[v.heist101.count])
					1: tap(4)
					2: tick(1 if v.heist101.pressure<index*20 else 0)
			ck(v.step==index+1,[i,index,v.desc])
			if bad: return
		ck(not v.active and J.new(fn_record).data.has("time_special110_"+str(i)),"record")
func run():
	guards()
	islands()
	a=preload("res://scenes/station.tscn").instantiate()
	fn_record="user://crossroads-"+str(randi())+".json"
	a.journal=J.new(fn_record)
	a.medal=preload("res://scripts/medal.gd").new(fn_record+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	w=a.waves
	v=w.v
	for k in 6:
		for branch in [1,2]:
			w.open(a,"midnight")
			choose(4)
			choose(k)
			ck(a.overture!=null and a.zone==Echo.ROUTES[k],"echo entry")
			if not a.overture: quit(1); return
			a.redraw()
			solve_echo(a.overture,k,branch)
			a.overture.play(a,.02,Vector2.ZERO,[0.,0.],[true,true])
			ck(a.overture==null and a.walk.resumed and a.journal.has("echo107_%d_%d"%[k,branch]),"bonus")
			a.enter(-1)
	for code in 12:
		ck(Echo.itinerary(code).size()==3,"set")
		ck(Echo.parse_tag(Echo.tag(code))==code,"shared code")
	for token in ["E0-01-0","E1-00-0","E2-00-3","", "E1-73-4"]:
		ck(Echo.parse_tag(token)==-1,"reject")
	ck(Echo.itinerary(-1)==[] and Echo.itinerary(12)==[],"out of range")
	w.open(a,"midnight")
	choose(5)
	choose(7)
	for k in Echo.itinerary(7):
		var leg=Echo.itinerary(7).find(k)
		if leg:
			a.enter(-1)
			w.open(a,"midnight")
			choose(5)
			choose(7)
			ck(Echo.resume_leg(preload("res://scripts/journal.gd").new(a.journal.path),7)==leg,"resume disk")
			ck(a.overture.leg==leg and a.overture.world==k,"resume")
		solve_echo(a.overture,k,1)
		a.overture.play(a,.02,Vector2.ZERO,[0.,0.],[true,true])
	ck(Echo.resume_leg(a.journal,7)==0,"replay")
	ck(a.zone==-1 and a.journal.has("relay111_"+Echo.tag(7)) and not a.journal.has("lock6"),"relay")
	streets()
	for node in a.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.4).timeout
	a.free()
	await process_frame
	print("CROSSROADS ",checks-bad,"/",checks," metres ",metres)
	quit(int(bad>0))
