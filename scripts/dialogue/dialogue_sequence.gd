class_name DialogueSequence
extends Resource
## Una escena de diálogo completa. Su `id` es el del guion (`docs/GUION_DIALOGOS.md`) y es también
## el que se guarda como visto en el avance: no cambiarlo tras publicar.

## Escena, número de línea desde 1, personaje y extensión: «intro_juego_01_sofia.ogg».
const VOICE_PATH := "res://assets/audio/dialogues/%s_%02d_%s.%s"
const VOICE_EXTENSIONS: Array[String] = ["ogg", "mp3", "wav"]

@export var id: StringName
## Vacío, usa el del catálogo.
@export var style: DialogueStyle
@export var skippable: bool = true
## Texto del botón en la última línea.
@export var closing_text: String = "Continuar"
@export var lines: Array[DialogueLine] = []


## La voz de una línea: la asignada en el recurso o el archivo con el nombre acordado. Nulo si aún no
## se ha grabado.
func get_voice(line_index: int) -> AudioStream:
	var line := lines[line_index]
	if line.voice_audio != null:
		return line.voice_audio
	for extension in VOICE_EXTENSIONS:
		var path := get_voice_path(line_index, extension)
		if ResourceLoader.exists(path, "AudioStream"):
			return load(path) as AudioStream
	return null


func get_voice_path(line_index: int, extension: String = VOICE_EXTENSIONS[0]) -> String:
	return VOICE_PATH % [id, line_index + 1, lines[line_index].speaker.id, extension]


func is_valid() -> bool:
	return not String(id).is_empty() and not lines.is_empty() \
			and lines.all(func(line: DialogueLine) -> bool: return line != null and line.is_valid())
