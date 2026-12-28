extends SceneTree
# Start from an empty profile. Use Nightwire key events, input masks and
# controller axes. Never edit world positions, clocks, AI, goals or awards.
var a
var w
var v
var checks=0
var bad=0
var ticks=0
var distance=0.
const DT=.02
const Pulse=preload("res://scripts/pulse101.gd")
const Echo=preload("res://scripts/echo96.gd")
var shots=OS.get_environment("BBU_SHOTS")

func _initialize(): call_deferred("run")
func ck(value,msg):
	checks+=1
	if not value:
		printerr("FAIL ",msg)
		bad+=1

func prototype():
	for fps in [30,50,72,90,120]:
		var dt=1./fps
		for mask in [1,2,4,0]:
			var h=Pulse.new()
			for i in fps: h.tick(dt,4 if mask==4 else 3,true,Vector3.ZERO,0.,8.)
			if mask in [1,2]:
				for i in range(fps/4): h.tick(dt,mask,true,Vector3.ZERO,0.,8.)
			var target=h.point
			ck(h.tick(dt,0,true,Vector3.ZERO,1.,8.)==(mask!=0),"release or cancel")
			ck(h.point==target and signf(target.x)==[0.,-1.,1.,0.,0.][mask],"preview direction")
			for i in fps: h.tick(dt,4,true,Vector3.ZERO,0.,8.)
			ck(not h.tick(dt,0,mask!=0,Vector3.ZERO,0.,8.),"cooldown or tracking loss")
	var s=Echo.new()
	for down in [true,false]:
		var direction=-1. if down else 1.
		ck(not s.stroke(0,null,down,.16),"reset on loss")
		ck(not s.stroke(0,1.3,down,.16),"baseline")
		ck(not s.stroke(0,1.3+direction*.1,down,.16),"small movement")
		ck(s.stroke(0,1.3+direction*.18,down,.16),"deliberate stroke")

func key(k): w.keypress(a,k)
func select(n):
	for i in n: key(KEY_RIGHT)
	key(KEY_ENTER)

func tick(p=0,axis=Vector2.ZERO):
	var old=v.pos
	v.tick(a,DT,axis,p,[Vector3.ZERO,Vector3.ZERO],[float(p&1),float((p>>1)&1)],[true,true],null)
	var ds=old.distance_to(v.pos)
	if ds>DT*4.4+.001: ck(false,"discontinuity")
	distance+=ds
	ticks+=1

func walk(to):
	for i in 550:
		var offset=to-v.pos
		if offset.length()<.1: return
		tick(0,Vector2(offset.x,-offset.z).normalized())
	ck(false,["walk failed",v.pos,to])

func tap(mask):
	tick(mask)
	tick()

func start(k):
	key(KEY_V)
	select(2)
	select(w.ROOT.find("Midnight|Północ"))
	select(k)
	ck(v.active and v.kind==10 and v.id==k,"menu entry")
	tick()

func leave():
	key(KEY_ESCAPE)
	select(w.ROOT.find("Return|Wróć"))
	ck(not v.land and a.zone==-1,"return through menu")

func shoot(file):
	if shots=="": return
	# Same game HUD and camera, no movement override.
	w.control(a,.14,Vector2.ZERO,Vector2.ZERO,false,false,[0.,0.],[true,true])
	await process_frame
	await RenderingServer.frame_post_draw
	print("SHOT ",file," draws=",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)," primitives=",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME))
	var img=root.get_texture().get_image()
	ck(img.save_png(shots.path_join(file+".png"))==OK,"export")

func route(k,ending):
	start(k)
	var e=v.story96
	if ending==0:
		for i in 175: tick()
		await shoot("midnight-"+str(k))
		for i in 33: tick(3)
		for i in 10: tick(1 if k!=1 else 2)
		var aim=e.pulse.point
		var d=e.watcher.position.distance_to(aim)
		tick()
		for i in 56: tick()
		ck(e.pulse.active>0 and e.watcher.position.distance_to(aim)<d-4.,"diversion")
		await shoot("lure-"+str(k))
		walk(e.COVES[k][0])
		ck(e.safe_mark==0,"refuge")
	for step in 3:
		if ending==2 and step==[0,2,2][k]:
			walk(e.RELICS[k])
			tap(4)
			ck(e.found,"relic")
		walk(v.goal)
		if ending==0 and step==0:
			for i in 30: tick(3)
			tick()
			ck(e.pulse.charge==0.,"pad takes priority")
		match k:
			0:
				if step==0:
					tap(2)
					ck(e.pattern==0,"wrong bell")
				for mask in [[1,2,4],[2,4,1],[4,2,1]][step]: tap(mask)
			1:
				if step==0:
					for i in 40: tick(1)
					tick(1,Vector2.RIGHT)
					ck(e.held==0,"movement interrupts")
				for i in 95: tick([1,2,3][step])
				tick()
			2:
				for i in 650:
					if v.step>step: break
					if fmod(v.time,3.)<.85 and e.previous!=int(v.time/3.):
						tap(4)
						if v.step==step:
							var before=e.pattern
							tap(4)
							ck(e.pattern==before,"no double punch")
					else: tick()
		ck(v.step==step+1,["stop",k,ending,step,v.time])
	walk(v.goal)
	if ending!=2:
		tap(4)
		ck(v.active,"secret locked")
	tap([1,2,4][ending])
	ck(not v.active and e.ending==ending and a.journal.has("end97_%d_%d"%[k,ending]),"saved ending")
	print("MIDNIGHT route=",k," end=",ending," t=",snappedf(v.time,.01)," cost=",snappedf(v.starting-v.remaining-v.time,.1))
	leave()

func defence():
	# Observe through the real camera, turn away by snap input, then recover.
	start(0)
	var guard=v.story96
	for i in 65: tick()
	ck(guard.alert==0.,"gaze")
	for i in 6: key(KEY_LEFT)
	for i in 25: tick()
	ck(guard.alert>0. and guard.alert<guard.WINDUP,"warning before chase")
	ck(guard.cue.contains("s") and guard.warning.text=="…","visible warning")
	var source=a.sound.player
	ck(guard.low and source and source.volume_db<=-26. and source.global_position.distance_to(guard.watcher.position+Vector3.UP*1.8)<.2,"quiet spatial warning source")
	var d=guard.watcher.position.distance_to(v.pos)
	for i in 50: tick()
	ck(guard.watcher.position.distance_to(v.pos)<d-.3,"pursuit")
	for i in 6: key(KEY_RIGHT)
	tick()
	ck(guard.alert==0.,"look back")
	walk(guard.COVES[0][0]+Vector3.BACK*1.35)
	ck(guard.immunity>1.8,"lantern")
	leave()
	start(1)
	guard=v.story96
	for i in 50: tick(0,Vector2.UP)
	ck(guard.alert>=guard.WINDUP,"steps")
	for i in 40: tick()
	ck(guard.alert==0.,"stand still")
	walk(guard.COVES[1][0])
	ck(guard.alert==0.,"quiet on moss")
	for i in 35: tick(4)
	tick()
	ck(guard.pulse.active>0,"single hand lure")
	leave()
	start(2)
	guard=v.story96
	for i in 48: tick()
	ck(guard.alert==0.,"green")
	for i in 56: tick()
	ck(guard.alert>=guard.WINDUP,"red")
	for i in 49: tick()
	ck(guard.alert==0.,"green resumes")
	leave()

func run():
	prototype()
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://midnight101-"+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	w=a.waves
	v=w.v
	defence()
	for k in 3:
		for ending in 3:
			await route(k,ending)
	print("MIDNIGHT101 checks=",checks," errors=",bad," ticks=",ticks," walked=",snappedf(distance,.01))
	if a.sound.player: a.sound.player.stop()
	for voice in a.sound.voices: voice.stop()
	await create_timer(.3).timeout
	a.free()
	await process_frame
	await process_frame
	quit(int(bad>0))
