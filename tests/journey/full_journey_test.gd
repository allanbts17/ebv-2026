class_name FullJourneyTest
extends GameFlowTestBase
## Juega la expedición real de principio a fin en un modo, como un niño: configuración inicial,
## portada, opciones, mapa, las cinco zonas con sus 75 retos, los sellos, la Carta Sellada, el resumen
## y «Borrar avance». Todo el avance sale de jugar; nada se marca como completado desde la prueba.
## La primera vez que sale un formato se equivoca dos veces, hace una pausa, pide ayuda y reinicia. Al final falla si
## quedó algún botón sin tocar (`ButtonCoverage`).
##
## Solo hay dos atajos: adelanta el reloj para que se acabe la arena, y vuelve a abrir las dos
## pantallas de una sola vez («¡Zona completada!» y «¡Los cinco sellos!») para probar sus otras salidas.
## Ejecutar: python tools/run_qa.py --suite recorrido_facil_test --suite recorrido_normal_test

const REAL_EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
const Kind := GameFlow.Screen
const EXERCISE_COUNT := 75

@export var difficulty: StringName = Difficulty.JUNIOR

var _coverage := ButtonCoverage.new()
var _player := ExercisePlayer.new(self)
var _rules := ScoringRules.load_default()
## Formatos en los que ya se probaron el error y la ayuda.
var _practiced: Dictionary[String, bool] = {}
## Veces que se resolvió cada reto, por su archivo.
var _solved: Dictionary[String, int] = {}
## Puntos mínimos y máximos que puede dar cada reto del desafío en curso.
var _score_ranges: Dictionary[int, Vector2i] = {}
## Lo que dijo el panel tras cada error del reto actual.
var _error_messages: Array[String] = []


func _test_id() -> String:
	return "recorrido_%s" % difficulty


func _get_expedition_data() -> ExpeditionData:
	return REAL_EXPEDITION


func _setup() -> void:
	_skips_setup = false
	_player.plays_live = true
	await super()


func _run() -> void:
	await _walk_setup()
	await _walk_title()
	await _walk_first_map()
	for level_index in _expedition().get_level_count():
		await _walk_level(level_index)
	await _walk_letter()
	await _walk_message_and_summary()
	_check_everything_played()
	await _walk_after_finishing()
	await _walk_one_time_exits()
	await _walk_reset()
	_check_coverage()
	GameSettings.new(_settings_path()).apply()
	_clear_files()
	_run_finished = true


# --- Antes de jugar --------------------------------------------------------------

func _walk_setup() -> void:
	_step("Configuración inicial")
	_check_kind(Kind.SETUP, "la primera vez se prepara la aventura")
	var setup := _game.get_screen() as OptionsScreen
	_check_reward_layout(setup, "configuración inicial")
	await _try_settings(setup)
	await _click(setup.get_primary_button())
	_check_kind(Kind.TITLE, "«¡Listo!» lleva a la portada")
	_check(_game.get_progress().difficulty == difficulty and _game.get_settings().timer_enabled, "se juega en el modo elegido y con tiempo")


## Toca cada ajuste dos veces, para dejarlo como estaba, y elige el modo de la prueba.
func _try_settings(screen: OptionsScreen) -> void:
	for option: StringName in [_other_difficulty(), difficulty]:
		await _click(screen.get_difficulty_selector().get_button(option))
		_check(_game.get_settings().difficulty == option, "se elige el modo %s" % Difficulty.get_display_name(option))
	await _toggle_twice([screen.get_sound_switch(), screen.get_music_switch(), screen.get_voice_switch(),
		screen.get_untimed_switch(), screen.get_reduce_motion_switch()])


func _toggle_twice(switches: Array[SettingSwitch]) -> void:
	for setting in switches:
		var before := setting.is_on
		await _click(setting)
		var changed := setting.is_on != before
		await _click(setting)
		_check(changed and setting.is_on == before, "«%s» cambia y vuelve" % setting._setting_name)


func _walk_title() -> void:
	_step("Portada, «Cómo jugar» y «Opciones»")
	await _use_audio_modal(_find(&"SoundButton") as Control)
	await _click(_find(&"HelpButton") as Control)
	_check_kind(Kind.HELP, "«Cómo jugar» se abre")
	_check_reward_layout(_reward(), "cómo jugar")
	await _use_audio_modal(_header_right())
	await _click(_header_back())
	_check_kind(Kind.TITLE, "y vuelve a la portada")
	await _visit_dialogues(false)
	for button_name: StringName in [&"MateoButton", &"SofiaButton"]:
		await _click(_find(button_name) as Control)
		await _wait(TitleLogo.GREETING_SECONDS + 0.1)
		_check_kind(Kind.DIALOGUES, "%s abre «Diálogos»" % button_name)
		await _click(_header_back())
	await _click(_find(&"OptionsButton") as Control)
	_check_kind(Kind.OPTIONS, "«Opciones» se abre")
	_check_reward_layout(_reward(), "opciones")
	await _try_settings(_game.get_screen() as OptionsScreen)
	await _click(_header_back())
	await _click(_find(&"OptionsButton") as Control)
	await _click(_reward().get_primary_button())
	await _click(_find(&"HelpButton") as Control)
	await _click(_reward().get_primary_button())
	_check_kind(Kind.MAP, "«¡A explorar!» de «Cómo jugar» abre el mapa")


## «Diálogos»: todas las escenas con candado al empezar, y todas disponibles al terminar.
func _visit_dialogues(is_unlocked: bool) -> void:
	await _click(_find(&"DialoguesButton") as Control)
	_check_kind(Kind.DIALOGUES, "«Diálogos» se abre")
	_check_reward_layout(_reward(), "diálogos")
	if not is_unlocked:
		await _use_audio_modal(_header_right())
	var screen := _game.get_screen() as DialoguesScreen
	for sequence in _expedition().dialogues.sequences:
		await _click(screen.get_dialogue_button(sequence.id))
		if is_unlocked:
			await _watch_dialogue(sequence.id, false)
		else:
			_check(_dialog().get_title() == "Diálogo por descubrir", "«%s» está por descubrir" % sequence.id)
			await _close_dialog()
	await _click(_header_back() if is_unlocked else screen.get_primary_button())
	_check_kind(Kind.TITLE, "y vuelve a la portada")


func _walk_first_map() -> void:
	_step("Mapa sin avance")
	await _watch_dialogue(&"intro_juego", true)
	_check_map_layout("mapa")
	await _use_audio_modal(_header_right())
	for level_index in range(1, 5):
		await _click(_map().get_marker(level_index))
		_check(_dialog().is_open() and _dialog().get_text().contains("zona %d" % level_index), "la zona %d está bloqueada" % (level_index + 1))
		await _close_dialog()
	await _click(_map().get_letter_button())
	_check(_dialog().get_text().ends_with("Te faltan 5."), "la carta pide los cinco sellos")
	await _close_dialog()

	await _click(_map().get_notebook_button())
	_check_reward_layout(_notebook(), "cuaderno vacío")
	await _use_audio_modal(_header_right())
	for row in _notebook().get_rows():
		await _click(row)
		_check(_dialog().get_title() == "Sello bloqueado", "falta el sello de %s" % row.get_seal_name())
		await _close_dialog()
	await _click(_notebook().get_secondary_button())
	await _click(_map().get_score_button())
	_check_kind(Kind.SCORE, "«Mis puntos» se abre")
	_check_reward_layout(_reward(), "mis puntos")
	await _use_audio_modal(_header_right())
	await _click(_reward().get_secondary_button())
	_check_kind(Kind.NOTEBOOK, "«Mis puntos» lleva al cuaderno")
	await _click(_header_back())
	await _click(_map().get_score_button())
	await _click(_header_back())
	await _click(_map().get_score_button())
	await _click(_reward().get_primary_button())
	await _click(_header_back())
	_check_kind(Kind.TITLE, "el mapa vuelve a la portada")
	await _click(_find(&"PlayButton") as Control)
	_check_kind(Kind.MAP, "y se entra otra vez")
	_check(not _game.get_dialogue().is_open(), "la presentación no se repite")


# --- Las zonas ---------------------------------------------------------------------

func _walk_level(level_index: int) -> void:
	var level := _level(level_index)
	_step("Zona %d · %s" % [level_index + 1, level.title])
	if _game.get_screen_kind() == Kind.MAP:
		await _click(_map().get_marker(level_index))
	_check(_game.get_screen_kind() == Kind.LEVEL and _level_view().get_level() == level, "la zona se abre")
	await _watch_dialogue(DialogueCatalog.level_start_id(level), level_index != 1)
	_check_level_layout(_level_view(), "zona %d" % (level_index + 1))
	if level_index == 0:
		await _use_audio_modal(_header_right())
	await _click(_level_view().get_seal_button())
	_check(_dialog().get_title() == "Sello de la zona", "el sello espera los cinco desafíos")
	await _close_dialog()

	for point_index in level.get_point_count():
		_check(_level_view().get_marker(point_index).get_state() == ExpeditionProgress.PointState.AVAILABLE,
			"el desafío %d está disponible" % (point_index + 1))
		await _open_point(point_index)
		await _play_point(level_index, point_index)
		await _finish_point(level_index, point_index)
	await _receive_seal(level_index)


## El primero, desde el aviso de un desafío bloqueado; los demás alternan el medallón y el botón dorado.
func _open_point(point_index: int) -> void:
	if point_index == 0:
		await _click(_level_view().get_marker(2))
		_check(_dialog().get_title() == "¡Aún no está disponible!", "el desafío 3 está bloqueado")
		await _choose(1)
		await _click(_level_view().get_marker(2))
		await _choose(0)
	elif point_index % 2 == 0:
		await _click(_level_view().get_marker(point_index))
	else:
		await _click(_level_view().get_play_button())
	_check(_game.get_screen_kind() == Kind.POINT and _session().get_point_index() == point_index, "se abre el desafío %d" % (point_index + 1))


func _play_point(level_index: int, point_index: int) -> void:
	_score_ranges.clear()
	await _play_exercise(level_index, point_index, 0)
	if point_index == 0:
		if level_index == 0:
			await _use_pause()
		await _leave_and_return(level_index % 2 == 1)
	elif level_index == 0 and point_index == 1:
		await _run_out_of_time(false)
		await _run_out_of_time(true)
		_score_ranges.clear()
		await _play_exercise(level_index, point_index, 0)
	await _play_exercise(level_index, point_index, 1)
	await _play_exercise(level_index, point_index, 2)


func _play_exercise(level_index: int, point_index: int, exercise_index: int) -> void:
	var session := _session()
	if session == null or session.get_exercise_index() != exercise_index:
		_check(false, "se llega al reto %d de la zona %d, desafío %d" % [exercise_index + 1, level_index + 1, point_index + 1])
		return
	_player.session = session
	var exercise := _session_exercise()
	var id := _player.file_id(exercise)
	var trivia_round := session.get_round()
	# Al pasar de reto la ronda se libera, y una referencia liberada se compara como nula.
	var round_id := trivia_round.get_instance_id()
	_check(trivia_round.get_title() == exercise.get_format_name() and session.get_clock() != null, "%s: muestra su formato y el reloj" % id)
	await _click(_find(&"AudioButton") as Control)
	_check(PromptNarrator.last_requested_text == exercise.prompt, "%s: se puede escuchar la consigna" % id)
	if not _practiced.has(exercise.get_format_name()):
		_practiced[exercise.get_format_name()] = true
		await _practice(exercise, id)
	await _click(_header_right())
	_check(not trivia_round.is_solved() and _feedback().state == TriviaFeedback.State.NEUTRAL, "%s: «Reiniciar» empieza de nuevo" % id)

	await _player.solve(exercise)
	_check(trivia_round.is_solved() and _feedback().state == TriviaFeedback.State.CORRECT
		and _feedback().get_message() == exercise.explanation, "%s: se resuelve jugando y explica la respuesta" % id)
	var run := session.get_run()
	var base := _rules.get_base_points(run.mistakes, run.used_help)
	var is_clean := run.mistakes == 0 and not run.used_help
	_score_ranges[exercise_index] = Vector2i(base, base + (_rules.max_time_bonus if is_clean else 0))
	_solved[exercise.resource_path] = _solved.get(exercise.resource_path, 0) + 1
	if exercise is StampSortExerciseData:
		# Avanza solo tras mostrar la explicación.
		var deadline := Time.get_ticks_msec() + 10000
		while _is_round(round_id) and Time.get_ticks_msec() < deadline:
			await get_tree().process_frame
	else:
		await _click(_find(&"PrimaryButton") as Control)
	await _frames()
	_check(not _is_round(round_id), "%s: pasa a lo siguiente" % id)


## Dos errores, con pista solo en Fácil, y la ayuda que habilitan.
func _practice(exercise: TriviaExerciseData, id: String) -> void:
	var trivia_round := _round()
	var help := _find(&"HelpButton") as Button
	_check(help.disabled, "%s: la ayuda empieza desactivada" % id)
	_error_messages.clear()
	trivia_round.mistake_made.connect(_note_error, CONNECT_DEFERRED)
	if _player.can_fail(exercise):
		for attempt in 2:
			await _player.make_mistake(exercise)
			_check(_session().get_run().mistakes == attempt + 1 and _error_messages.size() == attempt + 1,
				"%s: el error %d cuenta una vez" % [id, attempt + 1])
			_check(help.disabled == (attempt == 0), "%s: la ayuda llega con el segundo error (%d)" % [id, attempt + 1])
			if attempt == 0:
				await _interrupt(id)
		var shows_hint := _error_messages.all(func(message: String) -> bool: return message.contains(exercise.hint))
		var hides_hint := not _error_messages.any(func(message: String) -> bool: return message.contains(exercise.hint))
		_check(shows_hint if Difficulty.shows_guides(difficulty) else hides_hint,
			"%s: el error %s la pista" % [id, "muestra" if Difficulty.shows_guides(difficulty) else "no muestra"])
	else:
		await _interrupt(id)
		await _player.turn_until_help(exercise as WaterPathExerciseData)
	await _wait_shield()
	_check(not help.disabled, "%s: se ofrece la ayuda" % id)
	await _click(help)
	_check(_session().get_run().used_help, "%s: la ayuda se usa" % id)
	if not exercise is ArcadeExerciseData:
		# En las pruebas de acción los objetos siguen llegando y el panel puede cambiar enseguida.
		_check(_feedback().state == TriviaFeedback.State.HELP, "%s: la ayuda explica cómo seguir" % id)
	await _screenshot("%s_ayuda_%s" % [_test_id(), id])


## Pausa y ajustes de audio con el reto a medias: detienen el tiempo y no cambian el intento.
func _interrupt(id: String) -> void:
	var run := _session().get_run()
	var mistakes := run.mistakes
	await _click(_header_back())
	var time_left := run.time_left
	await _choose(0)
	await _use_audio_modal(_find(&"RightExtraButton") as Control)
	_check(_session().get_run() == run and run.mistakes == mistakes and time_left - run.time_left < 1.0,
		"%s: la pausa y el audio no cambian el intento" % id)


func _is_round(id: int) -> bool:
	return _round() != null and _round().get_instance_id() == id


func _note_error() -> void:
	_error_messages.append(_feedback().get_message())


# --- Pausa, salida y tiempo -----------------------------------------------------------

func _use_pause() -> void:
	var session := _session()
	await _click(_header_back())
	_check(_dialog().get_title() == "¿Necesitas una pausa?" and session.process_mode == Node.PROCESS_MODE_DISABLED, "la pausa detiene el reto")
	await _choose(0)
	_check(session.process_mode != Node.PROCESS_MODE_DISABLED, "«Continuar reto» lo reanuda")
	await _click(_header_back())
	for closes_with_back: bool in [true, false]:
		await _choose(1)
		var settings := _game.get_audio_settings()
		_check(settings != null, "la pausa abre los ajustes de audio")
		await _toggle_twice([settings.get_sound_switch(), settings.get_music_switch(), settings.get_voice_switch()])
		await _click(settings.find_child("LeftButton", true, false) as Control if closes_with_back else settings.get_primary_button())
		_check(_game.get_audio_settings() == null and _dialog().is_open(), "y vuelve a la pausa")
	await _choose(2)
	await _choose(0)
	_check(_session() == session and not _dialog().is_open(), "«Seguir jugando» conserva el reto")


## Sale con un reto resuelto y vuelve al siguiente; a veces cierra también el juego.
func _leave_and_return(closes_game: bool) -> void:
	var point_index := _session().get_point_index()
	var level_index := _expedition().levels.find(_session().get_level())
	await _leave_point()
	_check_kind(Kind.LEVEL, "se sale a la zona")
	if closes_game:
		await _reopen_game()
		_check_kind(Kind.TITLE, "al abrir otra vez el juego no se repite la configuración")
		await _click(_find(&"PlayButton") as Control)
		await _click(_map().get_marker(level_index))
	_check(_level_view().get_play_button().get_title() == "¡Continuar!", "la zona invita a continuar")
	await _click(_level_view().get_play_button())
	_check(_session().get_point_index() == point_index and _session().get_exercise_index() == 1, "se retoma en el reto 2")


## Adelanta el reloj hasta que se acabe la arena; después reintenta o vuelve a la zona.
func _run_out_of_time(retries: bool) -> void:
	var limit := _session().get_run().time_limit
	await _wait_shield()
	# Una esquina del reto: empezar a jugar inicia el reloj.
	await _click_at((_find(&"ExerciseHolder") as Control).get_global_rect().position + Vector2(3, 3))
	_session().get_run().time_left = 0.01
	await _frames(6)
	_check(_dialog().is_open() and _dialog().get_title() == "¡Se acabó la arena!", "se acaba la arena")
	if retries:
		await _choose(0)
	else:
		await _choose(1)
		_check_kind(Kind.LEVEL, "se puede volver a la zona")
		await _click(_level_view().get_play_button())
	_check(_session().get_exercise_index() == 0 and _session().get_run().time_limit > limit, "el desafío empieza otra vez y con más tiempo")


# --- Recompensas -----------------------------------------------------------------------

func _finish_point(level_index: int, point_index: int) -> void:
	var level := _level(level_index)
	var context := "zona %d, desafío %d" % [level_index + 1, point_index + 1]
	var done := _point_done()
	_check(done != null and _saved(difficulty).is_point_completed(level, point_index), "%s: completado y guardado" % context)
	if done == null:
		return
	_check_reward_layout(done, context)
	var expected := Vector2i.ZERO
	for exercise_index in _score_ranges:
		expected += _score_ranges[exercise_index]
	var score := _saved(difficulty).get_point_score(level, point_index)
	_check(_score_ranges.size() == 3 and score >= expected.x and score <= expected.y,
		"%s: %d puntos, entre %d y %d" % [context, score, expected.x, expected.y])
	_check(done.get_stars().filled == _saved(difficulty).get_point_stars(level, point_index), "%s: %d estrellas" % [context, done.get_stars().filled])
	if level_index == 0 and point_index == 0:
		await _use_audio_modal(_header_right())
	var is_last := point_index + 1 == level.get_point_count()
	_check(done.get_next_step() == (PointCompleteScreen.NextStep.SEAL if is_last else PointCompleteScreen.NextStep.LEVEL),
		"%s: lo siguiente es %s" % [context, "el sello" if is_last else "la zona"])
	if not is_last:
		await _click(_header_back() if point_index == 0 else done.get_primary_button())
		_check_kind(Kind.LEVEL, "%s: vuelve a la zona" % context)
		return
	# El sello ganado se puede recibir enseguida o desde la zona.
	match level_index:
		0:
			await _click(done.get_secondary_button())
			await _click(_level_view().get_play_button())
		1:
			await _click(_header_back())
			await _click(_level_view().get_seal_button())
		_:
			await _click(done.get_primary_button())
	_check_kind(Kind.LEVEL_DONE, "%s: se entrega el sello" % context)


func _receive_seal(level_index: int) -> void:
	var level := _level(level_index)
	await _watch_dialogue(DialogueCatalog.level_end_id(level), level_index != 1)
	var complete := _game.get_screen() as LevelCompleteScreen
	_check(complete.get_panels()[0].get_title() == "Sello de %s" % level.seal_name and _saved(difficulty).has_seal(level),
		"zona %d: gana el sello de %s" % [level_index + 1, level.seal_name])
	_check_reward_layout(complete, "zona %d completada" % (level_index + 1))
	await _screenshot("%s_sello_%d" % [_test_id(), level_index + 1])
	if level_index == 0:
		await _use_audio_modal(_header_right())
	if level_index == 3:
		await _click(complete.get_secondary_button())
		_check(_notebook().get_count_text() == "4 de 5 sellos", "el cuaderno guarda cuatro sellos")
		await _click(_header_back())
		return
	await _click(complete.get_primary_button())
	if level_index == 4:
		_check_kind(Kind.SEALS_READY, "aparecen los cinco sellos")
		return
	_check_kind(Kind.LEVEL_UNLOCKED, "se anuncia la zona %d" % (level_index + 2))
	_check_reward_layout(_reward(), "nueva zona %d" % (level_index + 2))
	match level_index:
		0:
			await _use_audio_modal(_header_right())
			await _click(_reward().get_primary_button())
			_check_kind(Kind.LEVEL, "«¡Explorar zona!» la abre")
		1:
			await _click(_reward().get_secondary_button())
			await _click(_notebook().get_secondary_button())
		2:
			await _click(_header_back())


# --- La Carta Sellada --------------------------------------------------------------------

func _walk_letter() -> void:
	_step("La Carta Sellada")
	_check_reward_layout(_reward(), "los cinco sellos")
	await _use_audio_modal(_header_right())
	await _click(_reward().get_primary_button())
	_check_kind(Kind.SEALED_LETTER, "se abre la Carta Sellada")
	_check_reward_layout(_reward(), "carta")
	var look := SealBadge.Look.GUIDE if Difficulty.shows_guides(difficulty) else SealBadge.Look.BLANK
	_check(_letter().get_phrases().all(func(phrase: LetterPhrase) -> bool: return phrase.get_badge().look == look),
		"los espacios %s el símbolo" % ("muestran" if Difficulty.shows_guides(difficulty) else "no muestran"))
	await _use_audio_modal(_header_right())
	await _click(_letter().get_phrase(0))
	_check(_letter().get_status_text() == "Primero toca uno de tus sellos.", "sin sello explica qué hacer")
	for wrong_phrase: int in [3, 4]:
		await _place(1, wrong_phrase)
	_check(_letter().get_letter().count_solved() == 0 and not _letter().get_primary_button().disabled, "dos errores activan la ayuda")
	await _click(_letter().get_primary_button())
	_check(_letter().get_phrase(1).mark == LetterPhrase.Mark.HINT, "la ayuda señala la frase")
	await _click(_letter().get_secondary_button())
	await _click(_notebook().get_primary_button())
	_check_kind(Kind.SEALED_LETTER, "el cuaderno lleva a la carta")
	await _click(_header_back())
	await _click(_map().get_letter_button())
	_check_kind(Kind.SEALED_LETTER, "el mapa lleva a la carta")
	for seal in _expedition().get_level_count():
		await _place(seal, seal)
	_check(_saved(difficulty).is_letter_opened(), "con los cinco sellos en su frase la carta se abre y se guarda")
	var deadline := Time.get_ticks_msec() + 8000
	while _game.get_screen_kind() != Kind.LETTER_MESSAGE and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	await _wait(LetterMessageScreen.UNFOLD_SECONDS + 0.2)
	_check_kind(Kind.LETTER_MESSAGE, "se despliega el mensaje")


func _walk_message_and_summary() -> void:
	_step("Mensaje y resumen")
	_check(_message().get_message_text() == _expedition().letter.message and _message().get_seal_count() == 5, "muestra el mensaje y los cinco sellos")
	_check_reward_layout(_message(), "mensaje")
	await _screenshot("%s_mensaje" % _test_id())
	await _use_audio_modal(_header_right())
	await _click(_message().get_listen_button())
	_check(AudioManager.is_trivia_voice_playing() and not _dialog().is_open(), "el mensaje se escucha")
	await _click(_message().get_secondary_button())
	await _click(_notebook().get_primary_button())
	_check_kind(Kind.LETTER_MESSAGE, "el cuaderno vuelve a mostrar el mensaje")
	await _click(_header_back())
	await _open_summary()
	await _watch_dialogue(DialogueCatalog.FINALE, true)
	var summary := _game.get_screen() as ExpeditionSummaryScreen
	_check(summary.get_stat_texts() == ["5 / 5", "5 / 5", "%d puntos" % _saved(difficulty).get_total_score(_expedition())],
		"el resumen cuenta zonas, sellos y puntos")
	_check_reward_layout(summary, "resumen")
	await _screenshot("%s_resumen" % _test_id())
	await _use_audio_modal(_header_right())
	await _click(summary.get_secondary_button())
	await _click(_notebook().get_secondary_button())
	await _open_summary()
	await _click(_header_back())
	_check_kind(Kind.TITLE, "el resumen vuelve al inicio")
	await _click(_find(&"PlayButton") as Control)
	await _open_summary()
	await _click(_reward().get_primary_button())
	_check_kind(Kind.TITLE, "«Volver al inicio» también")


## Desde el mapa: la carta abierta, su mensaje y «¡Terminar!».
func _open_summary() -> void:
	await _click(_map().get_letter_button())
	_check_kind(Kind.LETTER_MESSAGE, "la carta abierta muestra su mensaje")
	await _click(_message().get_primary_button())
	_check_kind(Kind.SUMMARY, "«¡Terminar!» muestra el resumen")


# --- Al terminar ---------------------------------------------------------------------------

## Con lo guardado en el archivo, no con lo que muestra la partida.
func _check_everything_played() -> void:
	_step("Avance guardado")
	var saved := _saved(difficulty)
	var expected := {}
	var points_done := true
	var total := 0
	for level in _expedition().levels:
		for point_index in level.get_point_count():
			points_done = points_done and saved.is_point_completed(level, point_index) and saved.get_point_stars(level, point_index) > 0
			total += saved.get_point_score(level, point_index)
			for exercise in level.get_point_for(point_index, difficulty).get_exercises():
				expected[exercise.resource_path] = true
	var missing := expected.keys().filter(func(path: String) -> bool: return not _solved.has(path))
	_check(expected.size() == EXERCISE_COUNT and _solved.size() == EXERCISE_COUNT and missing.is_empty(),
		"se jugaron los %d retos (%d) %s" % [EXERCISE_COUNT, _solved.size(), ", ".join(missing)])
	_check(points_done and saved.count_completed_levels(_expedition()) == 5, "los 25 desafíos y las 5 zonas están completos, con estrellas")
	_check(saved.has_all_seals(_expedition()) and saved.is_letter_opened(), "los cinco sellos y la carta también")
	_check(total == saved.get_total_score(_expedition()) and total > 0, "el puntaje suma los 25 desafíos (%d)" % total)
	var unseen := _expedition().dialogues.sequences.filter(func(sequence: DialogueSequence) -> bool: return not saved.has_seen_dialogue(sequence.id))
	_check(unseen.is_empty(), "se vieron todos los diálogos")
	_check(_saved(_other_difficulty()).is_empty(), "el otro modo sigue sin avance")


## Con todo completo y tras cerrar el juego: puntos, cuaderno y cada zona, con un desafío repetido.
func _walk_after_finishing() -> void:
	_step("Con la expedición completa")
	var total := _saved(difficulty).get_total_score(_expedition())
	await _reopen_game()
	await _visit_dialogues(true)
	await _click(_find(&"PlayButton") as Control)
	_check_map_layout("mapa completo")
	_check(_map().get_header().get_progress_text() == "5 de 5 zonas" and _map().get_letter_button().get_detail() == "Abierta",
		"el mapa recuerda la expedición completa")
	await _click(_map().get_score_button())
	_check(_reward().get_hero_title() == "%d puntos" % total, "«Mis puntos» muestra el total")
	_check_reward_layout(_reward(), "mis puntos al terminar")
	await _click(_reward().get_secondary_button())
	_check_reward_layout(_notebook(), "cuaderno completo")
	for row in _notebook().get_rows():
		await _click(row)
		_check(_dialog().get_title() == "Sello de %s" % row.get_seal_name(), "el cuaderno muestra el sello de %s" % row.get_seal_name())
		await _close_dialog()
	await _click(_header_back())
	for level_index in _expedition().get_level_count():
		await _visit_completed_level(level_index)


func _visit_completed_level(level_index: int) -> void:
	var level := _level(level_index)
	await _click(_map().get_marker(level_index))
	for button: Control in [_level_view().get_seal_button(), _level_view().get_play_button()]:
		await _click(button)
		_check(_dialog().get_title() == "Sello de %s" % level.seal_name, "zona %d: su sello se consulta" % (level_index + 1))
		await _close_dialog()
	for point_index in level.get_point_count():
		await _click(_level_view().get_marker(point_index))
		_check(_dialog().get_title() == "¿Explorar otra vez?", "zona %d: el desafío %d se puede repetir" % [level_index + 1, point_index + 1])
		await _choose(1)
	if level_index == 0:
		await _repeat_first_point()
	await _click(_header_back())
	_check_kind(Kind.MAP, "zona %d: vuelve al mapa" % (level_index + 1))


func _repeat_first_point() -> void:
	var before := _saved(difficulty).get_point_score(_level(0), 0)
	await _click(_level_view().get_marker(0))
	await _choose(0)
	_check(_session().is_replay(), "el desafío 1 se repite")
	_score_ranges.clear()
	for exercise_index in 3:
		await _play_exercise(0, 0, exercise_index)
	var after := _saved(difficulty).get_point_score(_level(0), 0)
	_check(_point_done() != null and _point_done().get_next_step() == PointCompleteScreen.NextStep.LEVEL and after >= before,
		"repetir no quita puntos ni entrega otra vez el sello (%d → %d)" % [before, after])
	await _click(_point_done().get_primary_button())


## Atajo: estas pantallas salen una sola vez y el recorrido ya siguió por una de sus salidas.
func _walk_one_time_exits() -> void:
	_step("Otras salidas de las pantallas de una sola vez")
	_game.show_level(4)
	_game.show_level_complete()
	await _click(_header_back())
	_check_kind(Kind.LEVEL, "«¡Zona completada!» vuelve a la zona")
	_game.show_seals_ready()
	await _click(_header_back())
	_check_kind(Kind.MAP, "«¡Los cinco sellos!» vuelve al mapa")
	_game.show_seals_ready()
	await _click(_reward().get_secondary_button())
	_check_kind(Kind.NOTEBOOK, "«¡Los cinco sellos!» lleva al cuaderno")
	await _click(_header_back())
	await _click(_header_back())


func _walk_reset() -> void:
	_step("Borrar avance")
	await _click(_find(&"OptionsButton") as Control)
	var button := (_game.get_screen() as OptionsScreen).get_reset_button()
	await _click(button)
	await _choose(Difficulty.ALL.size())
	_check(not _dialog().is_open(), "«Cancelar» no borra")
	for option: StringName in [_other_difficulty(), difficulty]:
		for confirms: bool in [false, true]:
			_check(_saved(difficulty).is_letter_opened(), "el avance sigue completo")
			await _click(button)
			await _choose(Difficulty.ALL.find(option))
			await _choose(1 if confirms else 0)
			if confirms:
				_check(_dialog().get_title() == "Avance borrado" and _saved(option).is_empty(), "se borra %s" % Difficulty.get_display_name(option))
				await _close_dialog()
	await _click(_reward().get_primary_button())
	await _click(_find(&"PlayButton") as Control)
	_check(_map().get_header().get_progress_text() == "0 de 5 zonas" and _game.get_dialogue().is_open(), "la aventura empieza desde cero")


func _check_coverage() -> void:
	_step("Botones")
	_watch_buttons()
	var missing := _coverage.get_missing()
	for key in missing:
		print("  sin tocar: " + key)
	_check(missing.is_empty(), "se tocaron todos los botones que aparecieron (%d de %d)" % [_coverage.count() - missing.size(), _coverage.count()])


# --- Ayudantes ---------------------------------------------------------------------------------

func _click_at(position: Vector2) -> void:
	_watch_buttons()
	await super(position)


func _watch_buttons() -> void:
	var screen := _game.get_screen()
	_coverage.watch(screen, "Reto «%s»" % _round().get_title() if _round() != null else Kind.find_key(_game.get_screen_kind()))
	if _dialog().is_open():
		_coverage.watch(_dialog(), "Aviso «%s»" % _dialog().get_title())
	if _game.get_audio_modal().is_open():
		_coverage.watch(_game.get_audio_modal(), "Ajustes rápidos de audio")
	if _game.get_dialogue().is_open():
		_coverage.watch(_game.get_dialogue(), "Diálogo")
	if _game.get_audio_settings() != null:
		_coverage.watch(_game.get_audio_settings(), "Ajustes de audio en la pausa")


## El botón de bocina: cada canal se cambia y vuelve, y «Listo» lo cierra.
func _use_audio_modal(button: Control) -> void:
	await _click(button)
	var modal := _game.get_audio_modal()
	_check(modal.is_open(), "la bocina abre los ajustes de audio (%s)" % Kind.find_key(_game.get_screen_kind()))
	await _toggle_twice([modal.get_sound_switch(), modal.get_music_switch(), modal.get_voice_switch()])
	await _wait(AudioSettingsModal.CLOSE_GUARD_MSEC / 1000.0)
	await _click(modal.get_close_button())
	_check(not modal.is_open(), "y «Listo» los cierra")


## Comprueba la escena de Sofía y Mateo y la lee entera, o la salta.
func _watch_dialogue(id: StringName, reads_all: bool) -> void:
	var dialogue := _game.get_dialogue()
	_check(dialogue.is_open() and dialogue.get_sequence().id == id, "aparece el diálogo «%s»" % id)
	var is_first_line := true
	while dialogue.is_open():
		while not dialogue.is_accepting_input():
			await get_tree().process_frame
		if not reads_all:
			await _click(dialogue.get_skip_button())
			continue
		if is_first_line and dialogue.get_listen_button().visible:
			await _click(dialogue.get_listen_button())
			_check(dialogue.is_speaking(), "«%s» se puede escuchar otra vez" % id)
		is_first_line = false
		await _click(dialogue.get_next_button())
	_check(_saved(difficulty).has_seen_dialogue(id), "«%s» queda visto" % id)


func _place(seal: int, phrase_index: int) -> void:
	var guard := SealedLetterScreen.PRESS_GUARD_MSEC / 1000.0 + 0.02
	await _wait(guard)
	await _click(_letter().get_token(seal))
	await _wait(guard)
	await _click(_letter().get_phrase(phrase_index))


func _check_kind(kind: GameFlow.Screen, description: String) -> void:
	_check(_game.get_screen_kind() == kind, "%s (%s)" % [description, Kind.find_key(_game.get_screen_kind())])


func _step(title: String) -> void:
	print("== %s · %s [%d s]" % [title, Difficulty.get_display_name(difficulty), Time.get_ticks_msec() / 1000])


func _other_difficulty() -> StringName:
	return Difficulty.SENIOR if difficulty == Difficulty.JUNIOR else Difficulty.JUNIOR


func _feedback() -> TriviaFeedback:
	return _find(&"Feedback") as TriviaFeedback


func _header_right() -> Control:
	return _find(&"RightButton") as Control


func _reward() -> RewardScreen:
	return _game.get_screen() as RewardScreen


func _letter() -> SealedLetterScreen:
	return _game.get_screen() as SealedLetterScreen


func _message() -> LetterMessageScreen:
	return _game.get_screen() as LetterMessageScreen
