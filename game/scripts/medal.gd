extends RefCounted

# Idempotent first collectible. Commit by renaming a verified temporary file.
var path: String

func _init(filename: String = "user://bell_v1.cfg") -> void:
	path = filename

func earned(source: String = path) -> bool:
	var data := ConfigFile.new()
	return FileAccess.file_exists(source) and data.load(source) == OK and data.get_value("badges", "bell", false) == true

func award() -> Error:
	if earned():
		return OK
	var data := ConfigFile.new()
	data.set_value("badges", "bell", true)
	var tmp := path + ".tmp"
	var error := data.save(tmp)
	if error != OK or not earned(tmp):
		return ERR_FILE_CANT_WRITE
	return DirAccess.rename_absolute(tmp, path)
