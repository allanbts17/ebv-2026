class_name PairingExerciseData
extends TriviaExerciseData
## «Pareo»: dos columnas; cada elemento de la izquierda forma pareja con uno de la derecha.
## La solución es la posición: `left_items[i]` va con `right_items[i]`. La vista mezcla
## la columna derecha al mostrarla.

const MIN_PAIRS := 2
const MAX_PAIRS := 4

@export var left_items: PackedStringArray = PackedStringArray()
@export var right_items: PackedStringArray = PackedStringArray()


func get_format_name() -> String:
	return "Pareo"


func get_pair_count() -> int:
	return left_items.size()


func is_correct_pair(left_index: int, right_index: int) -> bool:
	return left_index == right_index


func is_valid() -> bool:
	var pair_count := get_pair_count()
	var has_valid_count := pair_count >= MIN_PAIRS and pair_count <= MAX_PAIRS
	var columns_match := right_items.size() == pair_count
	return super() and has_valid_count and columns_match and _has_no_blank_items()


func _has_no_blank_items() -> bool:
	for item: String in left_items + right_items:
		if item.strip_edges().is_empty():
			return false
	return true
