extends RefCounted
const Trials=preload("res://scripts/trials52.gd")
const Valley=preload("res://scripts/valley52.gd")
const Art=preload("res://scripts/atelier52.gd")
const Works=preload("res://scripts/works.gd")
var locker=preload("res://scripts/locker52.gd").new()
const GROUPS=["Wyprawy • 36|Expeditions • 36","Próby • 17|Challenges • 17","Sny • 3|Dreams • 3","Archipelag • 8|Archipelago • 8","Narzędzia • 24|Tools • 24","Warsztat • 16|Workshop • 16","Kronika|Chronicle","Asysta ruchu|Motion assist","Stacja 59|Station 59","Kolekcja • 249|Collection • 249"]
const MAPS=["Peron|Platform","Labirynt|Maze","Magazyn|Depot","Pasaż|Shopping arcade","Kominy|Chimneys","Kolumny|Columns","Karuzela|Carousel"]
const SIZE=[36,17,3,8,24,16,7,0,0,7,6]
const START=[0,36,53]
var section:=0
var root
var trial
var valley
var pads:=[]
var props:=[]
var arms:=[]
var lights:=[]
var origin:=Transform3D.IDENTITY
var old_fog:=false
var old_density:=.022
var assist:=false
var recorded:=false
var equipped:=0
var draw_points:=[]
var selected:=0
var last_action:=false
var target:Node3D
var opponent:Node3D
var pins:=[]
var arena_pos:=Vector3.ZERO
var obstacles:=[]
var nav:=AStarGrid2D.new()
var route:=PackedVector2Array()
var nav_delay:=0.
var alarm:=0.
var maze:=0

func tr52(a,t:String)->String: return Valley.word(t,a.english)
func rows(a)->Array:
	var result=[]
	if a.panel=="deep52":
		for s in GROUPS: result.append(tr52(a,s))
		result[7]+="   "+a.on_off(assist)
	elif a.panel=="choice52":
		if section==11: return locker.rows(a)
		for i in SIZE[section]:
			match section:
				0,1,2:
					var num=START[section]+i
					result.append(("✓  " if a.journal.has52("trial52_"+str(num)) else "")+tr52(a,Trials.TITLES[num]))
				3: result.append(tr52(a,Valley.NAMES[i]))
				4: result.append(("◆  " if i==equipped else "")+tr52(a,Valley.TOOLS[i]))
				5: result.append(Valley.item(i+44,a.english))
				6:
					var names=["Próby|Trials","Miejsca|Places","Naprawy|Repairs","Receptury|Recipes","Bestiariusz|Bestiary","Klucze miasta|City keys","Tajemnice|Secrets"]
					var tags=["trial52_","find52_","repair52_","craft52_","beast52_","harbor52_","secret52_"]
					result.append(tr52(a,names[i])+"  %d / %d"%[a.journal.total52(tags[i]),[56,40,24,16,17,12,24][i]])
				9: result.append(tr52(a,MAPS[i]))
				10: result.append(tr52(a,locker.SLOTS[i])+"  •  "+str(locker.TOTAL[i]))
	return result

func detail(a)->String:
	var i=a.cursor
	if a.panel=="deep52":
		return tr52(a,["Sześć pasm • próby ruchowe|Six bands • motion challenges","Zagraj solo lub trenuj z cieniem|Solo or shadow practice","Teatr, fotografia, nasłuch|Theatre, photography, sonar","Gałka • ruch   A • cel   Chwyt • narzędzie|Stick • move   A • target   Grip • tool","Wybierz przed wyprawą na wyspy|Select before visiting the islands","Zbieraj materiały w źródłach i przystaniach|Gather resources at springs and docks","Zapis lokalny|Local progress","Zastąp szerokie ruchy chwytem|Replace wide gestures with grip","Powrót do stacji|Return to the station","Lustro i stacja • lokalne warianty|Mirror and station • local variants"][i])
	if section==10: return tr52(a,"Odkryj perły na wyspach • stań blisko i chwyć|Find island pearls • grip when close")
	if section==11: return locker.inspect(a,i-1)
	if section==6 and i==6: return tr52(a,"Trzy perły na wyspie • szukaj przy skraju|Three pearls per island • search the rim")
	if section<3: return tr52(a,Trials.BRIEF[START[section]+i])
	if section==3: return tr52(a,Valley.TOOLS[equipped])+"   •   "+tr52(a,"A • wybierz wyspę|A • select island")
	if section==4: return tr52(a,["Przyciąga do celu|Pull toward target","Przyspiesz|Speed burst","Szybuj|Glide","Przywołaj istotę|Lure a creature","Odciągnij istotę|Divert creature","Oprzyj się prądowi|Resist current","Łagodny pośpiech|Mild boost","Rozświetl teren|Illuminate area","Odwróć uwagę|Divert attention","Chroń naprawę|Shield repair","Zatrzymaj istotę|Stop creature","Spowolnij cykl|Slow the cycle","Przywołaj materiały|Fetch resources","Chroń naprawę|Protect repair","Osłoń teren|Guard area","Przyspiesz|Move faster","Zwiększ zasięg|Extend reach","Dalszy chwyt|Longer grip","Zmień cel|Cycle destination","Przyciągnij zasoby|Attract supplies","Osłoń naprawę|Cover repair","Oznacz miejsce|Mark spot","Łagodź prąd|Counter current","Zapisz gatunek do 9 m|Log species within 9 m"][i])
	if section==5:
		var pair=Valley.recipe(i)
		return tr52(a,Valley.NAMES[i/2])+" • "+Valley.item(pair[0],a.english)+" + "+Valley.item(pair[1],a.english)
	if section==9: return tr52(a,"Unikaj cienia. A • aktywuj totem lub bramę|Avoid shadow. A • activate totem or gate")
	return tr52(a,"Wróć do wyboru|Return to selection")

func choose(a):
	if a.panel=="deep52":
		section=10 if a.cursor==9 else a.cursor
		if section==8: a.go("top")
		elif section==7:
			assist=not assist
			var before=a.journal.snapshot()
			a.journal.data.assist52=assist
			if not a.journal.commit(before): restore_settings(a)
		else: a.go("choice52")
		return
	selected=a.cursor
	match section:
		0,1,2:
			if section==1 and selected==16:
				section=9
				a.go("choice52")
			else: begin(a,START[section]+selected)
		3: begin(a,-1)
		4:
			equipped=selected
			var before=a.journal.snapshot()
			a.journal.data.tool52=equipped
			if not a.journal.commit(before): restore_settings(a)
			a.go("deep52",3)
		5:
			var bag=Valley.new()
			bag.load_inventory(a)
			if bag.make(a,selected): a.notice("Gotowe","Crafted")
			else: a.notice("Brakuje składników","Missing materials")
		6: a.go("deep52",6)
		10:
			locker.slot=selected
			section=11
			a.go("choice52",locker.worn(a.journal,selected)+1)
		11: locker.equip(a,selected-1)
		9:
			maze=selected
			begin(a,52)

func back(a):
	if a.panel=="voyage52": a.go("choice52",selected)
	elif a.panel=="choice52" and section==9:
		section=1
		a.go("choice52",16)
	elif a.panel=="choice52" and section==11:
		section=10
		a.go("choice52",locker.slot)
	elif a.panel=="choice52": a.go("deep52",9 if section==10 else section)
	else:
		a.group=0
		a.go("section",a.GROUPS[0].find(50))

func close(a):
	if not is_instance_valid(root): return
	root.free()
	root=null
	trial=null
	valley=null
	a.rig.transform=origin
	a.env.fog_enabled=old_fog
	a.env.fog_density=old_density
	a.hud.show()
	if a.zone==-1 and a.world: a.world.show()
	a.left_safe=false
	a.right_safe=false
	for l in [pads,props,lights,arms,pins,draw_points,obstacles]: l.clear()

func begin(a,id:int):
	if a.room.active or a.room.guest or a.zone!=-1 or a.room.access.category=="CHILD": return
	old_fog=a.env.fog_enabled
	old_density=a.env.fog_density
	origin=a.rig.transform
	a.rig.position=Vector3.UP*a.offset
	a.rig.rotation=Vector3.ZERO
	root=Works.new()
	root.ink=a.island
	a.add_child(root)
	last_action=true
	recorded=false
	if id==-1:
		valley=Valley.new()
		valley.equipped=equipped
		valley.open(a,root,selected)
		a.env.fog_enabled=true
		a.env.fog_density=.016
	else:
		trial=Trials.new(id,int(a.journal.data.seed))
		if id==52: hunting(a)
		else: studio(a,id)
	a.go("voyage52")
	a.world.hide()

const Stage=preload("res://scripts/stages53.gd")
func studio(a,id:int):
	var theme=Stage.theme(id)
	var k=[0,1,2,3,4,5,0,3][theme]
	var stage=Stage.new(root)
	root.region=k
	root.block(Vector3(0,-.17,-2),Vector3(14,.32,16),Art.CLOTH[k])
	Art.portal(root,k,id,-2.62)
	if theme==3:
		root.block(Vector3(0,2.4,-5.89),Vector3(12,5.2,.24),"422334")
		root.block(Vector3(0,5.05,-2.8),Vector3(11,.21,10),Art.INK)
		for y in [.07,.24,2.64,4.66]:
			root.block(Vector3(0,y,-5.24),Vector3(10,.12,.19),Art.GOLD)
		for x in [-4,-2,0,2,4]:
			Art.stacks(root,Vector3(x,2.73,-5.65),x+id)
		for j in 17:
			root.block(Vector3(0,.01,-j*.33),Vector3(7,.028,.317),"693445" if j%3 else "573045")
		for x in [-1,1]:
			root.block(Vector3(x*.95,.03,-2.52),Vector3(.05,.01,5.41),Art.GOLD)
			Art.lamp(root,Vector3(x*1.41,2.63,-3.04),Art.LIT)
			Art.rod(root,Vector3(x*1.41,2.83,-3.04),Vector3(x*1.41,5.,-3.04),.037,Art.GOLD)
	stage.set_piece(theme,id)
	preload("res://scripts/rooms64.gd").stage(root,theme,id)
	Art.arc(root,Vector3.UP*.03,1.64,32,Art.GOLD,.03,1.,true)
	stage.console(theme)
	for i in 2:
		var x=i*2-1
		var lever=Node3D.new()
		root.add_child(lever)
		lever.position=Vector3(x*.42,1.22,-1.27)
		props.append(lever)
		var pad=a.island.shape(lever,Vector3.ZERO,Vector3(.33,.38,.16),Art.LIT,"box" if theme in [0,3,7] else "gem")
		pads.append(pad)
		if id not in [13,15]: stage.grip(a.island,lever,theme)
		lights.append(a.island.shape(root,Vector3(x*.42,.862,-1.23),Vector3(.38,.09,.38),Art.JADE,"pole"))
		if id in [13,15]:
			var shelf=Works.new()
			lever.add_child(shelf)
			Art.stacks(shelf,Vector3(x*.68,-1.2,-2.26),i+id)
			shelf.bake()
		if id in [13,15]:
			for y in [-.127,.127]:
				a.island.shape(lever,Vector3(0,y,.09),Vector3(.335,.017,.024),Art.GOLD)
			a.island.shape(lever,Vector3(-x*.147,.0,0),Vector3(.048,.385,.169),"814247","box")
			a.island.shape(lever,Vector3(0,0,.123),Vector3(.069,.024,.069),Art.GOLD,"pole").rotation.x=PI/2
			a.island.shape(lever,Vector3(0,-.275,0),Vector3(.05,.16,.05),"6c4953","pole")
		if id in [10,48,53]:
			arms.append(a.island.shape(lever,Vector3(0,1.,0),Vector3(.037,2.,.037),Art.GOLD,"pole"))
	target=a.island.shape(root,Vector3(0,1.62,-2.17),Vector3.ONE*.2,Art.JADE,"gem")
	if id==54:
		for i in 4:
			var part=a.island.shape(root,Vector3(-1.5+i,1.5,-3.6),Vector3(.79,2.1,.19),["427582","bf8745","893a61","638bc5"][i])
			part.hide()
			pins.append(part)
	if id==49:
		for i in 48:
			var bead=a.island.shape(root,Vector3.ZERO,Vector3.ONE*.028,Art.JADE,"gem")
			bead.hide()
			draw_points.append(bead)
	root.bake()
	root.light("ffc986")

func hunting(a):
	arena_pos=Vector3.ZERO
	alarm=0.
	root.block(Vector3.DOWN*.11,Vector3(24,.21,24),Art.CLOTH[maze%6])
	for s in [-1,1]:
		for v in [Vector3(1,0,0),Vector3(0,0,1)]:
			root.block(v*s*12.+Vector3.UP,Vector3(24,2.1,24)-v*23.9,Art.INK)
	# Keep the four objective lanes clear. The shadow shares the player's walls.
	for j in (12 if maze in [1,2,5] else 8):
		var x=1 if j%2 else -1
		var z=1 if (j/2)%2 else -1
		var r=j*PI/4+maze*.31
		var p=Vector3(cos(r),0,sin(r))*(3.45+(j%2)*1.5)
		match maze:
			0: p=Vector3(x*4,0,(j/2)*4-6)
			1: p=Vector3(x*(2.45+(j/4)*2.9),0,z*(3. if (j/4+x*z)%2 else 6.))
			2: p=Vector3(x*(2.8+(j/4)*2.7),0,z*(4.+.55*(j/4)))
			3: p=Vector3((j/2)*4-6,0,z*4.5)
			4: p=Vector3(x*(2 if j<4 else 6),0,z*(6 if j<4 else 2))
			5: p=Vector3(x*(3 if j<8 else 7),0,z*(3 if j<4 else 7))
		obstacles.append(p)
		root.block(p+Vector3.UP*1.35,Vector3(1.42,2.7,1.42),Art.INK,"pole" if maze==5 else "box")
		Art.lamp(root,p+Vector3.UP*2.9,Art.COLORS[maze%6])
		if maze==1: Art.tree(root,p,1,j)
		if maze==3: Art.stacks(root,p+Vector3.FORWARD*-.72,j)
		if maze==6: Art.dial(root,p+Vector3(0,1.5,.75),.7,j)
	for i in 4:
		var yaw=i*PI/2
		var point=Vector3(0,0,0)+Vector3(0,0,-12.-.35).rotated(Vector3.UP,yaw)
		preload("res://scripts/districts53.gd").new(root,point,yaw).gallery(12.,2.1,maze)
	nav.region=Rect2i(-22,-22,45,45)
	nav.cell_size=Vector2(.5,.5)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	for x in range(-22,23):
		for z in range(-22,23):
			nav.set_point_solid(Vector2i(x,z),not free_at(Vector3(x*.5,0,z*.5)))
	nav_delay=0.
	route.clear()
	for p in [Vector3(0,1,-9),Vector3(9,1,1),Vector3(-9,1,1),Vector3(0,1,9)]:
		pins.append(Stage.relic(a.island,root,p,pins.size()))
	opponent=Stage.watcher(a.island,root)
	root.bake()
	root.light("a4c6ff")
func free_at(p:Vector3):
	if absf(p.x)>11.48 or absf(p.z)>11.48: return false
	for o in obstacles:
		if absf(p.x-o.x)<1.02 and absf(p.z-o.z)<1.02: return false
	return true

func grid_point(p:Vector3):
	var c=Vector2i(clampi(roundi(p.x*2),-22,22),clampi(roundi(p.z*2),-22,22))
	if not nav.is_point_solid(c): return c
	for d in [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]:
		if nav.is_in_boundsv(c+d) and not nav.is_point_solid(c+d): return c+d
	return Vector2i.ZERO

func chase(a,dt:float,axis:Vector2,hit:bool):
	var d=a.rig.basis*Vector3(axis.x,0,-axis.y).limit_length()*dt*(2. if a.setting("slow_walk") else 3.45)
	for part in [Vector3(d.x,0,0),Vector3(0,0,d.z)]:
		if free_at(arena_pos+part): arena_pos+=part
	a.rig.position=arena_pos+Vector3.UP*a.offset
	var p=arena_pos+Vector3.UP
	var ghost=opponent.position
	var dir=ghost.direction_to(p)
	opponent.rotation.y=atan2(dir.x,dir.z)
	alarm-=dt
	trial.time-=dt
	if trial.time<=0:
		trial.lost=true
		return
	if alarm<0:
		nav_delay-=dt
		if nav_delay<=0.:
			nav_delay=.32
			route=nav.get_point_path(grid_point(ghost),grid_point(p))
			if route.size()>1: route.remove_at(0)
		var aim=p
		if route.size():
			aim=Vector3(route[0].x,1.,route[0].y)
			if aim.distance_to(ghost)<.09: route.remove_at(0)
		var forward=ghost.move_toward(aim,dt*(1.16+.14*trial.score))
		if free_at(forward): opponent.position=forward
		if p.distance_to(ghost)<.81:
			trial.miss()
			opponent.position=Vector3(-10 if arena_pos.x>0 else 10,1,10)
			nav_delay=0.
			alarm=3.
			return
	if hit:
		for i in 4:
			if (i<3 or trial.score==3) and pins[i].visible and pins[i].position.distance_to(p)<2.13:
				pins[i].hide()
				trial.win()
				a.sound.ring(3,p)
				break
	if not trial.done:
		var best=99.
		for i in (4 if trial.score==3 else 3):
			if pins[i].visible and pins[i].position.distance_to(p)<best:
				best=pins[i].position.distance_to(p)
				var local=a.rig.basis.inverse()*(pins[i].position-p)
				trial.caption=("↑" if -local.z>absf(local.x) else ("↓" if local.z>absf(local.x) else ("→" if local.x>0 else "←")))+"  %d m"%roundi(best)

func update_props(a,p,g):
	var t=trial
	var id=t.id
	for k in 2:
		var yes=t.side in [k,2]
		var danger=id in [23,43,47] or (not t.lit and id in [9,11,18,22,36,51])
		var col=Art.JADE if t.lit and yes else "435674"
		if danger and yes: col="ff6162"
		if id==42 and t.score%4==0 and yes: col="ffbf57"
		if id in [32,33,12,21] and not (id in [12,21] and t.elapsed<3.6): col="b18c74"
		pads[k].material_override=a.island.paint(("247b71" if yes else "79364d") if id in [13,15] else col)
		lights[k].material_override=a.island.paint(col)
		var b=props[k]
		b.rotation.z=(.47 if yes else 0.) if id==32 else 0.
		if id==33: b.position.y=.99 if yes else 1.47
		elif id in [10,48,53]: b.position.y=clampf(p[k].y,.97,1.55) if g[k]>.56 else 1.43
		elif id in [41,42]: b.position.y=1.38+.23*sin(t.elapsed*(2. if yes else 1.))
		elif id in [13,15]:
			var amount=clampf(absf(p[k].x-t.origin[k].x),0,.41) if g[k]>.56 else 0.
			if id==15 and t.stage==2 and k==t.side: amount=.39
			b.position.x=(k*2-1)*(.42+amount)
		if id==49 and g[k]>.56:
			var bead=draw_points[t.order%draw_points.size()]
			bead.position=p[k]
			bead.show()
			t.order+=1
	target.position.x=sin(t.elapsed*1.6)*.6 if id in [3,6,7,26,34,40,45] else 0.
	target.position.y=1.55+(.1*sin(t.elapsed*1.4) if not a.setting("quiet_effects") else 0.)
	if id==54:
		for k in 4: pins[k].visible=k<t.score or t.stage==1
	if t.sound>=0:
		a.sound.ring(t.sound,props[clampi(t.side,0,1)].global_position)
		if a.xr and not a.setting("quiet_effects") and t.side in [0,1]:
			a.controllers[t.side].trigger_haptic_pulse("haptic",0,.22,.055,0)

func restore_settings(a):
	assist=a.journal.data.get("assist52",false)==true
	var stored=a.journal.data.get("tool52",0)
	equipped=clampi(int(stored),0,23) if typeof(stored) in [TYPE_INT,TYPE_FLOAT] else 0

func interrupt():
	if trial: trial.freeze()
	if valley:
		valley.last_grip=[true,true]
		valley.previous=true
		valley.mission=0
	last_action=true

func step(a,dt:float,p:Array,g:Array,valid:Array,axis:Vector2,accept:bool):
	if not valid[0] or not valid[1]:
		interrupt()
		return
	var edge=accept and not last_action
	last_action=accept
	if valley:
		valley.step(a,root,dt,axis,g,accept)
		return
	if trial.done or trial.lost:
		if edge:
			var id=trial.id
			close(a)
			begin(a,id)
		return
	if trial.id==52: chase(a,dt,axis,edge)
	else:
		trial.step(dt,p,g,-a.cam.global_basis.z.x,assist or not a.xr)
		update_props(a,p,g)
	if trial.done and not recorded:
		var key="trial52_"+str(trial.id)
		var before=a.journal.snapshot()
		if not a.journal.has52(key): a.journal.award(1,key,-1,false)
		a.journal.flags52()[key]=true
		if trial.id==52: a.journal.flags52()["map52_"+str(maze)]=true
		recorded=a.journal.commit(before)
		if recorded: a.sound.ring(5,a.rig.position)

func hud(a):
	if valley: return valley.lines(a)
	var t=trial
	if not t: return ["","","","",""]
	var title=tr52(a,Trials.TITLES[t.id])
	if t.lost or t.done:
		var status=tr52(a,"Spróbuj ponownie|Try again") if t.lost else tr52(a,"Ukończono|Complete")
		if t.done and not recorded: status=tr52(a,"Błąd zapisu • powtórz próbę|Save failed • replay trial")
		return ["DEEP SIGNAL",title,status,"A  •  "+tr52(a,"Rewanż|Replay")+"     B  •  "+tr52(a,"Powrót|Return"),""]
	var action=tr52(a,"Chwyt L / R|Grip L / R") if a.xr else "Q / E"
	if t.id==52: action="A" if a.xr else "Space"
	var prompt=tr52(a,Trials.BRIEF[t.id])
	if t.id==15 and t.stage==2: prompt=tr52(a,"Przytrzymaj drugi chwyt przez sekundę|Hold the other grip for one second")
	return [title+"     %d / %d     ◆ %d    %d s"%[t.score,t.goal,t.lives,ceili(t.time)],"",t.caption,prompt,action+"      •     B / Esc"]
