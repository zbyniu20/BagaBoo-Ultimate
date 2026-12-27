extends SceneTree
# Art-only regression checks. Counts are for direct Works batches, not GPU draws.
var passed:=0
var failed:=0
var peak:=0
var total:=0
var low:=100
var high:=0
var a
func verify(ok:bool,what:String):
	if ok: passed+=1
	else:
		failed+=1
		printerr("FAIL "+what)

func audit(w,label:String):
	var count:=0
	var batches:=0
	var tris:=0
	for child in w.get_children():
		if child is MultiMeshInstance3D and child.multimesh.use_custom_data:
			var mm:MultiMesh=child.multimesh
			count+=mm.instance_count
			batches+=1
			tris+=mm.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3*mm.instance_count
			verify(mm.instance_count>0 and child.material_override is ShaderMaterial,label+" paint")
	verify(batches>0 and batches<=10,label+" batches")
	low=mini(low,batches)
	high=maxi(high,batches)
	peak=maxi(peak,tris)
	total=maxi(total,count)
	return count

func report(label:String):
	print(label," batches ",low,"..",high," peak pieces ",total," peak triangles ",peak)
	peak=0
	total=0
	low=100
	high=0

func _initialize(): call_deferred("run")
func run():
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://art53-"+str(OS.get_process_id())
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	for j in 7: a.journal.mark("lock"+str(j))
	a.set_physics_process(false)
	a.enter(-1)
	var hub=a.world.station
	audit(a.world,"station")
	report("station")
	for i in range(-1,7):
		hub.pos=hub.points[i]*.759 if i>=0 else Vector3.ZERO
		hub.step(a.rig,[Vector3.ZERO,Vector3.ZERO],[0.,0.],[false,false],Vector2.ZERO,.016,0.)
		verify(hub.near==i,"activation "+str(i))
		for j in 7: verify(hub.signals[j].visible==(i==j),"signal "+str(i))
	hub.pos=Vector3.ZERO
	var actor=a.crew.model(97,false)
	var normal=actor.head.mesh
	var uv=normal.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
	var channels={}
	for p in uv: channels[roundi(p.y*4.)]=true
	for k in [5,6,7]: verify(channels.has(k),"face UV "+str(k))
	for sample in [[6.,0],[7.,1],[14.9,1],[15.,2],[13.,2],[12.,1],[5.,0],[21.,2],[2.,0]]:
		a.crew.set_distance(actor,sample[0]*sample[0])
		verify(actor.get("detail",0)==sample[1],"LOD "+str(sample))
	verify(actor.head.mesh==normal,"restore face")
	actor.talking=true
	a.crew.face_voice(actor)
	verify(actor.head.material_override.get_shader_parameter("speaking")==true,"speaking")
	actor.talking=false
	a.crew.face_voice(actor)
	verify(actor.head.material_override==actor.chest.material_override,"silence")
	actor.root.free()
	var deep=a.deep52
	var themes={}
	for id in 56:
		if id==52: continue
		deep.begin(a,id)
		audit(deep.root,"studio "+str(id))
		themes[deep.Stage.theme(id)]=true
		verify(deep.pads.size()==2 and deep.lights.size()==2,"pair")
		for side in 2:
			verify(deep.props[side].position.is_equal_approx(Vector3((side*2-1)*.42,1.22,-1.27)),"control anchor")
		a.go("top")
	verify(themes.size()==8,"all themes")
	report("studios")
	for k in 7:
		deep.maze=k
		deep.begin(a,52)
		audit(deep.root,"maze")
		verify(deep.pins.size()==4 and deep.opponent.position==Vector3(10,1,10),"maze actors")
		a.go("top")
	report("maze")
	for i in 8:
		deep.selected=i
		deep.begin(a,-1)
		audit(deep.valley.cache[i],"island")
		a.go("top")
	report("islands")
	for id in range(1,36):
		a.enter(id)
		verify(a.zone==id and a.walk!=null and a.walk.stage_id==id,"loaded route "+str(id))
		audit(a.world,"campaign "+str(id))
		if id%4==0: await process_frame
	report("campaign")
	for id in [38,39,40,41,42,43,44,45,49,50,51,52,54,55,56]:
		a.enter(id)
		verify(a.zone==id,"loaded venue "+str(id))
		audit(a.world,"venue "+str(id))
		await process_frame
	report("venues")
	for i in 10:
		a.undertow_site=i
		a.enter(53)
		audit(a.world,"undertow "+str(i))
		await process_frame
	report("undertow")
	a.sound.ambience(-1)
	a.queue_free()
	await create_timer(.35).timeout
	print("Art53 ",passed,"/",passed+failed)
	quit(int(failed>0))
