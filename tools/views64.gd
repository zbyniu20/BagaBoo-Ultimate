extends SceneTree
# Desktop visual QA, direct viewport captures in an isolated profile.
var a
var folder:String
var lens:Camera3D
var picks:Array
var palms=[Vector3(-.25,1.12,-.4),Vector3(.25,1.12,-.4)]
func _initialize():
	var args=OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name()=="headless" or OS.has_feature("android"):
		quit(2)
		return
	folder=args[0]
	picks=Array(args).slice(1)
	if not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder) or not DirAccess.get_files_at(folder).is_empty():
		quit(2)
		return
	var valid=RegEx.new()
	valid.compile("^(station|menu|tutorial|player|face|copper|city|high|market|car|tide|driver|driving|clearhud|arcadeave|wharf|elevated|sunset|plaza|tram|canal|boulevard|port|avenue|garage|(dive|trial|map|hunter|walk|arena|motor|ward)[0-9]{1,2})$")
	for key in picks:
		if valid.search(key)==null:
			quit(2)
			return
		var value=key.to_int()
		if (key.begins_with("motor") and value>=12) or (key.begins_with("ward") and value>=9) or (key.begins_with("dive") and value>=10) or (key.begins_with("trial") and value>=56) or ((key.begins_with("map") or key.begins_with("walk") or key.begins_with("hunter")) and (value<1 or value>35)) or (key.begins_with("arena") and value not in [38,39,40,41,42,43,44,45,49,50,51,52,54,55,56]):
			quit(2)
			return
	call_deferred("run")
func shot(key:String,eye:Vector3,aim:Vector3,angle:=59.):
	lens.global_position=eye
	lens.look_at(aim)
	lens.fov=angle
	lens.make_current()
	for i in 2: await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	if img==null or img.save_png(folder.path_join(key+".png"))!=OK:
		push_error("Missing view "+key)
		quit(3)
		return
	print("FRAME ",key," ",img.get_size()," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
func run():
	seed(6459)
	var fn="user://views64-"+str(OS.get_process_id())+"-"+str(Time.get_unix_time_from_system())
	a=preload("res://scenes/station.tscn").instantiate()
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	for j in 7: a.journal.mark("lock"+str(j))
	a.set_physics_process(false)
	a.set_process(false)
	lens=Camera3D.new()
	root.add_child(lens)
	lens.near=.04
	a.stamp=2.65
	a.enter(-1)
	if picks.is_empty(): picks=["station","player","map8","map19","map24","map28","trial1","trial53","city","port","market"]
	for k in picks:
		seed(819+("driving" if k=="clearhud" else str(k)).hash())
		a.enter(-1)
		a.go("")
		a.hud.hide()
		a.status.hide()
		a.hint.hide()
		for h in a.hands:h.hide()
		if k=="menu":
			a.go("top")
			a.redraw()
			a.hud.show()
			await shot(k,a.cam.global_position,a.cam.global_position-a.cam.global_basis.z,56.)
		elif k=="tutorial":
			a.enter(0)
			a.hint.hide()
			a.status.hide()
			await shot(k,Vector3(0,1.55,1.12),Vector3(0,2.24,-7.),69.)
		elif k=="station":
			a.world.animate(21.,Vector3.ZERO)
			await shot(k,Vector3(0,1.57,.82),Vector3(0,2.54,-4.26),70.)
		elif k in ["player","face","copper"]:
			var actor=a.crew.model(5 if k=="copper" else 6,false)
			a.crew.dress(actor,0)
			actor.root.position=Vector3(0,0,-1.8)
			actor.root.rotation.y=PI+.28
			actor.head.rotation.y=-.19
			actor.tag.hide()
			for i in 2:
				actor.palms[i].position=Vector3((i*2-1)*.52,.79 if i==0 else .93,-.42)
				actor.palms[i].rotation.x=-.39
				a.crew.solve_arm(actor,i)
			await shot(k,Vector3(.15,1.47,.07),Vector3(0,1.51 if k=="face" else 1.22,-1.8),26. if k=="face" else 43.)
			actor.root.free()
		elif k.begins_with("map"):
			a.enter(k.trim_prefix("map").to_int())
			if a.walk==null or a.zone!=k.trim_prefix("map").to_int():
				push_error("Route unavailable "+k)
				quit(4)
				return
			a.trail_tick(.016,Vector2.ZERO,palms,[0.,0.],[true,true])
			await shot(k,Vector3(0,1.58,.96),Vector3(0,1.85,-6),68.)
		elif k.begins_with("hunter") or k.begins_with("walk"):
			var id=k.trim_prefix("hunter").trim_prefix("walk").to_int()
			a.enter(id)
			a.trail_tick(.016,Vector2.ZERO,palms,[0.,0.],[true,true])
			a.hud.hide()
			if k.begins_with("hunter"):
				var monster=a.world.monster
				var v=monster.global_basis.z
				await shot(k,monster.global_position+v*2.85+Vector3.UP*1.41,monster.global_position+Vector3.UP*1.37,58.)
			else:
				var p=a.walk.points
				var center=p.size()/2
				await shot(k,p[center-1]+Vector3.UP*1.56,p[center]+Vector3.UP*1.88,72.)
		elif k.begins_with("trial"):
			var s=a.deep52
			s.begin(a,k.trim_prefix("trial").to_int())
			s.step(a,.016,palms,[0.,0.],[true,true],Vector2.ZERO,false)
			await shot(k,Vector3(0,1.55,.27),Vector3(0,1.51,-3.3),67.)
			a.go("top")
		elif k.begins_with("arena"):
			a.enter(k.trim_prefix("arena").to_int())
			await shot(k,Vector3(0,1.6,.72),Vector3(0,2.11,-9.),78.)
		elif k.begins_with("dive"):
			a.undertow_site=k.trim_prefix("dive").to_int()
			a.enter(53)
			var d=a.hunt
			var start=d.center(d.start_cell)
			var v=(d.center(d.graph[d.start_cell][0])-start).normalized()
			d.shell.animate(.1,start,true)
			await shot(k,start-v*1.72+Vector3.UP*1.56,start+v*5.+Vector3.UP*1.4,69.)
		else:
			a.enter(36)
			a.city.foot=true
			var loc=Vector3(0,0,-4)
			var aim=Vector3(-2,3,-19)
			var height=1.68
			match k:
				"driving","clearhud":
					a.city.foot=false
					loc=Vector3(0,0,-12.)
					a.city.speed=5.
				"arcadeave":
					loc=Vector3(2.5,0,-5.5)
					aim=Vector3(4.,2.,-12.)
				"wharf":
					loc=Vector3(0.,0,-20.)
					aim=Vector3(3.,2.8,-42.)
					height=1.42
				"driver":
					a.city.foot=false
					loc=Vector3(0,0,-1.)
					aim=Vector3(0,-1.62,-8)
					height=1.58
				"sunset":
					loc=Vector3(0,0,-95)
					aim=Vector3(16,6,-107)
					a.phone.clock=189.
				"tram":
					loc=Vector3(-5,0,-11)
					aim=Vector3(1,6.42,-20)
					a.city.time=8.21
					height=4.79
				"plaza":
					loc=Vector3(1.06,0,-14.5)
					aim=Vector3(6,2.38,-17.61)
					height=1.58
				"elevated":
					loc=Vector3(3.21,0,-3.48)
					aim=Vector3(-12,5.63,-24.4)
					height=5.63
				"boulevard":
					loc=Vector3(1.58,0,-12.1)
					aim=Vector3(-6,2.4,-20)
					a.city.parking=Vector3(-1,0,-15.75)
					a.city.parked_yaw=PI-.51
					height=1.48
				"canal":
					a.city.time=77.
					loc=Vector3(12,0,-35)
					aim=Vector3(-7,1.97,-35.7)
					height=1.35
				"car":
					loc=Vector3(2.41,0,-3.36)
					aim=Vector3(0,1.07,0)
					height=1.13
				"tide":
					loc=Vector3(12,0,-39)
					aim=Vector3(-14,2,-51)
					a.city.time=77.
				"port":
					loc=Vector3(0,0,-23)
					aim=Vector3(12,2,-44)
					height=3.1
				"high":
					loc=Vector3(-11,0,-11)
					aim=Vector3(17,1,-35)
					height=13.2
				"market":
					loc=Vector3(312,0,-386)
					aim=Vector3(318,3,-402)
				"avenue":
					loc=Vector3(0,0,-174)
					aim=Vector3(3,5,-202)
				"garage":
					loc=Vector3(3,0,-6)
					aim=Vector3(0,1.7,2)
			if k.begins_with("motor"):
				a.city.vehicle=k.to_int()
				loc=Vector3(2.51,0,-3.22)
				aim=Vector3(0,.928,0)
				height=1.19
			if k.begins_with("ward"):
				var id=k.to_int()
				loc=Vector3(-240+240*(id%3),0,-360+156*(id/3))
				aim=loc+Vector3(5,3.8,-13)
			a.city.pos=loc
			a.city_tick(.015,Vector2.ZERO,true)
			a.world.coast.update(loc)
			if k in ["driving","clearhud"]:
				a.hud.show()
				a.redraw()
				if k=="clearhud":
					a.stamp+=6.
					a.redraw()
				await shot(k,a.cam.global_position,a.cam.global_position-a.cam.global_basis.z,78.)
				continue
			a.hud.hide()
			a.status.hide()
			a.hint.hide()
			await shot(k,loc+Vector3.UP*height,aim,63.)
	a.enter(-1)
	a.sound.ambience(-1)
	a.queue_free()
	await create_timer(.38).timeout
	quit()
