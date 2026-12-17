class_name PromptNarrator
extends RefCounted
## PROVISIONAL. Lee la consigna con la voz del sistema cuando hay una en español, como hace el
## prototipo con la síntesis del navegador. La solución de audio definitiva (voz grabada, ajustes
## de lectura en voz alta) está pendiente; este punto de entrada se reemplazará entonces.

const LANGUAGE := "es"
const SPEECH_RATE := 0.92


static func is_available() -> bool:
	return DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH) \
			and not DisplayServer.tts_get_voices_for_language(LANGUAGE).is_empty()


## Devuelve falso si no hay voz disponible; el juego se puede jugar igual leyendo.
static func speak(text: String) -> bool:
	if text.strip_edges().is_empty() or not is_available():
		return false
	var voice: String = DisplayServer.tts_get_voices_for_language(LANGUAGE)[0]
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(text, voice, 50, 1.0, SPEECH_RATE)
	return true
