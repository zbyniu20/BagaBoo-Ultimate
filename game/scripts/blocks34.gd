extends RefCounted

# A district workshop and an existing walk-in property. Markers are built
# once and culled by distance. No colliders are added to the drivable lanes.
const Coast=preload("res://scripts/coast.gd")
const Words=preload("res://scripts/words34.gd")
const PAINT=["","f4ac45","32dabc","9d62dc","f05473"]
const INK="18253b"
const MINT="37eed1"
const GOLD="ffbf57"
const LIGHT="fff6ac"
var homes:Array[Vector3]=[]
var bays:Array[Vector3]=[]
var garages:=[]
var signs:=[]
var windows:=[]
var keys:=[]
var district:=0
var damage_wait:=0.

static func number(j,k:String,limit:int)->int:
	var n=j.data.get(k,0)
	return clampi(int(n),0,limit) if typeof(n) in [TYPE_FLOAT,TYPE_INT] else 0

static func trust(j,id:int)->int:
	return number(j,"trust34_"+str(id),3)

static func tier(j,id:int)->int:
	return number(j,"home34_"+str(id),2)

func build(w,app):
	var ink=w.ink
	for i in 9:
		var hub:Vector3=app.street.night.hub(i)
		var bay:=hub+Vector3(-24,0,12)
		# Anchor the gantry on at least two occupied corners. Each post sits
		# within a parcel, outside the portion that can be walked or driven.
		var score_bay:=-INF
		for x in range(-4,1):
			for z in range(-2,3):
				var location:=hub+Vector3(12*x,0,12*z)
				if Coast.basin(location) or location.distance_to(hub)<12 or location.length()<14.: continue
				if Coast.district(location)!=i or location in Coast.SPOTS: continue
				var supports:=0
				for dx in [-1,0]:
					for dz in [-1,0]:
						if Coast.building(roundi(location.x/12.)+dx,roundi(location.z/12.)+dz): supports+=1
				var grade:=supports*10.-location.distance_to(hub+Vector3(-24,0,12))*.28
				if grade>score_bay:
					score_bay=grade
					bay=location
		bays.append(bay)
		var best:=INF
		var place:=Vector3.ZERO
		for x in range(-4,5):
			for z in range(-4,4):
				var lot:=hub+Vector3(x*12+6,0,z*12+6)
				if not Coast.building(floori(lot.x/12.),floori(lot.z/12.)) or Coast.basin(lot): continue
				if Coast.district(lot)!=i: continue
				var score:=lot.distance_to(hub+Vector3(26,0,4))
				if score<best:
					best=score
					place=lot
		homes.append(place)
		var g:=Node3D.new()
		w.add_child(g)
		g.position=bay
		var tint:String=Coast.TINT[i]
		var roof:=Vector3.UP*4.32
		ink.shape(g,roof,Vector3(6.,.32,5.6),INK)
		for s in [-1,1]:
			ink.shape(g,roof+Vector3(0,0,s*2.83),Vector3(6.1,.18,.1),tint)
			ink.shape(g,Vector3(2.07*s,.044,0),Vector3(.09,.048,5.24),GOLD)
			ink.shape(g,Vector3(1.63*s,4.14,0),Vector3(.19,.09,4.98),LIGHT)
			for k in 6:
				ink.shape(g,Vector3(1.81*s,.042,k*.78-2.),Vector3(.45,.04,.16),tint).rotation.y=.52*s
			# Suspension cables keep the floor clear on all four approaches.
			for side in [-1,1]:
				var foot:=Vector3(s*3.86,0,side*3.86)
				var lot:=bay+foot
				if not Coast.building(floori(lot.x/12.),floori(lot.z/12.)): continue
				ink.shape(g,foot+Vector3.UP*2.14,Vector3(.21,4.28,.21),INK)
				for k in 6:
					ink.shape(g,foot+Vector3.UP*(.45+k*.49),Vector3(.24,.21,.24),GOLD if k%2 else tint)
				ink.shape(g,foot*.84+Vector3.UP*4.24,Vector3(.26,.26,2.1),tint).rotation.y=side*s*.785
		for side in [-1,1]:
			for axis in 2:
				var yaw:float=axis*PI*.5
				var face:=Vector3(0,4.24,side*2.95).rotated(Vector3.UP,yaw)
				var normal:Vector3=Vector3.BACK.rotated(Vector3.UP,yaw)*side
				ink.shape(g,face,Vector3(3.39,1.16,.22),INK).rotation.y=yaw
				ink.shape(g,face+normal*.14+Vector3.UP*.54,Vector3(3.46,.083,.061),MINT).rotation.y=yaw
				ink.shape(g,face+normal*.15,Vector3(1.98,.19,.09),LIGHT).rotation=Vector3(0,yaw,.24)
				for k in [-1,1]:
					ink.shape(g,face+normal*.15+Vector3(1.07,.23+k*.17,0).rotated(Vector3.UP,yaw),Vector3(.54,.155,.095),GOLD).rotation=Vector3(0,yaw,k*.49)
				ink.shape(g,face+normal*.15+Vector3(-.98,-.21,0).rotated(Vector3.UP,yaw),Vector3(.47,.47,.12),GOLD,"gem")
		ink.combine(g,"bay34_"+str(i))
		garages.append(g)
		var home:=Node3D.new()
		w.add_child(home)
		home.position=place+Vector3(0,2.51,2.34)
		ink.shape(home,Vector3.ZERO,Vector3(3.45,.38,.28),INK)
		ink.shape(home,Vector3.DOWN*.17,Vector3(3.47,.05,.33),tint)
		ink.combine(home,"home34_"+str(i))
		signs.append(home)
		var key=ink.shape(home,Vector3(0,0,.2),Vector3(.3,.3,.11),GOLD,"gem")
		keys.append(key)
		var bulbs:=[]
		for k in 3:
			var row:=Node3D.new()
			home.add_child(row)
			for side in [-1,1]:
				var v:=Vector3(side*(.55+k*.43),0,.17)
				ink.shape(row,v,Vector3(.31,.14,.08),MINT)
				ink.shape(row,v+Vector3.DOWN*(.51+.16*k),Vector3(.16,.46,.17),GOLD,"gem")
			ink.combine(row,"home34_lights"+str(k))
			bulbs.append(row)
		windows.append(bulbs)
	refresh(app)

func refresh(app):
	var c=app.city
	var j=app.journal
	if app.street.night.paired:
		c.setup34=0
		c.damage34=0
		# Only the shared Quest city carries cosmetic paint. Tuning stays neutral.
		c.paint34=number(j,"paint34_"+str(c.vehicle),4) if app.street.shared.live else 0
	else:
		c.setup34=number(j,"setup34_"+str(c.vehicle),3)
		c.damage34=number(j,"damage34_"+str(c.vehicle),3)
		c.paint34=number(j,"paint34_"+str(c.vehicle),4)
	for i in 9:
		keys[i].visible=tier(j,i)>0
		for k in 3: windows[i][k].visible=trust(j,i)>k

func door(i:int)->Vector3:
	return homes[i]+Vector3.BACK*3.35

func tick(app,dt:float,allow:bool):
	var c=app.city
	for i in 9:
		garages[i].visible=not app.street.night.paired and c.pos.distance_squared_to(bays[i])<76.*76.
		signs[i].visible=not app.street.night.paired and c.pos.distance_squared_to(homes[i])<76.*76.
	damage_wait=maxf(0.,damage_wait-dt)
	if not allow or c.foot or c.damage34>=3 or damage_wait>0.: return
	if c.impact>(7.5 if c.setup34==3 else 4.5):
		damage_wait=4.
		var j=app.journal
		var before=j.snapshot(c)
		j.data["damage34_"+str(c.vehicle)]=c.damage34+1
		if j.commit(before,c):
			refresh(app)
			app.notice(Words.t("dent"),Words.t("dent"))

func price(j,i:int)->int:
	return (180+20*(i%3)) if tier(j,i)==0 else 145

func cost(c,j,i:int)->int:
	# Local tenants supply the garage. Tier two includes a service plan.
	if i==0: return c.damage34*(15 if tier(j,district)==2 else 20)
	if i==4 or i==6: return 0
	if i==5: return 15 if tier(j,district)==2 else 25
	if j.has("part34_%d_%d"%[c.vehicle,i]): return 0
	return [0,135,90,120][i]-(25 if trust(j,district)==3 else 0)

func service(app,i:int):
	var c=app.city
	var j=app.journal
	if c.foot or absf(c.speed)>.46 or c.pos.distance_to(bays[district])>3.: return
	if i not in range(7): return
	var charge:=cost(c,j,i)
	if c.coins<charge:
		app.city_message("funds")
		return
	var before=j.snapshot(c)
	c.coins-=charge
	if i==0: j.data["damage34_"+str(c.vehicle)]=0
	elif i in [5,6]:
		j.data["paint34_"+str(c.vehicle)]=1+c.paint34%4 if i==5 else 0
	else:
		if i<4: j.data.marks["part34_%d_%d"%[c.vehicle,i]]=true
		j.data["setup34_"+str(c.vehicle)]=i%4
	if j.commit(before,c):
		refresh(app)
		app.go("bay34",i)
		app.notice(Words.t("done"),Words.t("done"))

func manage(app,i:int):
	var c=app.city
	var j=app.journal
	if not c.foot or c.pos.distance_to(door(district))>2.42: return
	var owned:=tier(j,district)
	var before=j.snapshot(c)
	var amount:=0
	if i==0 and owned<2:
		amount=-price(j,district)
		j.data["home34_"+str(district)]=owned+1
	elif i==1 and owned>0:
		amount=number(j,"rent34_"+str(district),1200)
		j.data["rent34_"+str(district)]=0
	elif i==2 and owned>0:
		var lot:=homes[district]+Vector3.BACK*6
		if not Coast.passage(lot,false,true): return
		c.parking=lot
		c.parked_yaw=PI/2
		app.go("")
		app.notice(Words.t("parked"),Words.t("parked"))
		return
	else: return
	if c.coins+amount<0:
		j.data=before[0]
		app.city_message("funds")
		return
	c.coins=mini(100000000,c.coins+amount)
	if j.commit(before,c):
		refresh(app)
		app.go("house34",i)

func decorate(w,j,at:Vector3):
	var id:=homes.find(at)
	if id<0 or tier(j,id)==0: return
	var p:=Vector3(0,2.87,5.04)
	w.block(p,Vector3(3.94,.72,.16),INK)
	for k in 9:
		w.block(p+Vector3((k-4)*.41,0,-.12),Vector3(.32,.43,.09),Coast.TINT[k] if tier(j,k)>0 else "374457")
	if tier(j,id)>1:
		for side in [-1,1]:
			w.block(Vector3(side*1.65,3.6,0),Vector3(.09,.06,8.48),MINT)
			for k in 7:
				w.block(Vector3(side*1.65,3.33,k*1.24-3.72),Vector3(.25,.55,.25),GOLD if k%2 else MINT,"gem")
