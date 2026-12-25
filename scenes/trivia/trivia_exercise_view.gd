class_name TriviaExerciseView
extends Control
## Base de las escenas de reto. Cada formato representa sus datos, maneja su interacción
## y avisa el resultado con `answered`. Las reglas de ayuda y el avance viven en TriviaRound.
##
## Tras un error la vista sigue activa: muestra sus marcas y las quita
## ella misma al siguiente toque, sin botón de reintento. Los formatos de varios toques se
## comprueban con «Listo», que está en el pie común: la vista dice si lo necesita
## (`needs_confirmation`), si ya se puede pulsar (`is_ready_to_confirm`) y comprueba en `confirm`.

signal answered(is_correct: bool)
## El niño cambió el reto sin responder (eligió, colocó o quitó algo).
signal interacted

## «Modo con pistas»: la vista ofrece apoyos visuales o de ritmo. Se asigna antes de
## `show_exercise()`; los formatos sin apoyos lo ignoran.
var with_clues: bool = false


## Construye el reto desde cero. También se usa al reiniciar la ronda.
func show_exercise(_data: TriviaExerciseData) -> void:
	push_error("%s debe implementar show_exercise()." % name)


func set_interactive(_enabled: bool) -> void:
	push_error("%s debe implementar set_interactive()." % name)


## Quita las marcas de error. La vista lo llama al siguiente toque tras un error.
func clear_marks() -> void:
	push_error("%s debe implementar clear_marks()." % name)


## Señala el siguiente paso para que el niño lo reproduzca.
func reveal_help() -> void:
	push_error("%s debe implementar reveal_help()." % name)


## Qué revisar tras un error, según la respuesta dada. Se añade a la pista; vacío = solo la pista.
func get_error_detail() -> String:
	return ""


## Texto del panel de ayuda: cómo reproducir la respuesta marcada.
func get_help_message() -> String:
	return "La respuesta está marcada. Tócala para continuar."


## Texto del panel antes de responder: cómo se juega este formato.
func get_intro_message() -> String:
	return "Elige la mejor respuesta."


## Habilita «Ver ayuda» aunque no haya dos errores, para formatos donde el niño puede atascarse sin
## equivocarse (por ejemplo, girar losetas sin encontrar el camino).
func offers_help() -> bool:
	return false


## Verdadero en los formatos de varios toques, que se comprueban con «Listo».
func needs_confirmation() -> bool:
	return false


## «Listo» se puede pulsar (por ejemplo, con todas las casillas llenas).
func is_ready_to_confirm() -> bool:
	return false


## Tras acertar, el reto pasa solo al siguiente, sin esperar «Continuar».
func finishes_by_itself() -> bool:
	return false


## Comprueba la respuesta armada y emite `answered`.
func confirm() -> void:
	pass
