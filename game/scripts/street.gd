extends "res://scripts/quay.gd"
const Coast=preload("res://scripts/coast.gd")
const Door=preload("res://scripts/loft.gd")
var shared=preload("res://scripts/city81.gd").new()
var night=preload("res://scripts/night_wire.gd").new()
var watch=preload("res://scripts/watch.gd").new()
var traffic=preload("res://scripts/commute.gd").new()
var door:Node3D
var address:=Vector3.ZERO
var near:=false
var active:=false
var rear:=false
var heist=preload("res://scripts/heist35.gd").new()
var drive=preload("res://scripts/drive35.gd").new()
var life=preload("res://scripts/life34.gd").new()
var board=preload("res://scripts/dispatch33.gd").new()

static func kind(p:Vector3)->int:
	return posmod(floori(p.x/12.)+5*floori(p.z/12.)+Coast.district(p),6)

func build(w,app):
	journal=app.journal
	door=Node3D.new()
	w.add_child(door)
	w.ink.shape(door,Vector3(0,1.08,0),Vector3(1.44,2.16,.11),DARK)
	for side in [-1,1]:
		w.ink.shape(door,Vector3(side*.71,1.1,.07),Vector3(.08,2.24,.15),BLUE)
	w.ink.shape(door,Vector3(.44,.94,.13),Vector3(.15,.15,.15),GOLD,"gem")
	w.ink.shape(door,Vector3(0,2.25,.13),Vector3(1.9,.13,.68),GOLD)
	for s in [-1,1]:
		w.ink.shape(door,Vector3(s*.326,1.48,.077),Vector3(.555,.969,.033),"23516a")
		for y in [1.01,1.69,1.94]:
			w.ink.shape(door,Vector3(s*.326,y,.101),Vector3(.572,.045,.045),GOLD)
		for y in [.31,.59]:
			w.ink.shape(door,Vector3(s*.326,y,.081),Vector3(.531,.232,.057),"364260")
		w.ink.shape(door,Vector3(.111*s,1.18,.165),Vector3(.037,.34,.037),GOLD)
		w.ink.shape(door,Vector3(.654*s,1.14,.169),Vector3(.031,2.16,.037),GOLD)
	w.ink.combine(door,"loft-door65")
	door.hide()
	traffic.build(w,app,self)
	watch.build(w,app)
	night.build(w,app)
	board.build(w,app)
	life.build(w,app)
	drive.build(w)
	heist.build(w)
	ferry.build(w)
	harbor.setup(journal)
	restore_grid(w)

var ferry=preload("res://scripts/ferry160.gd").new()
var harbor=preload("res://scripts/harbor135.gd").new()
var grid_signs=[]
func restore_grid(w):
	harbor.refresh(journal)
	for i in 3:
		if grid_signs.size()<=i:
			var sign=Node3D.new()
			w.add_child(sign)
			sign.position=Vector3(-144+144*i,0,-192)
			w.ink.shape(sign,Vector3(2,1.9,0),Vector3(.1,3.8,.1),"292945")
			var letter=Label3D.new()
			sign.add_child(letter)
			letter.position=Vector3(2,4,0)
			letter.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			letter.font_size=74
			letter.pixel_size=.008
			grid_signs.append(sign)
		var stage=int(journal.data.get("grid109_"+str(i),0))
		var outcome=int(journal.data.get("outcome109_"+str(i),0))
		var mode=stage if stage else harbor.modes[i]
		var pole=grid_signs[i]
		pole.visible=mode in range(1,7)
		if pole.visible:
			var letter=pole.get_child(1)
			letter.modulate=Color("78eacc" if mode in [1,3,4] else "ff8869")
			letter.text=["","⚡","SOS","⚡ +","⚡ !","SOS +","SOS ◆"][mode]

func available(app)->bool:
	var c=app.city
	return not c.road35 and not c.busy34 and c.foot and not c.job and not c.load_mask and not app.room.active and not app.world.strand.enabled and app.world.tour.mode<0 and app.phone.mode<0

func update(app,dt:float):
	clock+=dt
	harbor.tick(app,dt)
	var c=app.city
	var x:=floori(c.pos.x/12.)
	var z:=floori(c.pos.z/12.)
	var best:=INF
	active=false
	near=false
	for row in [z,z-1,z+1]:
		if not Coast.building(x,row): continue
		var spot:=Vector3(x*12+6,0,row*12+6)
		var behind:bool=c.pos.z<spot.z
		var entry:=spot+Vector3.BACK*(-2.15 if behind else 2.15)
		var distance:float=c.pos.distance_squared_to(entry)
		if distance>=best: continue
		address=spot
		rear=behind
		best=distance
		door.position=entry
		door.rotation.y=PI if rear else 0.
	if dt>0:
		if shared.live:
			life.blocks.tick(app,dt,false)
		else:
			life.tick(app,dt)
			traffic.simulate(app,dt,available(app) and watch.mode<0 and board.job<0)
		watch.tick(app,dt)
	night.tick(app,dt)
	active=(board.job<0 or board.step==board.SEARCH) and not night.paired and watch.mode<0 and available(app) and traffic.guest<0 and best<144.
	door.visible=active
	near=active and c.pos.distance_to(door.position)<2.35

func use(app):
	if watch.mode>=0:
		watch.confirm27(app)
		return
	update(app,0.)
	if app.city.pair35:
		heist.use(app.city)
		return
	if app.city.road35 or life.use(app): return
	if board.use(app): return
	if board.job<0 and night.use(app): return
	if not near:
		if board.job<0 and available(app) and not shared.live: traffic.hire()
		return
	app.city.speed=0
	app.dash.hide()
	app.world.hide()
	var inside=Door.new()
	app.hunt=inside
	inside.from_rear=rear
	inside.start(app,address,kind(address))
	app.go("")

func label(app)->String:
	if heist.id>=0: return heist.hud(app.city)
	if drive.id>=0: return drive.hint(app.city)
	if shared.live:
		var common=shared.hint(app)
		if common!="": return common
	var info:String=life.prompt(app)
	if info!="": return info
	if board.job>=0:
		if board.step==board.SEARCH and near and address==board.address: return "A  •  "+Txt.t(66)+"   ◆"
		return board.hint(app)
	if watch.mode>=0: return watch.hint(app)
	var wire:String=night.hint(app)
	if wire!="" and not near: return wire
	if not near and available(app) and traffic.hint(app.city)!="": return traffic.hint(app.city)
	if not active: return ""
	var d:Vector3=app.rig.basis.inverse()*(door.position-app.city.pos)
	return ("A • "+Txt.t(66) if near else "%s %dm"%[("←" if d.x<0 else "→") if absf(d.x)>absf(d.z) else ("↑" if d.z<0 else "↓"),ceili(d.length())])+"   "+Txt.t(67+kind(address))
