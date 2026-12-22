class_name GameSettings
extends RefCounted
## Preferencias del jugador que se conservan entre partidas, en un JSON aparte del avance.
## El botón de sonido de las cabeceras silencia el bus principal; la dificultad se elige en la
## portada. Los ajustes separados de efectos y lectura en voz alta llegan con las pantallas auxiliares.

const GAME_PATH := "user://ajustes.json"
const KEY_SOUND := "sound_enabled"
const KEY_DIFFICULTY := "difficulty"

var path: String
var sound_enabled: bool = true
var difficulty: StringName = Difficulty.JUNIOR


func _init(file_path: String = GAME_PATH) -> void:
	path = file_path


## Sin archivo, o con uno dañado, usa los valores por defecto.
static func load_from(file_path: String = GAME_PATH) -> GameSettings:
	var settings := GameSettings.new(file_path)
	if FileAccess.file_exists(file_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(file_path))
		if parsed is Dictionary:
			if parsed.get(KEY_SOUND) is bool:
				settings.sound_enabled = parsed[KEY_SOUND]
			var saved_difficulty: Variant = parsed.get(KEY_DIFFICULTY)
			if saved_difficulty is String and Difficulty.is_valid(StringName(saved_difficulty)):
				settings.difficulty = StringName(saved_difficulty)
	return settings


func save() -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("No se pudieron guardar los ajustes en «%s» (error %d)." % [path, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify({ KEY_SOUND: sound_enabled, KEY_DIFFICULTY: String(difficulty) }, "\t"))
	file.close()
	return true


func apply() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), not sound_enabled)


func clear() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
