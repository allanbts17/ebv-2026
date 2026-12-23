extends GameFlowTestBase
## «Modo debug» en «Opciones» (`GameSettings.DEBUG_OPTION`): abre cualquier punto, permite saltar
## ejercicios y no toca el avance normal. Usa la expedición real.

const REAL_EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")


func _setup() -> void:
	await super()
	_game.expedition = REAL_EXPEDITION


func _clear_files() -> void:
	super()
	for difficulty in Difficulty.ALL:
		_debug_store(difficulty).clear()


func _debug_store(difficulty: StringName) -> ProgressStore:
	return ProgressStore.for_difficulty(difficulty, _progress_format().replace("user://", "user://debug_"))


func _run() -> void:
	if not GameSettings.DEBUG_OPTION:
		_game.show_options()
		_check((_game.get_screen() as OptionsScreen).get_debug_switch() == null, "sin el flag no se ofrece el modo debug")
		_run_finished = true
		return
	await _toggle_debug(true)
	_game.show_map()
	await _frames()
	await _click(_map().get_marker(4))
	var view := _game.get_screen() as LevelView
	_check(view != null and view.get_level().number == 5, "el nivel 5 se abre sin completar los anteriores")
	await _click(view.get_marker(4))
	_check(_session() != null and _session().get_point_index() == 4, "su último punto se abre directamente")
	await _screenshot("debug_saltar")
	await _click(_skip_button())
	_check(_session().get_exercise_index() == 1, "«Saltar» pasa al siguiente ejercicio")
	_check(_store().load_progress().is_empty(), "el avance normal no cambia")
	_game.call("_load_progress")
	_check(_game.get_progress().get_completed_exercises(REAL_EXPEDITION.get_level(4), 4) == 1,
			"al recargar se conserva el avance fuera de orden del modo debug")

	for difficulty in Difficulty.ALL:
		_game.call("_on_difficulty_selected", difficulty)
		_debug_store(difficulty).clear()
		_game.call("_load_progress")
		var seen := {}
		for level_index in 5:
			_game.show_level(level_index)
			for point_index in 5:
				_game.open_point(point_index)
				await _frames(1)
				for exercise_index in _session().get_exercise_count():
					seen[_session_exercise().resource_path] = true
					_skip_button().pressed.emit()
					await _frames(1)
		_check(seen.size() == 75, "%s: se recorren los 75 ejercicios (%d)" % [difficulty, seen.size()])

	await _toggle_debug(false)
	_game.show_map()
	await _frames()
	await _click(_map().get_marker(4))
	_check(_dialog().is_open(), "al apagarlo, el nivel 5 vuelve a estar bloqueado")
	_game.show_level(0)
	_game.open_point(0)
	await _frames()
	_check(_skip_button() == null, "al apagarlo no aparece «Saltar»")
	_clear_files()
	_run_finished = true


func _toggle_debug(expected: bool) -> void:
	_game.show_options()
	await _frames()
	var options := _game.get_screen() as OptionsScreen
	await _click(options.get_debug_switch())
	_check(options.get_debug_switch().is_on == expected and GameSettings.load_from(_settings_path()).debug_enabled == expected,
			"el interruptor cambia y se guarda: %s" % expected)
	await _screenshot("debug_opciones")


func _skip_button() -> Button:
	return _session().get_node_or_null("SkipButton") as Button
