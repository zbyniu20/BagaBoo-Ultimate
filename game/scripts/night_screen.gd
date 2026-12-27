extends "res://scripts/front.gd"
# A camera-space handset. No browser, web service or second viewport.
var track:=[]
var here
var pin
var map:=[]
var lines:=[]
var last_view:=[]

func line_at(y:float,size:int,color:String):
	var l:=Label3D.new()
	l.font_size=size
	l.position=Vector3(0,y,-1.79)
	l.modulate=Color(color)
	l.outline_size=0
	l.no_depth_test=true
	l.render_priority=9
	lines.append(l)
	add_child(l)

var launcher
var focus_bar
var selection=[]
var unread
var last_route_m:=-1
var next_m:=-1

var bezel
const MAP_SIZE=Vector2(.812,.54)
const MAP_Y=.118

func art(texture,size:Vector2,depth:=0.):
	var tile=plate(0,0,size.x,size.y,"ffffff",depth)
	var mat=tile.material_override
	mat.albedo_texture=texture
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold=.4
	return tile

func _ready():
	add_child(board)
	bezel=art(preload("res://assets/slate32.svg"),Vector2(1.02,2.06))
	launcher=art(preload("res://assets/launcher31.svg"),Vector2(1.02,2.06))
	focus_bar=plate(0,.14,.822,.18,"145464",.02)
	unread=plate(.179,-.008,.033,.033,"ff4253",.04)
	selection.append(art(preload("res://assets/focus32.svg"),Vector2(.199,.199),.03))
	var district=art(preload("res://assets/districts31.svg"),MAP_SIZE,.02)
	district.position.y=MAP_Y
	map.append(district)
	for k in 10: map.append(plate(0,0,.017,.017,"ffcc83",.05))
	for k in 12: track.append(plate(0,0,.012,.012,"d6ff80",.06))
	here=art(preload("res://assets/bearing53.svg"),Vector2(.064,.064),.075)
	pin=art(preload("res://assets/waypoint53.svg"),Vector2(.06,.06),.07)
	line_at(.911,31,"ffffff")
	lines[0].position.x=-.282
	line_at(.73,45,"fff4e2")
	for y in [.34,.14,-.06]: line_at(y,46 if y==.14 else 32,"ffdb99" if y==.14 else "bdd1e4")
	line_at(-.552,43,"f1efdf")
	line_at(-.67,35,"85dfd6")
	line_at(-.817,30,"c4d6ef")

func dot(node,p:Vector3):
	node.position.x=p.x/720.*MAP_SIZE.x
	node.position.y=MAP_Y-(p.z+192.)/480.*MAP_SIZE.y

func display(app,os,items:Array):
	var i:int=app.cursor
	var home:bool=os.page<0
	var quick_id:int=os.quick.destination(os,app.city,i) if os.page==15 else -1
	var geo:bool=(os.page==0 and i<9) or os.page==3 or quick_id>=0
	var heading:float=app.cam.global_rotation.y if geo else 0.
	var v:=[os.page,i,app.flash if app.flash_time>0 else "",app.journal.failed,items,os.hint_time>0,app.city.coins,os.digits,os.secret_call,app.city.pos,app.city.flooded,app.city.foot,os.target,int(app.phone.clock),os.Lang.index,os.total,app.xr,roundi(heading*57.29578)]
	show()
	if v==last_view: return
	last_view=v
	scale=Vector3(1.,1.,1.) if app.xr else Vector3(1.29,1.29,1.)
	launcher.visible=home
	unread.visible=home and os.apps.unread(app.journal)>0
	var dial:bool=os.page==9
	if dial: show_keys(items,i,3,true)
	elif grid: grid.hide()
	focus_bar.visible=not geo and not home and not dial
	bezel.visible=not home
	var marker=selection[0]
	marker.visible=home
	if home:
		marker.position.x=(i%4-1.5)*.220
		marker.position.y=-.32 if i>=16 else .536-int(i/4)*.205
	last_route_m=-1
	next_m=-1
	for tile in map: tile.visible=geo
	for tile in track: tile.hide()
	here.visible=geo
	pin.visible=geo
	var title:String="NIGHTWIRE" if os.page<0 else os.trn(os.APPS[os.page])
	var caption:String=os.detail(app,i) if os.page>=0 else os.detail(app,i-4) if i>=4 else ["Frame a ghost","Respond to a distress call","Locate your ride","End a phone activity"][i]
	if home:
		caption=("%s    /    %d • 45"%[os.district(app.world.coast.area),os.total]) if i>=4 else caption
		if os.Lang.index==1 and i<4: caption=["Uchwyć widmo","Odpowiedz na SOS","Wskaż drogę powrotną","Zatrzymaj zadanie"][i]
		if os.hint_time>0: caption=os.tip
	if geo:
		var point:Vector3=os.Quick.point(os,quick_id) if quick_id>=0 else os.hub(i) if os.page==0 else os.gate(i)
		dot(here,app.city.pos)
		here.rotation.z=heading
		dot(pin,point)
		for k in 10: dot(map[map.size()-10+k],os.gate(k))
		var road=os.navigation.path(app.city,point)
		while track.size()<road.size()-1:
			track.append(plate(0,0,.012,.012,"d6ff80",.06))
		for k in range(road.size()-1):
			var a:Vector3=road[k]
			var b:Vector3=road[k+1]
			var segment=track[k]
			dot(segment,(a+b)*.5)
			segment.mesh.size=Vector2(maxf(.013,absf(a.x-b.x)*MAP_SIZE.x/720.),maxf(.013,absf(a.z-b.z)*MAP_SIZE.y/480.))
			segment.show()
		if road.is_empty(): caption=os.trn(os.Quick.WORDS[9])
		else:
			last_route_m=ceili(os.Quick.distance(road,app.city.pos,point))
			var next_point=os.navigation.next(app.city,point)
			var local:Vector3=(next_point-app.city.pos).rotated(Vector3.UP,-heading)
			var arrow=("→" if local.x>0 else "←") if absf(local.x)>absf(local.z) else ("↑" if local.z<0 else "↓")
			next_m=ceili(local.length())
			caption="%s  %d m    /    %s  %s  %d m"%[os.trn(os.Quick.WORDS[12 if app.city.foot else 13]),last_route_m,os.trn(os.Quick.WORDS[11]),arrow,next_m]
	var fields:=["%s    /    $%d    /    %02d:%02d"%["AURORA" if os.total==45 else "NW",app.city.coins,int(app.phone.clock/60.)%24,int(app.phone.clock)%60],
		title+"    %02d / %02d"%[i+1,items.size()],items[(i-1+items.size())%items.size()],items[i],items[(i+1)%items.size()],items[i] if (geo or home) else "",caption,
		"↑ ↓   /   A   •   B   /   X" if app.xr else "↑ ↓    ENTER    ESC    P"]
	if home:
		fields[1]="%s    •    $%d"%["AURORA" if os.total==45 else "Nightwire",app.city.coins]
		fields[7]="← ↑ ↓ →    ENTER    ESC    P"
	if quick_id>=0: fields[5]=os.Quick.title(os,quick_id)
	if app.xr and home: fields[7]=os.T.t("hand")
	if dial:
		fields[5]=os.digits+"·".repeat(9-os.digits.length())
		fields[6]=os.trn("In-game calls only|Tylko w grze|Nur im Spiel|Solo en el juego|En jeu uniquement|Alleen in de game|Solo nel gioco|Somente no jogo")
		fields[7]="← ↑ ↓ →    A  •  B  /  X" if app.xr else "← ↑ ↓ →    ENTER    ESC    P"
	if app.flash_time>0: fields[6]=app.flash
	if app.journal.failed: fields[6]=os.T.t("again")
	fields[0]="%02d:%02d"%[int(app.phone.clock/60.)%24,int(app.phone.clock)%60]
	for k in fields.size():
		var label:Label3D=lines[k]
		label.visible=not (geo or home or dial) or k not in [2,3,4]
		label.text=fields[k]
		if k==6:
			fit_caption(label,fields[5]!="")
			continue
		var width:=.19 if k==0 else .776
		label.pixel_size=minf(.00186,width/maxf(1.,measure(label.text,label.font_size)))

# Use the full lower card when there is no subtitle. Wrap on word
# boundaries before shrinking the type, leaving room for the controls.
func fit_caption(label:Label3D,with_title:bool):
	var rows:=label.text.split("\n")
	var limit:=2 if with_title else 3
	var size:=label.font_size
	while rows.size()<limit:
		var longest:=-1
		var span:=.776/.00139
		for i in rows.size():
			var w:=measure(rows[i],size)
			if w>span and " " in rows[i].strip_edges():
				longest=i
				span=w
		if longest<0: break
		var words:=rows[longest].split(" ",false)
		var cut:=1
		var dist:=INF
		for j in range(1,words.size()):
			var diff:=absf(measure(" ".join(words.slice(0,j)),size)-span*.5)
			if diff<dist:
				cut=j
				dist=diff
		rows[longest]=" ".join(words.slice(0,cut))
		rows.insert(longest+1," ".join(words.slice(cut)))
	label.text="\n".join(rows)
	label.position.y=-.67 if with_title else -.609
	var height:=.135 if with_title else .235
	var step:=ThemeDB.fallback_font.get_height(size)+label.line_spacing
	label.pixel_size=minf(.00186,height/(rows.size()*step))
	for row in rows:
		label.pixel_size=minf(label.pixel_size,.776/maxf(1.,measure(row,size)))
