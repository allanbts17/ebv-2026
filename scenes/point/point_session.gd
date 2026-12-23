class_name PointSession
extends Control
## Juega la serie de ejercicios de un punto. Conoce la secuencia y el avance; cada ejercicio lo
## presenta un `TriviaRound`. El avance se registra y se guarda al pulsar «Continuar» tras
## resolver cada ejercicio, nunca antes. Al repetir un punto completado no se registra nada.

## Se resolvió el último ejercicio. `was_replay` indica que el punto ya estaba completado.
signal point_completed(was_replay: bool)
## «Volver» desde un ejercicio. El avance de los ejercicios anteriores ya está guardado.
signal exit_requested
## El botón de pausa, solo con `pause_enabled`.
signal pause_requested

const ROUND_SCENE: PackedScene = preload("res://scenes/trivia/trivia_round.tscn")

## La cabecera ofrece «Pausa» en lugar de «Volver». Cambiarlo antes de `start()`.
var pause_enabled: bool = false

var _level: LevelData
var _point_index: int = 0
var _progress: ExpeditionProgress
var _store: ProgressStore
var _exercise_index: int = 0
var _is_replay: bool = false
var _is_finished: bool = false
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
	if _is_finished:
		return
	_is_finished = true
	if not _is_replay and _round.is_solved():
		_record_exercise()
		if _exercise_index + 1 >= get_exercise_count():
			point_completed.emit(false)
			return
	exit_requested.emit()


func _record_exercise() -> void:
	if not _is_replay and _progress.record_exercise(_level, _point_index, _exercise_index) and _store != null:
		_store.save(_progress)


func _point() -> PointData:
	return _level.get_point_for(_point_index, _progress.difficulty)


func _show_exercise(exercise_index: int) -> void:
	_exercise_index = exercise_index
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
		_round.back_requested.connect(exit_requested.emit, CONNECT_DEFERRED)
	_round.set_context(_level.get_point_caption(_point_index), exercise_index, get_exercise_count())
	_round.auto_narrate = _progress.difficulty == Difficulty.JUNIOR
	_round.start(_point().get_exercise(exercise_index))


func _on_round_completed(_used_help: bool, source: TriviaRound) -> void:
	if source != _round or _is_finished:
		return
	# Activo antes del cambio diferido: un toque que llegue entretanto no cae en el ejercicio nuevo.
	_tap_shield.block_for()
	_record_exercise()
	if _exercise_index + 1 >= get_exercise_count():
		_is_finished = true
		point_completed.emit.call_deferred(_is_replay)
	else:
		_show_exercise.call_deferred(_exercise_index + 1)
