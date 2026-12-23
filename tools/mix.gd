extends SceneTree
func _initialize():
	var sound=preload("res://scripts/chime.gd").new()
	var cache=sound.render_bank()
	var failed:=ResourceSaver.save(cache,sound.BANK,ResourceSaver.FLAG_COMPRESS)!=OK
	sound.free()
	if not failed:
		var check=ResourceLoader.load("res://assets/station_bank.res","",ResourceLoader.CACHE_MODE_IGNORE)
		failed=check.get_meta("notes").size()!=6 or check.get_meta("effects").size()!=9 or check.get_meta("wind").data.size()!=66150
	print("Audio bank verified ",not failed)
	quit(int(failed))
