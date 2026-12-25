class_name PromptNarrator
extends RefCounted
## Lee las consignas con los audios grabados en `assets/audio/trivias/` (canal `Voice`) y,
## cuando un texto no tiene audio grabado (por ejemplo la carta o retos de laboratorio), recurre
## a la voz en español del sistema si está disponible.

const LANGUAGE := "es"
const SPEECH_RATE := 0.92

## Ajuste «Lectura en voz alta» (`GameSettings.apply`).
static var is_enabled: bool = true
## Último texto cuya lectura se solicitó (útil para pruebas cuando no hay voz disponible).
static var last_requested_text: String = ""


static func reset_last_request() -> void:
	last_requested_text = ""


static func is_available() -> bool:
	return DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH) \
			and not DisplayServer.tts_get_voices_for_language(LANGUAGE).is_empty()


## Devuelve falso si la lectura está desactivada o no hay audio grabado ni voz del sistema.
static func speak(text: String, clip_id: String = "") -> bool:
	if not is_enabled or text.strip_edges().is_empty():
		return false
	last_requested_text = text
	stop()
	var audio := _audio_manager()
	if not clip_id.is_empty() and audio != null and audio.play_trivia_voice(clip_id):
		return true
	if not is_available():
		return false
	var voice: String = DisplayServer.tts_get_voices_for_language(LANGUAGE)[0]
	DisplayServer.tts_speak(text, voice, 50, 1.0, SPEECH_RATE)
	return true


static func is_speaking() -> bool:
	var audio := _audio_manager()
	if audio != null and audio.is_trivia_voice_playing():
		return true
	return DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH) and DisplayServer.tts_is_speaking()


## Calla la lectura en curso: al pausar, al cambiar de pantalla o al desactivar la lectura.
static func stop() -> void:
	var audio := _audio_manager()
	if audio != null:
		audio.stop_trivia_voice()
	if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH) and DisplayServer.tts_is_speaking():
		DisplayServer.tts_stop()


static func _audio_manager() -> Node:
	var loop := Engine.get_main_loop() as SceneTree
	return loop.root.get_node_or_null(^"/root/AudioManager") if loop != null else null
