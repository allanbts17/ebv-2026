class_name ProgressStore
extends RefCounted
## Guarda y carga el avance en un archivo JSON. En la web `user://` vive en el almacenamiento
## del navegador, así que el avance se conserva sin conexión.

const GAME_PATH := "user://progreso.json"
const FORMAT_VERSION := 1

var path: String


func _init(file_path: String = GAME_PATH) -> void:
	path = file_path


## Sin archivo, o con uno dañado, empieza un avance vacío.
func load_progress() -> ExpeditionProgress:
	if not FileAccess.file_exists(path):
		return ExpeditionProgress.new()
	var json := JSON.new()
	var parse_error := json.parse(FileAccess.get_file_as_string(path))
	var parsed: Variant = json.data
	if parse_error != OK or not parsed is Dictionary or not parsed.get("points") is Dictionary:
		push_warning("El archivo de avance «%s» no se pudo leer; se empieza de cero." % path)
		return ExpeditionProgress.new()
	return ExpeditionProgress.from_dict(parsed["points"])


func save(progress: ExpeditionProgress) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("No se pudo guardar el avance en «%s» (error %d)." % [path, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify({ "version": FORMAT_VERSION, "points": progress.to_dict() }, "\t"))
	file.close()
	return true


func clear() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
