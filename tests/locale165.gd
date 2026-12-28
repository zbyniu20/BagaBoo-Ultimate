extends "layout140.gd"
func run():
	fixture()
	for i in 20: a.journal.mark("voy80_5_"+str(i))
	for i in 7: a.journal.mark("lock"+str(i))
	var screens=PAGES+["crew","contacts","stats","map","travel","photo","recover","setup92","journal","lab"]
	var visited=0
	var clips=0
	for lang in 8:
		a.apply_language(lang)
		w.open(a)
		for page in screens:
			w.go(a,page,0,false)
			for i in w.rows.size():
				w.cur=i
				w.refresh(a)
				if ThemeDB.fallback_font.get_string_size(w.rows[i],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x>216:
					clips+=1
					print("CLIP165 ",[page,w.rows[i]])
				ck(w.ui.detail!="" and w.ui.items[i]!="",page)
				visited+=1
		for source in [w.C.NOTES,w.C.ROUTES,w.C.STORY,w.v.ACTION,w.v.ROAD,Probe.Score.NAMES,Probe.Score.ACTION.values(),preload("res://scripts/stalker130.gd").TITLE]:
			for item in source:
				var key=item.split("|")[0]
				ck(w.localize(item)!="" and (lang<2 or w.Lex165.TEXT.has(key) or w.Cues.TEXT.has(key) or w.Locale112.words.has(key)),item)
		for key in w.Lex165.TEXT:
			var row=w.Lex165.TEXT[key]
			ck(row.size()==6 and not row.has("") and (lang<2 or w.localize(key)==row[lang-2]),key)
		w.close(a)
	print("LANG165 ",[visited,clips,failed])
	await clean()
	quit(int(failed>0 or clips>0))
