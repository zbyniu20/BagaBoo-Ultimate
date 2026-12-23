extends RefCounted
# Per-expedition state. The public clue and the test driver use the same
# dial the player sees. No automatic progression on proximity.
const T=preload("res://scripts/wire_text.gd")
var opened:=false
var channel:=0
var cue:=0
var previous:=0
var wrong:=0
var heat:=0.
var tanks:=[2,2,2]
var echo_at:=-1.
var destination:=Vector2i.ZERO
var echo:=0.
var route:=[]
var outcome:=0
var locked:=[]
var shutter:Node3D
var icon:Node3D

func rotate(angle:float):
	channel=posmod(channel+(-1 if angle>0 else 1),3)

func sound_radius(site:int)->float:
	return [10.,16.,6.+4*previous,7.,4.+3*tanks[0],8.,5.+heat*2,18.,6.,13.][site]

func title(d)->String:
	var notice:=""
	match d.site:
		0: notice="07:%02d  /  08:%02d  →  +60"%[10*(cue+1),10*(cue+1)]
		1: notice="♫  "+["←","↑","→"][cue]+"   ×   1.5s"
		2: notice="☼ %d  →  ♥ %d"%[previous+1,cue+1]
		3: notice="▥ "+str(cue+1)+"  ×   /   ↔"
		4: notice="%d • %d • %d   →   +1"%tanks
		5: notice="✉   "+["△","○","□"][cue]+("  /  ?" if d.stage==2 else "")
		6: notice="⚠ %.1f   /   1 ◷    2 ⚡"%heat
		7: notice="♫  "+str(route[0]+1)+" • "+str(route[1]+1)+" • "+str(route[2]+1)
		8: notice="↔   "+["↑——","—↑—","——↑"][cue]
		9: notice="♫  "+("1 / 2" if d.stage==2 else "%d + %d = ?"%[cue,1])
	return notice

func open(d,app):
	opened=true
	d.grace=maxf(d.grace,d.clock+2.)
	channel=0
	if not route.size():
		var a=d.rng.randi_range(1,2)
		route=[a,(a+1)%3,(a+2)%3]
	cue=route[d.stage]
	if d.site==2: cue=(previous+1)%3
	if d.site==3: cue=d.stage
	if d.site==1: cue=d.stage
	if d.site==7 and not app.setting("quiet_effects"):
		app.sound.ring(cue+1,d.pos)
		if app.xr and app.controllers[1].get_is_active():
			app.controllers[1].trigger_haptic_pulse("haptic",0.,.16,.06*(cue+1),0.)

func allowed(d)->bool:
	match d.site:
		1,3: return channel!=cue
		4: return channel!=previous and tanks[previous]>0
		5,9: return channel in [0,1] if d.stage==2 else channel==cue
		6: return (channel==0 and d.stage!=0 and d.quiet>=1.5) or (channel==1 and heat<4.)
	return channel==cue

func shutter_at(d):
	# A shortcut may close only if an alternate path exists.
	if locked.size():
		d.connect_cells(locked[0],locked[1])
		locked.clear()
		shutter.hide()
	var origin=d.order[d.stage]
	var candidates=d.graph[origin].duplicate()
	for k in candidates.size():
		var next=candidates[(k+channel)%candidates.size()]
		if d.at_cell in [origin,next] or d.next_cell in [origin,next]: continue
		d.graph[origin].erase(next)
		d.graph[next].erase(origin)
		if d.step_to(origin,next)!=origin:
			locked=[origin,next]
			if not shutter:
				shutter=d.shell.ink.shape(d.shell,Vector3.ZERO,Vector3(2.65,3,.18),"ad4164")
			shutter.position=(d.center(origin)+d.center(next))*.5+Vector3.UP*1.5
			shutter.rotation.y=PI/2 if origin.x!=next.x else 0.
			shutter.show()
			return
		d.connect_cells(origin,next)

func submit(d,app)->bool:
	if not opened:
		open(d,app)
		return false
	if not allowed(d):
		wrong+=1
		d.remembered=d.cell(d.pos)
		d.next_cell=d.at_cell
		d.alert=8.
		app.sound.ring(0,d.pos)
		echo=2.
		return false
	match d.site:
		1:
			destination=d.order[channel]
			if destination==d.cell(d.pos): destination=d.start_cell
			echo_at=d.clock+1.5
		2:
			d.effect=2
			d.expires=d.clock+3.
		3: shutter_at(d)
		4:
			tanks[previous]-=1
			tanks[channel]+=1
			shutter_at(d)
		5,9: outcome=channel
		6: heat+=2.5 if channel==1 else -minf(heat,2.)
	previous=channel
	opened=false
	return true

func tick(d,app,dt:float):
	heat=maxf(0.,heat-dt*.17)
	echo=maxf(0.,echo-dt)
	if echo_at>=0. and d.clock>=echo_at:
		echo_at=-1.
		echo=3.
		d.remembered=destination
		d.alert=6.
		if not app.setting("quiet_effects"): app.sound.ring(3,d.center(destination))

func label(d)->String:
	var dial:=str(channel+1)
	match d.site:
		0: dial="08:%02d"%(10*(channel+1))
		1: dial=["←","↑","→"][channel]
		5: dial=["△","○","□"][channel] if d.stage!=2 else str(channel+1)
	return "←    "+dial+"    →     A   "+("×" if echo>0 else "")
