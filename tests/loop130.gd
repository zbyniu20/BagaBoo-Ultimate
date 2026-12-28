extends "itch82.gd"
const Rail130=preload("res://scripts/last_train.gd")
func frame130(inputs):
	for i in 2:
		var g=games[i]
		var v=g.waves.v
		var n=g.waves.net
		if v.active:
			var dir=inputs[i][0]-v.pos
			var axis=Vector2(dir.x,-dir.z).limit_length() if dir.length()>.12 else Vector2.ZERO
			v.time+=.02
			v.train.tick(g,v,.02,axis,inputs[i][1],n)
			n.local=v.pos
			n.press=inputs[i][1]
		g.tick82(.02)
	await create_timer(.014).timeout

func run():
	var a=player(0)
	var b=player(1)
	for i in 2:
		press(a,"lan")
		press(b,"join")
	b.edit82="127.0.0.1"
	b.type82("OK")
	b.edit82=a.direct.code
	b.type82("OK")
	check(await pump(func():return games.all(func(g):return g.direct.members.size()==2 and g.waves.net.peers.size()==1)),"localhost")
	if not bad:
		for g in games:
			g.waves.mount(g)
			g.waves.begin(g,11,0)
		var t=a.waves.v.train
		var s=b.waves.v.train
		var destinations=[[Rail130.TICKET,Rail130.LEVER,4,0],[Rail130.LAMP,Rail130.LEVER,0,1],[Rail130.LAMP,Rail130.LEVER,1,0],[Vector3(-3,0,-3),Vector3(-3,0,-3),0,0],[Rail130.RIDER,Vector3(-3,0,-3),4,0],[Rail130.GATE,Rail130.GATE,4,0]]
		for d in destinations:
			for i in 250:
				await frame130([[d[0],0],[d[1],0]])
				if a.waves.v.pos.distance_to(d[0])<.24 and b.waves.v.pos.distance_to(d[1])<.24: break
			if d[0]==Vector3(-3,0,-3):
				for i in 34: await frame130([[d[0],4],[d[1],0]])
			for i in 14: await frame130([[d[0],d[2]],[d[1],d[3]]])
			print("LAN130 ",[t.phase,s.phase,t.rail,t.rescued,a.waves.v.pos,b.waves.v.pos])
		check(t.ending==1 and s.ending==1,"both rescued")
		check(a.journal.has("train105_1") and b.journal.has("train105_1"),"both journals")
	for g in games:
		g.leave82()
		for node in g.find_children("*","",true,false):
			if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
				node.stop()
				node.stream=null
	await create_timer(.35).timeout
	for g in games: g.free()
	await create_timer(.25).timeout
	print("LOOP130 ",checks-bad,"/",checks)
	quit(int(bad>0))
