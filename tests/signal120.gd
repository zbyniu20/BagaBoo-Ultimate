extends "input80.gd"
const Probe=preload("res://scripts/signal120.gd")
func fixture():
	a=preload("res://scenes/station.tscn").instantiate()
	var fn="user://trial120-"+str(randi())
	a.journal=preload("res://scripts/journal.gd").new(fn)
	a.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	root.add_child(a)
	a.set_physics_process(false)
	a.set_process(false)
	a.enter(-1)
	w=a.waves
	w.mount(a)
func clean():
	for n in a.find_children("*","",true,false):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			n.stop()
			n.stream=null
	await create_timer(.32).timeout
	a.free()
	await process_frame
func snap(name):
	var path=OS.get_environment("BBU_SHOTS")
	if path.is_empty(): return
	a.redraw()
	await RenderingServer.frame_post_draw
	ck(root.get_texture().get_image().save_png(path+"/"+name+".png")==OK,"snap")
func run():
	seed(120)
	fixture()
	for demo in [[1,1,1,2,1],[2,2,2,1,2],[1,1,1,1,1,1,2,1]]:
		w.open(a,"root")
		w.cur=w.ROOT.find("Signal 59|Sygnał 59")
		w.choose(a)
		ck(w.page=="signal120","open")
		w.cur=1
		w.choose(a)
		var r=a.instrument
		ck(r!=null,"instrument")
		if not r: quit(1);return
		r.capture=true
		var commands=[]
		for input in demo:
			for p in [0,input]:
				r.simulate(.02,p)
				commands.append(p)
				r.show(a)
			if r.step==1: await snap("switch"+str(demo[0]))
		ck(r.solved and r.errors==int(demo.size()>5),"solution")
		for repeat in 3:
			var copy=Probe.new()
			for action in commands: copy.simulate(.02,action)
			ck(copy.solved and copy.errors==r.errors and copy.branch==r.branch,"replay")
		r.finish(a)
		ck(a.walk.resumed and a.instrument==null and a.route120==demo[0],"walk")
		print("TRACE120 ",[commands,r.errors,r.branch])
		a.enter(-1)
	for i in 250:
		var s="→ %d / %d\nA • %.1fs"%[i,i+7,i*.1]
		w.caption(a,s)
		ck(w.hud.text==s,"cached digits")
	var tool=Probe.Contact.new()
	var z=Vector3.ZERO
	for i in 2:
		tool.sample(z,0,true,z,false)
		ck(tool.sample(z,1,true,z,false)=="grab","grab")
		ck(tool.sample(Vector3.LEFT*.06,1,true,z,false)=="use","use")
		ck(tool.sample(z,1,i==0,z,i==0)=="lost","wall or tracking")
		ck(tool.sample(z,1,true,z,false)=="free","no regrab")
	await clean()
	print("SIGNAL120 ",checks-failed,"/",checks)
	quit(int(failed>0))
