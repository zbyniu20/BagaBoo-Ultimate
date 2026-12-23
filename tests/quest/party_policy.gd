extends SceneTree
# Seeded virtual network, deterministic time, no vendor services or wall sleeps.
const Party=preload("res://quest/signal_party.gd")
const Arrival=preload("res://quest/arrival.gd")
var failures:=0
var checks:=0
var sent:=0
var lost:=0
var duplicates:=0
var stale:=0
var rng=RandomNumberGenerator.new()

func check(ok,label):
	checks+=1
	if not ok:
		failures+=1
		if failures<=10: printerr("FAIL ",label)
func _initialize(): call_deferred("run")

func send(queue,t,sender,receiver,b,delay,loss):
	sent+=1
	if rng.randi_range(0,99)<loss:
		lost+=1
		return
	var due_time=t+delay+rng.randi_range(-40,40)
	queue.append([due_time,sender,receiver,b])
	if sent%7==0:
		duplicates+=1
		queue.append([due_time+300,sender,receiver,b])

func play(n,gen,delay,loss):
	var players=[]
	for i in n:
		var g=Party.new()
		check(g.configure(i+1,n,gen,0),"admit")
		players.append(g)
	var host=players[0]
	var q=[]
	var complete=0
	var old=host.state(0)
	for t in range(0,140000,40):
		# Deliver all due traffic in reverse insertion order, including late duplicates.
		for k in range(q.size()-1,-1,-1):
			var m=q[k]
			if t<m[0]: continue
			if not players[m[2]-1].receive(m[1],m[3],t): stale+=1
			q.remove_at(k)
		if host.mode==Party.Mode.WAIT and host.marks==host.full(): check(host.start(t),"start")
		for p in players:
			if p.mode==Party.Mode.LIVE: p.submit(p.tone(p.me),t)
			elif p.mode==Party.Mode.WAIT: p.submit(4,t)
			var b=p.tick(t)
			if not b.size(): continue
			if p.me==1:
				for id in range(2,n+1): send(q,t,1,id,b,delay,loss)
			else: send(q,t,p.me,1,b,delay,loss)
		if players.all(func(p): return p.mode==Party.Mode.WON):
			complete=t
			break
	check(complete>0,"all complete")
	for p in players:
		check(p.completed==1 and p.beat==24 and p.strikes==0 and host.revision==p.revision,"agreement")
		check(not p.receive(1,old,complete),"old snapshot")
	for p in players:
		p.submit(4,complete)
		if p.me>1: host.receive(p.me,p.request,complete)
	check(host.start(complete+1),"rematch")
	check(not host.receive(2,players[1].request,complete+1),"old ready")
	for p in players:
		if p.me!=1:
			check(not p.receive(2,host.state(complete+2),complete+2),"non owner")
			check(p.receive(1,host.state(complete+2),complete+2) and p.round_id==2,"restart state")
	for p in players:
		p.configure(p.me,n,gen+1000,complete+2)
		check(not p.receive(1,old,complete+3),"room isolation")
	return complete

func run():
	rng.seed=20261223
	var total=0
	var slow=0
	for n in range(2,7):
		for delay in [50,150,300]:
			for loss in [1,3,5]:
				total+=1
				slow=maxi(slow,play(n,total,delay,loss))
	var newcomer=Arrival.new()
	var owner=Arrival.new()
	owner.reset(777,true)
	newcomer.reset(777,false)
	var delayed=owner.answer(2,newcomer.tick(0))
	newcomer.reset(777,false)
	newcomer.answer(1,delayed)
	check(newcomer.world==0,"old handshake after return")
	var response=owner.answer(2,newcomer.tick(500))
	newcomer.answer(3,response)
	check(newcomer.world==0,"wrong owner")
	newcomer.answer(1,response)
	check(newcomer.world==owner.world,"handshake")
	var h=Party.new()
	check(not h.configure(7,7,23,0) and not h.configure(7,6,23,0),"seventh")
	h.configure(1,2,23,0)
	h.marks=h.full()
	h.start(0)
	h.submit((h.tone(1)+1)%4,100)
	check(h.strikes==1,"wrong answer")
	h.tick(30200)
	h.tick(60300)
	check(h.mode==Party.Mode.LOST,"deadline loss")
	h.marks=h.full()
	check(h.start(60400),"recover from loss")
	h.beat=8
	h.configure(1,3,91,60600,true)
	var late=Party.new()
	late.configure(3,3,91,60600)
	check(late.receive(1,h.state(60600),60700) and late.beat==8 and late.marks==0,"late join")
	print("Party23 ",checks-failures,"/",checks," cases ",total," worst virtual ms ",slow," sent/drop/duplicates/ignored ",[sent,lost,duplicates,stale])
	quit(int(failures!=0))
