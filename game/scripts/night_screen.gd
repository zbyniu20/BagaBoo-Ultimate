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

func _ready():
	add_child(board)
	plate(0,0,1.53,1.79,"385069",0)
	plate(0,0,1.49,1.75,"0a1326",.01)
	plate(0,.74,1.47,.24,"172941",.02)
	plate(0,-.655,1.42,.006,"355075",.02)
	plate(0,.14,1.39,.17,"164b57",.02)
	plate(-.68,.14,.018,.17,"66ebc2",.03)
	for i in 3:
		for j in 3: map.append(plate((i-1)*.39,.12+(1-j)*.226,.38,.215,"203f59",.03))
	for i in range(-9,10): map.append(plate(i*.058,.12,.004,.67,"48728b",.04))
	for i in range(-6,7): map.append(plate(0,.12+i*.05,1.16,.004,"48728b",.04))
	map.append(plate(0,-.08,.1,.05,"1684c8",.05))
	map.append(plate(.019,-.08,.008,.072,"76ead4",.06))
	for k in 10: map.append(plate(0,0,.015,.015,"faa688",.05))
	for k in 12: track.append(plate(0,0,.012,.012,"b8f365",.06))
	here=plate(0,0,.036,.036,"60ffce",.07)
	pin=plate(0,0,.038,.038,"ffae54",.07)
	line_at(.721,39,"80ebd7")
	line_at(.53,44,"fff4e2")
	for y in [.34,.14,-.06]: line_at(y,46 if y==.14 else 32,"ffdb99" if y==.14 else "91acc7")
	line_at(-.326,39,"f1efdf")
	line_at(-.519,35,"85dfd6")
	line_at(-.737,34,"a4b8db")

func dot(node,p:Vector3):
	node.position.x=p.x/720.*1.16
	node.position.y=.12-(p.z+192.)/480.*.67

func display(app,os,items:Array):
	var i:int=app.cursor
	var geo:bool=(os.page==0 and i<9) or os.page==3
	var v:=[os.page,i,app.flash if app.flash_time>0 else "",app.journal.failed,items,os.hint_time>0,app.city.coins,os.digits,os.secret_call]
	show()
	if v==last_view: return
	last_view=v
	for tile in map: tile.visible=geo
	for tile in track: tile.hide()
	here.visible=geo
	pin.visible=geo
	var title:String="NIGHTWIRE" if os.page<0 else os.trn(os.APPS[os.page])
	var caption:String=os.detail(app,i) if os.page>=0 else os.detail(app,i-4) if i>=4 else ["Frame a ghost","Respond to a distress call","Locate your ride","End a phone activity"][i]
	if os.hint_time>0 and os.page==-1: caption=os.tip
	if geo:
		var point:Vector3=os.hub(i) if os.page==0 else os.gate(i)
		dot(here,app.city.pos)
		dot(pin,point)
		for k in 10: dot(map[map.size()-10+k],os.gate(k))
		var road=os.navigation.path(app.city,point)
		for k in mini(track.size(),road.size()-1):
			var a:Vector3=road[k]
			var b:Vector3=road[k+1]
			var segment=track[k]
			dot(segment,(a+b)*.5)
			segment.mesh.size=Vector3(maxf(.008,absf(a.x-b.x)*1.16/720.),maxf(.008,absf(a.z-b.z)*.67/480.),.004)
			segment.show()
		caption+="    %dm"%ceili(point.distance_to(app.city.pos))
	var fields:=["%s    /    $%d    /    %02d:%02d"%["AURORA" if os.total==45 else "NW",app.city.coins,int(app.phone.clock/60.)%24,int(app.phone.clock)%60],
		title+"    %02d / %02d"%[i+1,items.size()],items[(i-1+items.size())%items.size()],items[i],items[(i+1)%items.size()],items[i] if geo else "",caption,
		"↑ ↓   /   A   •   B   /   X" if app.xr else "↑ ↓    ENTER    ESC    P"]
	if app.xr and os.page<0: fields[5]=os.T.t("hand")
	if os.page==9: fields[5]="Local   /   No real calls"
	if app.flash_time>0: fields[6]=app.flash
	if app.journal.failed: fields[6]=os.T.t("again")
	lines[0].modulate=Color("da9fff" if os.total==45 else "80ebd7")
	for k in fields.size():
		var label:Label3D=lines[k]
		label.visible=not geo or k not in [2,3,4]
		label.text=fields[k]
		label.pixel_size=minf(.0021,1.3/maxf(1.,measure(label.text,label.font_size)))
