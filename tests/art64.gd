extends SceneTree
const P=preload("res://scripts/props64.gd")
const Route=preload("res://scripts/route64.gd")
const Rooms=preload("res://scripts/rooms64.gd")
var good:=0
var bad:=0

func check(value:bool,what:String):
	if value: good+=1
	else:
		printerr("FAIL "+what)
		bad+=1

func motif(w,key:String):
	for child in w.get_children():
		if child is MultiMeshInstance3D and child.multimesh.mesh==P.meshes[key]:
			return child.visibility_range_end>0 and child.multimesh.instance_count>0
	return false

func _initialize(): call_deferred("run")
func run():
	P.prepare()
	check(P.meshes.size()==18,"18 imported meshes")
	var total:=0
	var peak:=0
	for key in P.meshes:
		var mesh=P.meshes[key]
		var arrays=mesh.surface_get_arrays(0)
		var count=arrays[Mesh.ARRAY_INDEX].size()/3
		peak=maxi(peak,count)
		total+=count
		check(mesh.get_surface_count()==1 and count>0 and count<=1800,key+" surfaces")
		check(arrays[Mesh.ARRAY_COLOR]!=null and arrays[Mesh.ARRAY_NORMAL]!=null,key+" colour and normals")
	print("Original props: ",total," triangles, largest ",peak)
	var a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://art64-"+str(OS.get_process_id())
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	var board=Rooms.signboard
	check(board!=null and board.get_surface_count()==1,"single signboard")
	for i in 6:
		a.go("top",i)
		a.redraw()
		check(a.hud.focus_tile.visible and a.hud.labels[3].text=="","menu "+str(i))
	for id in 16:
		a.arcade(id,1337)
		check(is_instance_valid(a.cabinet64) and a.cabinet64.mesh==P.meshes[P.ARCADE[id]],"arcade "+str(id))
		a.go("top")
		check(a.cabinet64==null,"release "+str(id))
	for j in 7: a.journal.mark("lock"+str(j))
	for i in range(1,36):
		a.enter(i)
		check(a.zone==i and motif(a.world,Route.SIGNS[i]),"route "+str(i))
		if i%6==0: await process_frame
	for i in 10:
		a.undertow_site=i
		a.enter(53)
		check(a.hunt.site==i and motif(a.hunt.shell,Rooms.SITES[i]),"undertow "+str(i))
	for i in range(38,46):
		a.enter(i)
		check(a.zone==i and motif(a.world,["Valve","Masque","Rosette","Spool","Coil","Sand","Compass","Lantern"][i-38]),"arena "+str(i))
	a.enter(36)
	var c=a.world.coast
	var f=c.frontage64
	var shared=f.mm
	check(shared.instance_count==500,"bounded pool")
	for i in 9:
		var point=Vector3(-240+(i%3)*240,0,-360+(i/3)*156)
		c.update(point)
		check(c.area==i and f.writes==25,"jump "+str(i))
		c.update(point+Vector3.ONE*.2)
		check(c.changed==0 and shared==f.mm,"no rebuild")
		c.update(point+Vector3.RIGHT*12.)
		check(f.writes==5 and shared==f.mm,"strip reuse")
		c.update(point)
		# Dummy rendering has no GPU buffers to read. Run with a real
		# display driver for the additional per-instance position checks.
		if DisplayServer.get_name()=="headless": continue
		var visible:=0
		for j in shared.instance_count:
			var p=shared.get_instance_transform(j).origin
			if p.y<0.: continue
			visible+=1
			check(shared.custom_aabb.has_point(p) and c.building(floori(p.x/12),floori(p.z/12)),"storefront "+str(i))
			if p.y<2.3: check(absf(fposmod(p.x,12.)-6.)>1.3,"entrance")
		check(visible>0,"visible shops")
	a.enter(-1)
	check(Rooms.signboard==board,"reuse")
	a.sound.ambience(-1)
	a.queue_free()
	await create_timer(.35).timeout
	print("Art64 ",good,"/",good+bad)
	quit(int(bad>0))
