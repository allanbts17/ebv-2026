class_name TriviaExerciseView
extends Control
## Base de las escenas de ejercicio. Cada formato representa sus datos, maneja su interacción
## y avisa el resultado con `answered`. Las reglas de reintento y ayuda viven en TriviaRound.

signal answered(is_correct: bool)


## Construye el ejercicio desde cero. También se usa al reiniciar la ronda.
func show_exercise(_data: TriviaExerciseData) -> void:
	push_error("%s debe implementar show_exercise()." % name)


func set_interactive(_enabled: bool) -> void:
	push_error("%s debe implementar set_interactive()." % name)


## Quita las marcas de error antes de reintentar.
func clear_marks() -> void:
	push_error("%s debe implementar clear_marks()." % name)


## Señala la respuesta para que el niño la reproduzca.
func reveal_help() -> void:
	push_error("%s debe implementar reveal_help()." % name)


## Qué revisar tras un error, según la respuesta dada. Se añade a la pista; vacío = solo la pista.
func get_error_detail() -> String:
	return ""


## Texto del panel de ayuda: cómo reproducir la respuesta marcada.
func get_help_message() -> String:
	return "La respuesta está marcada. Tócala para continuar."
