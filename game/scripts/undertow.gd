extends "res://scripts/loft.gd"
# Each site has its own floor plan, fixtures, objective and hunting rule.
# The same graph drives construction, collisions, navigation and pursuit.
const SITES:=["Terminal Zero","Floodlight Stadium","Mercy Hospital","Afterhours Mall","The Dry Aquarium","Dead Letter Office","Kiln Nine","The Sunken Choir","The Wax Ferry","Last Transmission"]
const TASKS:=["Board the missing flight","Relight the stands","Restart the pulse","Shut the shutters","Fill the tanks","Stamp the lost mail","Cool the kilns","Tune the choir","Cast the passengers","Cut the broadcast"]
const PLANS:=[
	["11111","11101","11111","01110"],
	["11111","11011","11101","11111"],
	["10101","11111","11011","11111","01110"],
	["1111","1111","1111","0110"],
	["01110","11111","10111","11111"],
	["11111","11011","11111","01110","01110"],
	["111","111","101","111","111"],
	["00100","01110","11111","01110","01110","00100"],
	["010","111","111","111","111","010"],
	["10101","11111","01110","11111","10101","00100"]]
const COLORS:=["80caff","ff994e","74efc6","f183bb","48bee1","dbbe8c","ff6749","ab98fd","ffdb91","61e394"]
const DIR:=[Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]
const STEP:=5.
var graph:={}
var start_cell:=Vector2i.ZERO
var order:=[]
var rng:=RandomNumberGenerator.new()
var monster:Node3D
var relic:Node3D
var trace52:Node3D
var trace_cell52:=Vector2i(-1,-1)
var trace_stage52:=-1
var next_cell:=Vector2i.ZERO
var at_cell:=Vector2i.ZERO
var remembered:=Vector2i.ZERO
var alert:=0.
var effect:=-1
var next_event:=0.
var expires:=0.
var gait:=0
var skin:=0
var sense:=0
var grace:=0.
var fear:=0.
var quiet:=0.
var taps:=0
var trial27
var hits:=0
var lock=preload("res://scripts/frequency_lock.gd").new()
const Lab=preload("res://scripts/monster_lab.gd")
const Words=preload("res://scripts/wire_text.gd")
var attack:=0
var weak:=0
var training:=false
var protected_now:=false
var last_pulse:=-1.

func turn(rig,cam,angle):
	if lock.opened: lock.rotate(angle)
	else: super.turn(rig,cam,angle)

func counter(watched:bool)->bool:
	return [quiet>1.,watched,quiet<.1][weak]

func exposure(dist:float)->float:
	if protected_now: return -.87
	match attack:
		1: return 1.65 if dist<1.38 else -.5
		2: return .81 if dist<2.32 and fmod(clock,3.)<1.8 else -.53
	return 1. if dist<1.53 else -.65


func center(v:Vector2i)->Vector3:
	return Vector3(v.x-start_cell.x,0,v.y-start_cell.y)*STEP

func cell(p:Vector3)->Vector2i:
	return start_cell+Vector2i(roundi(p.x/STEP),roundi(p.z/STEP))

func connect_cells(a:Vector2i,b:Vector2i):
	graph[a].append(b)
	graph[b].append(a)

func generate(id:int,roll:int):
	rng.seed=roll
	site=id
	graph.clear()
	order.clear()
	var map=PLANS[id]
	start_cell=Vector2i(map[0].length()/2,map.size()-1)
	for y in map.size():
		for x in map[y].length():
			if map[y][x]=="1": graph[Vector2i(x,y)]=[]
	var stack:=[start_cell]
	while stack.size():
		var a=stack.back()
		var choices:=[]
		for d in DIR:
			if graph.has(a+d) and graph[a+d].is_empty(): choices.append(a+d)
		if choices.is_empty():
			stack.pop_back()
			continue
		var b=choices[rng.randi_range(0,choices.size()-1)]
		connect_cells(a,b)
		stack.append(b)
	# Concourse, stadium perimeter, ward spines, mall avenues,
	# flooded channels and furnace catwalks get different connections.
	for a in graph:
		for d in [Vector2i.RIGHT,Vector2i.DOWN]:
			if not graph.has(a+d) or a+d in graph[a]: continue
			var open:bool=rng.randf()<[.25,.25,.19,.3,.28,.05,.22,.21,.23,.11][site]
			match site:
				0: open=open or a.y==2
				1: open=open or (a.y in [0,3] if d.x else a.x in [0,4])
				2: open=open or a.x in [0,4] and d.y!=0
				3: open=open or a.y%2==0 and d.x!=0
				4: open=open or a.x in [1,3] and d.y!=0
				6: open=open or a.y in [1,3]
				7: open=open or a.x==2
				8: open=open or a.x==1 and d.y!=0
				9: open=open or a.y==3
			if open: connect_cells(a,a+d)
	# Ensure there is a second route, independent of the random tree.
	var loops:=0
	for a in graph: loops+=graph[a].size()
	loops=loops/2-graph.size()+1
	for a in graph:
		if loops>=2: break
		for delta in DIR:
			if graph.has(a+delta) and a+delta not in graph[a]:
				connect_cells(a,a+delta)
				loops+=1
				break
	var pool=graph.keys()
	pool.erase(start_cell)
	for i in 3:
		order.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))
	# A cycle elsewhere is insufficient. The last instrument must have
	# two simple paths back to the exit, even with a shared entrance hall.
	if not two_returns(order[2]):
		var choices:=pool.filter(two_returns)
		if not choices.is_empty():
			order[2]=choices[rng.randi_range(0,choices.size()-1)]
		else:
			for i in 2:
				if two_returns(order[i]):
					var old=order[2]
					order[2]=order[i]
					order[i]=old
					break
	order.append(start_cell)
	at_cell=order[1]
	next_cell=at_cell

func two_returns(origin:Vector2i)->bool:
	# Find one simple route. Look for an off-route detour that rejoins
	# it at a different vertex. This never mutates the navigation graph.
	var path:=[origin]
	while path.back()!=start_cell:
		var next:=step_to(path.back(),start_cell)
		if next==path.back(): return false
		path.append(next)
	var visited:={}
	for v in path:
		var queue:=[v]
		while not queue.is_empty():
			var at=queue.pop_back()
			for other in graph[at]:
				if other in path:
					if other!=v and at!=v: return true
				elif not visited.has(other):
					queue.append(other)
					visited[other]=true
	return false

func step_to(a:Vector2i,b:Vector2i)->Vector2i:
	if a==b: return a
	var queue:=[a]
	var first:={}
	first[a]=a
	while queue.size():
		var v=queue.pop_front()
		for n in graph[v]:
			if first.has(n): continue
			first[n]=n if v==a else first[v]
			if n==b: return first[n]
			queue.append(n)
	return a

func fixture(p:Vector3,h:String):
	preload("res://scripts/rooms64.gd").new(shell,p).ward(site,h)
	var w=shell
	match site:
		0: # Departures board and split wings
			w.block(p+Vector3.UP*2.35,Vector3(1.7,.65,.1),DARK)
			for i in 3: w.block(p+Vector3(0,2.18+.16*i,.06),Vector3(.85+.24*i,.05,.05),h)
			w.block(p+Vector3.UP,Vector3(1.7,.1,.38),h)
			w.block(p+Vector3.UP,Vector3(.27,.29,1.3),"dee6ed","gem")
		1:
			for i in 3: w.block(p+Vector3(0,.24+i*.36,-i*.38),Vector3(1.45,.46,.39),h if i%2 else DARK)
			w.block(p+Vector3.UP*1.65,Vector3(.47,.47,.47),GOLD,"gem")
		2:
			w.block(p+Vector3.UP*.71,Vector3(1.14,.28,1.75),"c6d3db")
			w.block(p+Vector3.UP*.35,Vector3(.88,.7,1.3),DARK)
			for i in 2: w.block(p+Vector3.UP*2.1,Vector3(.2,.8,.13) if i else Vector3(.8,.2,.13),RED)
		3:
			for i in 4:
				w.block(p+Vector3.UP*(.35+.51*i),Vector3(1.5,.09,.63),DARK)
				for s in [-1,1]: w.block(p+Vector3(s*.36,.57+.51*i,0),Vector3(.46,.35,.47),h if s==1 else GOLD)
		4:
			w.block(p+Vector3.UP*1.45,Vector3(1.52,2.9,1.52),"16466c","pole")
			for i in 4: w.block(p+Vector3(.23*sin(i*3),.6+i*.54,.76),Vector3(.6,.24,.14),h,"gem")
		5:
			for x in 3:
				for y in 4:
					w.block(p+Vector3(x*.52-.52,.4+y*.54,0),Vector3(.47,.48,.72),"8c5344")
					w.block(p+Vector3(x*.52-.52,.4+y*.54,.37),Vector3(.26,.06,.04),h)
		6:
			for i in 3: w.block(p+Vector3.UP*(.44+i*.82),Vector3(1.55-i*.28,.87,1.55-i*.28),"844037","pole")
			w.block(p+Vector3(0,.58,.76),Vector3(.77,.71,.12),h,"gem")
		7:
			for i in 5:
				var tall:=3.-absf(i-2)*.74
				w.block(p+Vector3(i*.31-.62,tall*.5,0),Vector3(.24,tall,.24),h,"pole")
		8:
			for i in [-1,1]:
				w.block(p+Vector3(i*.44,.92,0),Vector3(.64,1.73,.63),h,"gem")
				w.block(p+Vector3(i*.44,1.91,0),Vector3(.41,.5,.4),h,"pole")
		9:
			for i in 3:
				w.block(p+Vector3(0,.5+.87*i,0),Vector3(1.51,.85,.86),DARK)
				w.block(p+Vector3(0,.5+.87*i,.45),Vector3(1.28,.6,.05),h if i==1 else "385563")

func begin(app,id:int,roll:int):
	journal=app.journal
	generate(id,roll)
	var lab=Lab.design(journal,app.city!=null)
	skin=lab[0]
	gait=lab[1]
	sense=posmod(site+lab[2],3)
	attack=lab[3]
	weak=lab[4]
	if training: order[0]=graph[start_cell][0]
	if app.city:
		shell=preload("res://scripts/works.gd").new()
		shell.ink=app.island
		shell.cast_shadows=app.world.cast_shadows
		app.add_child(shell)
	else:
		shell=app.world
	var hue:String=COLORS[id]
	for a in graph:
		var p:=center(a)
		shell.block(p-Vector3.UP*.1,Vector3(5,.2,5),"263046" if (a.x+a.y)%2 else "29374b")
		shell.block(p+Vector3.UP*3.65,Vector3(5,.25,5),"101324")
		shell.block(p+Vector3.UP*3.5,Vector3(1.4,.07,.17),hue)
		flooring29(p,a,hue)
		preload("res://scripts/atelier52.gd").interior(shell,p,site)
		fixture(p+Vector3(-1.52,0,-1.45),hue)
		for d in DIR:
			var edge:=p+Vector3(d.x,0,d.y)*2.5
			var across:=Vector3(abs(d.y),0,abs(d.x))
			var thick:=Vector3(abs(d.x),0,abs(d.y))*.16
			if a+d not in graph[a]:
				if graph.has(a+d) and d.x+d.y<0: continue
				shell.solid(edge+Vector3.UP*1.78,across*5.+thick+Vector3.UP*3.56,"34304a")
				shell.block(edge+Vector3.UP*.25,across*4.9+thick*1.3+Vector3.UP*.08,hue)
			elif d.x+d.y>0:
				preload("res://scripts/districts53.gd").new(shell,edge,PI/2 if d.x else 0.).portal_trim(site)
				for s in [-1,1]:
					shell.solid(edge+across*1.87*s+Vector3.UP*1.75,across*1.26+thick+Vector3.UP*3.5,DARK)
				shell.block(edge+Vector3.UP*3.,across*2.6+thick+Vector3.UP,hue)
	preload("res://scripts/rooms64.gd").clinic(self)
	shell.bake()
	shell.light(hue)
	relic=shell.ink.shape(shell,center(order[0])+Vector3.UP*1.3,Vector3(.55,.85,.55),GOLD,"gem")
	# A repaired island gives a local bearing, never the position of a hideout.
	if not app.room.guest and not app.room.active and not training and preload("res://scripts/valley52.gd").new().restored(app,site%8):
		trace52=Node3D.new()
		shell.add_child(trace52)
		for s in [-1,1]:
			shell.ink.shape(trace52,Vector3(.15*s,0,0),Vector3(.066,.026,.44),"41ebc4").rotation.y=.8*s
		trace52.hide()
	lock.instrument(self)
	if not training:
		trial27=preload("res://scripts/crossing.gd").new(36+site,2,roll,center(order[2]),Vector3.FORWARD)
		trial27.gentle=app.setting("quiet_effects")
		trial27.build(shell)
		trial27.root.hide()
	monster=Node3D.new()
	shell.add_child(monster)
	var tint:String=["552943","255661","69607a"][skin]
	shell.ink.shape(monster,Vector3.UP*1.2,Vector3(.82,1.95,.57),tint,["gem","pole","box"][skin])
	for s in [-1,1]:
		shell.ink.shape(monster,Vector3(s*.55,1.18,0),Vector3(.18,1.75,.18),tint,"pole").rotation.z=.22*s
		shell.ink.shape(monster,Vector3(s*.17,1.91,.3),Vector3(.12,.17,.1),RED,"gem")
		var crest:int=preload("res://scripts/menagerie.gd").crest(journal)
		for i in crest+1:
			shell.ink.shape(monster,Vector3(s*(.19+i*.17),2.27,0),Vector3(.11,.76-i*.1,.13),preload("res://scripts/menagerie.gd").COLORS[crest],"gem").rotation.z=-.49*s
	for s in [-1,1]:
		shell.ink.shape(monster,Vector3(s*.148,1.93,.273),Vector3(.297,.22,.151),"101120","gem").rotation.z=.34*s
		shell.ink.shape(monster,Vector3(s*.164,1.904,.373),Vector3(.137,.063,.078),RED,"gem")
		shell.ink.shape(monster,Vector3(s*.488,1.571,.08),Vector3(.406,.286,.462),"382131","gem")
		for n in 3:
			shell.ink.shape(monster,Vector3(s*.692,.297,.12*(n-1)),Vector3(.113,.462-.066*n,.098),"c89a71","roof").rotation.z=PI+s*.17
		for n in 4:
			shell.ink.shape(monster,Vector3(s*.19,.963+n*.132,.269),Vector3(.352,.049,.107),"a67450","box").rotation.z=s*.31
	shell.ink.combine(monster,"undertow-%d-%d-%d"%[skin,site,preload("res://scripts/menagerie.gd").crest(journal)])
	monster.position=center(at_cell)
	next_event=rng.randf_range(7.,13.)
	grace=5.
	app.rig.rotation.y=0.
	app.rig.position=Vector3.UP*app.offset

func can(p:Vector3)->bool:
	var v:=cell(p)
	if not graph.has(v): return false
	var d:=p-center(v)
	if d.x < -.39 and d.z < -.35: return false
	if absf(d.x)>2.13 and (absf(d.z)>.94 or v+Vector2i(int(signf(d.x)),0) not in graph[v]): return false
	if absf(d.z)>2.13 and (absf(d.x)>.94 or v+Vector2i(0,int(signf(d.z))) not in graph[v]): return false
	return true

func locate():
	pass

func update_scene(dt:float):
	clock+=dt
	relic.rotation.y=clock

func tick(app,dt,axis,hands,grips,valid):
	var before:=pos
	dt=minf(dt,.08)
	super.tick(app,dt,axis,hands,grips,valid)
	if is_instance_valid(trace52):
		var here=cell(pos)
		if here!=trace_cell52 or stage!=trace_stage52:
			trace_cell52=here
			trace_stage52=stage
			trace52.visible=graph.has(here) and stage<3 and here!=order[stage]
			if trace52.visible:
				var next=step_to(here,order[stage])
				var d=center(next)-center(here)
				trace52.position=center(here)+d*.24+Vector3.UP*.055
				trace52.rotation.y=atan2(-d.x,-d.z)
	quiet=quiet+dt if before.distance_to(pos)<.002 else 0.
	if pos.distance_to(center(order[stage]))>1.55: lock.opened=false
	lock.tick(self,app,dt)
	lock.animate(self,app,dt)
	lock.bass(self,app,valid,grips)
	if trial27:
		var pending:bool=stage==2 and not trial27.solved
		trial27.root.visible=pending
		relic.visible=not pending
		if pending:
			lock.icon.hide()
			var contact:=[null,null]
			for i in 2:
				if valid[i]: contact[i]=app.rig.basis*hands[i]
			trial27.controls(app,valid)
			var mistakes:int=trial27.errors
			if trial27.update(dt,pos,contact):
				app.sound.ring(3,pos)
				grace=maxf(grace,clock+4.)
			elif trial27.errors>mistakes:
				alert=6.
				grace=clock
				remembered=cell(pos)
				app.sound.ring(0,pos)
			elif trial27.active and trial27.age<9.: grace=maxf(grace,clock+.25)
	if clock>=next_event:
		effect=rng.randi_range(0,2)
		expires=clock+4.
		next_event=clock+rng.randf_range(12.,21.)
		if not app.setting("quiet_effects"): app.sound.ring(1,monster.position)
	if clock>=expires: effect=-1
	shell.lantern.light_color=Color("f49183" if effect==0 and not app.setting("quiet_effects") else COLORS[site])
	# Visual state only. The AI reads the unchanged root transform.
	var body=monster.get_child(0)
	var tension=clampf(fear+alert*.12,0.,1.)
	if app.setting("quiet_effects"):
		body.rotation=Vector3.ZERO
		body.scale=Vector3.ONE
	else:
		body.rotation.z=.049*sin(clock*(1.66+tension*3.))
		body.rotation.x=.114*tension
		body.scale.y=.99+.024*cos(clock*2.71)-.072*tension
	var dist:=pos.distance_to(monster.position)
	var front:Vector3=-app.cam.global_basis.z
	var watched=front.dot(pos.direction_to(monster.position))>.73 and (at_cell==cell(pos) or cell(pos) in graph[at_cell])
	protected_now=counter(watched)
	var noise:=lock.sound_radius(site)*(1. if sense==0 else .7)
	var detected:bool=dist<4. or (quiet<.25 and dist<noise) or effect==0
	if site==1 and lock.echo>0.: detected=false
	if site==2 and quiet>1. and effect==2: detected=false
	if site==8 and watched and effect!=0: detected=false
	if site==6 and lock.heat>3.: detected=true
	var cue_action:=hazard29(before.distance_to(pos)/maxf(dt,.001),watched)
	cue29=cue_action
	if cue_action==1: detected=true
	if cue_action<0 and dist>2. and effect!=0: detected=false
	if site==9 and cue_action==2:
		remembered=order[(stage+1)%3]
		alert=3.
		detected=false
		grace=maxf(grace,clock+.3)
	if site==9 and clock<next_echo29-2. and quiet>.62 and dist>2.: detected=false
	if detected:
		remembered=cell(pos)
		alert=4.
	if dist<noise and clock>last_pulse+1.6:
		last_pulse=clock
		if not app.setting("quiet_effects"): app.sound.ring(site%6,monster.position)
	alert=maxf(0.,alert-dt)
	if clock<grace: return
	if monster.position.distance_to(center(next_cell))<.01:
		at_cell=next_cell
		var choices=graph[at_cell]
		next_cell=step_to(at_cell,remembered) if alert>0 else choices[rng.randi_range(0,choices.size()-1)]
	var speed:=1.02+.26*gait+.13*stage
	if sense==1 and watched: speed=0.
	if sense==2 and quiet>1. and dist>2.: speed*=.22
	if effect==1: speed*=1.6
	if effect==2: speed=0.
	if protected_now: speed*=.32
	if attack==1 and dist<4.: speed*=1.24
	if app.setting("slow_walk") or training: speed*=.52
	var aim:=center(next_cell)
	if monster.position.distance_to(aim)>.01: monster.look_at(aim,Vector3.UP,true)
	monster.position=monster.position.move_toward(aim,dt*speed)
	fear=clampf(fear+dt*exposure(dist),0.,1.)
	if fear>=1.:
		hits+=1
		fear=0.
		# Move the pursuer away, never teleport the camera.
		at_cell=start_cell if pos.length()>5. else order[1]
		next_cell=at_cell
		monster.position=center(at_cell)
		grace=clock+4.+minf(8.,hits*1.5)
		lock.opened=false
		if hits<=2: stage=maxi(0,stage-1)
		if trial27 and not trial27.solved: trial27.restart()
		taps=0
		relic.position=center(order[stage])+Vector3.UP*1.3

func action(app):
	if pos.distance_to(center(order[stage]))>1.55: return
	if stage==3:
		if training:
			if app.city: leave(app)
			else:
				app.enter(-1)
				app.go("creature",6)
			return
		var before=journal.snapshot(app.city)
		if site in [5,9]:
			journal.data["signal22_"+str(site)]=lock.outcome
			journal.data.marks["broadcast%d_%d"%[site,lock.outcome]]=true
		if not app.city:
			var id:="dive"+str(site)
			var score:=maxi(1,roundi(clock*1000.)+hits*5000)
			journal.data.best[id]=mini(score,int(journal.data.best.get(id,score)))
			journal.data.marks[id]=true
			if not journal.commit(before): return
			app.enter(-1)
			app.go("undertow",site)
			app.notice("Ukończono   %.2f s"%(score*.001),"Clear   %.2f s"%(score*.001))
			return
		var token:="undertow"+str(site)
		if not journal.has(token):
			app.city.coins=mini(100000000,app.city.coins+95)
			journal.data.marks[token]=true
		if not journal.commit(before,app.city): return
		leave(app)
		return
	if stage==2 and trial27 and not trial27.solved: return
	if not lock.submit(self,app): return
	stage=3 if training else stage+1
	app.sound.ring(stage,pos)
	relic.position=center(order[stage])+Vector3.UP*1.3
	remembered=cell(pos)
	alert=5.

func info(app)->Array:
	var v:=cell(pos)
	var goal:Vector2i=order[stage]
	var d:Vector3=app.rig.basis.inverse()*(center(step_to(v,goal))-pos)
	# Center before turning into the next corridor.
	if v!=goal and pos.distance_to(center(v))>1. and (center(step_to(v,goal))-center(v)).cross(pos-center(v)).length()>4.5: d=app.rig.basis.inverse()*(center(v)-pos)
	var arrow:=("←" if d.x<0 else "→") if absf(d.x)>absf(d.z) else ("↑" if d.z<0 else "↓")
	var hint=arrow+"  "+Words.t(["stop","look","move"][weak])+("   ✓" if protected_now else "")
	if pos.distance_to(center(goal))<1.55:
		hint="A / SPACE   "+(Words.t("exit") if stage==3 else "◈")
	if stage==2 and trial27 and not trial27.solved and pos.distance_to(center(goal))<1.55:
		return [SITES[site],trial27.hint(), "×" if trial27.penalty>0 else trial27.cue,"L / R  "+trial27.Words.t(0) if app.xr else "Q / E","B / ESC"]
	if lock.opened: hint=lock.label(self)
	var event=["Blood tide","Double footsteps","Time stands still"][effect] if effect>=0 else ""
	var direction:Vector3=app.rig.basis.inverse()*(monster.position-pos)
	if clock-last_pulse<.95: event="♫  "+(("←" if direction.x<0 else "→") if absf(direction.x)>absf(direction.z) else ("↑" if direction.z<0 else "↓"))
	if lock.echo>0 and site==1: event="♫   × 2"
	if not lock.opened and pos.distance_to(center(goal))>1.55:
		event=WARN29[site][int(app.english)]+(" !" if cue29==1 else " ✓" if cue29==-1 else " ↺" if cue29==2 else "")
		if site in [0,6] and fmod(clock,4.)<1.6: event+=" ●"
	var caption=lock.title(self) if lock.opened else TASKS[site] if stage<3 else Words.t("exit")
	return [SITES[site],caption,"%d/3    %s    ⚠ %d%%"%[stage,event,roundi(fear*100)],hint,"B / ESC   •   Menu"]

# A local hazard changes how safe a route is, without moving the camera.
const WARN29:=[
	["Skaner • przejdź po impulsie","Scanner • cross after pulse"],
	["Trybuny • trzymaj się krawędzi","Stands • stay on the edge"],
	["Oddział • zatrzymaj się na polu","Ward • stop on a tile"],
	["Witryny • omiń jasny pas","Displays • avoid light"],
	["Woda • przejdź powoli","Water • move slowly"],
	["Sortownia • użyj ślepego zaułka","Sorting • hide in dead ends"],
	["Piec • czekaj na chłód","Kiln • wait for cooling"],
	["Chór • nie biegnij pod dzwonami","Choir • walk under bells"],
	["Prom • obserwuj łowcę","Ferry • watch the hunter"],
	["Nadajnik • stań, by zmylić","Radio • stop to lure"]]
var cue29:=0
var next_echo29:=0.
func hazard29(speed:float,watched:bool)->int:
	var v:=cell(pos)
	var local:=pos-center(v)
	var marked:=marked29(v)
	var rush:=speed>1.55
	var pulse:=fmod(clock,4.)<1.6
	if training: return 0
	match site:
		0:
			if marked and pulse and speed>.45: return 1
		1:
			if absf(local.x)>1.34 and quiet>.25: return -1
		2:
			if marked and quiet>.58: return -1
		3:
			if absf(local.x)<.54 and rush: return 1
		4:
			if marked: return 1 if rush else -1
		5:
			if graph[v].size()==1 and quiet>.32: return -1
		6:
			if marked and pulse: return 1
		7:
			if marked and rush: return 1
		8:
			if watched and speed<1.6: return -1
		9:
			if marked and quiet>.62 and clock>=next_echo29:
				next_echo29=clock+5.
				return 2
	return 0

func marked29(v:Vector2i)->bool:
	return ((v.x+2*v.y+site)%3!=0 if site in [4,7] else (v.x+v.y)%2==0)

func flooring29(p:Vector3,v:Vector2i,hue:String):
	var marked:=marked29(v)
	if site==1:
		for s in [-1,1]: shell.block(p+Vector3(s*1.72,.007,0),Vector3(.78,.012,4.7),"327865")
	elif site==3:
		shell.block(p+Vector3.UP*.007,Vector3(1.08,.012,4.96),hue)
	elif site==5:
		if graph[v].size()==1: shell.block(p+Vector3.UP*.007,Vector3(3.9,.012,3.9),"327865")
	elif marked and site!=8:
		if site==7:
			for s in [-1,1]: shell.block(p+Vector3(.66*s,2.77,0),Vector3(.46,.51,.46),hue,"roof")
		else:
			shell.block(p+Vector3.UP*.007,Vector3(4.82,.012,4.82),["415980","245142","276452","6e3447","156795","7b5c3a","8c4135","523962","7c6733","276762"][site])
