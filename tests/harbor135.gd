extends "heist101.gd"
const Port=preload("res://scripts/harbor135.gd")
const Grid=preload("res://scripts/blackout109.gd")

func schedules():
	for i in 3:
		for seed_id in 10:
			var blocked=0
			for r in 6:
				var previous=Vector3.ZERO
				var stopped=0
				for second in 241:
					var at=Port.position_at(i,r,seed_id,3+seed_id%4,second)
					if not C.passage(at,true,true): blocked+=1
					if second and at.distance_to(previous)>2.6: blocked+=1
					stopped=stopped+1 if previous==at else 0
					if stopped>10: blocked+=1
					previous=at
			ck(blocked==0,[i,seed_id,blocked])
func districts():
	for i in 3:
		for end in 4:
			for cut in 3:
				for side in [1,2]:
					var g=Grid.new()
					g.setup(a.journal,i)
					var balance=a.city.coins
					var command=[1,4,2,3][end]
					for step in 3:
						if cut==step:
							var again=Grid.new()
							again.setup(J.new(fn_record),i)
							ck(again.state==g.state,"restore")
							g=again
						var approach=g.spot()+Vector3.RIGHT*(2 if side==1 else -2)
						ck(C.passage(approach,true,true) and approach.distance_to(g.spot())<4,"pavement")
						a.city.speed=.5 if end==2 and step==2 else 0.
						var action=[1+end/2,1+end%2,command][step]
						ck(g.act(a,action,action,.5,true),"commit")
					ck(a.city.coins==balance+(90 if cut==0 and side==1 else 0),"single reward")
					ck(Port.current(a.journal,i)==3+end,"active")
		a.city.pos=Port.post(i)
		var sim=a.street.harbor
		sim.tick(a,.05)
		ck(sim.group.size()==6,"six actors")
		a.paused=true
		sim.tick(a,1.)
		ck(Port.seconds(a.journal,i)==600,"pause")
		a.paused=false
		for sec in 600: sim.tick(a,1.)
		ck(Port.current(a.journal,i)==0 and a.journal.data["outcome109_"+str(i)]==6,"expiry")
func drives():
	for index in 100:
		var i=index%3
		var point=Port.post(i)+Vector3.FORWARD*(12*(index%4))
		a.journal.data["power135_"+str(i)]=100
		a.journal.data["outcome109_"+str(i)]=3 if index%2==0 else 6
		a.street.restore_grid(a.world)
		a.city.pos=point
		a.city.time=120. if (index/2)%2 else 0.
		var road=a.street.traffic
		for k in 60:
			a.city.pos.x+=.12
			road.tick(a,.033,false)
		ck(road.outage135==(index%2==1) and C.passage(a.city.pos,true,true),"road")
func jobs():
	for id in 3:
		for branch in [1,2]:
			for power in [3,6]:
				for split in [false,true]:
					a.enter(36)
					if not a.city.foot: a.city.action("park",0)
					var area="2" if id==0 else "1"
					a.journal.data["power135_"+area]=100
					a.journal.data["outcome109_"+area]=power
					ck(v.start(a,7,id),"start")
					v.heist101.special=true
					ck(walk(v.goal),"start on foot")
					tap(branch)
					for index in range(1,5):
						ck(walk(v.goal),"objective")
						if split: tick()
						for t in 140:
							if v.step!=index: break
							match id:
								0:
									var tape=[1,2,2,1] if index%2 else [2,1,1,2]
									if branch==2:
										tape[0]=3-tape[0]
										tape[3]=3-tape[3]
									tap(tape[v.heist101.count])
								1:
									if split and t==0:
										tap(1)
										tap(2)
									tap(4)
								2: tick(1 if v.heist101.pressure<index*20 else 0)
						ck(v.step==index+1,[id,index,v.desc])
						if bad: return
					ck(not v.active and a.journal.has("voy80_7_"+str(id)) and J.new(fn_record).data.has("time_special110_"+str(id)),"complete")
					v.leave(a)
func run():
	schedules()
	a=preload("res://scenes/station.tscn").instantiate()
	fn_record="user://harbor135-"+str(randi())
	a.journal=J.new(fn_record)
	a.medal=preload("res://scripts/medal.gd").new(fn_record+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.journal.mark("lock6")
	a.enter(36)
	w=a.waves
	v=w.v
	if not a.city.foot: a.city.action("park",0)
	districts()
	drives()
	if not bad: jobs()
	for n in a.find_children("*","",true,false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream=null
	await create_timer(.4).timeout
	a.free()
	await process_frame
	print("PORT135 ",checks-bad,"/",checks," m=",metres)
	quit(int(bad>0))
