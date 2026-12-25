extends GameFlowTestBase
## Las dos dificultades con clics de ratón: datos y reglas, el selector de «Opciones», los
## retos de cada una en el mismo mapa, el avance separado y que la elección se conserve.
## Ejecutar: godot --path . res://tests/game/difficulty_test.tscn

const JUNIOR := Difficulty.JUNIOR
const SENIOR := Difficulty.SENIOR


func _run() -> void:
	_check_level_data()
	_check_settings()
	_check_store()
	await _walk_selector()
	await _walk_separate_progress()
	await _walk_reopen()
	PromptNarrator.stop()
	var restore := GameSettings.new(_settings_path())
	restore.voice_enabled = true
	restore.apply()
	_clear_files()
	_run_finished = true


func _check_level_data() -> void:
	var level := _level(0)
	_check(level.get_points_for(JUNIOR) == level.points and level.get_points_for(SENIOR) == level.senior_points
		and not level.senior_points.is_empty(), "el nivel 1 tiene retos propios para cada dificultad")
	_check(level.get_point_for(0, SENIOR) == level.senior_points[0], "una zona desafío se pide por dificultad")
	_check(_level(1).senior_points.is_empty() and _level(1).get_points_for(SENIOR) == _level(1).points,
		"un nivel sin zonas desafío del modo Normal usa las de Fácil")
	var copy := level.duplicate() as LevelData
	copy.senior_points = level.senior_points.slice(0, 4)
	_check(not copy.is_valid(), "las dos dificultades comparten las mismas zonas desafío del mapa")
	copy.senior_points = level.senior_points.duplicate()
	copy.senior_points[4] = PointData.new()
	_check(not copy.is_valid(), "una zona desafío del modo Normal sin retos no es válida")

	var progress := ExpeditionProgress.new()
	progress.difficulty = SENIOR
	progress.record_exercise(level, 0, 0)
	progress.record_exercise(level, 0, 1)
	_check(progress.is_point_completed(level, 0), "en Normal la zona desafío 1 se completa con sus dos retos")
	var junior := ExpeditionProgress.new()
	junior.record_exercise(level, 0, 0)
	junior.record_exercise(level, 0, 1)
	_check(not junior.is_point_completed(level, 0), "en Fácil la zona desafío 1 necesita sus tres retos")


func _check_settings() -> void:
	var path := _settings_path()
	_check(GameSettings.load_from(path).difficulty == JUNIOR, "la dificultad inicial es Fácil")
	var settings := GameSettings.new(path)
	settings.difficulty = SENIOR
	settings.save()
	_check(GameSettings.load_from(path).difficulty == SENIOR and GameSettings.load_from(path).sound_enabled, "la dificultad se guarda con los ajustes")
	for content: String in ['{ "sound_enabled": false }', '{ "sound_enabled": false, "difficulty": "experto" }', '{ "sound_enabled": false, "difficulty": 3 }']:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(content)
		file.close()
		var loaded := GameSettings.load_from(path)
		_check(loaded.difficulty == JUNIOR and not loaded.sound_enabled, "sin una dificultad conocida usa Fácil: %s" % content)
	settings.clear()


func _check_store() -> void:
	_check(ProgressStore.for_difficulty(JUNIOR).path == "user://progreso_junior.json"
		and ProgressStore.for_difficulty(SENIOR).path == "user://progreso_senior.json", "cada dificultad tiene su archivo")
	_check(_store(SENIOR).load_progress().difficulty == SENIOR and _store(JUNIOR).load_progress().difficulty == JUNIOR,
		"el avance cargado sabe su dificultad")


func _walk_selector() -> void:
	_check(_find(&"DifficultySelector") == null, "la portada no muestra la dificultad")
	await _open_options()
	_check(_selector().get_selected() == JUNIOR and _selector().get_button(JUNIOR).look == FooterAction.Look.GREEN
		and _selector().get_button(SENIOR).look == FooterAction.Look.NEUTRAL, "las opciones empiezan en Fácil")
	_check(_selector().get_button(JUNIOR).get_detail() == "5 a 9 años" and _selector().get_button(SENIOR).get_detail() == "10 a 14 años",
		"cada opción dice su rango de edad")
	_check_selector_layout("opciones en vertical")
	await _screenshot("dificultad_01_facil")
	await _wait_shield()
	_double_click(_selector().get_button(SENIOR))
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.OPTIONS and _selector().get_selected() == SENIOR
		and _selector().get_button(SENIOR).look == FooterAction.Look.GREEN and _game.get_progress().difficulty == SENIOR,
		"tocar Normal la elige y carga su avance")
	_check(GameSettings.load_from(_settings_path()).difficulty == SENIOR, "la elección se guarda al tocarla")
	await _screenshot("dificultad_02_dificil")
	await _resize_window(WIDE_SIZE)
	_check_selector_layout("opciones en ancho")
	await _resize_window(PORTRAIT_SIZE)
	await _close_options()


func _walk_separate_progress() -> void:
	await _click(_find(&"PlayButton") as Control)
	_check(_map().get_header().get_caption() == "NORMAL · 10 A 14 AÑOS", "el mapa dice la dificultad")
	_check_map_layout("mapa en Normal")
	await _screenshot("dificultad_03_mapa")
	await _click(_map().get_marker(0))
	_check_level_layout(_level_view(), "nivel 1 en Normal")
	PromptNarrator.reset_last_request()
	await _click(_level_view().get_marker(0))
	_check(PromptNarrator.last_requested_text == "", "en Normal no lee la consigna automáticamente")
	_check(_session_exercise() == _level(0).senior_points[0].exercises[0] and _session().get_exercise_count() == 2,
		"la zona desafío 1 juega los retos del modo Normal")
	_check(not _round().with_clues and not _round().shows_hint, "en Normal no hay apoyos ni pista escrita")
	var reto_exercise := _session_exercise() as ChoiceExerciseData
	await _click(_choice_cards()[0 if reto_exercise.correct_index != 0 else 1])
	var feedback := _find(&"Feedback") as TriviaFeedback
	_check(feedback.state == TriviaFeedback.State.WRONG and not feedback.get_message().is_empty()
		and (reto_exercise.hint.is_empty() or not feedback.get_message().contains(reto_exercise.hint)), "en Normal un error anima sin dar la pista")
	await _solve_and_continue()
	await _solve_and_continue()
	_check(_point_done() != null and _find(&"ScoreRows").get_child_count() == 2,
		"la recompensa cuenta los retos del modo Normal")
	_check(_saved(SENIOR).is_point_completed(_level(0), 0) and _saved(JUNIOR).is_empty(), "solo cambia el avance de Normal")

	await _click(_point_done().get_secondary_button())
	await _click(_header_back())
	await _click(_header_back())
	await _open_options()
	await _click(_selector().get_button(JUNIOR))
	await _close_options()
	await _click(_find(&"PlayButton") as Control)
	_check(_map().get_header().get_caption() == "FÁCIL · 5 A 9 AÑOS", "el mapa vuelve a Fácil")
	await _click(_map().get_marker(0))
	_check(_level_view().get_header().get_progress_text() == "0 de 5 zonas desafío", "Fácil conserva su avance vacío")
	PromptNarrator.reset_last_request()
	await _click(_level_view().get_marker(0))
	_check(_session_exercise() == _level(0).points[0].exercises[0] and _session().get_exercise_count() == 3,
		"la misma zona desafío juega los retos de Fácil")
	_check(_round().with_clues and _round().shows_hint, "en Fácil hay apoyos y pista escrita")
	var easy_exercise := _session_exercise() as ChoiceExerciseData
	await _click(_choice_cards()[0 if easy_exercise.correct_index != 0 else 1])
	_check(not easy_exercise.hint.is_empty() and (_find(&"Feedback") as TriviaFeedback).get_message().contains(easy_exercise.hint),
		"en Fácil un error muestra la pista")
	var first_prompt := _session_exercise().prompt
	_check(PromptNarrator.last_requested_text == first_prompt, "en Fácil lee la consigna al abrir la zona desafío 1")
	await _solve_and_continue()
	var second_prompt := _session_exercise().prompt
	_check(second_prompt != first_prompt and PromptNarrator.last_requested_text == second_prompt,
		"en Fácil lee la consigna del reto 2 al avanzar")
	_check(_saved(JUNIOR).get_completed_exercises(_level(0), 0) == 1 and _saved(SENIOR).is_point_completed(_level(0), 0),
		"avanzar en Fácil no toca Normal")


func _walk_reopen() -> void:
	await _reopen_game()
	await _open_options()
	_check(_selector().get_selected() == JUNIOR, "al volver a abrir recuerda la última dificultad")
	await _click(_selector().get_button(SENIOR))
	await _reopen_game()
	await _open_options()
	_check(_selector().get_selected() == SENIOR, "también recuerda Normal")
	await _close_options()
	await _click(_find(&"PlayButton") as Control)
	await _click(_map().get_marker(0))
	_check(_level_view().get_header().get_progress_text() == "1 de 5 zonas desafío", "Normal conserva su zona desafío completada")
	await _check_auto_narration()


func _check_auto_narration() -> void:
	# En Fácil con lectura desactivada no lee nada.
	await _click(_header_back())
	await _click(_header_back())
	await _open_options()
	await _click(_selector().get_button(JUNIOR))
	await _close_options()
	var settings := GameSettings.load_from(_settings_path())
	settings.voice_enabled = false
	settings.save()
	settings.apply()
	await _click(_find(&"PlayButton") as Control)
	await _click(_map().get_marker(0))
	PromptNarrator.reset_last_request()
	await _click(_level_view().get_marker(0))
	_check(PromptNarrator.last_requested_text == "", "en Fácil sin lectura activada no lee la consigna")
	await _leave_point()


func _open_options() -> void:
	await _click(_find(&"OptionsButton") as Control)


func _close_options() -> void:
	await _click((_game.get_screen() as OptionsScreen).get_primary_button())


func _selector() -> DifficultySelector:
	return _find(&"DifficultySelector") as DifficultySelector


func _check_selector_layout(context: String) -> void:
	var buttons: Array = [_selector().get_button(JUNIOR), _selector().get_button(SENIOR), _find(&"PrimaryButton")]
	for button: Control in buttons:
		_check_inside_screen(button, "%s: botón" % context)
	_check(_none_overlap(buttons), "%s: los botones no se tocan" % context)
	_check(_selector().get_button(JUNIOR).size.y >= MIN_TOUCH and is_equal_approx(_selector().get_button(JUNIOR).size.x, _selector().get_button(SENIOR).size.x),
		"%s: las dos opciones son iguales y cómodas de tocar" % context)
	_check_reward_layout(_game.get_screen() as RewardScreen, context)
