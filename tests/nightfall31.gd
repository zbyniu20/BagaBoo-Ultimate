extends "continuity.gd"

func press(key):
	var event=InputEventKey.new()
	event.keycode=key
	event.pressed=true
	app._unhandled_key_input(event)
	app.redraw()

func run():
	boot()
	app.journal.mark("lock6")
	app.enter(36)
	var os=app.street.night
	var screen=os.screen
	var j=app.journal
	var city=app.city
	app.toggle_handset()
	check(app.panel=="phone" and app.menu_list().size()==20,"launcher")
	check(screen.launcher.mesh is QuadMesh and screen.launcher.visible,"whole sprite sheet")
	check(screen.map.size()==11 and screen.map[0].mesh is QuadMesh,"map sheet")
	for i in 20:
		app.go("phone",i)
		var bar=screen.selection[0]
		check(absf(bar.position.x-(i%4-1.5)*.220)<.001 and absf(bar.position.y-(-.32 if i>=16 else .536-int(i/4)*.205))<.001,"cursor")
		press(KEY_UP)
		check(app.cursor==posmod(i-4,20),"grid up")
		press(KEY_DOWN)
		check(app.cursor==i,"grid down")
		press(KEY_RIGHT)
		check(app.cursor==posmod(i+1,20),"right")
		press(KEY_LEFT)
		check(app.cursor==i,"left")
	app.select()
	check(os.page==15 and screen.map[0].visible and screen.last_route_m>0,"nearest preview")
	var closest=os.quick.closest(os,city)
	app.select()
	check(app.panel=="" and os.target==closest and closest in range(9,19),"nearest route")
	for k in [1,9,19,19]:
		os.pin(k)
		os.page=15
		app.go("handset",2)
		app.select()
		check(os.Quick.pins(j)[0]==k,"saved")
	check(os.Quick.pins(Journal.new(fn))==[19,9,1],"durable, one per destination")
	check(app.vault30.capture(j) and app.vault30.slots[0].body.contains("routes31"),"portable favourites")
	os.pin(2)
	app.go("handset",2)
	app.select()
	check(os.Quick.pins(j)==[19,9,1],"full list protected")
	app.go("handset",7)
	app.select()
	check(os.Quick.pins(j)==[19,1],"delete selected")
	os.apps.task=1
	app.go("handset",4)
	app.select()
	check(os.apps.task==1 and os.target==2,"no dispatch cancellation")
	os.apps.task=-1
	app.select()
	check(os.target==1 and app.panel=="","saved route")
	var old=j.data.routes31
	j.data.routes31=[-1,INF,"1",9]
	check(os.Quick.pins(j)==[],"corrupt pins")
	j.data.routes31=old
	for foot in [true,false]:
		for flooded in [true,false]:
			city.foot=foot
			city.flooded=flooded
			for from in 9:
				city.pos=os.hub(from)
				for k in 20:
					var to=os.Quick.point(os,k)
					var road=os.navigation.path(city,to)
					var distance=os.Quick.distance(road,city.pos,to)
					check(not road.is_empty() and distance>=city.pos.distance_to(to)-.01,"route")
					for i in range(1,road.size()):
						check(road[i].x==road[i-1].x or road[i].z==road[i-1].z,"orthogonal")
	app.go("phone",4)
	app.select()
	app.go("handset",0)
	check(screen.last_route_m>0 and screen.next_m>=0,"instructions")
	check(not screen.launcher.visible and screen.pin.visible,"map replaces launcher")
	var previous=screen.lines[6].text
	app.cam.rotation.y+=PI
	app.redraw()
	check(screen.lines[6].text!=previous,"guidance follows head yaw")
	app.phone.clock=72.
	app.redraw()
	check(screen.lines[0].text.ends_with("01:12"),"live time")
	app.toggle_handset()
	check(not screen.visible,"dismiss")
	app.enter(-1)
	app.toggle_handset()
	check(app.panel!="phone","no handset outside port")
	for id in range(1,36):
		app.enter(id)
		if id%4==0: await process_frame
		var count:=0
		for node in app.world.get_children():
			if node is MultiMeshInstance3D and node.multimesh.use_custom_data:
				count+=1
				check(node.multimesh.instance_count>0,"nonempty")
		check(count>=3 and count<=10,"material budget "+str(id))
	app.sound.ambience(-1)
	await process_frame
	app.free()
	# Let the audio mixer release the last active sample before exit.
	await create_timer(.15).timeout
	for ext in ["",".cfg",".bak",".new",".reserve",".timeline"]:
		if FileAccess.file_exists(fn+ext): DirAccess.remove_absolute(fn+ext)
	print("Nightfall31 ",passed,"/",passed+failed)
	quit(int(failed>0))
