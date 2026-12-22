class_name ProgressStore
extends RefCounted
## Guarda y carga el avance en un archivo JSON. En la web `user://` vive en el almacenamiento
## del navegador, así que el avance se conserva sin conexión.

## Un archivo por dificultad: «progreso_junior.json» y «progreso_senior.json».
const GAME_PATH_FORMAT := "user://progreso_%s.json"
## La versión 4 guarda los sellos entregados («delivered_seals») y la carta abierta
## («letter_opened»), que reemplazan a las pistas y al tesoro del desenlace provisional. Un
## archivo sin esas claves se lee igual: los sellos ganados quedan por entregar y la carta por abrir.
const FORMAT_VERSION := 4

var path: String
var difficulty: StringName


func _init(file_path: String, file_difficulty: StringName = Difficulty.JUNIOR) -> void:
	path = file_path
	difficulty = file_difficulty


## El archivo de una dificultad. `path_format` lleva un «%s» para su identificador.
static func for_difficulty(file_difficulty: StringName, path_format: String = GAME_PATH_FORMAT) -> ProgressStore:
	return ProgressStore.new(path_format % file_difficulty, file_difficulty)


## Sin archivo, o con uno dañado, empieza un avance vacío.
func load_progress() -> ExpeditionProgress:
	var progress := _read_progress()
	progress.difficulty = difficulty
	return progress


func _read_progress() -> ExpeditionProgress:
	if not FileAccess.file_exists(path):
		return ExpeditionProgress.new()
	var json := JSON.new()
	var parse_error := json.parse(FileAccess.get_file_as_string(path))
	var parsed: Variant = json.data
	if parse_error != OK or not parsed is Dictionary or not parsed.get("points") is Dictionary:
		push_warning("El archivo de avance «%s» no se pudo leer; se empieza de cero." % path)
		return ExpeditionProgress.new()
	var delivered: Variant = parsed.get("delivered_seals", [])
	var letter_opened: Variant = parsed.get("letter_opened", false)
	return ExpeditionProgress.from_dict(parsed["points"], delivered if delivered is Array else [],
			letter_opened is bool and letter_opened)


func save(progress: ExpeditionProgress) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("No se pudo guardar el avance en «%s» (error %d)." % [path, FileAccess.get_open_error()])
		return false
	var data := {
		"version": FORMAT_VERSION,
		"points": progress.to_dict(),
		"delivered_seals": Array(progress.get_delivered_seals()),
		"letter_opened": progress.is_letter_opened(),
	}
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true


func clear() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
