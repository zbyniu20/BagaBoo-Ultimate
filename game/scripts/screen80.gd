extends Node2D
const C=preload("res://scripts/charts80.gd")
const INK=Color("11172b")
const DIM=Color("a7bdd3")
const LIGHT=Color("edf7ff")
const GOLD=Color("ffd58e")
var theme=0
var tint=Color("5af4d1")
var small=false
var width=640.
var head="NIGHTWIRE"
var items=[]
var choice=0
var launcher=false
var detail=""
var help=""
var time=""
var people=0
var map=false
var view
var surface
var loc=Vector3.ZERO
var area=0
var focus=Vector3.ZERO
var extent=60.
var yaw=0.
var bearing=0.
var point=null
var tags=[]
var visited=[]
var roads=[]
var photo
var scale_ui=1.
var pointer=Vector2(-1,-1)
func mount(cam,mini):
	small=mini
	width=288. if mini else 640.
	view=SubViewport.new()
	view.size=Vector2i(288,288) if mini else Vector2i(640,824)
	view.transparent_bg=true
	view.disable_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	cam.add_child(view)
	view.add_child(self)
	surface=MeshInstance3D.new()
	cam.add_child(surface)
	surface.mesh=QuadMesh.new()
	surface.mesh.size=Vector2(.186,.186) if mini else Vector2(.64,.824)
	surface.position=Vector3(.34,-.16,-.78) if mini else Vector3(0,0,-.84)
	surface.layers=1<<18
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture=view.get_texture()
	m.no_depth_test=true
	m.render_priority=123
	surface.material_override=m
	surface.cast_shadow=0
	surface.hide()
func update_screen():
	surface.show()
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	queue_redraw()
func box(x,y,w,h,c,r=12):
	var s=StyleBoxFlat.new()
	s.bg_color=c
	s.set_corner_radius_all(r)
	draw_style_box(s,Rect2(x,y,w,h))
func text(p,s,font_size=22,c=LIGHT,w=-1):
	var font=ThemeDB.fallback_font
	var line=str(s)
	while w>0 and font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>w and font_size>14: font_size-=1
	if w>0 and font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>w: line=line.left(int(w/(font_size*.61)))+"…"
	draw_string(font,p,line,HORIZONTAL_ALIGNMENT_LEFT,w,font_size,c)
func proj(p):
	var v=Vector2(p.x-focus.x,p.z-focus.z).rotated(yaw)*((115. if small else 262.)/extent)
	if not small: v.y=.74*v.y-.83*p.y
	return v+(Vector2(144,144) if small else Vector2(320,388))
func dot(p,color,r=6):
	var at=proj(p)
	if small: at=Vector2(144,144)+(at-Vector2(144,144)).limit_length(115)
	else: at=at.clamp(Vector2(50,172),Vector2(590,586))
	draw_circle(at,r+3,INK)
	draw_circle(at,r,color)
func atlas():
	var ctr=Vector2(144,144) if small else Vector2(320,388)
	if small:
		draw_circle(ctr,133,Color("101c30ed"))
		draw_arc(ctr,129,0,TAU,64,tint,3,true)
	else: box(28,154,584,452,Color("0b1628"))
	for j in 3: draw_arc(ctr,(j+1)*(37 if small else 68),0,TAU,48,Color("24405a"),1.8,true)
	if area==1:
		for i in 12:
			var p=C.centre(i)
			if not small and extent>=250:
				var outline=PackedVector2Array()
				for x in [-1,1]:
					for z in [-x,x]:
						outline.append(proj(p+Vector3(x*56,0,z*75)))
				draw_colored_polygon(outline,Color(C.TINT[i]).darkened(.67))
				for k in 6:
					var v=proj(p+Vector3(sin(k*4.)*31,0,cos(k*3.)*48))
					var h=5+int(absf(cos(i*k))*20)
					draw_rect(Rect2(v-Vector2(3,h),Vector2(6,h)),Color(C.TINT[i]).darkened(.26))
					draw_circle(v-Vector2(0,h),3,LIGHT)
			if p.distance_to(focus)<extent*1.35: dot(p,tint if i in visited else DIM,4)
		for j in 80:
			var p=C.site(j)
			if p.distance_to(focus)<extent and j%12 in visited: draw_circle(proj(p),2.,DIM)
	elif area==2:
		var step=12 if extent<160 else 36
		for i in range(-360,361,step):
			for j in range(-432,49,step):
				var p=Vector3(i,0,j)
				if p.distance_to(focus)>extent*.95: continue
				var at=proj(p)
				for s in [Vector3.RIGHT,Vector3.BACK]: draw_line(at,proj(p+s*step),Color("2d5264"),1.5)
				if not small:
					var v=proj(p+Vector3(step*.5,0,step*.5))
					var h=6+absi(i*3+j*5)%11
					draw_rect(Rect2(v-Vector2(3,h),Vector2(6,h)),Color("466d88"))
				if small and extent>150: break
	for k in range(1,roads.size()):
		if roads[k].distance_to(focus)<extent: draw_line(proj(roads[k-1]),proj(roads[k]),GOLD,3,true)
	for q in tags: dot(q,Color("fc82aa"))
	if point!=null: dot(point,GOLD,8)
	var at=proj(loc)
	var dir=Vector2(0,-1).rotated(yaw-bearing)
	draw_colored_polygon(PackedVector2Array([at+dir*14,at-dir*9+dir.orthogonal()*9,at-dir*5,at-dir*9-dir.orthogonal()*9]),tint)
	if small: text(Vector2(135,38),"N",16)
const GRID=Vector2(29,141)
const CELL=Vector2(194,116)
const APP_COUNT=12
func index_at(p):
	if launcher:
		var q=p-GRID
		if q.x<0 or q.y<0 or q.x>=3*CELL.x or q.y>=4*CELL.y: return -1
		var idx=(choice/APP_COUNT)*APP_COUNT+int(q.y/CELL.y)*3+int(q.x/CELL.x)
		return idx if idx<items.size() else -1
	if p.y<166 or p.y>=606 or p.x<26 or p.x>=614: return -1
	return (choice/10)*10+int((p.y-166)/88)*2+int(p.x>=320)

func home_icons():
	# One layout defines the live ray targets, captions and paging.
	var first=choice/APP_COUNT*APP_COUNT
	var font=ThemeDB.fallback_font
	for i in APP_COUNT:
		var n=first+i
		if n>=items.size(): break
		var pos=GRID+Vector2(i%3,i/3)*CELL
		var x=pos.x+CELL.x*.5
		var y=pos.y+42
		var focus=n==choice
		var colour=Color(C.TINT[n%12])
		if focus:
			box(pos.x+3,pos.y+1,188,111,tint,23)
			box(pos.x+6,pos.y+4,182,105,Color("193548"),21)
		box(x-34,y-32,68,66,Color("060d1b"),19)
		box(x-34,y-34,68,65,colour,19)
		box(x-31,y-31,62,34,colour.lightened(.11),16)
		draw_set_transform(Vector2(x,y-1),0,Vector2.ONE*1.35)
		app_icon(n)
		draw_set_transform(Vector2.ZERO)
		var size=22
		var title=items[n]
		while size>14 and font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>180: size-=1
		draw_string(font,Vector2(x-90,y+58),title,HORIZONTAL_ALIGNMENT_CENTER,180,size,tint if focus else LIGHT)
	var pages=ceili(items.size()/float(APP_COUNT))
	for i in pages:
		var on=i==first/APP_COUNT
		var w=22 if on else 8
		box(320+(i-(pages-1)*.5)*27-w*.5,609,w,8,tint if on else Color("556382"),4)

func stroke(coords):
	var points=PackedVector2Array()
	for i in range(0,coords.size(),2): points.append(Vector2(coords[i],coords[i+1]))
	draw_polyline(points,INK,2.65,true)

func app_icon(n):
	match n:
		0:
			stroke([-14,-9,-5,-13,5,-9,14,-13,14,9,5,13,-5,9,-14,13,-14,-9])
			stroke([-5,-13,-5,9]); stroke([5,-9,5,13])
		2,18:
			stroke([-10,14,-10,-14,11,-14,6,-6,11,1,-10,1])
		6:
			for i in [-1,1]:
				for j in [-1,1]: stroke([i*6,j*13,i*13,j*13,i*13,j*6])
			stroke([-11,0,11,0])
		7,17:
			stroke([-11,0,-11,13,11,13,11,0,-11,0])
			draw_arc(Vector2(0,-1),8,PI,TAU,16,INK,3,true)
			draw_circle(Vector2(0,6),2.6,INK)
		8,15:
			stroke([-10,-12,10,-12,8,0,0,7,-8,0,-10,-12])
			stroke([0,7,0,13]); stroke([-7,13,7,13])
			stroke([-10,-8,-15,-8,-14,-2,-7,2]); stroke([10,-8,15,-8,14,-2,7,2])
		11:
			draw_rect(Rect2(-14,-11,28,22),INK,false,2.6)
			stroke([-13,7,-6,-2,0,4,4,0,13,9]); draw_circle(Vector2(6,-6),2.5,INK)
		12:
			stroke([13,-4,13,-9,-13,-9,-13,11,13,11,13,-4,4,-4,4,4,13,4])
		13:
			for j in 3: stroke([j*9-9,12,j*9-9,2-j*7])
		14:
			stroke([-11,-13,11,-13,5,-3,5,13,-5,13,-5,-3,-11,-13]); stroke([-8,-8,8,-8])
		16:
			stroke([-14,12,-14,-3,0,-13,14,-3,14,12]); stroke([-8,12,-8,0,8,0,8,12])
		19:
			stroke([-15,-11,-10,-11,-6,6,9,6,14,-5,-8,-5])
			for i in [-5,8]: draw_circle(Vector2(i,12),2.5,INK)
		20:
			draw_circle(Vector2.ZERO,3,INK)
			for i in [8,14]:
				for j in [0,PI]: draw_arc(Vector2.ZERO,i,j-.93,j+.93,14,INK,2.6,true)
		21:
			stroke([-14,-10,14,-10,14,7,-2,7,-10,14,-10,7,-14,7,-14,-10]); stroke([-8,-2,8,-2])
		22:
			stroke([-14,-10,-8,-14,-3,-6,-7,-2,2,7,6,3,14,8,10,14,2,12,-12,-2,-14,-10])
		24:
			draw_rect(Rect2(-13,-10,26,22),INK,false,2.6); stroke([-13,-4,13,-4])
			for i in [-7,7]: stroke([i,-14,i,-7])
		25,26:
			draw_arc(Vector2.ZERO,12,-PI*.81,PI*.79,26,INK,3,true); stroke([-11,-14,-11,-5,-2,-5])
		_: icon91(Vector2.ZERO,n,INK)

func _draw():
	if small: atlas(); return
	tint=[Color("5af4d1"),Color("ffb338"),Color("da95ff")][theme]
	box(0,0,640,824,Color("698398"),49)
	box(4,4,632,816,Color("090e1a"),46)
	box(13,13,614,798,INK,40)
	box(232,24,176,27,Color("050912"),15)
	for i in 7:
		var h=[3,6,9,5,8,4,2][i]
		draw_line(Vector2(293+i*9,37-h),Vector2(293+i*9,37+h),tint,3.)
	text(Vector2(47,54),time,19)
	text(Vector2(488,54),("●  %d / 30"%people) if people else "NW   4.0",19,tint)
	if launcher:
		text(Vector2(40,112),"Nightwire",39,LIGHT,410)
		text(Vector2(480,108),"%02d / %02d"%[choice+1,items.size()],24,tint,130)
		home_icons()
	else:
		text(Vector2(40,119),head,38,LIGHT,490)
		text(Vector2(526,112),"%02d"%[choice+1],28,tint)
		box(40,139,558,4,Color("3c5066"),2)
		box(40,139,558.*(choice+1)/maxi(1,items.size()),4,tint,2)
		if map: atlas()
		elif photo:
			draw_texture_rect(photo,Rect2(34,175,572,330),false)
		else:
			for i in 10:
				var n=choice/10*10+i
				if n>=items.size(): break
				var x=32+292*(i%2)
				var y=167+88*(i/2)
				var sel=n==choice
				box(x,y+3,282,76,Color("081122"),19)
				box(x,y,282,76,tint if sel else Color("203049"),19)
				if not sel:
					box(x+8,y+12,42,52,Color("132037"),13)
				else:
					box(x+268,y+23,4,30,INK,2)
				var ic=INK if sel else Color(C.TINT[n%12])
				icon91(Vector2(x+29,y+38),n,ic)
				text(Vector2(x+56,y+46),items[n],23,INK if sel else LIGHT,216)
	box(32,626,576,77,Color("172539"),15)
	box(33,638,4,53,tint,2)
	text(Vector2(48,660),detail.get_slice("\n",0),22,GOLD,542)
	text(Vector2(48,688),detail.get_slice("\n",1),19,DIM,542)
	if items and not launcher: progress91()
	text(Vector2(42,758),help,21,DIM,553)
	box(232,787,176,6,LIGHT,3)
	if pointer.x>=0: draw_circle(pointer,9,tint)
func icon91(p,n,c):
	match n:
		0,4:
			draw_arc(p,13,0,TAU,24,c,2.,true)
			draw_colored_polygon(PackedVector2Array([p+Vector2(7,-10),p+Vector2(-1,4),p+Vector2(-8,8),p+Vector2(-3,-2)]),c)
		1,8,14:
			draw_colored_polygon(PackedVector2Array([p+Vector2(4,-16),p+Vector2(-11,2),p+Vector2(0,2),p+Vector2(-4,16),p+Vector2(11,-2),p+Vector2(1,-2)]),c)
		3,23:
			for s in [-1,1]:
				draw_circle(p+Vector2(6*s,-6),4.6,c)
				draw_arc(p+Vector2(7*s,10),7,PI,TAU,14,c,3,true)
		5,7:
			for s in [-1,1]:
				draw_line(p+Vector2(12*s,-13),p+Vector2(9*s,6),c,3,true)
				draw_line(p+Vector2(9*s,6),p+Vector2(0,12),c,3,true)
				draw_circle(p+Vector2(5*s,0),2.6,c)
		10,11:
			draw_rect(Rect2(p-Vector2(14,10),Vector2(28,20)),c,false,2.)
			draw_arc(p,6,0,TAU,18,c,2.,true)
		9,16,20:
			for s in [-1,0,1]:
				draw_line(p+Vector2(10*s,-12),p+Vector2(10*s,12),c,2.)
				draw_circle(p+Vector2(10*s,6 if s==0 else -5),4,c)
		_:
			draw_arc(p,14,.6,TAU,5+n%5,c,3,true)
			draw_circle(p,5,c)
func progress91():
	box(43,718,548,4,Color("30435d"),2)
	box(43,718,maxf(6.,548.*(choice+1)/items.size()),4,tint,2)
