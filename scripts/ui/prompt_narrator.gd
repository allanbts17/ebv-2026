class_name PromptNarrator
extends RefCounted
## PROVISIONAL. Lee la consigna con la voz del sistema cuando hay una en español, como hace el
## prototipo con la síntesis del navegador. La solución de audio definitiva (voz grabada
## o de producción) está pendiente; este punto de entrada se reemplazará entonces.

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


## Devuelve falso si la lectura está desactivada o no hay voz disponible; el juego se puede jugar igual leyendo.
static func speak(text: String) -> bool:
	if not is_enabled or text.strip_edges().is_empty():
		return false
	last_requested_text = text
	if not is_available():
		return false
	var voice: String = DisplayServer.tts_get_voices_for_language(LANGUAGE)[0]
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(text, voice, 50, 1.0, SPEECH_RATE)
	return true


static func is_speaking() -> bool:
	return DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH) and DisplayServer.tts_is_speaking()


## Calla la lectura en curso: al pausar, al cambiar de pantalla o al desactivar la lectura.
static func stop() -> void:
	if is_speaking():
		DisplayServer.tts_stop()
