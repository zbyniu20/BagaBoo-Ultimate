extends "continuity.gd"
# Screenshots use the normal camera. Run with -- /path/to/frames/ and append
# "before" only to capture the original profile before installing the change.
var w
var reference:=false
var large:=false
var old_scale:=0.
var previous_label:=0.

func switch_size():
	w.open(app,"settings")
	check(w.page=="settings" and w.rows.size()>=7,"size option")
	if w.rows.size()<7: return
	for i in 6: w.keypress(app,KEY_RIGHT)
	w.keypress(app,KEY_ENTER)
	large=not large
	check(app.setting("large_captions101")==large,"toggle via Nightwire")
	check(Journal.new(fn).data.get("large_captions101")==large,"saved size")
	w.keypress(app,KEY_V)

func snap(tag):
	if OS.get_cmdline_user_args().is_empty(): return
	await process_frame
	await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	var variant="before" if reference else ("large" if large else "standard")
	var path=OS.get_cmdline_user_args()[0].path_join(tag+"-"+variant+".png")
	check(frame.save_png(path)==OK,"shot "+tag)
	print("Shot ",tag," ",variant," ",root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)," draws")

func story(k):
	check(w.v.start(app,10,k),"start")
	for i in 185: w.control(app,.02,Vector2.ZERO,Vector2.ZERO,false,false,[0.,0.],[true,true])
	var hud=w.hud
	check(hud.is_visible_in_tree() and not hud.text.is_empty(),"story prompt")
	if not reference:
		check(w.caption_back.is_visible_in_tree() and w.caption_back.material_override.albedo_color.a>.85,"contrast")
		check(w.caption_back.material_override.render_priority<hud.outline_render_priority and hud.outline_render_priority<hud.render_priority,"layer order")
		var extent=w.caption_back.mesh.size
		var text_size=ThemeDB.fallback_font.get_multiline_string_size(hud.text,HORIZONTAL_ALIGNMENT_LEFT,-1,hud.font_size)*hud.pixel_size
		check(extent.x>text_size.x and extent.y>text_size.y and extent.x<1.14,"plate fits")
		var scale=hud.font_size*hud.pixel_size
		if not large: old_scale=scale
		else: check(scale>old_scale*1.17,"larger story text")
		check(w.v.land.signpost.font_size>=48 and w.v.land.signpost.outline_size>=15 and w.v.land.signpost.position.z>.04,"target contrast")
		check(w.v.story96.warning.font_size>=80,"danger contrast")
	await snap("midnight"+str(k))
	w.v.leave(app)
	w.reset(app)

func road():
	var d=app.street.drive
	app.go("routes35",4)
	app.select()
	d.launch(app.city)
	for i in 180: d.drive(app,1./90.,Vector2(0,1),false)
	app.city_tick(1./90.,Vector2(0,1),false)
	app.redraw()
	var row=app.hud.labels[3]
	var bg=app.hud.strips[3]
	check(bg.is_visible_in_tree() and row.text.contains("/5"),"road prompt")
	if not reference:
		if not large: previous_label=row.font_size
		else: check(row.font_size>previous_label,"larger roads")
		check(row.font_size>=47 and row.outline_size==14 and bg.material_override.albedo_color.a>.9,"contrast road")
		check(row.position.y-bg.scale.y*.0575>app.hud.labels[4].position.y+app.hud.strips[4].scale.y*.0575,"separate legend")
	await snap("road")
	d.choose(app,0)
	app.go("break")
	app.redraw()
	check(row.font_size==44 and row.outline_size==8,"menu restored")
	app.go("")

func run():
	reference="before" in OS.get_cmdline_user_args()
	boot()
	app.set_process(false)
	app.enter(-1)
	app.go("")
	w=app.waves
	w.mount(app)
	if not reference and not w.has_method("caption"):
		printerr("FAIL missing caption code")
		quit(1)
		return
	for k in 3:
		await story(k)
		if not reference:
			switch_size()
			await story(k)
			switch_size()
	app.journal.mark("lock6")
	app.enter(36)
	app.go("")
	await road()
	if not reference:
		switch_size()
		await road()
		var prompt="Puść gaz   •   5/5   ✓   →   Śluzy stoczni   ☆   Trzymaj hamulec 0.6 s"
		var wrapped=w.readable_lines(prompt,54,2.17/.00158)
		check(wrapped.contains("\n") and wrapped.replace("\n","").replace(" ","")==prompt.replace(" ",""),"no dropped words")
	app.queue_free()
	await create_timer(.3).timeout
	print("Legible101 ",passed,"/",passed+failed)
	quit(int(failed>0))
