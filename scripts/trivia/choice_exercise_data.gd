class_name ChoiceExerciseData
extends TriviaExerciseData
## «Escoge la mejor opción»: dos o tres tarjetas y una sola respuesta válida.

const MIN_OPTIONS := 2
const MAX_OPTIONS := 3

@export var options: PackedStringArray = []
@export var correct_index: int = 0


func get_format_name() -> String:
	return "Escoge la mejor opción"


func is_correct(option_index: int) -> bool:
	return option_index == correct_index


func is_valid() -> bool:
	var has_valid_option_count := options.size() >= MIN_OPTIONS and options.size() <= MAX_OPTIONS
	var has_valid_solution := correct_index >= 0 and correct_index < options.size()
	return super() and has_valid_option_count and has_valid_solution
