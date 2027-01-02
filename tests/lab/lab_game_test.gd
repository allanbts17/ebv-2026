extends LabFlowTest
## El laboratorio juega como el juego: retos reales por mecánica, modos Fácil y Normal, reloj,
## pausa, tiempo agotado y resultado con «Repetir» y «Siguiente reto».
## Ejecutar: godot --path . res://tests/lab/lab_game_test.tscn

var _rules := ScoringRules.load_default()


func _run() -> void:
	await _frames()
	_check_formats()
	await _walk_clock_and_pause()
	await _walk_time_up()
	await _walk_result()
	await _walk_hard_mode()
	GameSettings.new(_settings_path()).clear()
	_run_finished = true


func _check_formats() -> void:
	var total := 0
	var lists := _format_lists()
	for list in lists:
		total += list.get_child_count()
	_check(lists.size() == 17 and total == 75, "ofrece los 75 retos en sus 17 mecánicas (%d en %d)" % [total, lists.size()])
	_check(lists.all(func(list: Control) -> bool: return not list.visible), "las mecánicas empiezan cerradas")


func _walk_clock_and_pause() -> void:
	_check(_lab.get_easy_switch().is_on and not _lab.get_timer_switch().is_on, "empieza con los ajustes del juego")
	_check_catalog_fits()
	await _screenshot("lab_01_catalogo")
	await _click_in_catalog(_lab.get_timer_switch())
	_check(_lab.get_timer_switch().is_on and not GameSettings.load_from(_settings_path()).timer_enabled,
		"activar el reloj aquí no cambia los ajustes del juego")
	var list := _format_lists()[0]
	await _click_in_catalog(list.get_parent().get_child(list.get_index() - 1) as Control)
	_check(list.visible, "tocar una mecánica muestra sus retos")
	await _frames()
	_check_catalog_fits()
	await _screenshot("lab_02_mecanica")
	await _click_in_catalog(list.get_child(0) as Control)
	var session := _lab.get_session()
	_check(session != null and session.get_clock() != null, "el reto muestra el reloj")
	_check(session.get_run().time_limit == _rules.get_exercise_seconds(_exercise(), Difficulty.JUNIOR), "con el tiempo del modo Fácil")
	_check(_round().auto_narrate and _round().shows_hint and _round().with_clues, "con los apoyos del modo Fácil")
	await _wait_narration()
	var before := session.get_run().time_left
	await _wait(0.4)
	_check(session.get_run().time_left < before, "el reloj corre")
	await _screenshot("lab_03_ejercicio")
	await _click(_back())
	before = session.get_run().time_left
	await _wait(0.4)
	_check(_lab.get_dialog().is_open() and session.get_run().time_left == before, "la pausa detiene el reloj")
	await _screenshot("lab_04_pausa")
	await _choose(1)
	await _click((_lab.find_child("OverlayHost", true, false).get_child(0) as OptionsScreen).get_primary_button())
	_check(_lab.get_dialog().is_open(), "los ajustes de audio vuelven a la pausa")
	await _choose(0)
	_check(_lab.get_session() == session, "se sigue en el mismo reto")


func _walk_time_up() -> void:
	var limit := _lab.get_session().get_run().time_limit
	await _expire()
	_check(_lab.get_dialog().get_title() == "¡Se acabó la arena!", "avisa que se acabó el tiempo")
	await _choose(0)
	_check(is_equal_approx(_lab.get_session().get_run().time_limit, limit * 1.25), "repite con más tiempo")


func _walk_result() -> void:
	var first := _exercise()
	await _solve_choice()
	var dialog := _lab.get_dialog()
	_check(_is_catalog_visible() and dialog.is_open(), "al terminar muestra el resultado")
	_check(dialog.get_text().contains("de %d segundos" % roundi(_rules.get_exercise_seconds(first, Difficulty.JUNIOR) * 1.25))
		and dialog.get_text().contains("1 vez"), "con el tiempo usado: %s" % dialog.get_text())
	_check((dialog.get_extra() as RewardPanel).get_title() == "150 puntos", "y con el puntaje")
	_check(get_viewport().get_visible_rect().encloses((dialog.find_child("Card", true, false) as Control).get_global_rect()),
		"el resultado cabe en la ventana")
	await _screenshot("lab_05_resultado")
	await _choose(0)
	_check(_exercise() == first and _lab.get_session().get_run().retries == 0, "«Repetir» empieza de nuevo el mismo")
	await _solve_choice()
	await _choose(1)
	_check(_exercise() != first and _exercise().get_format_name() == first.get_format_name(), "«Siguiente» abre otro de la misma mecánica")
	await _expire()
	await _choose(1)
	_check(_is_catalog_visible() and _lab.get_session() == null, "al agotarse el tiempo también se puede volver")


func _walk_hard_mode() -> void:
	await _wait(TriviaLab.TAP_GUARD_SECONDS)
	await _click_in_catalog(_lab.get_easy_switch())
	# Un rompecabezas cambia de piezas según el modo.
	for list in _format_lists():
		var data := _first_exercise(list)
		if data is JigsawExerciseData:
			await _click_in_catalog(list.get_parent().get_child(list.get_index() - 1) as Control)
			await _click_in_catalog(list.get_child(0) as Control)
	var puzzle := _exercise() as JigsawExerciseData
	_check(puzzle != null and puzzle.columns == 3, "el modo Normal abre su variante")
	_check(_lab.get_session().get_run().time_limit == _rules.get_exercise_seconds(puzzle, Difficulty.SENIOR), "con el tiempo del modo Normal")
	_check(_round().auto_narrate and not _round().shows_hint and not _round().with_clues, "lee la consigna, pero sin apoyos")
	await _screenshot("lab_06_reto")
	await _leave()
	_check(_is_catalog_visible(), "la pausa permite volver al laboratorio")


## Un texto largo no debe ensanchar el catálogo y cortarlo por los lados.
func _check_catalog_fits() -> void:
	var catalog := _lab.find_child("Catalog", true, false) as Control
	_check(catalog.size.x <= (_lab.find_child("Column", true, false) as Control).size.x + 0.5, "el catálogo cabe a lo ancho")


# --- Ayudantes -----------------------------------------------------------------

func _solve_choice() -> void:
	await _click(_choice_cards()[(_exercise() as ChoiceExerciseData).correct_index])
	await _press_primary()
	await _frames()


func _expire() -> void:
	await _wait_shields()
	await _wait_narration()
	_lab.get_session().get_run().time_left = 0.01
	await _frames(4)


func _wait_narration() -> void:
	while _round().is_narrating():
		await get_tree().process_frame


func _click_in_catalog(control: Control) -> void:
	(_lab.find_child("CatalogScroll", true, false) as ScrollContainer).ensure_control_visible(control)
	await _frames()
	await _click(control)


## Los retos de cada mecánica: cada botón va seguido de su lista.
func _format_lists() -> Array[Control]:
	var lists: Array[Control] = []
	for child in _lab.find_child("FormatList", true, false).get_children():
		if child is VBoxContainer:
			lists.append(child)
	return lists


## Los datos del primer botón de una lista, por su consigna.
func _first_exercise(list: Control) -> TriviaExerciseData:
	var prompt := (list.get_child(0) as Button).text.get_slice("\n", 1)
	for level in _lab.expedition.levels:
		for point in level.points:
			for data in point.get_exercises():
				if data.prompt.get_slice("\n", 0) == prompt:
					return data
	return null


func _exercise() -> TriviaExerciseData:
	var session := _lab.get_session()
	var difficulty := Difficulty.JUNIOR if _lab.get_easy_switch().is_on else Difficulty.SENIOR
	return session.get_level().get_point_for(session.get_point_index(), difficulty).get_exercise(session.get_exercise_index())
