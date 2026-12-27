extends SceneTree
var a
var v
var arena
var hero
var runner
var me
var lens
func _initialize(): call_deferred("run")
func shot(key):
	for k in (47 if key=="after" else 14): arena.show_actors(a,v,me,.016)
	for j in 3: await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	print(key," ",runner.mask," visible ",arena.actors[2].palms[0].visible," ",arena.actors[2].palms[1].visible)
	img.save_png(OS.get_environment("BBU_SHOTS")+"/"+key+".png")
func run():
	seed(8484)
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://frame84-"+str(randi())+".json"
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_process(false)
	a.set_physics_process(false)
	a.enter(-1)
	a.english=false
	a.waves.mount(a)
	a.waves.open(a,"monster")
	a.waves.role=2
	a.waves.form=1
	a.waves.begin(a,9,3)
	v=a.waves.v
	arena=v.game
	if not arena.can_show:a.waves.toggle_parts(a)
	a.hud.hide()
	a.status.hide()
	a.hint.hide()
	for h in a.hands:h.hide()
	lens=Camera3D.new()
	root.add_child(lens)
	lens.fov=39.
	v.pos=Vector3(0,0,3.8)
	lens.global_position=v.pos+Vector3.UP*1.72
	lens.look_at(Vector3(0,1.52,0))
	lens.make_current()
	hero=arena.person(1,Vector3(.87,0,0))
	hero.beast=true
	hero.hands=[Vector3(.31,1.34,.4),Vector3(1.59,1.21,.43)]
	runner=arena.person(2,Vector3(-.72,0,.1))
	runner.hands=[Vector3(-1.26,1.28,.41),Vector3(-.08,1.37,.47)]
	me=arena.person(3,v.pos)
	arena.players={1:hero,2:runner,3:me}
	arena.local_id=3
	arena.selected=true
	arena.joining=0
	await shot("before")
	hero.hands[0]=Vector3(-.53,1.05,.24)
	hero.p=1
	arena.capture(hero,.02)
	assert(hero.grasp==2)
	hero.hands[1]=Vector3(-.16,1.08,.46)
	hero.p=3
	arena.capture(hero,.02)
	assert(hero.part==2)
	await shot("grasp")
	hero.hands[1].x+=.59
	arena.capture(hero,.02)
	assert(runner.mask==2 and hero.grasp==0 and hero.score==1)
	await shot("strike")
	hero.p=0
	hero.hands=[Vector3(.31,1.34,.4),Vector3(1.59,1.21,.43)]
	await shot("after")
	assert(arena.actors[2].palms[0].visible and not arena.actors[2].palms[1].visible)
	v.leave(a)
	quit()
