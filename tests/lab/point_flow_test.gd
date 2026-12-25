extends LabFlowTest
## Recorre la zona desafío jugable del laboratorio con clics de ratón: secuencia de retos de
## formatos distintos, avance solo al continuar, doble toque sin avance duplicado, salida y
## reanudación tras reabrir el laboratorio, desbloqueo, repetición y borrado del avance.
## Ejecutar: godot --path . res://tests/lab/point_flow_test.tscn

const State := ExpeditionProgress.PointState
const SCRATCH_PATH := "user://test_progreso_danado.json"


func _run() -> void:
	await _frames()
	_check_data()
	_check_progress_model()
	_check_store()
	await _check_catalog_and_lock()
	await _walk_first_exercise_and_double_tap()
	await _walk_exit_and_resume()
	await _walk_finish_first_point()
	await _walk_replay()
	await _walk_second_point_wide()
	await _walk_clear_progress()
	_run_finished = true


# --- Modelo sin interfaz ---------------------------------------------------------

func _check_data() -> void:
	_check(_level().is_valid(), "el nivel de práctica es válido")
	_check(_level().get_point_caption(1) == "Nivel 1 · Zona Desafío 2", "la zona desafío se nombra desde 1")
	var formats := {}
	for exercise in _level().get_point_for(0, Difficulty.JUNIOR).exercises:
		formats[exercise.get_format_name()] = true
	_check(formats.size() == 3, "la primera zona desafío combina tres formatos distintos")
	_check(not PointData.new().is_valid(), "una zona desafío sin retos no es válida")
	var level := LevelData.new()
	level.points = _level().points
	_check(not level.is_valid(), "un nivel sin identificador no es válido")


func _check_progress_model() -> void:
	var level := _level()
	var progress := ExpeditionProgress.new()
	_check(progress.get_point_state(level, 0) == State.AVAILABLE, "la primera zona desafío empieza disponible")
	_check(progress.get_point_state(level, 1) == State.LOCKED, "la segunda zona desafío empieza bloqueada")
	_check(not progress.record_exercise(level, 1, 0), "no registra avance en una zona desafío bloqueada")
	_check(not progress.record_exercise(level, 0, 1), "no registra un reto fuera de orden")
	_check(progress.record_exercise(level, 0, 0), "registra el primer reto")
	_check(not progress.record_exercise(level, 0, 0), "no registra dos veces el mismo reto")
	_check(progress.get_point_state(level, 0) == State.IN_PROGRESS, "la zona desafío queda en curso")
	_check(progress.get_start_exercise(level, 0) == 1, "se reanuda en el siguiente reto")
	progress.record_exercise(level, 0, 1)
	progress.record_exercise(level, 0, 2)
	_check(progress.get_point_state(level, 0) == State.COMPLETED, "el último reto completa la zona desafío")
	_check(progress.get_point_state(level, 1) == State.AVAILABLE, "completar una zona desafío desbloquea la siguiente")
	_check(progress.get_start_exercise(level, 0) == 0, "repetir empieza en el primer reto")
	_check(not progress.record_exercise(level, 0, 0), "repetir no cambia el avance")
	var copy := ExpeditionProgress.from_dict(progress.to_dict())
	_check(copy.is_point_completed(level, 0) and copy.get_point_state(level, 1) == State.AVAILABLE,
		"el avance se conserva al pasar por un diccionario")
	var damaged := ExpeditionProgress.from_dict({
		"suelto": 5, 3: {}, "lab_prueba/2": {"done": "dos"},
		"lab_prueba/0": {"done": 2.0, "completed": false},
	})
	_check(damaged.to_dict().size() == 1 and damaged.get_completed_exercises(level, 0) == 2,
		"descarta las entradas mal formadas y acepta números de JSON")


func _check_store() -> void:
	var store := ProgressStore.new(SCRATCH_PATH)
	var file := FileAccess.open(SCRATCH_PATH, FileAccess.WRITE)
	file.store_string("{ esto no es JSON")
	file.close()
	_check(store.load_progress().is_empty(), "un archivo dañado empieza un avance vacío")
	var progress := ExpeditionProgress.new()
	progress.record_exercise(_level(), 0, 0)
	_check(store.save(progress), "guarda el avance")
	_check(store.load_progress().get_completed_exercises(_level(), 0) == 1, "carga el avance guardado")
	store.clear()
	_check(not FileAccess.file_exists(SCRATCH_PATH), "borra el archivo de avance")
	_check(ProgressStore.for_difficulty(Difficulty.JUNIOR).path != _progress_path(), "las pruebas no usan el archivo del juego")


# --- Recorrido -----------------------------------------------------------------

func _check_catalog_and_lock() -> void:
	_check(_point_buttons().size() == 3, "el catálogo muestra las tres zonas desafío")
	_check(_point_text(0).contains("Disponible") and _point_text(1).contains("Bloqueada"),
		"los botones muestran el estado de cada zona desafío")
	await _screenshot("punto_00_catalogo")
	await _open_point(1)
	_check(_lab.get_session() == null and _is_catalog_visible(), "una zona desafío bloqueada no se abre")
	_check(_label_text("StatusLabel") == "Completa la zona desafío anterior.", "explica por qué está bloqueada")


func _walk_first_exercise_and_double_tap() -> void:
	await _open_point(0)
	_check(_lab.get_session() != null and not _is_catalog_visible(), "abre la zona desafío disponible")
	_check(_header().get_caption() == "Nivel 1 · Zona Desafío 1", "la cabecera ubica nivel y zona desafío")
	_check(_header().get_progress_text() == "Reto 1 de 3", "la cabecera muestra el reto")
	_check_round_fits("zona desafío vertical")
	await _screenshot("punto_01_ejercicio_1")

	await _solve_current()
	_check(_round().is_solved(), "resuelve el primer reto")
	_check(_progress().get_completed_exercises(_level(), 0) == 0, "resolver no registra avance antes de «Continuar»")

	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_lab.get_session().get_exercise_index() == 1, "«Continuar» pasa al segundo reto")
	_check(_progress().get_completed_exercises(_level(), 0) == 1, "un doble toque registra un solo avance")
	_check(_saved().get_completed_exercises(_level(), 0) == 1, "el avance se guarda al completar el reto")
	_check(_header().get_progress_text() == "Reto 2 de 3", "la cabecera avanza al reto 2")
	_check(_round().get_title() != "Escoge la mejor opción", "el segundo reto es de otro formato")

	# Un toque inmediato sobre el reto nuevo no cuenta.
	var wrong := _wrong_choice(_exercise() as ChoiceExerciseData)
	await _click_at(_choice_cards()[wrong].get_global_rect().get_center())
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL, "el reto nuevo ignora un toque inmediato")
	await _wait_shield()
	await _click(_choice_cards()[wrong])
	_check(_feedback_state() == TriviaFeedback.State.WRONG, "pasado el instante, el reto responde")


func _walk_exit_and_resume() -> void:
	await _leave()
	await _frames()
	_check(_is_catalog_visible() and _lab.get_session() == null, "«Volver» sale de la zona desafío")
	_check(_point_text(0).contains("En curso") and _point_text(0).contains("reto 2 de 3"),
		"la zona desafío queda en curso con su siguiente reto")
	_check(_progress().get_completed_exercises(_level(), 0) == 1, "salir con un error no registra avance")

	await _reload_lab()
	_check(_point_text(0).contains("En curso"), "el avance sigue tras reabrir el laboratorio")
	await _open_point(0)
	_check(_lab.get_session().get_exercise_index() == 1, "reanuda desde el siguiente reto pendiente")
	_check(_header().get_progress_text() == "Reto 2 de 3", "la cabecera indica el reto reanudado")
	await _solve_and_continue()


func _walk_finish_first_point() -> void:
	_check(_round().get_title() == "Elige todas las que encajan", "el tercer reto se confirma con «Listo»")
	await _solve_current()
	await _screenshot("punto_02_ultimo_ejercicio")
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_is_catalog_visible(), "el último reto cierra la zona desafío")
	_check(_label_text("StatusLabel") == "Zona Desafío 1 completada.", "avisa que la zona desafío se completó")
	_check(_progress().get_point_state(_level(), 0) == State.COMPLETED, "la zona desafío queda completada")
	_check(_progress().count_completed_points(_level()) == 1, "un doble toque final completa una sola zona desafío")
	_check(_saved().is_point_completed(_level(), 0), "la zona desafío completada se guarda")
	_check(_point_text(1).contains("Disponible") and _point_text(2).contains("Bloqueada"),
		"se desbloquea solo la zona desafío siguiente")
	await _click(_point_buttons()[1])
	_check(_is_catalog_visible(), "el catálogo ignora un toque inmediato tras la zona desafío")
	await _screenshot("punto_03_completado")


func _walk_replay() -> void:
	_check(_point_text(0).contains("Toca para repetir"), "la zona desafío completada ofrece repetir")
	await _open_point(0)
	_check(_lab.get_session().is_replay(), "abre la zona desafío como repetición")
	_check(_header().get_progress_text() == "Reto 1 de 3", "la repetición empieza en el primero")
	await _solve_and_continue()
	_check(_lab.get_session().get_exercise_index() == 1, "la repetición avanza por la serie")
	_check(_progress().is_point_completed(_level(), 0) and _progress().get_completed_exercises(_level(), 0) == 0,
		"repetir no cambia el avance")
	await _leave()
	await _frames()
	_check(_is_catalog_visible(), "«Volver» sale de la repetición")
	_check(_point_text(0).contains("Completada"), "salir de la repetición conserva la zona desafío completada")


func _walk_second_point_wide() -> void:
	await _resize_window(WIDE_SIZE)
	await _open_point(1)
	_check(_header().get_caption() == "Nivel 1 · Zona Desafío 2", "abre la segunda zona desafío")
	_check_round_fits("zona desafío ancho")
	await _screenshot("punto_04_ancho")
	await _solve_and_continue()
	await _solve_and_continue()
	_check(_label_text("StatusLabel") == "Zona Desafío 2 completada.", "completa la segunda zona desafío")
	_check(_point_text(2).contains("Disponible"), "se desbloquea la tercera zona desafío")
	await _screenshot("punto_05_catalogo_ancho")
	await _resize_window(PORTRAIT_SIZE)


func _walk_clear_progress() -> void:
	await _dismiss_result()
	await _wait(TriviaLab.TAP_GUARD_SECONDS)
	var button := _lab.find_child("ClearProgressButton", true, false) as Button
	_scroll_to(button)
	await _frames()
	await _click(button)
	_check(_point_text(0).contains("Disponible") and _point_text(1).contains("Bloqueada"),
		"borrar el avance vuelve al inicio")
	_check(not FileAccess.file_exists(_progress_path()), "borra el archivo de avance de prueba")


# --- Ayudantes -----------------------------------------------------------------

func _open_point(point_index: int) -> void:
	await _dismiss_result()
	await _wait(TriviaLab.TAP_GUARD_SECONDS)
	var button := _point_buttons()[point_index]
	_scroll_to(button)
	await _frames()
	await _click(button)


## Resuelve el reto actual por su entrada normal.
func _solve_current() -> void:
	var exercise := _exercise()
	if exercise is SelectAllExerciseData:
		for option_index in (exercise as SelectAllExerciseData).correct_indices:
			await _click(_choice_cards()[option_index])
		await _press_primary()
	elif exercise is ChoiceExerciseData:
		await _click(_choice_cards()[(exercise as ChoiceExerciseData).correct_index])
	else:
		_check(false, "la prueba sabe resolver «%s»" % exercise.get_format_name())


func _solve_and_continue() -> void:
	await _solve_current()
	await _press_primary()
	await _frames()


func _wait_shield() -> void:
	var session := _lab.get_session()
	if session == null:
		return
	var shield := session.find_child("TapShield", true, false) as TapShield
	while shield.is_blocking():
		await get_tree().process_frame


## Simula cerrar y volver a abrir el juego con el mismo archivo de avance.
func _reload_lab() -> void:
	remove_child(_lab)
	_lab.queue_free()
	_add_lab()
	await _frames()


func _scroll_to(control: Control) -> void:
	(_lab.find_child("CatalogScroll", true, false) as ScrollContainer).ensure_control_visible(control)


func _level() -> LevelData:
	return _lab.practice_level


func _progress() -> ExpeditionProgress:
	return _lab.get_progress()


func _saved() -> ExpeditionProgress:
	return ProgressStore.new(_progress_path()).load_progress()


func _exercise() -> TriviaExerciseData:
	var session := _lab.get_session()
	return _level().get_point_for(session.get_point_index(), Difficulty.JUNIOR).get_exercise(session.get_exercise_index())


func _header() -> ScreenHeader:
	return _round().find_child("Header", true, false) as ScreenHeader


func _point_buttons() -> Array[Button]:
	var buttons: Array[Button] = []
	for child in _lab.find_child("PointList", true, false).get_children():
		if child is Button and not child.is_queued_for_deletion():
			buttons.append(child)
	return buttons


func _point_text(point_index: int) -> String:
	return _point_buttons()[point_index].text


func _wrong_choice(data: ChoiceExerciseData) -> int:
	return 0 if data.correct_index != 0 else 1
