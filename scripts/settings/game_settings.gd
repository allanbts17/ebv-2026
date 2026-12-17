class_name GameSettings
extends RefCounted
## Preferencias del jugador que se conservan entre partidas, en un JSON aparte del avance.
## Por ahora solo el botón de sonido de las cabeceras, que silencia el bus principal. Los
## ajustes separados de efectos y lectura en voz alta llegan con las pantallas auxiliares.

const GAME_PATH := "user://ajustes.json"
const KEY_SOUND := "sound_enabled"

var path: String
var sound_enabled: bool = true


func _init(file_path: String = GAME_PATH) -> void:
	path = file_path


## Sin archivo, o con uno dañado, usa los valores por defecto.
static func load_from(file_path: String = GAME_PATH) -> GameSettings:
	var settings := GameSettings.new(file_path)
	if FileAccess.file_exists(file_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(file_path))
		if parsed is Dictionary and parsed.get(KEY_SOUND) is bool:
			settings.sound_enabled = parsed[KEY_SOUND]
	return settings


func save() -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("No se pudieron guardar los ajustes en «%s» (error %d)." % [path, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify({ KEY_SOUND: sound_enabled }, "\t"))
	file.close()
	return true


func apply() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), not sound_enabled)


func clear() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
