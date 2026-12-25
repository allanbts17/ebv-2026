class_name GameSettings
extends RefCounted
## Preferencias del jugador que se conservan entre partidas, en un JSON aparte del avance.
## Se cambian en «Opciones» o en el modal de «Ajustes de audio». Cada ajuste de audio controla
## exclusivamente su canal: «Sonidos» silencia el bus SFX, «Música» silencia Music y «Lectura en
## voz alta» controla el bus Voice y la lectura del sistema (`PromptNarrator`).

## Muestra «Modo debug» en «Opciones». Se comparte visible, pero apagado por defecto (`debug_enabled`). En false también apaga el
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
const KEY_SETUP_DONE := "setup_done"

var path: String
## Solo efectos de sonido (bus `SFX`).
var sound_enabled: bool = true
## Solo la música de fondo (bus `Music`).
var music_enabled: bool = true
## Solo la lectura en voz alta y voces de diálogos (bus `Voice` y `PromptNarrator`).
var voice_enabled: bool = true
var difficulty: StringName = Difficulty.JUNIOR
## Reloj de arena de los desafíos. En «Opciones» se ofrece al revés: «Jugar sin tiempo».
var timer_enabled: bool = true
## «Menos movimiento»: sin partículas ni rebotes (`JuiceFx`).
var reduce_motion: bool = false
## Todo desbloqueado y con botón «Saltar», para revisar los retos.
var debug_enabled: bool = false
## Ya se terminó la configuración inicial, que aparece solo la primera vez que se abre el juego.
var setup_done: bool = false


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
			# Un archivo sin esta clave es de una versión anterior: ese jugador ya conoce el juego.
			var saved_setup: Variant = parsed.get(KEY_SETUP_DONE)
			settings.setup_done = saved_setup if saved_setup is bool else true
			var saved_difficulty: Variant = parsed.get(KEY_DIFFICULTY)
			if saved_difficulty is String and Difficulty.is_valid(StringName(saved_difficulty)):
				settings.difficulty = StringName(saved_difficulty)
	return settings


func save() -> bool:
	var error := SafeFile.write_text(path, JSON.stringify({
		KEY_SOUND: sound_enabled, KEY_VOICE: voice_enabled, KEY_DIFFICULTY: String(difficulty),
		KEY_TIMER: timer_enabled, KEY_REDUCE_MOTION: reduce_motion, KEY_MUSIC: music_enabled, KEY_DEBUG: debug_enabled,
		KEY_SETUP_DONE: setup_done,
	}, "\t"))
	if error != OK:
		push_error("No se pudieron guardar los ajustes en «%s» (error %d)." % [path, error])
	return error == OK


## Verdadero si al menos uno de los tres canales de audio está activado.
func is_any_audio_enabled() -> bool:
	return sound_enabled or music_enabled or voice_enabled


func apply() -> void:
	_set_bus_mute(&"Master", false)
	_set_bus_mute(&"SFX", not sound_enabled)
	_set_bus_mute(&"Music", not music_enabled)
	_set_bus_mute(&"Voice", not voice_enabled)
	PromptNarrator.is_enabled = voice_enabled
	JuiceFx.reduce_motion = reduce_motion
	ExpeditionProgress.unlock_all = DEBUG_OPTION and debug_enabled
	if not voice_enabled:
		PromptNarrator.stop()


static func _set_bus_mute(bus_name: StringName, is_muted: bool) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus >= 0:
		AudioServer.set_bus_mute(bus, is_muted)


func clear() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
