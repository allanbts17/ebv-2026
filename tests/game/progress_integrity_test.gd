extends GameFlowTestBase
## Reproducciones H03/H04: JSON semánticamente dañado, guardado transaccional y reintento
## por las entradas normales del juego. Sin archivos compartidos con el jugador.

const REAL_EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
const CORRUPT_PATH := "user://qa_integrity_corrupt_%s.json"


func _run() -> void:
	_check_corrupt_progress()
	_check_store_failures()
	await _walk_write_failure()
	await _walk_exit_failure()
	await _walk_seal_failure()
	await _walk_letter_failure()
	_clear_files()
	_run_finished = true


func _check_corrupt_progress() -> void:
	for difficulty in Difficulty.ALL:
		var level := REAL_EXPEDITION.get_level(0)
		var store := ProgressStore.for_difficulty(difficulty, CORRUPT_PATH)
		var p0 := ExpeditionProgress.point_key(level, 0)
		var p1 := ExpeditionProgress.point_key(level, 1)
		var p2 := ExpeditionProgress.point_key(level, 2)
		var later := ExpeditionProgress.point_key(REAL_EXPEDITION.get_level(1), 0)
		var good := {"done": 0, "completed": true}
		var file := FileAccess.open(store.path, FileAccess.WRITE)
		file.store_string(JSON.stringify({
			"version": 4,
			"points": {p0: good, p1: {"done": 999, "completed": false}, p2: good,
				later: good, "unknown/0": good},
			"delivered_seals": [String(level.id), "unknown"],
			"letter_opened": true,
		}))
		file.close()
		var loaded := store.load_progress(REAL_EXPEDITION.levels)
		_check(loaded.difficulty == difficulty, "%s: conserva la dificultad" % difficulty)
		_check(loaded.is_point_completed(level, 0), "%s: conserva la zona desafío anterior válida" % difficulty)
		_check(loaded.get_start_exercise(level, 1) == 0 and loaded.get_completed_exercises(level, 1) == 0,
			"%s: done=999 no bloquea la reanudación" % difficulty)
		_check(loaded.to_dict().size() == 1 and not loaded.is_point_unlocked(level, 2)
			and not loaded.is_level_unlocked(REAL_EXPEDITION, 1), "%s: descarta zonas desafío inválidas o fuera de secuencia" % difficulty)
		_check(loaded.get_delivered_seals().is_empty() and not loaded.is_letter_opened(),
			"%s: descarta sellos y carta no ganados" % difficulty)
		_check(loaded.record_exercise(level, 1, 0), "%s: se puede continuar tras reparar" % difficulty)
		_check(store.save(loaded) and store.load_progress(REAL_EXPEDITION.levels).get_start_exercise(level, 1) == 1,
			"%s: el avance reparado se guarda y reabre" % difficulty)
		store.clear()
	var level := _level(0)
	for invalid in [-1, 1.5, 1.0e30, "1", null]:
		var progress := ExpeditionProgress.from_dict({ExpeditionProgress.point_key(level, 0): {
			"done": invalid, "completed": false}})
		_check(progress.is_empty(), "rechaza valor inválido de done: %s" % str(invalid))
	var inconsistent := ExpeditionProgress.from_dict({ExpeditionProgress.point_key(level, 0): {
		"done": 1, "completed": true}})
	_check(inconsistent.is_empty(), "rechaza estado completado contradictorio")
	var direct := ExpeditionProgress.from_dict({ExpeditionProgress.point_key(level, 0): {
		"done": 999, "completed": false}})
	_check(direct.get_start_exercise(level, 0) == 0 and direct.record_exercise(level, 0, 0),
		"la reproducción directa de H03 permite volver a empezar")


## Reproducción original de H04 y fallo al reemplazar un destino no escribible.
func _check_store_failures() -> void:
	var progress := ExpeditionProgress.new()
	var candidate := progress.snapshot()
	candidate.record_exercise(_level(0), 0, 0)
	var missing := ProgressStore.new("user://qa_integrity_missing/progreso.json")
	_check(not missing.commit(progress, candidate) and progress.is_empty(),
		"directorio inexistente: no confirma un avance sin guardar")
	var blocked := ProgressStore.new("user://qa_integrity_destination")
	_check(DirAccess.make_dir_absolute(blocked.path) == OK, "destino de reemplazo bloqueado")
	_check(not blocked.commit(progress, candidate) and progress.is_empty(),
		"fallo al renombrar: no confirma el avance")
	_check(not FileAccess.file_exists(blocked.path + ".tmp") and DirAccess.dir_exists_absolute(blocked.path),
		"fallo al renombrar: limpia solo el temporal y no borra el destino")
	DirAccess.remove_absolute(blocked.path)


## Bloquea la escritura del temporal sin destruir el archivo anterior.
func _block_save() -> void:
	_check(DirAccess.make_dir_absolute(_store().path + ".tmp") == OK, "simula escritura fallida")


func _unblock_save() -> void:
	_check(DirAccess.remove_absolute(_store().path + ".tmp") == OK, "restaura permisos de escritura simulados")


func _walk_write_failure() -> void:
	_game.show_level(0)
	_game.open_point(0)
	await _solve_and_continue()
	_check(_saved().get_completed_exercises(_level(0), 0) == 1, "primer reto persistido")
	var saved_text := FileAccess.get_file_as_string(_store().path)
	_block_save()
	await _solve_and_continue()
	_check(_dialog().is_open() and _dialog().get_title() == "No se pudo guardar", "H04: aviso explícito de guardado")
	_game._point_pause._show_pause()
	_check(_dialog().get_title() == "No se pudo guardar", "la pausa no sustituye el aviso de guardado")
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT and _session().get_exercise_index() == 1
		and _round().is_solved(), "H04: mantiene el reto resuelto, sin avanzar")
	_check(_game.get_progress().get_completed_exercises(_level(0), 0) == 1
		and FileAccess.get_file_as_string(_store().path) == saved_text,
		"H04: no cambia el progreso en memoria ni el archivo válido")
	await _choose(0)
	_check(_dialog().is_open() and _session().get_exercise_index() == 1, "reintentar sin reparar conserva el aviso")
	_unblock_save()
	await _choose(0)
	await _frames()
	_check(not _dialog().is_open() and _session().get_exercise_index() == 2
		and _saved().get_completed_exercises(_level(0), 0) == 2, "reintento exitoso: avanza exactamente una vez")
	_check(not FileAccess.file_exists(_store().path + ".tmp"), "no deja temporal después de guardar")


func _walk_exit_failure() -> void:
	await _solve()
	_block_save()
	await _leave_point()
	_check(_dialog().is_open() and _game.get_screen_kind() == GameFlow.Screen.POINT
		and not _saved().is_point_completed(_level(0), 0), "salir con acierto sin guardar no completa la zona desafío")
	await _choose(1)
	_check(not _dialog().is_open() and _round().is_solved(), "puede seguir en la misma ronda")
	_unblock_save()
	await _leave_point()
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT_DONE and _saved().is_point_completed(_level(0), 0),
		"salida confirmada tras reparar completa y guarda la zona desafío")
	await _reopen_game()
	_check(_game.get_progress().is_point_completed(_level(0), 0), "al reabrir se conserva la zona desafío reparada")


func _walk_seal_failure() -> void:
	_complete_points(_game.get_progress(), _level(0), _level(0).get_point_count())
	_save()
	_game.show_level(0)
	_block_save()
	_game.show_level_complete()
	_check(_dialog().is_open() and _game.get_screen_kind() == GameFlow.Screen.LEVEL
		and _game.get_progress().is_seal_pending(_level(0)) and _saved().is_seal_pending(_level(0)),
		"fallo al guardar sello: no se marca entregado")
	_unblock_save()
	await _choose(0)
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL_DONE and not _saved().is_seal_pending(_level(0)),
		"reintentar entrega y guarda el sello")


func _walk_letter_failure() -> void:
	for level in _expedition().levels:
		_complete_points(_game.get_progress(), level, level.get_point_count())
	_save()
	_game.show_sealed_letter()
	_block_save()
	var screen := _game.get_screen() as SealedLetterScreen
	for seal in _expedition().get_level_count():
		await _click(screen.get_token(seal))
		await _click(screen.get_phrase(seal))
	_check(_dialog().is_open() and not _game.get_progress().is_letter_opened()
		and not _saved().is_letter_opened(), "carta: error no marca apertura")
	await _wait(SealedLetterScreen.OPEN_DELAY_SECONDS + 0.1)
	_check(_game.get_screen_kind() == GameFlow.Screen.SEALED_LETTER, "no revela la carta sin guardar")
	_unblock_save()
	await _choose(0)
	_check(_game.get_screen_kind() == GameFlow.Screen.LETTER_MESSAGE and _saved().is_letter_opened(),
		"reintento de carta persiste antes de revelar mensaje")
