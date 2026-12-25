extends GameFlowTestBase
## «Modo debug» en «Opciones» (`GameSettings.DEBUG_OPTION`): abre cualquier zona desafío, permite saltar
## retos y no toca el avance normal. Usa la expedición real.

const REAL_EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")


func _setup() -> void:
	await super()
	_game.expedition = _without_dialogues(REAL_EXPEDITION)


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
	_game.show_options()
	_check(not (_game.get_screen() as OptionsScreen).get_secondary_button().visible, "sin el modo debug no se ofrecen los laboratorios")
	await _toggle_debug(true)
	await _walk_labs()
	_game.show_map()
	await _frames()
	await _click(_map().get_marker(4))
	var view := _game.get_screen() as LevelView
	_check(view != null and view.get_level().number == 5, "el nivel 5 se abre sin completar los anteriores")
	await _click(view.get_marker(4))
	_check(_session() != null and _session().get_point_index() == 4, "su última zona desafío se abre directamente")
	await _screenshot("debug_saltar")
	await _click(_skip_button())
	_check(_session().get_exercise_index() == 1, "«Saltar» pasa al siguiente reto")
	_check(_store().load_progress().is_empty(), "el avance normal no cambia")
	_game.call("_load_progress")
	_check(_game.get_progress().get_completed_exercises(REAL_EXPEDITION.get_level(4), 4) == 1,
			"al recargar se conserva el avance fuera de orden del modo debug")

	await _walk_arcade_pause()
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
		_check(seen.size() == 75, "%s: se recorren los 75 retos (%d)" % [difficulty, seen.size()])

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


## La pausa detiene la canasta, también con los ajustes de audio y la confirmación de salida abiertos.
func _walk_arcade_pause() -> void:
	_game.show_level(0)
	_game.open_point(3)
	await _wait_shield()
	var view := _round()._view as CatchExerciseView
	_check(view != null, "la zona desafío 4 del nivel 1 empieza con la canasta")
	await _click(view._field)
	await _wait(0.6)
	_check(view.is_running() and view.get_items().size() > 0, "la canasta está en marcha")
	await _click(_header_back())
	var item := view.get_items()[0]
	var stopped_at := item.position.y
	await _wait(0.5)
	_check(is_equal_approx(item.position.y, stopped_at), "la pausa detiene los objetos")
	await _choose(1)
	await _wait(0.4)
	await _click(_game.get_audio_settings().get_primary_button())
	await _choose(2)
	await _wait(0.4)
	_check(is_equal_approx(item.position.y, stopped_at), "siguen detenidos en los ajustes y al confirmar la salida")
	await _choose(0)
	await _wait(0.5)
	_check(item.position.y > stopped_at, "al seguir jugando continúan desde donde estaban")
	await _leave_point()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "desde la pausa se puede salir al nivel")


## «Laboratorios» abre cada uno dentro del juego y permite volver.
func _walk_labs() -> void:
	var options := _game.get_screen() as OptionsScreen
	_check(options.get_secondary_button().visible, "con el modo debug se ofrecen los laboratorios")
	_check_reward_layout(options, "opciones con laboratorios")
	await _click(options.get_secondary_button())
	var labs := _game.get_screen() as LabsScreen
	_check(labs != null and labs.get_lab_buttons().size() == 2, "la pantalla ofrece los dos laboratorios")
	_check_reward_layout(labs, "laboratorios")
	await _screenshot("debug_laboratorios")
	await _click(labs.get_lab_buttons()[0])
	var trivia_lab := _game.get_screen() as TriviaLab
	_check(trivia_lab != null, "abre el de retos")
	await _screenshot("debug_laboratorio_trivias")
	trivia_lab.open_sample(trivia_lab.samples[0])
	await _frames()
	await _click(trivia_lab.find_child("RoundHost", true, false).find_child("LeftButton", true, false) as Control)
	await _wait(InfoDialog.CLOSE_GUARD_MSEC / 1000.0)
	await _click(trivia_lab.get_dialog().get_choice_buttons()[2])
	await _wait(TapShield.DEFAULT_SECONDS)
	_check(_game.get_screen() == trivia_lab and trivia_lab.get_session() == null, "volver de un ejemplo deja en su catálogo")
	await _click(trivia_lab.find_child("CatalogHeader", true, false).find_child("LeftButton", true, false) as Control)
	_check(_game.get_screen() is LabsScreen, "desde el catálogo se vuelve a los laboratorios")
	await _click((_game.get_screen() as LabsScreen).get_lab_buttons()[1])
	var dialogue_lab := _game.get_screen() as DialogueLab
	_check(dialogue_lab != null, "abre el de diálogos")
	await _screenshot("debug_laboratorio_dialogos")
	dialogue_lab.open_scene(DialogueLab.CATALOG.sequences[0])
	_check(dialogue_lab.get_overlay().is_open() and _game.get_progress().get_seen_dialogues().is_empty(), "reproduce una escena sin marcarla como vista")
	dialogue_lab.get_overlay().stop()
	await _click(dialogue_lab.get_exit_button())
	await _click((_game.get_screen() as LabsScreen).get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.OPTIONS, "«Listo» vuelve a las opciones")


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
