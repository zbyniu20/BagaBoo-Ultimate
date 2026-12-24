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

func sheet(texture):
	var tile=plate(0,.12,1.16,.67,"ffffff",.03)
	tile.material_override.albedo_texture=texture
	return tile

func _ready():
	add_child(board)
	plate(0,0,1.54,1.82,"325664",0)
	plate(0,0,1.51,1.79,"091525",.01)
	plate(0,.718,1.49,.195,"102c3c",.02)
	plate(0,.849,.29,.037,"030916",.03)
	plate(0,-.644,1.34,.005,"335265",.02)
	plate(0,-.841,.31,.013,"8acccc",.03)
	focus_bar=plate(0,.14,1.39,.17,"164b57",.02)
	launcher=sheet(preload("res://assets/launcher31.svg"))
	unread=plate(.556,.098,.039,.039,"ff7059",.06)
	for side in [-1,1]:
		selection.append(plate(0,0,.196,.009,"ffdc90",.05))
		selection.append(plate(0,0,.009,.155,"ffdc90",.05))

	map.append(sheet(preload("res://assets/districts31.svg")))
	for k in 10: map.append(plate(0,0,.015,.015,"faa688",.05))
	for k in 12: track.append(plate(0,0,.012,.012,"b8f365",.06))
	here=plate(0,0,.036,.036,"60ffce",.07)
	pin=plate(0,0,.038,.038,"ffae54",.07)
	line_at(.717,36,"80ebd7")
	line_at(.53,44,"fff4e2")
	for y in [.34,.14,-.06]: line_at(y,46 if y==.14 else 32,"ffdb99" if y==.14 else "91acc7")
	line_at(-.315,41,"f1efdf")
	line_at(-.514,35,"85dfd6")
	line_at(-.737,32,"a4b8db")

func dot(node,p:Vector3):
	node.position.x=p.x/720.*1.16
	node.position.y=.12-(p.z+192.)/480.*.67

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
	scale=Vector3(1.,1.,1.) if app.xr else Vector3(1.28,1.28,1.)
	launcher.visible=home
	unread.visible=home and os.apps.unread(app.journal)>0
	focus_bar.visible=not geo and not home
	for k in selection.size():
		var marker=selection[k]
		marker.visible=home
		if home:
			var side:float=-1. if k<2 else 1.
			marker.position.x=(i%5-2)*.232+(.096*side if k%2 else 0.)
			marker.position.y=.12+(1.5-int(i/5))*.1675+(.077*side if k%2==0 else 0.)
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
		dot(pin,point)
		for k in 10: dot(map[map.size()-10+k],os.gate(k))
		var road=os.navigation.path(app.city,point)
		while track.size()<road.size()-1:
			track.append(plate(0,0,.012,.012,"b8f365",.06))
		for k in range(road.size()-1):
			var a:Vector3=road[k]
			var b:Vector3=road[k+1]
			var segment=track[k]
			dot(segment,(a+b)*.5)
			segment.mesh.size=Vector2(maxf(.008,absf(a.x-b.x)*1.16/720.),maxf(.008,absf(a.z-b.z)*.67/480.))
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
		fields[1]="NIGHTWIRE   /   %02d"%[i+1]
		fields[7]="← ↑ ↓ →    ENTER    ESC    P"
	if quick_id>=0: fields[5]=os.Quick.title(os,quick_id)
	if app.xr and home: fields[7]=os.T.t("hand")
	if os.page==9: fields[5]="Tylko w grze" if os.Lang.index==1 else "Local   /   No real calls"
	if app.flash_time>0: fields[6]=app.flash
	if app.journal.failed: fields[6]=os.T.t("again")
	lines[0].modulate=Color("da9fff" if os.total==45 else "80ebd7")
	for k in fields.size():
		var label:Label3D=lines[k]
		label.visible=not (geo or home) or k not in [2,3,4]
		label.text=fields[k]
		label.pixel_size=minf(.0021,1.3/maxf(1.,measure(label.text,label.font_size)))
