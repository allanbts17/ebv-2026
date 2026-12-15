class_name WhoIsExerciseData
extends ChoiceExerciseData
## «¿Quién es?» (GDD §4): la consigna es la pista del personaje y cada opción es un retrato con
## su nombre visible. Comparte reglas y escena con «Escoge la mejor opción»; aquí los retratos
## son obligatorios.


func get_format_name() -> String:
	return "¿Quién es?"


func is_valid() -> bool:
	return super() and has_images()
