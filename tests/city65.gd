extends SceneTree
const Fleet=preload("res://scripts/fleet65.gd")
const Coast=preload("res://scripts/coast.gd")
var passed:=0
var failed:=0
func check(ok:bool,what:String):
	if ok: passed+=1
	else:
		failed+=1
		printerr("FAIL "+what)

func _initialize(): call_deferred("run")
func run():
	var a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://city65-"+str(OS.get_process_id())+"-"+str(Time.get_unix_time_from_system())
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	var start=a.zone
	a.enter(36)
	check(a.zone==start,"lock remains")
	a.journal.mark("lock6")
	a.enter(36)
	check(a.zone==36 and a.city!=null,"enter port")
	var c=a.world.coast
	var source=c.terraces.templates
	var peak=0
	for k in 12:
		var v=a.crew.vehicle(a.world,false,k,"934742")
		check(v.get_child_count()>0,"visual "+str(k))
		if k in Fleet.IDS:
			var body=v.get_node("Coachwork")
			var copy=a.crew.vehicle(a.world,true,k,"47b1ba")
			var other=copy.get_node("Coachwork")
			var geo=body.mesh.surface_get_arrays(0)
			var n=geo[Mesh.ARRAY_INDEX].size()/3
			peak=maxi(n,peak)
			check(body.mesh.get_surface_count()==1 and n<=2200 and n>=500,"mesh budget "+str(k))
			check(body.mesh==other.mesh and body.material_override!=other.material_override,"shared geometry and independent paint")
			var bounds=body.mesh.get_aabb()
			check(bounds.position.y>=-.008 and bounds.position.y<.03 and bounds.size.z<3.51,"floor and length")
			check(bounds.size.x<2.31 and bounds.size.x>1.5 and bounds.size.y<2.06,"size")
			var tags={}
			for uv in geo[Mesh.ARRAY_TEX_UV]: tags[roundi(uv.x*4.)]=true
			check(tags.size()==5,"five surfaces in one material")
			copy.free()
		v.free()
	print("Peak vehicle triangles ",peak)
	var f=c.frontage64
	var mk=c.terraces
	var peak_tri=0
	var max_live=0
	var min_live=9999
	var seen={}
	for k in 9:
		var p=Vector3(-240+(k%3)*240,0,-360+(k/3)*156)
		c.update(p)
		check(c.area==k,"district "+str(k))
		for j in 9:
			var eye=p+Vector3(j*12,0,0)
			c.update(eye)
			var b=c.batch
			var mapping=b.count==b.mesh.visible_instance_count and b.count<=1350
			for i in b.count:
				if b.rows[b.keys[i]]!=i or b.poses[b.keys[i]].origin.y< -1.: mapping=false
			check(mapping and b.count==b.rows.size()-b.rows.count(-1),"dense city rows")
			max_live=maxi(b.count,max_live)
			min_live=mini(b.count,min_live)
			var facing=0
			var cells=0
			for x in range(c.center.x-2,c.center.x+3):
				for z in range(c.center.y-2,c.center.y+3):
					var lot=Vector2i(x,z)
					if Coast.building(x,z) and not c.landmarks.has(lot):
						facing+=1+int(z==c.center.y)
						cells+=2+int(x==c.center.x)+int(z==c.center.y)
			check(f.mm.visible_instance_count==facing*10 and facing<=30,"shopfront occlusion")
			var total=0
			var tris=0
			for i in 4:
				var pool=mk.pools[i]
				var count=pool.visible_instance_count
				total+=count
				tris+=count*pool.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
				if count>0: seen[i]=true
				check(pool.mesh==source[i] and pool.instance_count==mk.CAPACITY[i] and count<=mk.CAPACITY[i] and pool.mesh.get_surface_count()==1,"bounded kit")
				if DisplayServer.get_name()!="headless":
					for row in count:
						var pose=pool.get_instance_transform(row)
						var center=pose.origin
						var offset=center-Vector3(c.center.x*12+6,0,c.center.y*12+6)
						check(offset.dot(pose.basis.z)<.001,"back sides not drawn")
						check(Coast.building(floori(center.x/12),floori(center.z/12)),"avoid squares")
			peak_tri=maxi(tris,peak_tri)
			check(total==cells and total<=60,"exact number of visible sides")
			c.update(eye)
			check(c.changed==0,"stable")
	check(seen.size()==4,"all styles")
	check(peak_tri<=10000,"terrace triangle budget")
	print("Peak terrace triangles ",peak_tri)
	print("Live city boxes ",min_live," to ",max_live," / 1350")
	for mesh in source:
		var data=mesh.surface_get_arrays(0)
		var vertices=data[Mesh.ARRAY_VERTEX].size()
		check(vertices<=data[Mesh.ARRAY_INDEX].size()/36*8,"welded corners")
		print("Terrace vertices ",vertices," vs ",data[Mesh.ARRAY_INDEX].size()/36*24)
	c.update(Vector3.ZERO)
	var count_full=mk.count.duplicate()
	for i in 12: mk.frame(.025,c)
	check(not mk.reduced,"ignore brief spike")
	for i in 62: mk.frame(.025,c)
	check(mk.reduced and mk.count[3]==0 and mk.count[0]+mk.count[1]+mk.count[2]<=24 and count_full!=mk.count,"reduce distant decorations only")
	for i in 350: mk.frame(.0139,c)
	check(mk.reduced,"avoid oscillation")
	for i in 740: mk.frame(.0139,c)
	check(not mk.reduced and count_full==mk.count,"restore after sustained recovery")
	var vehicle=a.city
	vehicle.foot=false
	for i in [0,6,7,10,11,8]:
		vehicle.vehicle=i
		a.city_tick(.016,Vector2.ZERO,true)
		check(a.cabin35.visible==(i in Fleet.IDS),"correct cockpit "+str(i))
	var resting=a.console65.needle.rotation.z
	a.console65.sample(9.,.7,.1)
	check(a.console65.needle.rotation.z<resting and a.console65.wheel.rotation.z<0,"instruments")
	vehicle.foot=true
	a.city_tick(.016,Vector2.ZERO,true)
	check(not a.dash.visible and a.world.parked!=null,"on foot")
	for i in [1,5,14,18,24,25]:
		a.enter(i)
		check(a.zone==i and a.world.get_node_or_null("Moon65")!=null,"world "+str(i))
		await process_frame
	a.enter(-1)
	a.sound.ambience(-1)
	a.queue_free()
	await create_timer(.4).timeout
	print("City65 ",passed,"/",passed+failed)
	quit(int(failed>0))
