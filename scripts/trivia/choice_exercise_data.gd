class_name ChoiceExerciseData
extends TriviaExerciseData
## «Escoge la mejor opción»: dos o tres tarjetas y una sola respuesta válida.
## Las tarjetas pueden llevar un dibujo además del texto (GDD §3).

const MIN_OPTIONS := 2
const MAX_OPTIONS := 3

@export var options: PackedStringArray = PackedStringArray()
@export var correct_index: int = 0
## Opcional: un dibujo por opción, en el mismo orden. Vacío = solo texto.
@export var option_images: Array[Texture2D] = []


func get_format_name() -> String:
	return "Escoge la mejor opción"


func is_correct(option_index: int) -> bool:
	return option_index == correct_index


func has_images() -> bool:
	return not option_images.is_empty()


func get_option_image(option_index: int) -> Texture2D:
	return option_images[option_index] if has_images() else null


func is_valid() -> bool:
	var has_valid_option_count := options.size() >= MIN_OPTIONS and options.size() <= MAX_OPTIONS
	var has_valid_solution := correct_index >= 0 and correct_index < options.size()
	return super() and has_valid_option_count and has_valid_solution and has_nonblank_texts(options) and _has_valid_images()


func _has_valid_images() -> bool:
	if not has_images():
		return true
	return option_images.size() == options.size() and not option_images.has(null)
