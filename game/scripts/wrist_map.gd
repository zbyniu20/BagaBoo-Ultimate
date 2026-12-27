extends MeshInstance3D
# One unlit surface in world space, rebuilt at 8 Hz while consulted.
# The same scene coordinates drive movement and the miniature. No second camera.
const Coast=preload("res://scripts/coast.gd")
const Dive=preload("res://scripts/undertow.gd")
const NAME:="Wrist map|Mapa na nadgarstku|Handgelenkkarte|Mapa de muñeca|Carte au poignet|Polskaart|Mappa al polso|Mapa no pulso"
const HELP:="Raise left hand • M|Unieś lewą dłoń • M|Linke Hand heben • M|Alza la mano izquierda • M|Lève la main gauche • M|Linkerhand omhoog • M|Alza la mano sinistra • M|Levanta a mão esquerda • M"
const BASE:=Color("0a1525")
const WALL:=Color("526780")
const OPEN:=Color("243952")
const GOLD:=Color("ffbf57")
const ICE:=Color("59ffe0")
const FRIEND:=Color("86bcff")
const WHITE:=Color("fff6df")
const EDGE:=.92
var visited:={}
var scene_id:=0
var refresh:=0.
var team_state:=-1
var delay:=0.
var area:=""
var friends:=0
var goal_visible:=false
var lines:=0
var shape:=ImmediateMesh.new()
var paint:=StandardMaterial3D.new()
var center:=Vector3.ZERO
var span:=1.
var nav=preload("res://scripts/harbor_map.gd").new()

func _init():
	name="WristMap"
	mesh=shape
	paint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	paint.no_depth_test=true
	paint.render_priority=3
	paint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.vertex_color_use_as_albedo=true
	paint.vertex_color_is_srgb=true
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hide()

func reset():
	hide()
	area=""
	team_state=-1
	lines=0
	visited.clear()
	delay=0.
	refresh=0.
	scene_id=0
	friends=0
	goal_visible=false
	shape.clear_surfaces()

func suspend():
	hide()
	delay=0.
	refresh=0.

func pt(p:Vector3)->Vector2:
	var v:=(p-center)/span
	return Vector2(v.x,-v.z)

func triangle(a:Vector2,b:Vector2,c:Vector2,color:Color):
	shape.surface_set_color(color)
	for v in [a,b,c]: shape.surface_add_vertex(Vector3(v.x,v.y,0.))

func box(p:Vector2,d:Vector2,c:Color,clip:=true):
	var a:=p-d*.5
	var b:=p+d*.5
	if clip:
		a=a.max(Vector2.ONE*-EDGE)
		b=b.min(Vector2.ONE*EDGE)
	if b.x<=a.x or b.y<=a.y: return
	var l:=Vector2(a.x,b.y)
	var r:=Vector2(b.x,a.y)
	triangle(a,b,l,c)
	triangle(a,r,b,c)

func path(a:Vector3,b:Vector3,width:float,color:Color):
	var p:=pt(a)
	var q:=pt(b)
	box((p+q)*.5,(p-q).abs()+Vector2.ONE*width,color)
	lines+=1

func pin(p:Vector3,c:Color,diamond:bool):
	var v:=pt(p)
	if not v.is_finite(): return
	var m:=maxf(absf(v.x),absf(v.y))
	if m>.83: v*=.83/m
	if diamond:
		for sign53 in [-1,1]:
			triangle(v+Vector2(0,.096*sign53),v+Vector2(-.084,0),v+Vector2(.084,0),BASE)
		triangle(v+Vector2(0,.082),v+Vector2(-.066,0),v+Vector2(.066,0),c)
		triangle(v-Vector2(0,.082),v+Vector2(-.066,0),v+Vector2(.066,0),c)
		box(v,Vector2.ONE*.041,BASE)
		goal_visible=true
	else:
		box(v,Vector2.ONE*.137,BASE)
		box(v,Vector2.ONE*.105,c)
		friends+=1

func port(app):
	var c=app.city
	center=c.pos
	span=48. if c.foot else 72.
	# City blocks are aligned to the same 12 metre grid as HarborMap.
	var tile:=nav.tile(center)
	var radius:=ceili(span/12.)
	for i in range(-radius,radius+1):
		for j in range(-radius,radius+1):
			var p:=nav.point(tile+Vector2i(i,j))
			if not c.road(p): continue
			var hue:=Color("2a6ca3") if Coast.basin(p) and c.flooded else OPEN
			if not c.online and Coast.court(p+Vector3(6,0,6)):
				box(pt(p+Vector3(6,0,6)),Vector2.ONE*12./span,Color("3c777b"))
			box(pt(p),Vector2.ONE*(6.8/span),hue)
			for step in [Vector3.RIGHT,Vector3.BACK]:
				if c.road(p+step*6.) and c.road(p+step*12.):
					box(pt(p+step*6.),Vector2(12.,6.8)/span if step.x else Vector2(6.8,12.)/span,hue)
	var target:Vector3=c.target()
	if app.world.strand.active(c,app.room.seat!=0): target=app.world.strand.target()
	if app.world.tour.mode>=0: target=app.world.tour.target()
	if app.phone.mode>=0: target=app.phone.target
	if app.street:
		var s=app.street
		if s.night.active(app): target=s.night.destination()
		if s.watch.mode>=0: target=s.watch.goals[s.watch.phase]
		if s.board.job>=0: target=s.board.target
	target=app.map_destination(target)
	var route:=nav.path(c,target)
	for i in range(1,route.size()): path(route[i-1],route[i],.026,ICE)
	if c.foot: box(pt(c.parking),Vector2.ONE*.09,WHITE)
	pin(target,GOLD,true)
	for p in app.map_crew(): pin(p,FRIEND,false)

func dive(d):
	center=d.pos
	span=16.
	for v in visited:
		var p:Vector3=d.center(v)
		box(pt(p),Vector2.ONE*.2,OPEN)
		for next in d.graph[v]:
			if visited.has(next) and v<next: path(p,d.center(next),.088,WALL)
	if visited.has(d.order[d.stage]): pin(d.center(d.order[d.stage]),GOLD,true)

func arena(app):
	var y=app.yard26
	var f=app.field26
	center=Vector3(0,0,0)
	span=18.
	box(Vector2.ZERO,Vector2.ONE*1.78,OPEN)
	for w in y.walls:
		box(pt(w.get_center()),Vector2(w.size.x,w.size.z)/span+Vector2.ONE*.012,WALL)
	for id in f.crew_at:
		if id==app.party23.me or app.link_ab.session.hidden.has(id): continue
		pin(f.crew_at[id],Color("ff897e") if f.marked&f.bit(id) else FRIEND,false)
	if f.needs_rescue(): return
	if f.kind==f.RACE:
		pin(f.post(f.progress29(app.party23.me)),GOLD,true)
	elif f.kind==f.ESCAPE and f.task<f.seats:
		if f.beacon or app.party23.me==f.scout(): pin(f.spot(f.station()),GOLD,true)
		if f.layout==1 and not f.beacon and app.party23.me==f.scout(): pin(f.spot(3),WHITE,true)
	elif f.kind in [f.RESCUE,f.ESCAPE]:
		pin(f.escape if f.switches&8 else f.spot(f.station() if f.kind==f.RESCUE else 3 if f.switches&4 else 2),GOLD,true)
	elif f.kind in [f.PORT,f.HUNT]:
		pin(f.spot(1 if f.kind==f.PORT and f.layout==2 and f.scout()==app.party23.me else f.station()),GOLD,true)

func sample(app,dt:float,raised:bool):
	var next:=""
	var identity:int=0
	if app.setting("wrist_map") and not app.blocked and app.xr_focused:
		if app.spatial_active():
			var f=app.field26
			if f.live and not f.result and f.kind in [f.RESCUE,f.ESCAPE,f.HUNT,f.PORT,f.LAVA,f.RACE]:
				next="team"
				identity=app.yard26.get_instance_id()
		elif app.panel=="" and app.hunt is Dive:
			next="dive"
			identity=app.hunt.shell.get_instance_id()
		elif app.panel=="" and app.city and not app.hunt:
			next="port"
			identity=app.world.get_instance_id()
	if next=="":
		suspend()
		return
	if area!=next or scene_id!=identity:
		reset()
		area=next
		scene_id=identity
	if area=="dive":
		var d=app.hunt
		var cell=d.cell(d.pos)
		if d.graph.has(cell): visited[cell]=true
	if not raised:
		suspend()
		return
	delay+=dt
	if delay<.18: return
	show()
	refresh-=dt
	# Keep movement at 8 Hz but invalidate visibility and role changes
	# immediately. Six seats, four mode bits and bounded board fields.
	if area=="team":
		var f=app.field26
		var pins:=0
		for id in f.crew_at:
			if id!=app.party23.me and not app.link_ab.session.hidden.has(id): pins|=f.bit(id)
		var state:int=pins|(f.marked<<6)|(f.kind<<12)|(f.task<<16)|(f.beacon<<19)|(f.switches<<21)
		if team_state!=state:
			team_state=state
			refresh=0.
	if refresh>0.: return
	refresh=.125
	shape.clear_surfaces()
	shape.surface_begin(Mesh.PRIMITIVE_TRIANGLES,paint)
	box(Vector2.ZERO,Vector2.ONE*2.,WALL,false)
	box(Vector2.ZERO,Vector2.ONE*1.955,BASE,false)
	# Bezel markings sit outside the fog-of-war clip. No extra pass.
	for s in [-1,1]:
		for j in range(-4,5):
			var d=.048 if j%2==0 else .024
			box(Vector2(.2*j,.951*s),Vector2(.016,d),GOLD if j==0 else WALL,false)
			box(Vector2(.951*s,.2*j),Vector2(d,.016),GOLD if j==0 else WALL,false)
	# North tick, always map-up. Heading follows the headset.
	triangle(Vector2(-.075,.93),Vector2(.075,.93),Vector2(0,1.0),ICE)
	lines=0
	goal_visible=false
	friends=0
	match area:
		"team": arena(app)
		"port": port(app)
		"dive": dive(app.hunt)
	var loc:=pt(app.yard26.previous) if area=="team" else Vector2.ZERO
	var facing:Vector3=-app.cam.global_basis.z
	var up:=Vector2(facing.x,-facing.z).normalized()
	var side:=up.orthogonal()
	triangle(loc+up*.147,loc-up*.087+side*.103,loc-up*.087-side*.103,BASE)
	triangle(loc+up*.118,loc-up*.065+side*.075,loc-up*.065-side*.075,WHITE)
	shape.surface_end()

func follow(app,dt:float,valid:bool,fixed:=false):
	var cam=app.cam
	var raised:=Input.is_key_pressed(KEY_M) if not app.xr else false
	var at:Vector3=cam.global_transform*Vector3(-.32,-.04,-.78)
	var looking:bool=not app.xr
	if app.xr and valid:
		var hand:Vector3=app.input_hand(0).global_position
		var eye:Vector3=cam.to_local(hand)
		raised=hand.y>cam.global_position.y-(.4 if visible else .31) and eye.z<-.19 and absf(eye.x)<.58
		looking=eye.z<-.19 and eye.x*eye.x+eye.y*eye.y<.14*eye.z*eye.z
		at=hand+cam.global_basis*Vector3(-.02,.105,-.035)
	if app.walk: app.guide65.glance(dt,raised and looking and app.panel=="" and not app.blocked and app.xr_focused)
	if fixed:
		raised=true
		at=cam.global_transform*Vector3(.32,-.12,-.78)
	sample(app,dt,raised)
	if visible:
		var size:=clampf(cam.global_position.distance_to(at)*.21,.055,.14)
		global_transform=Transform3D(cam.global_basis.orthonormalized().scaled(Vector3.ONE*size),at)
