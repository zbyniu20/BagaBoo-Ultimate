extends "continuity.gd"
const Roads=preload("res://scripts/arteries35.gd")
const GPS=preload("res://scripts/harbor_map.gd")
func run():
	boot()
	app.journal.mark("lock6")
	app.enter(36)
	var c=app.city
	var gps=GPS.new()
	var count:=0
	var sites:=[]
	for i in 9:
		for d in [0.,144.]:
			sites.append(Roads.center(i,d)*Vector3(1,0,1))
	for mission in app.street.heist.SITES:
		for stage in mission:
			for location in stage: sites.append(location)
	for flood in [true,false]:
		c.flooded=flood
		for dest in sites:
			var path=gps.path(c,dest)
			var clear:bool=path.size()>1 and path[0]==Vector3.ZERO and path[-1]==dest
			for i in range(1,path.size()):
				var a:Vector3=path[i-1]
				var b:Vector3=path[i]
				var yaw:float=atan2(a.x-b.x,a.z-b.z)
				var steps:=ceili(a.distance_to(b)*2.)
				for k in steps+1:
					var v:=a.lerp(b,k/float(steps))
					if not c.clearance(v,yaw):
						if clear: print("blocked ",dest," at ",v," flood ",flood)
						clear=false
					count+=1
			check(clear,"garage to "+str(dest))
	print("Approach35 ",passed,"/",passed+failed," samples ",count)
	app.queue_free()
	await create_timer(.4).timeout
	quit(int(failed>0))
