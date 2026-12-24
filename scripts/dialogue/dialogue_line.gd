class_name DialogueLine
extends Resource
## Una intervención de un personaje.

enum SideOverride { AUTO, LEFT, RIGHT }

@export var speaker: DialogueCharacter
@export var expression: StringName = DialogueCharacter.DEFAULT_EXPRESSION
@export var side_override: SideOverride = SideOverride.AUTO
## Admite BBCode básico, como [b]Reverencia[/b].
@export_multiline var text: String = ""
## Opcional. Vacío, se usa el archivo con el nombre acordado (`DialogueSequence.get_voice`).
@export var voice_audio: AudioStream
## Opcional, para una línea con un aspecto especial.
@export var style_override: DialogueStyle


func get_side() -> DialogueCharacter.StageSide:
	match side_override:
		SideOverride.LEFT:
			return DialogueCharacter.StageSide.LEFT
		SideOverride.RIGHT:
			return DialogueCharacter.StageSide.RIGHT
	return speaker.default_side


func is_valid() -> bool:
	return speaker != null and speaker.is_valid() and not text.strip_edges().is_empty()
