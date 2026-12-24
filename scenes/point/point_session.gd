class_name PointSession
extends Control
## Juega la serie de ejercicios de un punto. Conoce la secuencia y el avance; cada ejercicio lo
## presenta un `TriviaRound`. El avance se registra y se guarda al pulsar «Continuar» tras
## resolver cada ejercicio o al confirmar la salida con un ejercicio resuelto.
## Si falla el guardado, permanece en la misma ronda. Repetir no modifica el progreso.

## Se resolvió el último ejercicio. `was_replay` indica que el punto ya estaba completado.
signal point_completed(was_replay: bool)
## «Volver» desde un ejercicio. El avance de los ejercicios anteriores ya está guardado.
signal exit_requested
## El botón de pausa, solo con `pause_enabled`.
signal pause_requested

const ROUND_SCENE: PackedScene = preload("res://scenes/trivia/trivia_round.tscn")

## La cabecera ofrece «Pausa» en lugar de «Volver». Cambiarlo antes de `start()`.
var pause_enabled: bool = false
## GameFlow comparte su aviso; el laboratorio crea uno local solo al fallar.
var save_dialog: InfoDialog

var _level: LevelData
var _point_index: int = 0
var _progress: ExpeditionProgress
var _store: ProgressStore
var _exercise_index: int = 0
var _is_replay: bool = false
var _is_finished: bool = false
var _transition_pending: bool = false
var _round: TriviaRound

@onready var _round_host: Container = %RoundHost
@onready var _tap_shield: TapShield = %TapShield


## `store` puede ser nulo para jugar sin guardar.
func start(level: LevelData, point_index: int, progress: ExpeditionProgress, store: ProgressStore) -> void:
	_level = level
	_point_index = point_index
	_progress = progress
	_store = store
	_is_replay = progress.is_point_completed(level, point_index)
	_is_finished = false
	_transition_pending = false
	_show_exercise(progress.get_start_exercise(level, point_index))


func get_level() -> LevelData:
	return _level


func get_point_index() -> int:
	return _point_index


func get_exercise_index() -> int:
	return _exercise_index


func get_exercise_count() -> int:
	return _point().get_exercise_count()


func get_round() -> TriviaRound:
	return _round


func is_replay() -> bool:
	return _is_replay


## Sale del punto tras confirmarlo en la pausa. Un ejercicio ya resuelto cuenta aunque falte pulsar
## «Continuar»: el aviso promete conservar lo completado. Si era el último, el punto termina.
func leave() -> void:
	if _is_finished or _transition_pending or (save_dialog != null and save_dialog.is_open()):
		return
	if not _is_replay and _round.is_solved():
		if not _record_exercise():
			_show_save_error(leave)
			return
		if _exercise_index + 1 >= get_exercise_count():
			_is_finished = true
			point_completed.emit(false)
			return
	_is_finished = true
	exit_requested.emit()


## Primero registra en una copia. El modelo visible no cambia si no se pudo guardar.
func _record_exercise() -> bool:
	if _is_replay:
		return true
	var candidate := _progress.snapshot()
	if not candidate.record_exercise(_level, _point_index, _exercise_index):
		return false
	if _store != null:
		return _store.commit(_progress, candidate)
	_progress.replace_with(candidate)
	return true


func _show_save_error(retry: Callable) -> void:
	_round.allow_completion_retry()
	if save_dialog == null:
		save_dialog = preload("res://scenes/ui/info_dialog.tscn").instantiate() as InfoDialog
		add_child(save_dialog)
		save_dialog.closed.connect(_tap_shield.block_for)
	ProgressSaveDialog.open(save_dialog, retry, "Seguir en el ejercicio")


func _point() -> PointData:
	return _level.get_point_for(_point_index, _progress.difficulty)


func _show_exercise(exercise_index: int) -> void:
	_exercise_index = exercise_index
	_transition_pending = false
	PromptNarrator.stop()
	if _round != null:
		_round_host.remove_child(_round)
		_round.queue_free()
	_round = ROUND_SCENE.instantiate() as TriviaRound
	_round_host.add_child(_round)
	_round.completed.connect(_on_round_completed.bind(_round))
	if pause_enabled:
		_round.show_pause_action()
		_round.back_requested.connect(pause_requested.emit, CONNECT_DEFERRED)
	else:
		_round.back_requested.connect(leave, CONNECT_DEFERRED)
	_round.set_context(_level.get_point_caption(_point_index), exercise_index, get_exercise_count())
	# Los dos modos comparten los ejercicios: «Fácil» añade lectura automática, pista y apoyos.
	var is_easy := Difficulty.shows_guides(_progress.difficulty)
	_round.auto_narrate = is_easy
	_round.with_clues = is_easy
	_round.shows_hint = is_easy
	_round.start(_point().get_exercise(exercise_index))


func _on_round_completed(_used_help: bool, source: TriviaRound) -> void:
	if source != _round or _is_finished or _transition_pending:
		return
	if save_dialog != null and save_dialog.is_open():
		_round.allow_completion_retry()
		return
	# Activo antes del cambio diferido: un toque que llegue entretanto no cae en el ejercicio nuevo.
	_tap_shield.block_for()
	if not _record_exercise():
		_show_save_error(_on_round_completed.bind(_used_help, source))
		return
	_transition_pending = true
	if _exercise_index + 1 >= get_exercise_count():
		_is_finished = true
		point_completed.emit.call_deferred(_is_replay)
	else:
		_show_exercise.call_deferred(_exercise_index + 1)
