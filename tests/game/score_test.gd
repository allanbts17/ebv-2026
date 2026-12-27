extends GameFlowTestBase
## Tiempo y puntuación: reglas, guardado (también con archivos antiguos o dañados), reloj que se
## detiene y se agota, puntaje sin trucos (reiniciar o salir), récords, «Jugar sin tiempo» y
## estrellas de la zona. Las pantallas de puntaje están en `score_screens_test`.
## Ejecutar: godot --path . res://tests/game/score_test.tscn

const REAL_EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")

var _rules := ScoringRules.load_default()


func _run() -> void:
	_check_rules()
	_check_run()
	_check_saving()
	await _walk_clock_start()
	await _walk_clock()
	await _walk_mistakes_and_exit()
	await _walk_time_up()
	await _walk_replay()
	await _walk_save_failure()
	await _walk_untimed()
	_clear_files()
	GameSettings.new(_settings_path()).apply()
	_run_finished = true


func _check_rules() -> void:
	_check(_rules.is_valid(), "las reglas son válidas")
	_check([_rules.get_base_points(0, false), _rules.get_base_points(1, false), _rules.get_base_points(2, false),
		_rules.get_base_points(9, false), _rules.get_base_points(0, true)] == [100, 70, 50, 50, 30], "puntos según errores y ayuda")
	_check(_rules.get_time_bonus(0, 60) == 50 and _rules.get_time_bonus(18, 60) == 50, "resolver pronto da el premio completo")
	_check(_rules.get_time_bonus(39, 60) == 25 and _rules.get_time_bonus(60, 60) == 0 and _rules.get_time_bonus(90, 60) == 0,
		"el premio baja hasta cero")
	_check([[0, 0, 0], [0, 1, 0], [1, 1, 0], [0, 2, 0], [1, 1, 1], [0, 3, 0], [2, 1, 1], [0, 0, 9]].map(
		func(mistakes: Array) -> int: return _rules.get_stars(_scores(mistakes))) == [3, 3, 2, 2, 2, 2, 1, 1],
		"3 estrellas hasta con 1 error y 2 hasta con 3, sumando los tres retos")
	_check([_rules.get_stars(_scores([0, 0, 0], 1)), _rules.get_stars(_scores([1, 2, 0], 1)),
		_rules.get_stars(_scores([0, 0, 0], 2)), _rules.get_stars(_scores([]))] == [2, 2, 1, 0],
		"con ayuda no hay 3 estrellas, y con dos ayudas queda 1")
	_check([0, 209, 210, 299, 300].map(func(score: int) -> int: return ScoringRules.get_legacy_stars(score, 3))
		== [0, 1, 2, 2, 3], "un puntaje antiguo conserva sus estrellas")
	_check([0, 1499, 1500, 3000, 4500, 6499, 6500, 11250].map(func(score: int) -> int: return _rules.get_rank_index(score, 0))
		== [0, 0, 1, 2, 3, 3, 4, 4], "cada rango empieza en su puntaje")
	_check(_rules.get_rank_index(11250, 1) == 3 and _rules.get_rank_index(1500, 1) == 1,
		"con una estrella menos no se llega al rango más alto")
	var lowest := (_rules.points_no_mistakes * 2 + _rules.points_one_mistake) * 25
	_check(_rules.is_top_rank(lowest, 0), "con todas las estrellas siempre se llega, también sin tiempo (%d)" % lowest)
	_check(_rules.get_max_points(75) == 11250, "el máximo del juego es 11 250")
	var complete := true
	var generous := true
	for level in REAL_EXPEDITION.levels:
		for point_index in level.get_point_count():
			for difficulty in Difficulty.ALL:
				for exercise in level.get_point_for(point_index, difficulty).get_exercises():
					complete = complete and _rules.format_seconds.has((exercise.get_script() as Script).resource_path.get_file())
					generous = generous and _rules.get_exercise_seconds(exercise, Difficulty.JUNIOR) \
							> _rules.get_exercise_seconds(exercise, Difficulty.SENIOR)
	_check(complete, "cada formato del juego tiene su tiempo")
	_check(generous, "Fácil siempre da más tiempo que Normal")


## Un reto por cada cantidad de errores; los primeros `helps`, con ayuda.
func _scores(mistakes: Array, helps: int = 0) -> Array[ExerciseScore]:
	var scores: Array[ExerciseScore] = []
	for count: int in mistakes:
		var score := ExerciseScore.new()
		score.mistakes = count
		score.used_help = scores.size() < helps
		scores.append(score)
	return scores


func _check_run() -> void:
	var point := _level(0).get_point_for(0, Difficulty.JUNIOR)
	var first := PointRun.begin(_rules, point, Difficulty.JUNIOR)
	var again := PointRun.begin(_rules, point, Difficulty.JUNIOR, 0, 1)
	_check(is_equal_approx(again.time_limit, first.time_limit * 1.25), "cada repetición da un 25 % más de tiempo")
	_check(not first.tick(1.0) and first.tick(9999.0) and not first.tick(1.0), "el tiempo se agota una sola vez")
	again.is_timed = false
	_check(not again.tick(9999.0) and again.time_left == again.time_limit, "sin tiempo el reloj no corre")
	again.finish_exercise(_rules, 60)
	_check(again.get_score() == 100, "sin tiempo no hay premio por rapidez")
	var loaded := PointRun.from_dict(JSON.parse_string(JSON.stringify(again.to_dict())))
	_check(loaded != null and loaded.get_score() == 100 and loaded.retries == 1, "el intento se guarda y se lee")


func _check_saving() -> void:
	var store := _store()
	var progress := ExpeditionProgress.new()
	_complete_points(progress, _level(0), 1)
	store.save(progress)
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(store.path))
	old.erase("scores")
	old["version"] = 5
	_write(store.path, old)
	var loaded := store.load_progress(_expedition().levels)
	_check(loaded.is_point_completed(_level(0), 0) and loaded.get_point_score(_level(0), 0) == 0
		and loaded.get_point_stars(_level(0), 0) == 0, "un avance antiguo se conserva, sin puntaje")
	var key := ExpeditionProgress.point_key(_level(0), 0)
	var later := ExpeditionProgress.point_key(_level(0), 3)
	for bad: Variant in [-5, 1.5, "100", null, 1.0e30, []]:
		old["scores"] = {"best": {key: bad}, "runs": {later: bad}}
		_write(store.path, old)
		loaded = store.load_progress(_expedition().levels)
		_check(loaded.is_point_completed(_level(0), 0) and loaded.get_point_score(_level(0), 0) == 0
			and loaded.scores.get_run(later) == null, "un puntaje dañado se descarta sin tocar el avance: %s" % str(bad))
	old["scores"] = {"best": {key: 280, later: 400}, "runs": {}}
	_write(store.path, old)
	loaded = store.load_progress(_expedition().levels)
	_check(loaded.get_total_score(_expedition()) == 280 and loaded.scores.get_best(later) == 0,
		"solo cuentan los puntajes de desafíos completados")
	_check(loaded.get_point_stars(_level(0), 0) == 2, "un avance sin estrellas conserva las que mostraba")
	for stars: Variant in [1, 3]:
		old["scores"] = {"best": {key: 280}, "stars": {key: stars}, "runs": {}}
		_write(store.path, old)
		_check(store.load_progress(_expedition().levels).get_point_stars(_level(0), 0) == stars, "las estrellas guardadas mandan")
	for bad: Variant in [-1, 4, 1.5, "3", null, []]:
		old["scores"] = {"best": {key: 280}, "stars": {key: bad}, "runs": {}}
		_write(store.path, old)
		_check(store.load_progress(_expedition().levels).get_point_stars(_level(0), 0) == 2,
			"unas estrellas dañadas se descartan: %s" % str(bad))
	store.clear()


## El reloj espera la lectura o el primer toque; sin lectura, solo el toque.
func _walk_clock_start() -> void:
	PromptNarrator.is_enabled = true
	_game.show_level(0)
	_game.open_point(0)
	var run := _session().get_run()
	# Lectura larga simulada: no depende de la voz de cada equipo.
	_round()._is_narrating = true
	_round()._narration_msec = Time.get_ticks_msec() + 60000
	await _wait_shield()
	await _click(_find(&"PromptLabel") as Control)
	_check(run.time_left == run.time_limit, "mientras se lee la consigna el reloj espera")
	await _touch_exercise()
	await _wait(0.3)
	_check(_round().is_narrating() and run.time_left < run.time_limit, "tocar el reto lo inicia sin esperar la lectura")
	PromptNarrator.is_enabled = false
	_game.show_level(0)
	_game.open_point(1)
	run = _session().get_run()
	await _touch_exercise()
	_check(run.time_left == run.time_limit, "un toque absorbido al cambiar de pantalla no lo inicia")
	await _wait_shield()
	await _wait(1.3)
	_check(run.time_left == run.time_limit and run.elapsed == 0.0, "sin lectura el reloj espera el primer toque")
	await _touch_exercise()
	await _wait(0.3)
	_check(run.time_left < run.time_limit, "sin lectura empieza al tocar")
	PromptNarrator.is_enabled = true
	_game.show_level(0)


## Toca una esquina del reto, sin responder.
func _touch_exercise() -> void:
	await _click_at((_find(&"ExerciseHolder") as Control).get_global_rect().position + Vector2(3, 3))


## Espera a que el reloj arranque. Los retos de prueba no tienen audio grabado: en un equipo sin voz
## del sistema (o sin ventana) no hay lectura y hace falta el primer toque.
func _wait_clock_start() -> void:
	await _wait_narration()
	await _wait_shield()
	if not _round().has_started():
		await _touch_exercise()


func _walk_clock() -> void:
	_game.show_level(0)
	_game.open_point(0)
	var session := _session()
	_check(session.get_clock() != null and session.get_run().is_timed, "el desafío muestra el reloj")
	await _wait_clock_start()
	var before := session.get_run().time_left
	await _wait(0.4)
	_check(session.get_run().time_left < before, "el reloj corre mientras se juega")
	_check(session.get_clock().get_text() == "%d s" % ceili(session.get_run().time_left), "muestra los segundos que quedan")
	_check_inside_screen(session.get_clock(), "el reloj")
	await _screenshot("puntos_01_reloj")
	await _click(_header_back())
	before = session.get_run().time_left
	await _wait(0.4)
	_check(session.get_run().time_left == before, "la pausa detiene el reloj")
	_check((_dialog().get_extra() as RewardPanel).get_text() == "El reloj está detenido", "la pausa lo explica")
	await _choose(0)
	await _solve()
	before = session.get_run().time_left
	await _wait(0.4)
	_check(session.get_run().time_left == before, "leer la explicación no gasta tiempo")
	session.get_run().time_left = _rules.warning_seconds - 1.0
	await _click(_find(&"PrimaryButton") as Control)
	_check(session.get_exercise_index() == 1 and session.get_clock().is_warning(), "el tiempo pasa al siguiente reto y avisa al final")
	await _screenshot("puntos_02_poco_tiempo")
	_check(session.get_run().scores[0].points == 100 and session.get_run().scores[0].bonus == 50, "sin errores y rápido: 150")


func _walk_mistakes_and_exit() -> void:
	var session := _session()
	_round().mistake_made.emit()
	_round().restart()
	_check(session.get_run().mistakes == 1, "«Reiniciar» no borra los errores")
	session.get_run().time_left = 100.0
	await _leave_point()
	var saved := _saved().scores.get_run(ExpeditionProgress.point_key(_level(0), 0))
	_check(saved != null and saved.mistakes == 1 and saved.time_left <= 100.0 and saved.time_left > 90.0,
		"salir guarda el tiempo y los errores")
	await _reopen_game()
	_game.show_level(0)
	_game.open_point(0)
	_check(_session().get_exercise_index() == 1 and _session().get_run().mistakes == 1
		and _session().get_run().time_left <= 100.0, "al volver sigue el mismo intento")
	await _solve_and_continue()
	_check(_session().get_run().scores[1].get_total() == 70, "un error vale 70, sin premio")


func _walk_time_up() -> void:
	var session := _session()
	var limit := session.get_run().time_limit
	await _wait_clock_start()
	session.get_run().time_left = 0.01
	await _frames(4)
	_check(_dialog().is_open() and _dialog().get_title() == "¡Se acabó la arena!", "avisa que se acabó el tiempo")
	_check(session.process_mode == Node.PROCESS_MODE_DISABLED, "el reto se detiene")
	_check(_saved().get_completed_exercises(_level(0), 0) == 0 and not _saved().is_point_completed(_level(0), 0),
		"el desafío vuelve a empezar")
	_check_inside_screen(_dialog().find_child("Card", true, false) as Control, "el aviso de tiempo")
	await _screenshot("puntos_03_se_acabo")
	await _choose(0)
	_check(session.get_exercise_index() == 0 and session.get_run().scores.is_empty()
		and is_equal_approx(session.get_run().time_limit, limit * 1.25), "se repite el desafío con más tiempo")
	await _wait_clock_start()
	session.get_run().time_left = 0.01
	await _frames(4)
	await _choose(1)
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "también se puede volver a la zona")
	await _reopen_game()
	_game.show_level(0)
	_game.open_point(0)
	_check(_session().get_run().retries == 2, "el tiempo extra se conserva al volver")
	_round().help_used.emit()
	for exercise_index in 3:
		await _solve_and_continue()
	var done := _point_done()
	_check(done != null and _saved().is_point_completed(_level(0), 0), "el desafío se completa tras repetirla")
	_check(_saved().get_point_score(_level(0), 0) == 330 and done.get_panels()[0].get_title() == "330 puntos",
		"guarda y muestra el puntaje (%d)" % _saved().get_point_score(_level(0), 0))
	_check(done.get_stars().filled == 2, "con una ayuda muestra 2 estrellas aunque pase de 300 puntos")
	_check(_saved().scores.get_run(ExpeditionProgress.point_key(_level(0), 0)) == null, "el intento terminado no queda guardado")
	_check_reward_layout(done, "desafío con puntaje")
	await _screenshot("puntos_04_completado")


func _walk_replay() -> void:
	_game.show_level(0)
	await _wait_shield()
	_check(_level_view().get_marker(0).get_stars() == 2 and _level_view().get_marker(1).get_stars() == 0, "la zona muestra las estrellas")
	_check_level_layout(_level_view(), "zona con estrellas")
	await _screenshot("puntos_05_nivel")
	_game.open_point(0)
	await _wait_clock_start()
	_session().get_run().time_left = 0.01
	await _frames(4)
	_check(_dialog().get_text().contains("mejor puntaje") and _saved().is_point_completed(_level(0), 0)
		and _saved().get_point_score(_level(0), 0) == 330, "agotar el tiempo al repetir no quita nada")
	await _choose(0)
	_round().help_used.emit()
	for exercise_index in 3:
		_round().mistake_made.emit()
		await _solve_and_continue()
	_check(_saved().get_point_score(_level(0), 0) == 330 and _point_done().get_panels()[0].get_text() == "Tu mejor puntaje: 330",
		"un puntaje menor conserva el mejor")
	_game.open_point(0)
	for exercise_index in 3:
		await _solve_and_continue()
	_check(_saved().get_point_score(_level(0), 0) == 450 and _point_done().get_panels()[0].get_text().begins_with("¡Nuevo récord!"),
		"un puntaje mayor es récord")
	_check(_point_done().get_stars().filled == 3 and _saved().get_point_stars(_level(0), 0) == 3, "sin errores se ganan y guardan las 3")
	_check_reward_layout(_point_done(), "récord")
	await _screenshot("puntos_06_record")


## Si no se puede guardar, al reintentar el reto se puntúa una sola vez.
func _walk_save_failure() -> void:
	_game.open_point(1)
	DirAccess.make_dir_absolute(_store().path + ".tmp")
	await _solve_and_continue()
	_check(_dialog().is_open() and _session().get_run().scores.is_empty(), "sin guardar no se suma el puntaje")
	DirAccess.remove_absolute(_store().path + ".tmp")
	await _choose(0)
	_check(_session().get_run().scores.size() == 1 and _saved().scores.get_run(
		ExpeditionProgress.point_key(_level(0), 1)).scores.size() == 1, "al reintentar se suma una vez")
	await _leave_point()


func _walk_untimed() -> void:
	_game.show_options()
	var options := _game.get_screen() as OptionsScreen
	_check(not options.get_untimed_switch().is_on, "se empieza jugando con tiempo")
	await _wait_shield()
	_check_reward_layout(options, "opciones con tiempo")
	await _screenshot("puntos_07_opciones")
	await _click(options.get_untimed_switch())
	_check(options.get_untimed_switch().is_on and not GameSettings.load_from(_settings_path()).timer_enabled, "«Jugar sin tiempo» se guarda")
	_game.show_level(0)
	_game.open_point(1)
	_check(_session().get_clock() == null and not _session().get_run().is_timed, "sin tiempo no hay reloj")
	await _solve_and_continue()
	_check(_saved().get_point_score(_level(0), 1) == 250, "sin tiempo cada reto vale hasta 100")


func _wait_narration() -> void:
	await _wait_shield()
	while _round().is_narrating():
		await get_tree().process_frame


func _write(path: String, data: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
