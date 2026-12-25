class_name GameSettings
extends RefCounted
## Preferencias del jugador que se conservan entre partidas, en un JSON aparte del avance.
## Se cambian en «Opciones». Los sonidos (también con el botón de las cabeceras) silencian el bus
## principal; la lectura en voz alta es un ajuste aparte, porque la voz del sistema no pasa por él.

## Muestra «Modo debug» en «Opciones». PONER EN FALSE ANTES DE COMPARTIR EL JUEGO: también apaga el
## modo en los dispositivos que lo dejaron activado.
const DEBUG_OPTION := true

const GAME_PATH := "user://ajustes.json"
const KEY_SOUND := "sound_enabled"
const KEY_MUSIC := "music_enabled"
const KEY_VOICE := "voice_enabled"
const KEY_DIFFICULTY := "difficulty"
const KEY_TIMER := "timer_enabled"
const KEY_REDUCE_MOTION := "reduce_motion"
const KEY_DEBUG := "debug_enabled"

var path: String
var sound_enabled: bool = true
## Solo la música de fondo; sin sonidos tampoco se oye.
var music_enabled: bool = true
var voice_enabled: bool = true
var difficulty: StringName = Difficulty.JUNIOR
## Reloj de arena de los desafíos. En «Opciones» se ofrece al revés: «Jugar sin tiempo».
var timer_enabled: bool = true
## «Menos movimiento»: sin partículas ni rebotes (`JuiceFx`).
var reduce_motion: bool = false
## Todo desbloqueado y con botón «Saltar», para revisar los retos.
var debug_enabled: bool = false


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
			if parsed.get(KEY_MUSIC) is bool:
				settings.music_enabled = parsed[KEY_MUSIC]
			if parsed.get(KEY_VOICE) is bool:
				settings.voice_enabled = parsed[KEY_VOICE]
			if parsed.get(KEY_TIMER) is bool:
				settings.timer_enabled = parsed[KEY_TIMER]
			if parsed.get(KEY_REDUCE_MOTION) is bool:
				settings.reduce_motion = parsed[KEY_REDUCE_MOTION]
			if parsed.get(KEY_DEBUG) is bool:
				settings.debug_enabled = parsed[KEY_DEBUG]
			var saved_difficulty: Variant = parsed.get(KEY_DIFFICULTY)
			if saved_difficulty is String and Difficulty.is_valid(StringName(saved_difficulty)):
				settings.difficulty = StringName(saved_difficulty)
	return settings


func save() -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("No se pudieron guardar los ajustes en «%s» (error %d)." % [path, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify({
		KEY_SOUND: sound_enabled, KEY_VOICE: voice_enabled, KEY_DIFFICULTY: String(difficulty),
		KEY_TIMER: timer_enabled, KEY_REDUCE_MOTION: reduce_motion, KEY_MUSIC: music_enabled, KEY_DEBUG: debug_enabled,
	}, "\t"))
	file.close()
	return true


func apply() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), not sound_enabled)
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Music"), not music_enabled)
	PromptNarrator.is_enabled = voice_enabled
	JuiceFx.reduce_motion = reduce_motion
	ExpeditionProgress.unlock_all = DEBUG_OPTION and debug_enabled
	if not voice_enabled:
		PromptNarrator.stop()


func clear() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
