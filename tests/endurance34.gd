extends "continuity.gd"
const Coast=preload("res://scripts/coast.gd")
const Route=preload("res://scripts/harbor_map.gd")
func run():
	boot()
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var s=app.street
	var life=s.life
	var b=life.blocks
	var e=life.event
	var route=Route.new()
	var doors:={}
	var bays:={}
	var peak:=0
	var count=app.world.get_child_count()
	for id in 9:
		var bay=b.bays[id]
		bays[bay]=true
		doors[b.homes[id]]=true
		var posts:=0
		for x in [-1,1]:
			for z in [-1,1]:
				var p=bay+Vector3(x*3.86,0,z*3.86)
				if Coast.building(floori(p.x/12.),floori(p.z/12.)):
					posts+=1
					check(not Coast.road(p,true),"anchors outside walking area")
		check(posts>=2,"bay supports "+str(id))
		c.pos=Vector3.ZERO
		c.foot=false
		for water in [true,false]:
			c.flooded=water
			var road=route.path(c,bay)
			check(not road.is_empty() and road[-1]==bay,"bay connected")
			for v in 10:
				c.vehicle=v
				var ok:=true
				for i in range(1,road.size()):
					var a:Vector3=road[i-1]
					var z:Vector3=road[i]
					var angle=Vector3.FORWARD.signed_angle_to(a.direction_to(z),Vector3.UP)
					for k in ceili(a.distance_to(z))+1:
						var at=a.move_toward(z,float(k))
						if not c.clearance(at,angle) or not Coast.passage(at,false,water): ok=false
				check(ok,"bay route "+str([id,water,v]))
		c.vehicle=0
		c.pos=s.night.hub(id)
		for k in 10:
			e.accept(app)
			for frame in 17:
				life.tick(app,1./30.)
				s.traffic.simulate(app,1./30.,false)
			e.reset(c)
			life.law.report(app,3)
			for frame in 17: life.tick(app,1./30.)
			life.law.finish(app,false)
			peak=maxi(peak,app.world.get_child_count())
			check(not c.busy34 and not life.law.drone.visible and not e.marker.visible,"reset")
		await process_frame
	check(doors.size()==9 and bays.size()==9,"distinct locations")
	check(peak==count,"fixed world node count")
	print("Endurance34 ",passed,"/",passed+failed," world children ",count," peak ",peak)
	app.queue_free()
	await create_timer(.4).timeout
	quit(int(failed>0))
