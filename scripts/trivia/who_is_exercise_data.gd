class_name WhoIsExerciseData
extends ChoiceExerciseData
## «¿Quién o qué es?» (GDD §4): la consigna describe a un personaje, un objeto o un lugar y cada
## opción es su imagen con el nombre visible. Comparte reglas y escena con «Escoge la mejor
## opción»; aquí las imágenes son obligatorias.


func get_format_name() -> String:
	return "¿Quién o qué es?"


func is_valid() -> bool:
	return super() and has_images()
