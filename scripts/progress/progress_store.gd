class_name ProgressStore
extends RefCounted
## Guarda y carga el avance en un archivo JSON. En la web `user://` vive en el almacenamiento
## del navegador, así que el avance se conserva sin conexión.

## Un archivo por dificultad: «progreso_junior.json» y «progreso_senior.json».
const GAME_PATH_FORMAT := "user://progreso_%s.json"
## La versión 7 guarda las estrellas («scores.stars»), que antes salían del puntaje. La 6 añade los puntajes («scores»). La 5 añade los diálogos vistos («seen_dialogues»). La 4 guarda los sellos entregados («delivered_seals») y la carta abierta
## («letter_opened»), que reemplazan a las pistas y al tesoro del desenlace provisional. Un
## archivo sin esas claves se lee igual: los sellos ganados quedan por entregar y la carta por abrir.
const FORMAT_VERSION := 7

var path: String
var difficulty: StringName


func _init(file_path: String, file_difficulty: StringName = Difficulty.JUNIOR) -> void:
	path = file_path
	difficulty = file_difficulty


## El archivo de una dificultad. `path_format` lleva un «%s» para su identificador.
static func for_difficulty(file_difficulty: StringName, path_format: String = GAME_PATH_FORMAT) -> ProgressStore:
	return ProgressStore.new(path_format % file_difficulty, file_difficulty)


## Sin archivo o con JSON ilegible empieza vacío; con las zonas se conserva solo
## la cadena válida de progreso y se descartan las entradas incoherentes.
func load_progress(levels: Array[LevelData] = []) -> ExpeditionProgress:
	var progress := _read_progress()
	progress.difficulty = difficulty
	if not levels.is_empty():
		progress.sanitize_for_levels(levels)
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
	var seen_dialogues: Variant = parsed.get("seen_dialogues", [])
	return ExpeditionProgress.from_dict(parsed["points"], delivered if delivered is Array else [],
			letter_opened is bool and letter_opened, seen_dialogues if seen_dialogues is Array else [],
			parsed.get("scores"))


## Si falla, el último archivo confirmado sigue intacto (`SafeFile`).
func save(progress: ExpeditionProgress) -> bool:
	var data := {
		"version": FORMAT_VERSION,
		"points": progress.to_dict(),
		"delivered_seals": Array(progress.get_delivered_seals()),
		"letter_opened": progress.is_letter_opened(),
		"seen_dialogues": Array(progress.get_seen_dialogues()),
		"scores": progress.scores.to_dict(),
	}
	var error := SafeFile.write_text(path, JSON.stringify(data, "\t"))
	if error != OK:
		push_error("No se pudo guardar el avance en «%s» (error %d)." % [path, error])
	return error == OK


## Confirma la operación en memoria únicamente después de guardarla en disco.
func commit(progress: ExpeditionProgress, candidate: ExpeditionProgress) -> bool:
	if not save(candidate):
		return false
	progress.replace_with(candidate)
	return true


func clear() -> void:
	for file_path in [path, path + ".tmp"]:
		if FileAccess.file_exists(file_path):
			DirAccess.remove_absolute(file_path)
