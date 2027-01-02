extends FlowTestBase
## Archivos de avance con valores imposibles y fallos de escritura fuera del camino que ya prueba
## `progress_integrity_test`: salir, agotar el tiempo y terminar la configuración inicial.
## Ejecutar: godot --headless --path . res://tests/game/damaged_save_test.tscn

const EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
const SESSION_SCENE: PackedScene = preload("res://scenes/point/point_session.tscn")
const GAME_SCENE: PackedScene = preload("res://scenes/game/game.tscn")
const PATH_FORMAT := "user://damaged_save_test_%s.json"

var _rules := ScoringRules.load_default()
var _level: LevelData = EXPEDITION.get_level(0)
var _key: String = ExpeditionProgress.point_key(_level, 0)


func _run() -> void:
	PromptNarrator.is_enabled = false
	for difficulty in Difficulty.ALL:
		_check_impossible_score(difficulty)
		await _check_impossible_time(difficulty)
	_check_impossible_partial_score()
	await _check_failed_leave()
	await _check_failed_expiry()
	await _check_failed_setup()
	PromptNarrator.stop()
	_run_finished = true


func _write(store: ProgressStore, content: Dictionary) -> void:
	var file := FileAccess.open(store.path, FileAccess.WRITE)
	file.store_string(JSON.stringify(content))
	file.close()


func _check_impossible_score(difficulty: StringName) -> void:
	var store := ProgressStore.for_difficulty(difficulty, PATH_FORMAT)
	var highest := _rules.get_max_points(3)
	for value: int in [highest, highest + 1, 999999]:
		_write(store, {"version": 6, "points": {_key: {"done": 0, "completed": true}}, "scores": {"best": {_key: value}, "runs": {}}})
		var progress := store.load_progress(EXPEDITION.levels)
		var score := progress.get_point_score(_level, 0)
		_check(progress.is_point_completed(_level, 0), "%s: %d puntos no borran el desafío completado" % [difficulty, value])
		if value == highest:
			_check(score == highest, "%s: el puntaje máximo se conserva" % difficulty)
		else:
			_check_known("M07", score <= highest, "%s: %d puntos guardados se leen como %d, máximo %d" % [difficulty, value, score, highest])
	store.clear()


func _check_impossible_partial_score() -> void:
	var saved := PointRun.begin(_rules, _level.get_point_for(0, Difficulty.JUNIOR), Difficulty.JUNIOR, 1).to_dict()
	saved["scores"][0]["points"] = 999999
	var run := PointRun.from_dict(saved)
	_check_known("M07", run == null or run.get_score() <= _rules.get_max_points(1), "un reto a medias acepta %d puntos" % (run.get_score() if run != null else 0))


func _check_impossible_time(difficulty: StringName) -> void:
	var store := ProgressStore.for_difficulty(difficulty, PATH_FORMAT)
	var point := _level.get_point_for(0, difficulty)
	var limit := _rules.get_point_seconds(point, difficulty, 0, 0)
	for is_damaged: bool in [false, true]:
		var run := PointRun.begin(_rules, point, difficulty)
		run.tick(10.0)
		var saved := run.to_dict()
		if is_damaged:
			saved.merge({"time_limit": 1.0e20, "time_left": 1.0e20, "elapsed": 0.0}, true)
		_write(store, {"version": 6, "points": {}, "scores": {"best": {}, "runs": {_key: saved}}})
		var session := _open_session(store.load_progress(EXPEDITION.levels), store)
		await _frames()
		var loaded := session.get_run()
		var before := loaded.time_left
		loaded.tick(1.0)
		var works := is_equal_approx(loaded.time_limit, limit) and before <= limit and loaded.time_left < before
		if is_damaged:
			_check_known("M11", works, "%s: un tiempo guardado imposible deja el reloj quieto en «%s»" % [difficulty, session.get_clock().get_text()])
		else:
			_check(works and is_equal_approx(before, limit - 10.0), "%s: el tiempo guardado se retoma y corre" % difficulty)
		await _close(session)
	store.clear()


func _check_failed_leave() -> void:
	var store := ProgressStore.for_difficulty(Difficulty.JUNIOR, PATH_FORMAT)
	var progress := ExpeditionProgress.new()
	_check(store.save(progress), "hay un avance guardado")
	var session := _open_session(progress, store)
	await _frames()
	session.get_run().tick(10.0)
	session.get_run().mistakes = 2
	var left := [false]
	session.exit_requested.connect(func() -> void: left[0] = true)
	_block(store.path, true)
	session.leave()
	await _frames()
	var is_warned := session.save_dialog != null and session.save_dialog.is_open()
	var kept := progress.scores.get_run(_key)
	_check(is_warned or (left[0] and kept != null and kept.mistakes == 2), "salir sin poder guardar conserva el intento en la partida")
	_check_known("M08", is_warned, "salir sin poder guardar no avisa")
	_block(store.path, false)
	await _close(session)
	store.clear()


func _check_failed_expiry() -> void:
	var store := ProgressStore.for_difficulty(Difficulty.JUNIOR, PATH_FORMAT)
	var progress := ExpeditionProgress.new()
	_check(progress.record_exercise(_level, 0, 0) and store.save(progress), "hay un reto resuelto y guardado")
	var session := _open_session(progress, store)
	await _frames()
	_block(store.path, true)
	session._expire()
	await _frames()
	_check(progress.get_completed_exercises(_level, 0) == 0, "agotar la arena reinicia el desafío en la partida")
	_check_known("M08", session.save_dialog != null and session.save_dialog.is_open(), "agotar la arena sin poder guardar no avisa")
	_block(store.path, false)
	await _close(session)
	store.clear()


func _check_failed_setup() -> void:
	var settings := GameSettings.new("user://damaged_save_test_settings.json")
	settings.clear()
	var game := GAME_SCENE.instantiate() as GameFlow
	game.settings_path = settings.path
	game.progress_path_format = PATH_FORMAT
	add_child(game)
	await _frames()
	_check(game.get_screen_kind() == GameFlow.Screen.SETUP, "la primera vez sale la configuración inicial")
	_block(settings.path, true)
	(game.get_screen() as OptionsScreen).primary_pressed.emit()
	await _frames()
	_check_known("M09", game.get_dialog().is_open(), "«¡Listo!» sin poder guardar los ajustes no avisa")
	_block(settings.path, false)
	settings.clear()
	await _close(game)


## Una carpeta en el lugar de la copia temporal impide escribir el archivo (`SafeFile`).
func _block(path: String, is_blocked: bool) -> void:
	var temp_path := path + ".tmp"
	var error := DirAccess.make_dir_absolute(temp_path) if is_blocked else DirAccess.remove_absolute(temp_path)
	_check(error == OK, "la escritura queda %s" % ("bloqueada" if is_blocked else "libre"))


func _open_session(progress: ExpeditionProgress, store: ProgressStore) -> PointSession:
	var session := SESSION_SCENE.instantiate() as PointSession
	add_child(session)
	session.timer_enabled = true
	session.start(_level, 0, progress, store)
	return session


func _close(node: Node) -> void:
	node.queue_free()
	await _frames()
