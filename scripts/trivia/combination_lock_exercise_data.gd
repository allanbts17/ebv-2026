class_name CombinationLockExerciseData
extends TriviaExerciseData
## «Candado antiguo»: tres o cuatro ruedas con opciones; se abre al alinear la combinación.

const MIN_WHEELS := 3
const MAX_WHEELS := 4
const MIN_OPTIONS := 3
const MAX_OPTIONS := 5

## Opciones de cada rueda, de arriba abajo.
@export var wheels: Array[PackedStringArray] = []
## Posición correcta de cada rueda.
@export var solution_indices: PackedInt32Array = PackedInt32Array()
## Opcional: frase que se forma con las ruedas, con un espacio `___` por rueda y en su orden.
@export_multiline var sentence: String = ""


func get_format_name() -> String:
	return "Candado antiguo"


func has_sentence() -> bool:
	return not sentence.is_empty()


func get_sentence_parts() -> PackedStringArray:
	return sentence.split(FillBlankExerciseData.BLANK)


## Posición inicial: ninguna rueda empieza resuelta.
func get_start_index(wheel: int) -> int:
	var options := wheels[wheel].size()
	return (solution_indices[wheel] + 1 + wheel % (options - 1)) % options


func is_valid() -> bool:
	if not super() or wheels.size() < MIN_WHEELS or wheels.size() > MAX_WHEELS or solution_indices.size() != wheels.size():
		return false
	for index in wheels.size():
		var options := wheels[index]
		if options.size() < MIN_OPTIONS or options.size() > MAX_OPTIONS or not has_nonblank_texts(options):
			return false
		if solution_indices[index] < 0 or solution_indices[index] >= options.size():
			return false
		for option in options:
			if options.count(option) > 1:
				return false
	return not has_sentence() or sentence.count(FillBlankExerciseData.BLANK) == wheels.size()
