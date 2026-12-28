extends "signal120.gd"
const PAGES=["home","root","signal120","routes","expert","midnight","echo107","relay111","pilot110","grid109","special110","diagnostics","again","jobs","cargo","secrets","games","monster","maps","shop","city","operations","story","orders","raids","settings","cycle","wallet","awards","events"]
func light(c):
	var v=c.srgb_to_linear()
	return v.r*.2126+v.g*.7152+v.b*.0722
func ratio(fg,bg): return (light(fg)+.05)/(light(bg)+.05)
func run():
	fixture()
	var screens=0
	var clips=0
	var rows=0
	var contrast=100.
	var font=ThemeDB.fallback_font
	for lang in 8:
		a.apply_language(lang)
		w.open(a)
		for large in [false,true]:
			a.journal.data.large_captions101=large
			for page in PAGES:
				w.go(a,page,0,false)
				ck(w.page==page and not w.rows.is_empty(),page)
				if page=="root": ck(w.rows[7]=="◇ ?","hide locked area")
				if page=="signal120": ck("?" in w.rows[35],"hide secret")
				for n in w.rows.size():
					var msg=w.rows[n]
					var size=font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,14)
					if size.x>216:
						clips+=1
						print("LONG140 ",[lang,page,n,msg,size.x])
					rows+=1
					w.ui.choice=n
					var point=Vector2(173+292*(n%2),205+88*((n%10)/2))
					if page=="home":
						point=Vector2(126+194*(n%3),199+116*((n%12)/3))
						ck(size.x<=180,"app label "+msg)
					ck(w.ui.index_at(point)==n and size.y<76 and not msg.is_empty(),page)
				w.caption(a,w.rows[0])
				ck(w.caption_back.mesh.size.y<.46 and w.caption_back.mesh.size.x<1.14,"caption")
				screens+=1
		w.close(a)
	for tint in [Color("5af4d1"),Color("ffb338"),Color("da95ff")]:
		contrast=minf(contrast,ratio(tint,w.ui.INK))
	contrast=minf(contrast,ratio(w.ui.LIGHT,Color("203049")))
	ck(contrast>=4.5 and screens==480 and clips==0,"colors and count")
	print("NIGHT140 ",[screens,rows,clips,contrast])
	await clean()
	print("LAYOUT140 ",checks-failed,"/",checks)
	quit(int(failed>0))
