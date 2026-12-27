extends SceneTree
# One client, 29 remote players and its local reflection.
var passed:=0
var failed:=0
func check(ok:bool,label:String):
	if ok: passed+=1
	else:
		failed+=1
		printerr("FAIL ",label)
func _initialize(): call_deferred("run")
func run():
	var crew=preload("res://scripts/crew.gd").new()
	var room=preload("res://scripts/room.gd").new()
	var gallery=preload("res://scripts/gallery.gd").new()
	var rig:=Node3D.new()
	var cam:=Node3D.new()
	root.add_child(rig)
	rig.add_child(cam)
	rig.add_child(crew)
	crew.voice=preload("res://scripts/voice.gd").new()
	crew.ink=preload("res://scripts/archipelago.gd").new()
	gallery.ink=crew.ink
	room.guest=30
	for id in range(1,31):
		var pose:=[0,1.58,0,-.55,.37,-.15,.42,1.18,-.56,.02*id]
		room.team.append([id,-1,[id*1.5,0,0],pose,id==1,false,0,0,[],0,0,0,0])
	crew.update(room,-1,Vector3.ZERO,.02)
	check(crew.actors.size()==29 and not crew.actors.has(30),"local avatar excluded")
	check(crew.actors[1].boss and crew.actors[1].tag.text.contains("BoyIsGamer"),"admin")
	check(crew.actors[5].head.material_override==crew.actors[11].head.material_override,"shared fur")
	check(crew.actors[5].head.material_override!=crew.actors[6].head.material_override,"distinct colors")
	for a in crew.actors.values():
		var remote:bool=a.id>=5
		var distant53:bool=a.id>=10
		check(a.get("detail",0)==(2 if distant53 else 1 if remote else 0),"distance band")
		check(a.head.mesh==crew.actors[10 if distant53 else 5 if remote else 1].head.mesh,"shared mesh at same distance")
		check(a.get("far",false)==remote and a.parts.size()==8 and a.root.get_child_count()==8,"only upper body")
		var triangles:=0
		for part in a.parts:
			check(part.mesh.get_surface_count()==1 and part.material_override==a.head.material_override,"one shared coat")
			triangles+=part.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
		check(triangles>0 and triangles<=(600 if distant53 else 4100 if remote else 11277),"triangle limit")
		for i in 2:
			var hand:Node3D=a.palms[i]
			var shoulder:Vector3=a.chest.position+a.chest.basis*Vector3(.303*(2*i-1),.179,.005)
			for offset in [Vector3.ZERO,Vector3.UP*.84,Vector3.DOWN,Vector3.FORWARD*.6,Vector3(.18,.12,-.32)]:
				var target:Vector3=shoulder+offset
				hand.position=target
				crew.solve_arm(a,i)
				var arm:Node3D=a.arms[i]
				var fore:Node3D=a.elbows[i]
				check(hand.position.is_equal_approx(target) and hand.transform.is_finite(),"hand tracking")
				check((arm.position-arm.basis.y*.5).is_equal_approx(shoulder),"shoulder")
				check((arm.position+arm.basis.y*.5).is_equal_approx(fore.position-fore.basis.y*.5),"elbow")
				check((fore.position+fore.basis.y*.5).is_equal_approx(target),"wrist")
	var walker=crew.actors[5]
	var distant=walker.head.mesh
	var near=crew.actors[1].head.mesh
	check(near!=distant,"simplified mesh")
	for sample in [[2.,distant],[3.,near],[1.,near],[0.,distant]]:
		await process_frame
		crew.update(room,-1,Vector3(sample[0],0,0),.02)
		check(walker.head.mesh==sample[1] and walker.parts.size()==8,"stationary player and distance hysteresis")
	gallery.open(null,crew,rig,room.guest,false)
	cam.position=Vector3.UP*1.58
	var palms:=[Vector3(-.4,.81,-.32),Vector3(.42,1.2,-.44)]
	gallery.reflect(crew,cam,palms,[true,false],0)
	var a=gallery.avatar
	check(a.parts.size()==8 and a.root.get_child_count()==8 and not a.has("legs"),"waist up reflection")
	check(a.palms[0].name=="HandRight" and a.palms[0].position.is_equal_approx(Vector3(-.4,.81,.32)),"reflection")
	check(not a.arms[1].visible and not a.elbows[1].visible and not a.palms[1].visible,"tracking loss")
	gallery.reflect(crew,cam,palms,[true,true],1)
	check(a.palms[1].visible and a.elbows[1].visible and a.arms[1].visible,"tracking restored")
	gallery.close()
	room.team.clear()
	# The renderer coalesces multiple physics ticks per frame.
	await process_frame
	crew.update(room,-1,Vector3.ZERO,.02)
	check(crew.actors.is_empty(),"cleanup")
	crew.voice.free()
	crew.ink.free()
	rig.queue_free()
	await process_frame
	print("Gorilla ",passed,"/",passed+failed)
	quit(1 if failed else 0)
