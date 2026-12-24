extends SceneTree
var app
var passed:=0
var failed:=0
func _initialize(): call_deferred("run")
func check(ok,label):
	if ok: passed+=1
	else:
		failed+=1
		printerr("FAIL ",label)
func choose(index:int):
	app.cursor=index
	app.select()
	app.redraw()
func snap(name:String):
	if not OS.get_cmdline_user_args(): return
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]+name+".png")==OK,name)
func run():
	var fn:="user://style28-%d-%d"%[OS.get_process_id(),randi()]
	app=preload("res://scenes/station.tscn").instantiate()
	app.journal=preload("res://scripts/journal.gd").new(fn)
	app.medal=preload("res://scripts/medal.gd").new(fn+".cfg")
	app.journal.data.language="pl"
	root.add_child(app)
	app.set_physics_process(false)
	app.enter(-1)
	var j=app.journal
	var a=app.shop
	check(a.balance(j)==90 and a.saved==0,"fresh")
	for code in [0,1,200,a.LIMIT-1,177638]:
		check(a.pack(a.unpack(code))==code,"code")
	check(a.unpack(a.LIMIT)==a.unpack(0),"invalid")
	choose(3)
	choose(app.GROUPS[3].find(47))
	check(app.panel=="shop","entry")
	choose(0)
	choose(6)
	check(a.unpack(a.saved)[1]==6,"dye")
	app.parent_menu()
	choose(1)
	choose(2)
	check(app.panel=="checkout" and app.cursor==0,"confirm defaults to cancel")
	choose(0)
	check(a.balance(j)==90 and not a.owned(j,2,2),"cancel")
	choose(2)
	choose(1)
	check(a.balance(j)==60 and a.owned(j,2,2),"buy")
	choose(0)
	choose(2)
	check(a.balance(j)==60,"no duplicate")
	app.parent_menu()
	choose(2)
	choose(5)
	check(app.panel=="try_on" and a.balance(j)==60,"insufficient")
	choose(3)
	choose(1)
	check(a.balance(j)==15 and j.stars()==0 and j.xp()==0,"no XP spent")
	j.damaged=true
	var old:int=a.saved
	check(not a.apply(app,1,false) and a.saved==old and j.data.style28==old,"rollback")
	j.damaged=false
	j.award(1,"play")
	check(a.balance(j)==25,"XP earned")
	app.parent_menu()
	choose(3)
	choose(1)
	app.parent_menu()
	choose(4)
	choose(1)
	app.parent_menu()
	choose(1)
	app.cursor=4
	app.redraw()
	await snap("shop")
	choose(4)
	check(a.saved==j.data.style28,"preview has no effect")
	app.parent_menu()
	choose(8)
	app._physics_process(.02)
	check(app.gallery.avatar.extras.size()==4 and app.gallery.avatar.parts.size()==8,"reflection")
	app.parent_menu()
	check(app.panel=="shop","back")
	choose(9)
	choose(1)
	var suit=a.saved
	check(a.preset(j,0)==suit,"save set")
	choose(1)
	check(app.panel=="replace" and app.cursor==0,"confirm overwrite")
	choose(0)
	app.parent_menu()
	choose(0)
	choose(3)
	check(a.saved!=suit,"change")
	app.parent_menu()
	choose(9)
	choose(0)
	check(a.saved==suit and a.balance(j)==25,"restore")
	app.parent_menu()
	choose(1)
	j.data.xp=500
	app.cursor=5
	app.redraw()
	await snap("eclipse")
	choose(5)
	await snap("confirm")
	choose(0)
	for id in [1,2,3,4,5,7]:
		a.slot=id
		for option in a.SIZE[id]:
			app.go("try_on",option)
			check(a.mannequin.parts.size()==8,"no legs")
	var reload=app.Journal.new(fn)
	check(a.load_style(reload,0,0)==a.saved,"reload")
	var outfit=app.crew.model(4,false)
	app.crew.dress(outfit,a.saved)
	app.crew.set_distance(outfit,64.)
	check(not outfit.extras[3].visible,"hide far")
	app.crew.set_distance(outfit,4.)
	check(outfit.extras[3].visible,"restore near")
	app.crew.dress(outfit,0)
	check(outfit.extras.is_empty(),"clear")
	app.go("top")
	check(not is_instance_valid(a.stage) and not app.hud.split,"cleanup")
	app.queue_free()
	await process_frame
	print("Style28 ",passed,"/",passed+failed)
	quit(int(failed>0))
