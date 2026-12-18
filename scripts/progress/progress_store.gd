class_name ProgressStore
extends RefCounted
## Guarda y carga el avance en un archivo JSON. En la web `user://` vive en el almacenamiento
## del navegador, así que el avance se conserva sin conexión.

const GAME_PATH := "user://progreso.json"
## La versión 2 añade las pistas entregadas («revealed_clues»); la 3, el tesoro encontrado
## («treasure_found»). Los archivos anteriores se leen igual: sus pistas se entregan al volver a
## sus niveles y el tesoro queda por encontrar.
const FORMAT_VERSION := 3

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
	var revealed: Variant = parsed.get("revealed_clues", [])
	var treasure_found: Variant = parsed.get("treasure_found", false)
	return ExpeditionProgress.from_dict(parsed["points"], revealed if revealed is Array else [],
			treasure_found is bool and treasure_found)


func save(progress: ExpeditionProgress) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("No se pudo guardar el avance en «%s» (error %d)." % [path, FileAccess.get_open_error()])
		return false
	var data := {
		"version": FORMAT_VERSION,
		"points": progress.to_dict(),
		"revealed_clues": Array(progress.get_revealed_clues()),
		"treasure_found": progress.is_treasure_found(),
	}
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true


func clear() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
