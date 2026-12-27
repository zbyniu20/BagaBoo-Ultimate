extends SceneTree
const Party=preload("res://quest/signal_party.gd")
const Tour=preload("res://quest/tour24.gd")
const Hello=preload("res://quest/arrival.gd")
var passed=0
var failed=0
func check(ok):
	if ok: passed+=1
	else:
		failed+=1
		if failed<4: print_stack()
func _initialize():
	for n in [2,3,4,5,6,7,8,12,16,24,30]:
		var seats=[]
		var tours=[]
		var host=Hello.new()
		host.reset(990+n,true)
		for i in n:
			var seat=Party.new()
			var guest=Hello.new()
			guest.reset(990+n,false)
			if i:
				guest.answer(1,host.answer(i+1,guest.tick(10)))
				check(guest.world==host.world)
			check(seat.configure(i+1,n,host.world,100))
			seats.append(seat)
			tours.append(Tour.new())
		var p=seats[0]
		for step in 25:
			for i in range(1,n): check(seats[i].receive(1,p.state(100),100))
			for i in n:
				var peer=seats[i]
				check(peer.submit(4 if not step else peer.tone(i+1),100))
				if i:
					var req=peer.tick(101)
					check(p.receive(i+1,req,101))
					check(not p.receive(i+1,req,101))
			if not step:
				check(p.marks==(1<<n)-1)
				check(seats[-1].receive(1,p.state(101),101) and seats[-1].marks==p.marks)
				check(p.start(102))
			if step==12 and n>2:
				var standby=Party.new()
				check(standby.configure(2,n,host.world,100))
				check(standby.receive(1,p.state(111),111))
				check(standby.configure(1,n-1,9001,112,true))
				check(standby.beat==12 and standby.marks==0 and standby.mode==Party.Mode.LIVE)
				check(not standby.receive(2,p.state(115),115))
		check(p.mode==Party.Mode.WON)
		if n>=3:
			for i in n:
				if i: check(seats[i].receive(1,p.state(110),110))
				tours[i].toggle(seats[i],true)
				if i: check(tours[0].receive(p,i+1,tours[i].packet(seats[i],150),true))
			check(tours[0].votes()==n)
			var b=tours[0].packet(p,152)
			for i in range(1,n):
				check(not tours[i].receive(seats[i],1,b,false))
				check(tours[i].receive(seats[i],1,b,true) and tours[i].city)
	check(not Party.new().configure(1,31,42,0))
	print("Station52 ",passed,"/",passed+failed)
	quit(int(failed>0))
