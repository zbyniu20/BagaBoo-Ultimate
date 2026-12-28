extends SceneTree
const Journal=preload("res://scripts/journal.gd")
const Vault=preload("res://scripts/vault30.gd")
const Trail=preload("res://scripts/walk.gd")
const Train=preload("res://scripts/last_train.gd")
const Lang=preload("res://scripts/locale_book.gd")
var bad=0
var checks=0
func ck(ok,label):
	checks+=1
	if not ok:
		if bad<10: printerr("FAIL ",label)
		bad+=1
func _initialize(): call_deferred("run")
func hands():
	for hz in [60,72,90,120]:
		for reach in [.42,.60,.85]:
			for y in [1.01,1.42]:
				for i in 2:
					var sim=Trail.new("NN",0,1)
					var gear=sim.gear
					var hand=Vector3(0,y,-reach)
					sim.pos=gear.ROPE-Vector3(.357,0,-reach)
					var held=[0.,0.]
					held[i]=.95
					var seen=[true,true]
					var tips=[hand,hand]
					gear.update(sim,tips,held,seen,Basis.IDENTITY,1./hz)
					ck(not gear.hanging,"precise")
					gear.assist112=true
					gear.update(sim,tips,held,seen,Basis.IDENTITY,1./hz)
					ck(gear.latched[i],"near assist")
					seen[i]=false
					gear.update(sim,tips,held,seen,Basis.IDENTITY,1./hz)
					ck(not gear.hanging and sim.flight==0,"no impulse")
					seen[i]=true
					sim.motion.add_box(sim.pos+hand+Vector3.RIGHT*.17,Vector3(.04,.65,.3))
					gear.update(sim,tips,held,seen,Basis.IDENTITY,1./hz)
					ck(not gear.hanging,"blocked hand")
					var train=Train.new()
					ck(train.gesture(1,1<<i,tips,seen)==0,"neutral")
					tips[i].y-=.14
					ck(train.gesture(1,1<<i,tips,seen)==1<<i,"pull")
					seen[i]=false
					ck(train.gesture(1,1<<i,tips,seen)==0,"loss")
					seen[i]=true
					ck(train.gesture(1,1<<i,tips,seen)==0,"rebase")
func saves(path):
	var j=Journal.new(path)
	j.mark("level0")
	j.mark("lock6")
	for i in 1000:
		var old=j.snapshot()
		var index=i%3
		j.data["grid109_"+str(index)]=i%7
		j.data.last_train=i%3
		j.data["outcome109_"+str(index)]=3+i%4
		j.data.xp=i
		ck(j.commit(old),"commit")
		j=Journal.new(path)
		ck(j.has("lock6") and j.has("level0") and j.data.xp==i and j.data.last_train==i%3 and j.data["grid109_"+str(index)]==i%7,"reload")
	var a=Vault.new()
	a.attach(j)
	var old=j.snapshot()
	j.data.last_train=9
	ck(not j.commit(old) and j.data.last_train==0,"rollback")
	ck(not a.capture(j),"failed save blocks synchronization")
	j=Journal.new(path)
	a=Vault.new()
	a.attach(j)
	var peer=Journal.new(path+"-other")
	peer.mark("level19")
	var b=Vault.new()
	b.attach(peer)
	ck(a.received(j,b.pack(b.slots))=="stop" and a.status=="conflict","conflict")
	ck(a.slots.size()>0 and a.conflict.size()>0 and Journal.new(path).has("lock6") and Journal.new(peer.path).has("level19"),"both kept")
	var archive=Vault.decode(Vault.pack(Vault.combine(a.slots+a.conflict)))
	ck(archive.size()==2 and archive[0].body.contains("grid109_0") and archive[0].body.contains("last_train"),"two copies")
func run():
	hands()
	var key="user://offline114-"+str(randi())
	saves(key)
	var a=preload("res://scenes/station.tscn").instantiate()
	a.journal=Journal.new(key+"-scenes")
	a.medal=preload("res://scripts/medal.gd").new(key+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	a.waves.mount(a)
	for i in (500 if OS.get_environment("BBU_500")=="1" else 100):
		var scene=i%5
		if scene<3: a.open_echo(i%6)
		elif scene==3: a.waves.v.start(a,11,0)
		else: a.waves.v.start(a,10,i%3)
		await process_frame
		a.enter(-1)
		await process_frame
		ck(not a.overture and not a.waves.v.train and not a.waves.v.land and a.zone==-1,"unload")
		if i%10==9: print("CYCLES ",i+1," nodes ",get_node_count()," bytes ",OS.get_static_memory_usage())
	for lang in 8:
		a.apply_language(lang)
		for large in [true,false]:
			a.journal.data.large_captions101=large
			var w=a.waves
			w.open(a,"midnight")
			ck(w.rows.size()==7,"phone")
			for prompt in w.Cues.TEXT:
				ck(w.Cues.TEXT[prompt].size()==6 and (lang<2 or w.localize(prompt)==w.Cues.TEXT[prompt][lang-2]),["locale",lang,prompt])
			var echo=preload("res://scripts/encounters107.gd").new()
			for k in 6:
				echo.world=k
				for stage in 3:
					echo.branch=0 if not stage else 2
					echo.warning=2. if stage==2 else 0.
					w.caption(a,echo.cue(a))
					var bounds=w.caption_back.mesh.size
					ck(bounds.x<1.14 and bounds.y<.46,["echo",lang,k,bounds])
			w.close(a)
			w.v.start(a,11,0)
			for k in 4:
				w.v.train.phase=k
				w.v.train.rail=1 if k>=2 else 0
				w.v.train.guide(a,w.v)
				w.caption(a,w.v.desc)
				var size=w.caption_back.mesh.size
				ck(size.x<1.14 and size.y<.46 and not w.hud.text.is_empty(),["caption",lang,k,size])
			w.v.leave(a)
	for node in a.find_children("*","",true,false):
		if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
			node.stop()
			node.stream=null
	await create_timer(.3).timeout
	a.free()
	await process_frame
	print("OFFLINE114 ",checks-bad,"/",checks)
	quit(int(bad>0))
