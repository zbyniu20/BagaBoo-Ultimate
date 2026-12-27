extends RefCounted
const POS=[Vector3(-84,0,-12),Vector3(-144,0,-12),Vector3(-84,0,-120),Vector3(48,0,-12),Vector3(96,0,-72),Vector3(240,0,-120),Vector3(240,0,-348),Vector3(108,0,-300),Vector3(12,0,-204),Vector3(-108,0,-204),Vector3(-228,0,-300),Vector3(-300,0,-84)]
var selected:=-1
var next:=0
var light:OmniLight3D
var target:Node3D
var snapshot:=[]
var page:=0
var board:Node3D
var cooldown:=0.

func rows(a):
	return [a.line("Mapa","Map"),a.line("Bieżący cel","Current goal"),a.line("Ekipa","Crew"),a.line("Portfel","Wallet"),a.line("Latarka","Flashlight"),a.line("Zapisz punkt","Drop pin"),a.line("Mój punkt","My pin"),a.line("Kronika","Chronicle"),a.line("Klucze portu","Harbour keys"),a.line("Zasilanie skarbca","Vault power"),a.line("Wróć","Back")]

func point(a)->Vector3:
	if a.city and not a.hunt: return a.city.pos
	if a.walk: return a.walk.pos
	if a.hunt and "pos" in a.hunt: return a.hunt.pos
	return a.rig.position-Vector3.UP*a.offset

func bearing(a,d:Vector3):
	var v=a.cam.global_basis.inverse()*d
	var dir="↑" if -v.z>absf(v.x) else ("↓" if v.z>absf(v.x) else ("→" if v.x>0 else "←"))
	return dir+"   %d m"%roundi(d.length())

func can_cut(a):
	return a.city and not a.hunt and not a.city.online and not a.room.guest and not a.room.active and a.city.job==7 and a.city.seals==1 and a.journal.total52("harbor52_")==12

func describe(a)->String:
	var pos=point(a)
	match a.cursor:
		0: return "X  %.1f      Z  %.1f"%[pos.x,pos.z]
		1:
			if a.walk: return a.destination(0)+"   %d  ·  %d / %d"%[a.zone,a.walk.count,a.walk.points.size()]
			if a.city and selected>=0: return "◆ "+bearing(a,POS[selected]-pos)
			if a.hunt and "site" in a.hunt: return a.hunt.TASKS[a.hunt.site]
			return a.line("Stacja • Wyprawy → Deep Signal","Station • Expeditions → Deep Signal")
		2: return str(a.room.count)+"  •  MIC "+a.on_off(a.voice.live) if a.room.guest else "Solo"
		3: return "%d XP   •   %d ◆"%[a.journal.xp(),a.shop.balance(a.journal)]
		4: return a.on_off(is_instance_valid(light) and light.visible)
		5: return a.line("A • oznacz bieżącą pozycję","A • mark current position")
		6: return bearing(a,snapshot[1]-pos) if snapshot.size()==2 and snapshot[0]==a.zone else "—"
		7: return "Deep Signal  %d / 56    ◆   %d / 40"%[a.journal.total52("trial52_"),a.journal.total52("find52_")]
		8: return "%d / 12   "%a.journal.total52("harbor52_")+(a.line("A • namierz klucz","A • locate key") if a.city and not a.hunt and not a.room.guest else a.line("Tylko w porcie solo","Solo port only"))
		9:
			if not can_cut(a): return a.line("12 kluczy • Skarbiec mgły solo • zdobądź kartę","12 keys • Solo Fog vault • Get keycard")
			if a.city.quiet_vault52: return a.line("Alarm wyłączony","Alarm disabled")
			return a.line("A • wyłącz alarm","A • cut power") if pos.distance_to(POS[0])<3.6 else "◆  "+bearing(a,POS[0]-pos)
	return "B"

func open(a):
	if a.panel=="relay52":
		a.go("")
		return
	if a.panel!="" or a.zone==0 or a.spatial_active() or a.room.active or a.room.guest: return
	a.go("relay52")
	draw(a)

func choose(a):
	match a.cursor:
		4:
			if not is_instance_valid(light):
				light=OmniLight3D.new()
				a.cam.add_child(light)
				light.position.z=-.42
				light.omni_range=4.8
				light.light_energy=1.44
				light.light_color=Color("ffdda7")
			else: light.visible=not light.visible
		5: snapshot=[a.zone,point(a)]
		8:
			if not a.city or a.hunt or a.room.guest: return
			selected=-1
			for i in 12:
				var k=(next+i)%12
				if not a.journal.has52("harbor52_"+str(k)):
					selected=k
					next=(k+1)%12
					break
			if selected>=0:
				if not is_instance_valid(target): target=a.island.shape(a.world,Vector3.ZERO,Vector3(.34,.74,.34),"ffbf57","gem")
				target.position=POS[selected]+Vector3.UP*1.35
				target.show()
			a.go("")
		9:
			if can_cut(a) and point(a).distance_to(POS[0])<3.6:
				a.city.quiet_vault52=true
				a.sound.ring(3,point(a))
				a.go("")
				a.notice("Alarm wyłączony","Alarm disabled")
		10: a.go("")
		_: a.go("")
func tick(a,dt):
	if selected<0 or not a.city or a.hunt or a.room.guest or a.panel!="": return
	cooldown-=dt
	target.rotation.y+=dt
	var distance=point(a).distance_to(POS[selected])
	if distance<3.6:
		if a.journal.mark52("harbor52_"+str(selected)):
			a.sound.ring(3,point(a))
			a.notice("Klucz portu • %d / 12"%a.journal.total52("harbor52_"),"Harbour key • %d / 12"%a.journal.total52("harbor52_"))
			target.hide()
			selected=-1
	elif cooldown<=0 and a.flash_time<=0:
		cooldown=5.
		var dir=bearing(a,POS[selected]-point(a))
		a.notice("Klucz  "+dir,"Key  "+dir)
func close_map():
	if is_instance_valid(board): board.free()
	board=null

func reset():
	close_map()
	if is_instance_valid(light): light.free()
	if is_instance_valid(target): target.free()
	selected=-1
	snapshot=[]

func draw(a):
	close_map()
	if a.cursor!=0: return
	board=Node3D.new()
	a.cam.add_child(board)
	board.position=Vector3(0,-.165,-1.62)
	var pos=point(a)
	var coords=[]
	if a.walk:
		for i in mini(a.walk.points.size(),a.walk.count+2): coords.append(a.walk.points[i])
	elif a.city and not a.hunt:
		for i in 12:
			if a.journal.has52("harbor52_"+str(i)) or i==selected: coords.append(POS[i])
	elif a.hunt and "graph" in a.hunt and a.hunt.has_method("center"):
		for cell in a.wrist.visited:
			if a.hunt.graph.has(cell): coords.append(a.hunt.center(cell))
	for p in coords:
		var ratio=.00048 if a.city else .010
		var d=Vector2(p.x-pos.x,pos.z-p.z)*ratio
		if absf(d.y)<.135 and absf(d.x)<.54: a.island.shape(board,Vector3(d.x,d.y,0),Vector3(.023,.023,.012),"ffbf57","gem")
	a.island.shape(board,Vector3(0,0,.01),Vector3(.027,.037,.014),"37eed1","roof")
