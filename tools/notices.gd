extends SceneTree

func _init() -> void:
	var file := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	file.store_line(Engine.get_license_text())
	for item in Engine.get_copyright_info():
		file.store_line(JSON.stringify(item))
	for id in Engine.get_license_info():
		file.store_line(id)
		file.store_line(Engine.get_license_info()[id])
	file.close()
	quit()
