class_name DialogueCatalog
extends Resource
## Las escenas de diálogo de una expedición. `GameFlow` las pide por su identificador; si una no
## existe, el juego sigue sin ella.

const INTRO := &"intro_juego"
const FINALE := &"final_juego"

@export var default_style: DialogueStyle
@export var sequences: Array[DialogueSequence] = []


static func level_start_id(level: LevelData) -> StringName:
	return StringName("n%d_inicio" % level.number)


static func level_end_id(level: LevelData) -> StringName:
	return StringName("n%d_fin" % level.number)


## Nulo si no hay una escena con ese identificador.
func get_sequence(id: StringName) -> DialogueSequence:
	for sequence in sequences:
		if sequence.id == id:
			return sequence
	return null


func is_valid() -> bool:
	if default_style == null:
		return false
	var ids := {}
	for sequence in sequences:
		if sequence == null or not sequence.is_valid() or ids.has(sequence.id):
			return false
		ids[sequence.id] = true
	return true
