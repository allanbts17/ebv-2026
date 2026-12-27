class_name PointSession
extends Control
## Juega la serie de retos de un desafío. Conoce la secuencia y el avance; cada reto lo
## presenta un `TriviaRound`. El avance se registra y se guarda al pulsar «Continuar» tras
## resolver cada reto o al confirmar la salida con un reto resuelto.
## Si falla el guardado, permanece en la misma ronda. Repetir no modifica el progreso, solo puede
## mejorar el puntaje. `PointRun` lleva el tiempo y los puntos: el reloj de cada reto empieza al
## terminar la lectura de la consigna o con el primer toque, y se detiene tras acertar y en la pausa. Si se acaba, el desafío vuelve a empezar.

## Se resolvió el último reto. `was_replay` indica que el desafío ya estaba completado.
signal point_completed(was_replay: bool)
## «Volver» desde un reto. El avance de los retos anteriores ya está guardado.
signal exit_requested
## El botón de pausa, solo con `pause_enabled`.
signal pause_requested
## El botón de bocina en la cabecera del reto.
signal audio_settings_requested
## Se acabó la arena. El desafío ya quedó reiniciado; `retry()` lo muestra desde el principio.
signal time_expired

## Un fotograma más largo (pestaña en segundo plano, tirón) no gasta más tiempo que este.
const MAX_TICK_SECONDS := 0.25
const ROUND_SCENE: PackedScene = preload("res://scenes/trivia/trivia_round.tscn")

## La cabecera ofrece «Pausa» en lugar de «Volver». Cambiarlo antes de `start()`.
var pause_enabled: bool = false
## El desafío tiene tiempo límite. Cambiarlo antes de `start()`.
var timer_enabled: bool = false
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
var _rules: ScoringRules = ScoringRules.load_default()
var _run: PointRun
var _result: PointResult
var _clock: SandClock
var _sound_enabled: bool = true
var _audio_action_enabled: bool = false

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
	_result = null
	var first_exercise := progress.get_start_exercise(level, point_index)
	_run = null if _is_replay else progress.scores.get_run(_key())
	if _run == null or _run.scores.size() != first_exercise:
		_run = PointRun.begin(_rules, _point(), progress.difficulty, first_exercise, _run.retries if _run != null else 0)
	_run.is_timed = timer_enabled
	_show_exercise(first_exercise)


func _process(delta: float) -> void:
	if not _is_clock_running():
		return
	var is_expired := _run.tick(minf(delta, MAX_TICK_SECONDS))
	_refresh_clock()
	if is_expired:
		_expire()


## Vuelve a mostrar el desafío desde el primer reto, tras `time_expired`.
func retry() -> void:
	_show_exercise(0)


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


func get_run() -> PointRun:
	return _run


## El puntaje del desafío terminado; nulo antes.
func get_result() -> PointResult:
	return _result


## Activa el icono de ajustes de audio en la cabecera del reto.
func enable_audio_action(is_enabled: bool) -> void:
	_audio_action_enabled = true
	set_sound_enabled(is_enabled)


## Actualiza el icono de ajustes de audio si está habilitado.
func set_sound_enabled(is_enabled: bool) -> void:
	_sound_enabled = is_enabled
	if _audio_action_enabled and _round != null:
		_round.set_sound_enabled(is_enabled)


## Nulo si se juega sin tiempo.
func get_clock() -> SandClock:
	return _clock


func is_replay() -> bool:
	return _is_replay


## Sale del desafío tras confirmarlo en la pausa. Un reto ya resuelto cuenta aunque falte pulsar
## «Continuar»: el aviso promete conservar lo completado. Si era el último, el desafío termina.
func leave() -> void:
	if _is_finished or _transition_pending or (save_dialog != null and save_dialog.is_open()):
		return
	var is_last := _exercise_index + 1 >= get_exercise_count()
	if _round.is_solved() and (is_last or not _is_replay):
		if not _record_exercise():
			_show_save_error(leave)
			return
		if is_last:
			_is_finished = true
			point_completed.emit(_is_replay)
			return
	elif not _is_replay:
		_save_run()
	_is_finished = true
	exit_requested.emit()


## Primero registra en una copia. El modelo visible no cambia si no se pudo guardar.
func _record_exercise() -> bool:
	var run := _run.copy()
	run.finish_exercise(_rules, _rules.get_exercise_seconds(_point().get_exercise(_exercise_index), _progress.difficulty))
	var candidate := _progress.snapshot()
	if not _is_replay and not candidate.record_exercise(_level, _point_index, _exercise_index):
		return false
	var has_changes := not _is_replay
	var result: PointResult = null
	if _exercise_index + 1 >= get_exercise_count():
		result = PointResult.new(_rules, run, _progress.get_point_score(_level, _point_index))
		candidate.scores.clear_run(_key())
		has_changes = candidate.scores.submit(_key(), result.score) or has_changes
		has_changes = candidate.scores.submit_stars(_key(), result.stars) or has_changes
	elif not _is_replay:
		candidate.scores.set_run(_key(), run)
	if has_changes and not _commit(candidate):
		return false
	_run = run
	_result = result
	return true


func _commit(candidate: ExpeditionProgress) -> bool:
	if _store != null:
		return _store.commit(_progress, candidate)
	_progress.replace_with(candidate)
	return true


## Guarda el tiempo y los errores del intento al salir. Si falla no se interrumpe al niño: vale para
## esta partida.
func _save_run() -> void:
	var candidate := _progress.snapshot()
	candidate.scores.set_run(_key(), _run)
	if not _commit(candidate):
		_progress.replace_with(candidate)


func _is_clock_running() -> bool:
	return _run != null and _round != null and not _is_finished and not _transition_pending \
			and _round.is_playable() and not _round.is_solved() and _round.has_started() \
			and not (save_dialog != null and save_dialog.is_open())


## Se acabó la arena: el desafío empieza otra vez, con más tiempo. Si ya estaba completado, lo conserva.
func _expire() -> void:
	PromptNarrator.stop()
	_run = PointRun.begin(_rules, _point(), _progress.difficulty, 0, _run.retries + 1)
	_run.is_timed = timer_enabled
	if not _is_replay:
		var candidate := _progress.snapshot()
		candidate.restart_point(_level, _point_index, _run)
		if not _commit(candidate):
			_progress.replace_with(candidate)
	time_expired.emit()


func _refresh_clock() -> void:
	if _clock != null:
		_clock.show_time(_run.time_left, _run.time_limit, _rules.warning_seconds)


func _key() -> String:
	return ExpeditionProgress.point_key(_level, _point_index)


func _show_save_error(retry: Callable) -> void:
	_round.allow_completion_retry()
	if save_dialog == null:
		save_dialog = preload("res://scenes/ui/info_dialog.tscn").instantiate() as InfoDialog
		add_child(save_dialog)
		save_dialog.closed.connect(_tap_shield.block_for)
	ProgressSaveDialog.open(save_dialog, retry, "Seguir en el reto")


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
	_round.mistake_made.connect(func() -> void: _run.mistakes += 1)
	_round.help_used.connect(func() -> void: _run.used_help = true)
	_clock = null
	if _run.is_timed:
		_clock = SandClock.new()
		_round.show_clock(_clock)
		_refresh_clock()
	if pause_enabled:
		_round.show_pause_action()
		_round.back_requested.connect(pause_requested.emit, CONNECT_DEFERRED)
	else:
		_round.back_requested.connect(leave, CONNECT_DEFERRED)
	if _audio_action_enabled:
		_round.set_sound_enabled(_sound_enabled)
		_round.audio_settings_requested.connect(audio_settings_requested.emit, CONNECT_DEFERRED)
	_round.set_context(_level.get_point_caption(_point_index), exercise_index, get_exercise_count())
	# Los dos modos comparten los retos y la lectura automática; «Fácil» añade pista y apoyos.
	var is_easy := Difficulty.shows_guides(_progress.difficulty)
	_round.auto_narrate = true
	_round.with_clues = is_easy
	_round.shows_hint = is_easy
	_round.start(_point().get_exercise(exercise_index))


func _on_round_completed(_used_help: bool, source: TriviaRound) -> void:
	if source != _round or _is_finished or _transition_pending:
		return
	if save_dialog != null and save_dialog.is_open():
		_round.allow_completion_retry()
		return
	# Activo antes del cambio diferido: un toque que llegue entretanto no cae en el reto nuevo.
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
