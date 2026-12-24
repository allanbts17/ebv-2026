class_name ClueExerciseView
extends TriviaExerciseView
## Base de las pruebas dinámicas que, en «modo con pistas», señalan el siguiente paso cuando el
## niño lleva un rato sin avanzar. Esperar antes de señalar le deja intentarlo primero.

const CLUE_DELAY := 4.0

var _is_interactive: bool = false
var _idle_seconds: float = 0.0


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled


func _process(delta: float) -> void:
	if not with_clues or not _is_interactive:
		return
	var was_waiting := _idle_seconds < CLUE_DELAY
	_idle_seconds += delta
	if was_waiting and _idle_seconds >= CLUE_DELAY:
		_show_clue()


## Llamar cuando el niño avanza: la siguiente pista vuelve a esperar.
func _restart_clue_wait() -> void:
	_idle_seconds = 0.0


## Señala el siguiente paso.
func _show_clue() -> void:
	pass
