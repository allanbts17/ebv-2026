class_name TriviaExerciseData
extends Resource
## Datos comunes de cualquier ejercicio de trivia: consigna, pista y explicación del acierto.
## Cada formato añade su solución en una subclase.

@export_multiline var prompt: String = ""
## Se muestra después de un error.
@export_multiline var hint: String = ""
## Se muestra al acertar.
@export_multiline var explanation: String = ""


func get_format_name() -> String:
	return "Ejercicio"


func is_valid() -> bool:
	return not prompt.strip_edges().is_empty()
