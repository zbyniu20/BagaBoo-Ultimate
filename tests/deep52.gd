extends SceneTree
const T=preload("res://scripts/trials52.gd")
const V=preload("res://scripts/valley52.gd")
const Journal=preload("res://scripts/journal.gd")
var checks:=0
var failures:=0
var a
var palms=[Vector3(-.25,1.12,-.4),Vector3(.25,1.12,-.4)]
var free=[0.,0.]
func test(ok:bool,label:String):
	checks+=1
	if not ok:
		printerr("FAIL "+label)
		failures+=1
func _initialize(): call_deferred("run")
func tick(t,h:int,d:=.05):
	var g=[float(h in [0,2]),float(h in [1,2])]
	t.step(d,palms,g,.5,true)
func solve(t):
	for j in 450:
		if t.done or t.lost: break
		tick(t,-1,.1)
		var h=t.side
		match t.id:
			0,5,30,37,55:
				if t.stage==1 and not t.lit: continue
			6:
				for k in 7: tick(t,h,.1)
				continue
			7,29: h=int(t.scratch==2+t.score%3)
			8,13,24,54: h=2
			9,11,18,22,36,51:
				if t.phase<.8 or t.phase>1.6: continue
			12,21:
				if t.elapsed<3.65: continue
				h=t.pattern[t.score]
			15:
				tick(t,h)
				tick(t,h)
				for k in 13: tick(t,2,.1)
				continue
			19,38:
				if t.calm<.61: continue
			20: h=h^int(t.score>=4)
			23,31,35,43,47: h=1-h
			25:
				if not t.stage: h=2
			27,28:
				for k in 7: tick(t,h,.1)
				continue
			50: h=t.side
		tick(t,h)
	test(t.done and not t.lost,"solve %d step %d stage %d"%[t.id,t.score,t.stage])
func manual():
	var t=T.new(13,1)
	var spread=[Vector3(-.44,1,-.4),Vector3(.44,1,-.4)]
	t.step(.01,palms,[1.,1.],0.,false)
	for k in 45: t.step(.01,spread,[1.,1.],0.,false)
	test(t.score==1,"one opening, one page")
	t.freeze()
	t.step(.01,spread,[1.,1.],0.,false)
	test(t.score==1,"tracking recovery")
	t=T.new(15,1)
	var hand=t.side
	var grip=[1.-hand,float(hand)]
	t.step(.01,palms,grip,0.,false)
	t.step(.01,spread,grip,0.,false)
	test(t.stage==2,"slide the selected book")
	for k in 11: t.step(.1,spread,[1.,1.],0.,false)
	test(t.score==1,"silent stacks brake")
	t=T.new(15,1)
	t.step(.01,palms,[1.-t.side,float(t.side)],0.,true)
	t.step(.01,palms,free,0.,true)
	test(t.stage==2,"short assist grip")

func port():
	var r=a.relay52
	var c=a.city
	var road=preload("res://scripts/harbor_map.gd").new()
	for i in 12:
		a.go("relay52",8)
		a.select()
		test(r.selected==i and not road.path(c,r.POS[i]).is_empty(),"GPS to key "+str(i))
		c.pos=r.POS[i]
		r.tick(a,.02)
		test(r.selected==-1 and a.journal.total52("harbor52_")==i+1,"collect key "+str(i))
	test(not r.can_cut(a),"no bypass before mission")
	c.home()
	c.action("mission",7)
	c.pos=c.SITES[7][0]
	for k in 10: c.tick(.1,0.,0.,true)
	test(r.can_cut(a),"card and keys authorize switch")
	a.go("relay52",9)
	a.select()
	test(not c.quiet_vault52,"switch range")
	c.pos=r.POS[0]
	a.select()
	test(c.quiet_vault52,"switch")
	c.pos=c.SITES[7][1]
	for k in 18: c.tick(.1,0.,0.,true)
	test(not c.chasing and c.seals==3 and not c.quiet_vault52,"silent second stage")
	c.reset_job()

func wardrobe():
	var w=a.deep52.locker
	var count=0
	for k in 6:
		a.go("deep52",9)
		a.select()
		a.cursor=k
		a.select()
		test(a.deep52.section==11 and a.menu_list().size()==w.TOTAL[k]+1,"wardrobe "+str(k))
		for i in w.TOTAL[k]:
			a.cursor=i+1
			a.redraw()
			test(is_instance_valid(w.preview) and w.preview.get_child_count()==1,"merged preview "+str(count))
			count+=1
		a.select()
		test(w.worn(a.journal,k)==w.TOTAL[k]-1,"equip local "+str(k))
	test(count==249,"local wardrobe")
	a.gallery.open(a.world,a.crew,a.rig)
	w.mirror(a)
	a.go("mirror")
	a.go("top")
	test(is_instance_valid(w.display) and w.cuffs.size()==2,"station and wrists")
	var portable=JSON.parse_string(preload("res://scripts/vault30.gd").body(a.journal.data))
	test(portable.has("signals52") and portable.has("look52_4") and portable.has("cargo52"),"portable fields")

func island_paths(v):
	# Reachable cells at one metre spacing, including all transfer bridges.
	var grid=AStarGrid2D.new()
	grid.region=Rect2i(-30,-30,253,125)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for x in range(-30,223):
		for z in range(-30,95):
			if not v.clear(Vector3(x,0,z)): grid.set_point_solid(Vector2i(x,z))
	for k in 8:
		for j in 8:
			var p=V.center(k)+(V.SPOTS[j]+Vector3.BACK*2 if j<5 else V.hollow(k,j-5))
			var at=Vector2i(roundi(p.x),roundi(p.z))
			test(not grid.get_id_path(Vector2i.ZERO,at).is_empty(),"walkable "+str(k)+"/"+str(j))
	test(not v.clear(Vector3(32,0,-12)) and v.clear(Vector3(32,0,0)),"bridge boundary")

func run():
	manual()
	var fn="user://trial-52-"+str(OS.get_process_id())+"-"+str(randi())
	a=preload("res://scenes/station.tscn").instantiate()
	a.journal=Journal.new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.enter(-1)
	var s=a.deep52
	var old=a.journal.stars()
	test(T.TITLES.size()==56 and T.GOALS.size()==56 and T.BRIEF.size()==56,"catalogue")
	a.go("top")
	a.select()
	a.cursor=a.GROUPS[0].find(50)
	a.select()
	test(a.panel=="deep52","menu entry")
	for i in 56:
		a.go("deep52",0 if i<36 else (1 if i<53 else 2))
		a.select()
		a.cursor=i-s.START[s.section]
		a.select()
		if i==52: a.select()
		test(a.panel=="voyage52" and s.trial.id==i,"trial "+str(i))
		for step in 3:
			s.step(a,.016,palms,free,[true,true],Vector2.ZERO,false)
			a.redraw()
		s.step(a,.016,palms,free,[false,true],Vector2.ZERO,false)
		s.step(a,.016,palms,free,[true,true],Vector2.ZERO,false)
		if i!=52:
			for roll in [1,4,2367]: solve(T.new(i,roll))
		if i==0:
			for j in 3:
				for x in [[1.,0.],free,[0.,1.],free]: s.step(a,.02,palms,x,[true,true],Vector2.ZERO,false)
			test(a.journal.has52("trial52_0"),"reward")
			var earned=a.journal.xp()
			s.step(a,.01,palms,free,[true,true],Vector2.ZERO,true)
			test(s.trial.score==0 and not s.trial.done,"replay")
			for j in 3:
				for x in [[1.,0.],free,[0.,1.],free]: s.step(a,.02,palms,x,[true,true],Vector2.ZERO,false)
			test(s.trial.done and a.journal.xp()==earned,"reward once")
		a.parent_menu()
		test(a.panel=="choice52" and not s.root and a.world.visible,"cleanup "+str(i))
		a.parent_menu()
	test(a.journal.stars()==old,"classic stars")
	for i in 7:
		s.section=9
		a.go("choice52",i)
		a.select()
		for pin in s.pins:
			test(not s.nav.get_id_path(Vector2i.ZERO,s.grid_point(pin.position)).is_empty(),"path to objective")
			s.arena_pos=pin.position-Vector3.UP
			s.chase(a,.01,Vector2.ZERO,true)
		test(s.trial.done,"gate "+str(i))
		s.trial.done=false
		s.trial.time=.001
		s.chase(a,.01,Vector2.ZERO,false)
		test(s.trial.lost and not s.trial.done,"timeout")
		a.parent_menu()
	for k in 8:
		a.go("deep52",3)
		a.select()
		a.cursor=k
		a.select()
		var v=s.valley
		test(v!=null and v.tile==k,"island")
		if k==0: island_paths(v)
		for i in [3,4,0,1,2]:
			var pos=V.center(k)+V.SPOTS[i]+Vector3(0,a.offset,1.6)
			test(v.clear(pos),"reach "+str(k*5+i))
			a.rig.position=pos
			v.step(a,s.root,.02,Vector2.ZERO,free,false)
			v.step(a,s.root,.02,Vector2.ZERO,free,true)
			if i==2:
				for j in 4:
					var z=(v.mission+i+k)%2
					v.step(a,s.root,.02,Vector2.ZERO,free,false)
					v.step(a,s.root,.02,Vector2.ZERO,[1.-z,float(z)],false)
			if i<3: test(a.journal.has52("repair52_"+str(k*3+i)),"job "+str(k*3+i))
			a.redraw()
		for j in 3:
			var spot=V.center(k)+V.hollow(k,j)+Vector3.UP*(a.offset-1.14)
			test(v.clear(spot) and v.seek(a,spot) and not v.seek(a,spot),"secret once")
		for id in 24:
			v.equipped=id
			v.cooldown=0.
			v.activate(a)
			test(v.cooldown>0.,"tool")
		test(v.gates[k].visible,"transit ready")
		a.rig.position=V.center(k)+V.SPOTS[0]+Vector3(0,a.offset,1.6)
		s.step(a,.01,palms,free,[true,true],Vector2.ZERO,false)
		s.step(a,.01,palms,free,[true,true],Vector2.ZERO,true)
		test(v.tile==(k+1)%8 and v.cache.size()<=4,"transit and streaming")
		a.parent_menu()
		test(a.env.fog_enabled==s.old_fog and is_equal_approx(a.env.fog_density,s.old_density),"restore environment")
	test(a.journal.total52("repair52_")==24 and a.journal.total52("craft52_")==16 and a.journal.total52("find52_")==40,"island totals")
	test(a.journal.total52("secret52_")==24,"all secrets")
	wardrobe()
	var restored=Journal.new(fn)
	test(restored.total52("repair52_")==24 and restored.has52("trial52_0"),"reload")
	for i in [0,1,2,3,4,5,6,9]:
		s.section=i
		a.go("choice52")
		for j in a.menu_list().size():
			a.cursor=j
			test(s.detail(a)!="","details")
	a.go("")
	for id in [-1,1,16,53,36]:
		if id==36: a.journal.mark("lock6")
		a.enter(id)
		a.go("")
		a.relay52.open(a)
		test(a.panel=="relay52","relay "+str(id))
		for j in 11:
			a.cursor=j
			a.redraw()
		a.parent_menu()
		if id==36: port()
		if id==53:
			a.hunt.tick(a,.01,Vector2.ZERO,palms,free,[true,true])
			test(is_instance_valid(a.hunt.trace52) and a.hunt.trace52.visible,"island clue")
	a.enter(-1)
	a.free()
	await create_timer(.48).timeout
	for suffix in ["",".cfg",".reserve",".bak",".new"]: if FileAccess.file_exists(fn+suffix): DirAccess.remove_absolute(fn+suffix)
	print("Deep52 ",checks-failures,"/",checks)
	quit(int(failures>0))
