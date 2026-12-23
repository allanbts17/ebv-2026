class_name SelectAllExerciseData
extends TriviaExerciseData
## «Elige todas las que encajan» (GDD §9): el niño marca o desmarca tarjetas y pulsa «Listo».
## Acierta si la selección contiene todas las tarjetas válidas y ninguna otra.

const MIN_OPTIONS := 3
const MAX_OPTIONS := 6

@export var options: PackedStringArray = PackedStringArray()
## Posiciones de `options` que encajan. Debe haber al menos una que encaje y una que no.
@export var correct_indices: PackedInt32Array = PackedInt32Array()
## Muestra cuántas hay que elegir («Elegidas: 1 de 3»). Si es falso, solo cuenta las elegidas.
@export var announce_count: bool = true


func get_format_name() -> String:
	return "Elige todas las que encajan"


func get_correct_count() -> int:
	return correct_indices.size()


func is_option_correct(option_index: int) -> bool:
	return correct_indices.has(option_index)


func is_selection_correct(selected: Array[int]) -> bool:
	return count_missing(selected) == 0 and count_extra(selected) == 0


## Tarjetas válidas que faltan en la selección.
func count_missing(selected: Array[int]) -> int:
	var missing := 0
	for option_index in correct_indices:
		if not selected.has(option_index):
			missing += 1
	return missing


## Tarjetas elegidas que no encajan.
func count_extra(selected: Array[int]) -> int:
	var extra := 0
	for option_index in selected:
		if not is_option_correct(option_index):
			extra += 1
	return extra


func is_valid() -> bool:
	var has_valid_option_count := options.size() >= MIN_OPTIONS and options.size() <= MAX_OPTIONS
	var has_valid_solution := correct_indices.size() >= 1 and correct_indices.size() < options.size()
	return super() and has_valid_option_count and has_valid_solution and has_nonblank_texts(options) and _has_valid_indices()


func _has_valid_indices() -> bool:
	var seen: Array[int] = []
	for option_index in correct_indices:
		if option_index < 0 or option_index >= options.size() or seen.has(option_index):
			return false
		seen.append(option_index)
	return true
