extends FlowTestBase
## Recorre el juego con clics de ratón: portada, mapa general, las cinco vistas de nivel y las
## recompensas con la expedición de prueba. Comprueba los estados de niveles y puntos, los
## bloqueos, que los medallones queden sobre la ilustración visible en vertical y en ancho, la
## reanudación de un punto, «¡Punto completado!», la entrega única de cada pista, «¡Nuevo
## nivel!», el cuaderno, «¡Las cinco pistas!», la búsqueda del tesoro (mapa en fragmentos y
## lugar del cofre), el cofre, su mensaje, el resumen final, el avance tras cerrar el juego, los
## dobles toques y el botón de sonido.
## Ejecutar: godot --path . res://tests/game/game_flow_test.tscn

const GAME_SCENE: PackedScene = preload("res://scenes/game/game.tscn")
const TitleLogoScript = preload("res://scenes/title/title_logo.gd")
const TEST_PROGRESS_PATH := "user://test_progreso.json"
const TEST_SETTINGS_PATH := "user://test_ajustes.json"
const State := ExpeditionProgress.PointState
const LevelState := ExpeditionProgress.LevelState
const Look := MedalBadge.Look
## Un marcador debe ser cómodo de tocar (DESIGN.md §6, holgado en unidades lógicas).
const MIN_TOUCH := 96.0
const NextStep := PointCompleteScreen.NextStep
const Mark := PointTrack.Mark

var _game: GameFlow


func _setup() -> void:
	ProgressStore.new(TEST_PROGRESS_PATH).clear()
	GameSettings.new(TEST_SETTINGS_PATH).clear()
	await _open_game()


func _run() -> void:
	_check_data()
	_check_level_rules()
	_check_clue_rules()
	_check_treasure_rules()
	await _walk_title()
	await _walk_map_locked()
	await _walk_level_locked()
	await _walk_point_resume_and_finish()
	await _walk_reload()
	await _walk_next_point_from_reward()
	await _walk_level_completed()
	await _walk_clue_delivered_once()
	await _walk_notebook()
	await _walk_all_levels_layout()
	await _walk_wide()
	await _walk_treasure_unlocked()
	await _walk_treasure_search()
	await _walk_treasure_found()
	await _walk_sound()
	_cleanup()
	_run_finished = true


# --- Datos y reglas --------------------------------------------------------------

func _check_data() -> void:
	var expedition := _expedition()
	_check(expedition.is_valid(), "la expedición de prueba es válida")
	_check(expedition.get_level_count() == 5, "la expedición tiene cinco niveles")
	var titles: Array[String] = []
	for level in expedition.levels:
		titles.append(level.title)
		_check(String(level.id).begins_with("prueba_"), "el nivel %d se identifica como prueba" % level.number)
	_check(titles == ["Patio de las Alas", "Galería de la Tapa", "Terraza de las Tablas", "Sendero de los Brotes", "Dunas del Maná"],
		"los niveles siguen el orden aprobado")
	_check(expedition.get_level(0).point_positions[0] == Vector2(0.28, 0.73), "el Patio usa los centros de DESIGN.md")
	var level := LevelData.new()
	level.id = &"x"
	level.points = expedition.get_level(0).points.duplicate()
	level.background = expedition.get_level(0).background
	_check(not level.is_valid(), "un nivel con escenario necesita una posición por punto")
	level.point_positions = expedition.get_level(0).point_positions.duplicate()
	_check(level.is_valid(), "con las posiciones el nivel es válido")
	level.point_positions[0] = Vector2(1.2, 0.5)
	_check(not level.is_valid(), "una posición fuera de la ilustración no es válida")
	_check(expedition.get_level(0).get_caption() == "NIVEL 1 · REVERENCIA", "el subtítulo une número y tema")


func _check_level_rules() -> void:
	var expedition := _expedition()
	var progress := ExpeditionProgress.new()
	_check(progress.get_level_state(expedition, 0) == LevelState.AVAILABLE, "el primer nivel empieza disponible")
	_check(progress.get_level_state(expedition, 1) == LevelState.LOCKED, "el segundo nivel empieza bloqueado")
	_check(progress.get_next_point(expedition.get_level(0)) == 0, "el siguiente punto es el primero")
	_complete_points(progress, expedition.get_level(0), 4)
	_check(progress.get_next_point(expedition.get_level(0)) == 4, "el siguiente punto es el primero sin completar")
	_check(progress.get_level_state(expedition, 1) == LevelState.LOCKED, "con un punto pendiente el nivel sigue abierto")
	_complete_points(progress, expedition.get_level(0), 5)
	_check(progress.get_level_state(expedition, 0) == LevelState.COMPLETED, "con todos sus puntos el nivel se completa")
	_check(progress.get_next_point(expedition.get_level(0)) == -1, "un nivel completo no tiene siguiente punto")
	_check(progress.get_level_state(expedition, 1) == LevelState.AVAILABLE, "completar un nivel desbloquea el siguiente")
	_check(progress.get_level_state(expedition, 2) == LevelState.LOCKED, "solo se desbloquea el nivel siguiente")
	_check(progress.count_completed_levels(expedition) == 1, "cuenta los niveles completados")


func _check_clue_rules() -> void:
	var expedition := _expedition()
	_check(expedition.get_clue_region(0) == Rect2(0, 0.8, 1, 0.2) and expedition.get_clue_region(4) == Rect2(0, 0, 1, 0.2),
		"cada nivel entrega su franja del mapa, del campamento a la última zona")
	var symbols: Array[String] = []
	for level in expedition.levels:
		symbols.append(level.clue_name)
	_check(symbols == ["Querubines", "Propiciatorio", "Tablas de la Ley", "Vara de Aarón", "Maná"],
		"las pistas llevan los símbolos de los cinco niveles")
	var level := expedition.get_level(0)
	var saved_icon := level.clue_icon
	level.clue_icon = null
	_check(not expedition.is_valid(), "un nivel de la expedición necesita el símbolo de su pista")
	level.clue_icon = saved_icon

	var progress := ExpeditionProgress.new()
	_check(not progress.has_clue(level) and not progress.is_clue_pending(level), "sin completar el nivel no hay pista")
	_check(not progress.reveal_clue(level), "no se entrega una pista que no se ganó")
	_complete_points(progress, level, 5)
	_check(progress.has_clue(level) and progress.is_clue_pending(level), "al completar el nivel la pista espera su entrega")
	_check(progress.count_clues(expedition) == 1 and not progress.has_all_clues(expedition), "cuenta la pista ganada")
	_check(progress.reveal_clue(level) and not progress.is_clue_pending(level), "la pista se entrega")
	_check(not progress.reveal_clue(level), "la pista se entrega una sola vez")
	_check(progress.has_clue(level), "la pista entregada sigue en el cuaderno")

	var store := ProgressStore.new(TEST_PROGRESS_PATH)
	store.save(progress)
	var loaded := store.load_progress()
	_check(loaded.has_clue(level) and not loaded.is_clue_pending(level), "la entrega de la pista se guarda")
	var old_format := FileAccess.open(TEST_PROGRESS_PATH, FileAccess.WRITE)
	old_format.store_string(JSON.stringify({ "version": 1, "points": progress.to_dict() }))
	old_format.close()
	_check(store.load_progress().is_clue_pending(level), "un archivo sin pistas entregadas se lee y la pista queda por entregar")
	store.clear()


func _check_treasure_rules() -> void:
	var expedition := _expedition()
	var treasure := expedition.treasure
	_check(treasure != null and treasure.is_valid(5) and String(treasure.id).begins_with("prueba_"),
		"la búsqueda final de prueba es válida y se identifica como prueba")
	_check(treasure.spot_positions[treasure.treasure_spot] == Vector2(0.2, 0.7) and treasure.get_place_title() == "Los relieves de alas",
		"el cofre está en los relieves de alas del prototipo")
	var saved_order := treasure.tray_order
	treasure.tray_order = PackedInt32Array([0, 0, 1, 2, 3])
	_check(not treasure.is_valid(5) and not expedition.is_valid(), "la bandeja debe traer cada fragmento una vez")
	treasure.tray_order = saved_order
	_check(expedition.is_valid(), "la expedición vuelve a ser válida")

	var puzzle := MapPuzzle.for_expedition(expedition)
	_check(range(5).map(func(slot: int) -> int: return puzzle.get_solution_piece(slot)) == [4, 3, 2, 1, 0],
		"el mapa va de las Dunas (arriba) al campamento (abajo), como las franjas de las pistas")
	_check(not puzzle.touch_slot(0), "sin pieza elegida un espacio vacío no cambia")
	puzzle.select_piece(4)
	_check(puzzle.get_selected_piece() == 4, "se elige una pieza")
	puzzle.select_piece(4)
	_check(puzzle.get_selected_piece() == MapPuzzle.EMPTY, "tocar la pieza elegida la suelta")
	puzzle.select_piece(3)
	puzzle.touch_slot(0)
	_check(puzzle.get_slot_piece(0) == 3 and puzzle.get_selected_piece() == MapPuzzle.EMPTY and puzzle.count_placed() == 1,
		"una pieza elegida se pone en el espacio tocado")
	puzzle.select_piece(4)
	puzzle.touch_slot(0)
	_check(puzzle.get_slot_piece(0) == 4 and not puzzle.is_piece_placed(3), "una pieza sobre otra la devuelve a la bandeja")
	puzzle.select_piece(4)
	puzzle.touch_slot(1)
	_check(puzzle.get_slot_piece(0) == MapPuzzle.EMPTY and puzzle.get_slot_piece(1) == 4, "una pieza puesta se recoloca")
	puzzle.touch_slot(1)
	_check(puzzle.get_selected_piece() == 4 and puzzle.count_placed() == 0, "sin pieza elegida, tocar un espacio lleno levanta su pieza")
	for slot in 5:
		puzzle.select_piece([3, 4, 2, 1, 0][slot])
		puzzle.touch_slot(slot)
	_check(puzzle.is_full() and not puzzle.is_solved() and puzzle.find_wrong_slot() == 0, "encuentra el primer espacio equivocado")
	puzzle.select_piece(4)
	puzzle.touch_slot(0)
	puzzle.select_piece(3)
	puzzle.touch_slot(1)
	_check(puzzle.is_solved(), "con cada pieza en su espacio el mapa queda unido")

	var progress := ExpeditionProgress.new()
	_check(not progress.find_treasure(expedition) and not progress.is_treasure_found(), "sin las cinco pistas no se encuentra el tesoro")
	for level in expedition.levels:
		_complete_points(progress, level, level.get_point_count())
	_check(progress.find_treasure(expedition) and progress.is_treasure_found(), "con las cinco pistas se encuentra el tesoro")
	_check(not progress.find_treasure(expedition), "el tesoro se encuentra una sola vez")
	var store := ProgressStore.new(TEST_PROGRESS_PATH)
	store.save(progress)
	_check(store.load_progress().is_treasure_found(), "el tesoro encontrado se guarda")
	var old_format := FileAccess.open(TEST_PROGRESS_PATH, FileAccess.WRITE)
	old_format.store_string(JSON.stringify({ "version": 2, "points": progress.to_dict(), "revealed_clues": [] }))
	old_format.close()
	var loaded := store.load_progress()
	_check(not loaded.is_treasure_found() and loaded.has_all_clues(expedition), "un archivo anterior se lee con el tesoro por encontrar")
	store.clear()


# --- Recorrido -------------------------------------------------------------------

func _walk_title() -> void:
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE, "el juego empieza en la portada")
	var logo := _find(&"Logo") as TitleLogoScript
	_check(logo != null, "la portada usa la composición animada del logo")
	_check(logo.get_title_art().texture.resource_path.ends_with("logo-titulo.webp"), "la portada muestra el título original")
	_check(logo.get_ribbon_art().texture.resource_path.ends_with("logo-cinta.webp"), "la portada muestra la cinta del lema")
	var boy := logo.get_boy()
	var girl := logo.get_girl()
	_check(boy.base_texture.resource_path.ends_with("explorador-nino-base.webp") and boy.get_bone_count() >= 6 and boy.is_animating(),
		"el niño explorador se anima con Skeleton2D de 6+ huesos y AnimationPlayer")
	_check(girl.base_texture.resource_path.ends_with("exploradora-nina-base.webp") and girl.get_bone_count() >= 6 and girl.is_animating(),
		"la niña exploradora se anima con Skeleton2D de 6+ huesos y AnimationPlayer")
	_check(not is_equal_approx(boy.get_animation_player().current_animation_position, girl.get_animation_player().current_animation_position),
		"los dos exploradores están desfasados")
	_check_title_logo_layout(logo, "portada vertical")
	_check_inside_screen(_find(&"PlayButton") as Control, "portada: «¡A explorar!»")
	await _screenshot("juego_00_portada")

	# Comprueba que los huesos se mueven realmente y que ambos recorren todos los estados de parpadeo (0..3).
	var boy_head_start := boy.get_bone("Head").rotation
	var girl_mag_start := girl.get_bone("Magnifier").rotation
	var boy_seen := {}
	var girl_seen := {}
	var boy_moved := false
	var girl_moved := false
	for _tick in 150:
		boy_seen[boy.get_current_blink_frame()] = true
		girl_seen[girl.get_current_blink_frame()] = true
		if absf(boy.get_bone("Head").rotation - boy_head_start) > 0.005:
			boy_moved = true
		if absf(girl.get_bone("Magnifier").rotation - girl_mag_start) > 0.01:
			girl_moved = true
		boy.advance(0.035)
		girl.advance(0.035)
	_check(boy_moved and girl_moved, "los huesos Head (niño) y Magnifier (niña) se animan en tiempo real")
	_check(boy_seen.size() == 4 and girl_seen.size() == 4, "ambos exploradores recorren los 4 estados de parpadeo (0..3)")

	# Captura un instante real del AnimationPlayer con gesto intermedio + niño cerrado (2) y niña semicerrada (1).
	boy.get_animation_player().seek(1.1, true)
	girl.get_animation_player().seek(1.2, true)
	boy.set_blink_for_preview(2)
	girl.set_blink_for_preview(1)
	await _frames(2)
	await _screenshot("juego_00b_portada_parpadeo")
	boy.clear_blink_preview()
	girl.clear_blink_preview()

	await _click(_find(&"HelpButton") as Control)
	_check(_dialog().is_open() and _dialog().get_title() == "¡Exploradores!", "«Cómo jugar» abre el aviso de instrucciones")
	await _screenshot("juego_01_como_jugar")
	await _close_dialog()

	await _wait_shield()
	_double_click(_find(&"PlayButton") as Control)
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "«¡A explorar!» abre el mapa")
	_check(not _dialog().is_open(), "el segundo toque no toca nada en el mapa")


func _check_title_logo_layout(logo: TitleLogoScript, context: String) -> void:
	var shown := logo.get_shown_rect()
	var expected_ratio := TitleLogoScript.REFERENCE_SIZE.x / TitleLogoScript.REFERENCE_SIZE.y
	var actual_ratio := shown.size.x / maxf(shown.size.y, 1.0)
	_check(absf(actual_ratio - expected_ratio) < 0.01, "%s: el logo conserva su proporción" % context)
	_check_inside_screen(logo.get_title_art(), "%s: título" % context)
	_check_inside_screen(logo.get_boy(), "%s: explorador" % context)
	_check_inside_screen(logo.get_girl(), "%s: exploradora" % context)
	_check_inside_screen(logo.get_ribbon_art(), "%s: cinta" % context)
	var play_button := _find(&"PlayButton") as Control
	_check(logo.get_boy().get_global_rect().end.y <= play_button.get_global_rect().position.y + 1.0
		and logo.get_girl().get_global_rect().end.y <= play_button.get_global_rect().position.y + 1.0,
		"%s: los exploradores no tapan el botón principal" % context)


func _walk_map_locked() -> void:
	var map := _map()
	_check(map.get_header().get_title() == "Mapa de la aventura", "el mapa tiene su título")
	_check(map.get_header().get_progress_text() == "0 de 5 niveles", "el mapa empieza con 0 de 5 niveles")
	_check(map.get_marker(0).get_look() == Look.AVAILABLE and map.get_marker(0).get_status_text() == "Nivel 1 · Disponible",
		"el nivel 1 está disponible")
	_check(map.get_marker(0).get_medal().is_number_visible(), "el medallón disponible muestra su número")
	var all_locked := true
	for level_index in range(1, 5):
		all_locked = all_locked and map.get_marker(level_index).get_look() == Look.LOCKED
	_check(all_locked and map.get_marker(1).get_status_text() == "Nivel 2 · Bloqueado", "los demás niveles están bloqueados")
	_check(not map.get_marker(1).get_medal().is_number_visible(), "el medallón bloqueado muestra el candado sin número")
	_check(map.get_notebook_button().get_detail() == "0 de 5 pistas", "el cuaderno muestra 0 de 5 pistas")
	_check(map.get_treasure_button().look == FooterAction.Look.NEUTRAL and map.get_treasure_button().get_detail() == "Bloqueado",
		"el tesoro final empieza bloqueado")
	_check_map_layout("mapa vertical")
	await _screenshot("juego_02_mapa")

	await _click(map.get_marker(1))
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "un nivel bloqueado no se abre")
	_check(_dialog().is_open() and _dialog().get_title() == "Galería de la Tapa"
		and _dialog().get_text().contains("nivel 1"), "explica qué nivel hay que completar")
	await _screenshot("juego_03_nivel_bloqueado")
	await _close_dialog()
	await _click(map.get_notebook_button())
	var notebook := _notebook()
	_check(notebook != null and notebook.get_count_text() == "0 de 5 pistas", "«Mi cuaderno» abre el cuaderno con 0 de 5 pistas")
	_check(_row_clues(notebook) == [false, false, false, false, false], "las cinco pistas están por encontrar")
	_check(notebook.get_rows()[0].get_fragment().locked and notebook.get_rows()[0].get_clue_name() == "Querubines",
		"una pista que falta se ve tenue y nombra su símbolo")
	_check(notebook.get_primary_button().disabled and notebook.get_treasure_panel().get_title() == "Tesoro final bloqueado"
		and notebook.get_treasure_panel().get_text() == "Faltan 5 pistas para descubrirlo.", "el tesoro está bloqueado y dice cuántas faltan")
	_check_reward_layout(notebook, "cuaderno vacío")
	await _screenshot("juego_02b_cuaderno_vacio")
	await _click(notebook.get_rows()[0])
	_check(_dialog().get_title() == "Pista bloqueada" and _dialog().get_text() == "Completa Patio de las Alas para encontrarla.",
		"una pista que falta explica dónde encontrarla")
	await _close_dialog()
	await _click(notebook.get_secondary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "«Mapa» vuelve al mapa")
	map = _map()
	await _click(map.get_treasure_button())
	_check(_dialog().get_title() == "Tesoro final" and _dialog().get_text().begins_with("Reúne"), "el tesoro pide las cinco pistas")
	_check(_dialog().get_text().ends_with("Te faltan 5."), "el tesoro dice cuántas pistas faltan")
	await _close_dialog()

	await _click(map.get_header().find_child("LeftButton", true, false) as Control)
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE, "«Volver» del mapa lleva a la portada")
	await _click(_find(&"PlayButton") as Control)
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "se vuelve a entrar al mapa")


func _walk_level_locked() -> void:
	await _wait_shield()
	_double_click(_map().get_marker(0))
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "el nivel 1 se abre desde el mapa")
	var view := _level_view()
	_check(view.get_level() == _expedition().get_level(0), "abre el Patio de las Alas")
	_check(view.get_board().texture.resource_path.ends_with("patio-de-las-alas.webp"), "usa el fondo aprobado del Patio")
	_check(view.get_header().get_caption() == "NIVEL 1 · REVERENCIA" and view.get_header().get_title() == "Patio de las Alas",
		"la cabecera dice nivel, tema y nombre")
	_check(view.get_header().get_progress_text() == "0 de 5 puntos", "el nivel empieza con 0 de 5 puntos")
	_check(_point_looks(view) == [Look.AVAILABLE, Look.LOCKED, Look.LOCKED, Look.LOCKED, Look.LOCKED],
		"el punto 1 está disponible y los demás bloqueados")
	_check(view.get_clue_button().look == FooterAction.Look.NEUTRAL and view.get_clue_button().has_badge()
		and view.get_clue_button().get_detail() == "Bloqueada", "la pista del nivel empieza bloqueada con candado")
	_check(view.get_play_button().get_title() == "¡A explorar!" and view.get_play_button().get_detail() == "Punto 1",
		"la acción principal invita a explorar el punto 1")
	_check(_game.get_dialog().is_open() == false, "el segundo toque no abre un punto")
	_check_level_layout(view, "nivel 1 vertical")
	await _screenshot("juego_04_nivel_1")

	await _click(view.get_marker(2))
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and _dialog().get_title() == "Punto 3"
		and _dialog().get_text().contains("punto 2"), "un punto bloqueado explica qué completar")
	await _close_dialog()
	await _click(view.get_clue_button())
	_check(_dialog().get_text().begins_with("Completa los 5 puntos"), "la pista bloqueada pide los cinco puntos")
	await _close_dialog()


func _walk_point_resume_and_finish() -> void:
	await _wait_shield()
	_double_click(_level_view().get_marker(0))
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT, "el medallón disponible abre el punto")
	_check(_session().get_point_index() == 0 and _session().get_exercise_index() == 0, "empieza en el primer ejercicio")
	_check(_round().find_child("Header", true, false).get_caption() == "Nivel 1 · Punto 1", "la ronda se ubica en el nivel")
	await _solve_and_continue()
	_check(_session().get_exercise_index() == 1, "avanza al segundo ejercicio")
	await _click(_round().find_child("LeftButton", true, false) as Control)
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "«Volver» del punto lleva al nivel")
	var view := _level_view()
	_check(view.get_marker(0).get_state() == State.IN_PROGRESS and view.get_marker(0).get_look() == Look.CURRENT
		and view.get_marker(0).get_status_text() == "En curso", "el punto queda en curso con su resplandor")
	_check(view.get_play_button().get_title() == "¡Continuar!" and view.get_play_button().get_detail() == "Punto 1",
		"la acción principal invita a continuar el punto")
	await _screenshot("juego_05_punto_en_curso")

	await _wait_shield()
	_double_click(view.get_play_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT and _session().get_exercise_index() == 1,
		"«¡Continuar!» reanuda en el ejercicio pendiente")
	await _solve_and_continue()
	await _solve_and_continue()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT_DONE, "al completar el punto aparece «¡Punto completado!»")
	var done := _point_done()
	_check(done.get_header().get_title() == "¡Punto completado!" and done.get_header().get_caption() == "NIVEL 1 · PUNTO 1",
		"la cabecera ubica el punto completado")
	_check(done.get_hero_title() == "¡Gran trabajo!" and done.get_hero_text() == "Resolviste los ejercicios del punto 1.",
		"felicita por el punto")
	var panels := done.get_panels()
	_check(panels[0].get_text() == "3 de 3 · ¡Lo lograste!" and panels[0].has_mark(), "cuenta los ejercicios resueltos")
	_check(panels[1].get_title() == "Patio de las Alas" and panels[1].get_text() == "1 de 5 puntos completados",
		"muestra el avance del nivel")
	_check(done.get_point_track().get_marks() == [Mark.DONE, Mark.NEXT, Mark.PENDING, Mark.PENDING, Mark.PENDING],
		"la fila de puntos marca el completado y el siguiente")
	_check(done.get_next_step() == NextStep.NEXT_POINT and panels[2].get_text() == "Punto 2 · Continúa la expedición."
		and done.get_primary_button().get_title() == "¡Continuar!", "anuncia el siguiente punto")
	_check(done.get_secondary_button().get_title() == "Volver al nivel", "ofrece volver al nivel")
	_check(_saved().is_point_completed(_level(0), 0), "el punto ya está guardado al mostrar la recompensa")
	_check_reward_layout(done, "punto completado")
	await _screenshot("juego_06a_punto_completado")
	await _wait_shield()
	_double_click(done.get_secondary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "«Volver al nivel» lleva al nivel")
	view = _level_view()
	_check(_point_looks(view).slice(0, 3) == [Look.COMPLETED, Look.AVAILABLE, Look.LOCKED],
		"el punto 1 queda completado y se desbloquea el 2")
	_check(view.get_header().get_progress_text() == "1 de 5 puntos" and view.get_header().get_steps().filled == 1,
		"la cabecera cuenta el punto completado")
	_check(view.get_play_button().get_title() == "¡A explorar!" and view.get_play_button().get_detail() == "Punto 2",
		"la acción principal pasa al punto 2")
	_check(not _dialog().is_open() and _game.get_screen_kind() == GameFlow.Screen.LEVEL,
		"el segundo toque no abre nada en el nivel")
	await _screenshot("juego_06_punto_completado")


func _walk_reload() -> void:
	await _reopen_game()
	await _click(_find(&"PlayButton") as Control)
	await _click(_map().get_marker(0))
	_check(_point_looks(_level_view()).slice(0, 2) == [Look.COMPLETED, Look.AVAILABLE], "el avance sigue tras cerrar el juego")


## Desde «¡Punto completado!», «¡Continuar!» abre el siguiente punto.
func _walk_next_point_from_reward() -> void:
	await _click(_level_view().get_marker(1))
	await _solve_and_continue()
	await _solve_and_continue()
	var done := _point_done()
	_check(done != null and done.get_header().get_caption() == "NIVEL 1 · PUNTO 2", "el punto 2 termina en su recompensa")
	_check(done.get_point_track().get_marks().slice(0, 3) == [Mark.DONE, Mark.DONE, Mark.NEXT], "la fila marca dos puntos")
	await _wait_shield()
	_double_click(done.get_primary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT and _session().get_point_index() == 2
		and _session().get_exercise_index() == 0, "«¡Continuar!» abre el punto 3 desde su primer ejercicio")
	await _wait_shield()
	_check(_session().get_exercise_index() == 0, "el segundo toque no resuelve nada en el punto nuevo")
	await _click(_round().find_child("LeftButton", true, false) as Control)
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "se sale del punto 3 al nivel")


## Completa el nivel 1 jugando su último ejercicio: entrega de la pista y nuevo nivel.
func _walk_level_completed() -> void:
	var level := _level(0)
	_complete_points(_game.get_progress(), level, 4)
	_game.get_progress().record_exercise(level, 4, 0)
	_save()
	_game.show_level(0)
	await _click(_level_view().get_play_button())
	_check(_session().get_point_index() == 4 and _session().get_exercise_index() == 1, "se juega el último ejercicio del nivel")
	await _solve_and_continue()
	var done := _point_done()
	_check(done != null and done.get_next_step() == NextStep.CLUE, "el último punto anuncia la pista")
	var clue_panel := done.get_panels()[2]
	_check(clue_panel.get_title() == "¡Tu pista está lista!" and clue_panel.get_image() == PointCompleteScreen.SCROLL_IMAGE
		and done.get_primary_button().get_title() == "¡Ver pista!", "invita a ver la pista")
	_check(done.get_point_track().get_marks().all(func(mark: Mark) -> bool: return mark == Mark.DONE),
		"los cinco puntos quedan completados")
	_check(_saved().is_clue_pending(level), "la pista está ganada y aún sin entregar")
	await _screenshot("juego_07a_ultimo_punto")

	await _wait_shield()
	_double_click(done.get_primary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL_DONE, "«¡Ver pista!» abre «¡Nivel completado!»")
	var complete := _game.get_screen() as LevelCompleteScreen
	_check(complete.get_header().get_caption() == "NIVEL 1 · REVERENCIA" and complete.get_hero_title() == "¡Encontraste una pista!"
		and complete.get_hero_text() == "Completaste Patio de las Alas.", "celebra la pista del nivel")
	var fragment := complete.get_fragment()
	_check(fragment.texture == _expedition().map_background and fragment.region == _expedition().get_clue_region(0)
		and fragment.symbol == level.clue_icon and not fragment.locked, "muestra el fragmento del mapa con su símbolo")
	_check(_art_keeps_ratio_in(fragment), "el fragmento no deforma el mapa")
	_check(is_equal_approx(fragment.rotation_degrees, LevelCompleteScreen.FRAGMENT_TILT_DEGREES), "el fragmento va inclinado")
	_check(complete.get_panels()[0].get_title() == "Fragmento de Querubines"
		and complete.get_panels()[0].get_text() == "¡Ya está guardado en tu cuaderno!", "nombra la pista y dice que está guardada")
	_check(complete.get_panels()[1].get_text() == "Se desbloqueó Galería de la Tapa.", "anuncia el nivel desbloqueado")
	_check(complete.get_primary_button().get_title() == "¡Continuar!" and complete.get_secondary_button().get_title() == "Mi cuaderno",
		"ofrece continuar o abrir el cuaderno")
	_check(not _saved().is_clue_pending(level) and _saved().has_clue(level), "la entrega queda guardada")
	_check_inside_screen(fragment, "el fragmento")
	_check_reward_layout(complete, "nivel completado")
	await _screenshot("juego_07b_pista")

	await _wait_shield()
	_double_click(complete.get_primary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL_UNLOCKED, "«¡Continuar!» anuncia el nuevo nivel")
	var unlocked := _game.get_screen() as LevelUnlockedScreen
	_check(unlocked.get_header().get_title() == "¡Nuevo nivel!" and unlocked.get_hero_text() == "Ahora puedes explorar Galería de la Tapa.",
		"nombra el nivel que se abre")
	_check(unlocked.get_preview().texture == _level(1).background and unlocked.get_badge_text() == "Nivel 2 disponible",
		"muestra la ilustración del nivel 2")
	_check(unlocked.get_panels()[0].get_title() == "1 de 5 pistas", "cuenta las pistas reunidas")
	_check(unlocked.get_collection().get_found() == [true, false, false, false, false], "la colección marca la pista del nivel 1")
	_check_reward_layout(unlocked, "nuevo nivel")
	await _screenshot("juego_07c_nuevo_nivel")
	await _click(unlocked.get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and _level_view().get_level() == _level(1),
		"«¡Explorar nivel!» abre el nivel 2")
	_check(_level_view().get_board().texture.resource_path.ends_with("mapa-galeria.webp"), "usa el fondo de la Galería")
	await _click(_level_view().get_header().find_child("LeftButton", true, false) as Control)
	var map := _map()
	_check(map.get_marker(0).get_status_text() == "Nivel 1 · Completado" and map.get_marker(0).get_look() == Look.COMPLETED,
		"el mapa marca el nivel 1 completado")
	_check(map.get_marker(1).get_look() == Look.AVAILABLE and map.get_marker(2).get_look() == Look.LOCKED,
		"se desbloquea el nivel 2")
	_check(map.get_header().get_progress_text() == "1 de 5 niveles" and map.get_notebook_button().get_detail() == "1 de 5 pistas",
		"el mapa cuenta el nivel y la pista")
	await _screenshot("juego_08_mapa_nivel_2")


## Una pista entregada se consulta, pero no se vuelve a entregar: ni al repetir un punto ni al
## volver a abrir el juego.
func _walk_clue_delivered_once() -> void:
	await _click(_map().get_marker(0))
	var view := _level_view()
	_check(view.get_clue_button().look == FooterAction.Look.GREEN and view.get_clue_button().get_detail() == "Disponible"
		and view.get_play_button().get_title() == "¡Ver pista!", "el nivel completo ofrece ver su pista")
	await _screenshot("juego_09a_nivel_completado")
	await _click(view.get_play_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and _dialog().is_open() and _dialog().get_title() == "Querubines",
		"«¡Ver pista!» muestra la pista ya entregada, sin volver a entregarla")
	var fragment := _dialog().get_extra() as ClueFragment
	_check(fragment != null and fragment.region == _expedition().get_clue_region(0), "el aviso muestra el fragmento")
	await _screenshot("juego_09b_consulta_pista")
	await _close_dialog()

	await _click(view.get_marker(0))
	_check(_session().is_replay(), "un punto completado se repite")
	for exercise in 3:
		await _solve_and_continue()
	var done := _point_done()
	_check(done != null and done.get_next_step() == NextStep.LEVEL, "al repetir el punto no se vuelve a entregar la pista")
	_check(done.get_panels()[2].get_title() == "Nivel completado" and done.get_primary_button().get_title() == "¡Continuar!",
		"recuerda que el nivel ya está completo")
	await _click(done.get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "«¡Continuar!» vuelve al nivel")

	await _reopen_game()
	await _click(_find(&"PlayButton") as Control)
	await _click(_map().get_marker(0))
	await _click(_level_view().get_clue_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and _dialog().get_title() == "Querubines",
		"tras cerrar el juego la pista sigue entregada")
	await _close_dialog()
	await _click(_level_view().get_header().find_child("LeftButton", true, false) as Control)


func _walk_notebook() -> void:
	await _click(_map().get_notebook_button())
	var notebook := _notebook()
	_check(notebook.get_count_text() == "1 de 5 pistas" and _row_clues(notebook) == [true, false, false, false, false],
		"el cuaderno tiene la pista del nivel 1")
	_check(not notebook.get_rows()[0].get_fragment().locked and notebook.get_rows()[1].get_fragment().locked,
		"la pista obtenida se ve con su símbolo y las demás tenues")
	_check(notebook.get_treasure_panel().get_text() == "Faltan 4 pistas para descubrirlo." and notebook.get_primary_button().disabled,
		"el tesoro sigue bloqueado")
	_check_reward_layout(notebook, "cuaderno con una pista")
	await _screenshot("juego_09c_cuaderno")
	await _click(notebook.get_rows()[0])
	_check(_dialog().get_title() == "Querubines" and _dialog().get_text() == "Pista obtenida en Patio de las Alas. Puedes usarla en la búsqueda final."
		and _dialog().get_extra() is ClueFragment, "tocar una pista obtenida la muestra")
	await _close_dialog()
	await _click(notebook.get_rows()[2])
	_check(_dialog().get_text() == "Completa Terraza de las Tablas para encontrarla.", "tocar una pista que falta dice dónde está")
	await _close_dialog()
	await _click(notebook.get_header().find_child("LeftButton", true, false) as Control)
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "«Volver» del cuaderno lleva al mapa")


## Cada nivel con su fondo y sus cinco medallones en la parte visible de la ilustración.
func _walk_all_levels_layout() -> void:
	for level_index in 5:
		_game.show_level(level_index)
		await _wait_shield()
		_check_level_layout(_level_view(), "nivel %d vertical" % (level_index + 1))
		await _screenshot("juego_10_nivel_%d" % (level_index + 1))


func _walk_wide() -> void:
	await _resize_window(WIDE_SIZE)
	var column := _game.find_child("Column", true, false) as Control
	_check(absf(column.get_global_rect().get_center().x - get_viewport().get_visible_rect().get_center().x) < 1.0
		and column.size.x <= 720.5, "la columna de juego queda centrada en ventana ancha")
	_game.show_level(0)
	await _wait_shield()
	_check_level_layout(_level_view(), "nivel 1 ancho")
	await _screenshot("juego_11_nivel_ancho")
	_game.show_map()
	await _wait_shield()
	_check_map_layout("mapa ancho")
	await _screenshot("juego_12_mapa_ancho")
	_game.show_notebook()
	await _wait_shield()
	_check_reward_layout(_notebook(), "cuaderno ancho")
	await _screenshot("juego_12b_cuaderno_ancho")
	_game.show_title()
	await _wait_shield()
	_check_title_logo_layout(_find(&"Logo") as TitleLogoScript, "portada ancha")
	_check_inside_screen(_find(&"PlayButton") as Control, "portada ancha: «¡A explorar!»")
	await _screenshot("juego_13_portada_ancha")
	await _resize_window(PORTRAIT_SIZE)


## Las demás pistas, con la última ganada pero sin entregar (como si se hubiera cerrado el juego
## antes de verla): la vista del nivel la entrega y se abre «¡Las cinco pistas!».
func _walk_treasure_unlocked() -> void:
	for level in _expedition().levels:
		_complete_points(_game.get_progress(), level, level.get_point_count())
	for level_index in 4:
		_game.get_progress().reveal_clue(_level(level_index))
	_save()
	_game.show_map()
	await _wait_shield()
	var map := _map()
	_check(map.get_header().get_progress_text() == "5 de 5 niveles" and map.get_notebook_button().get_detail() == "5 de 5 pistas",
		"el mapa cuenta los cinco niveles y las cinco pistas")
	_check(map.get_treasure_button().look == FooterAction.Look.GOLD and map.get_treasure_button().get_detail() == "Disponible",
		"con las cinco pistas el tesoro final se vuelve dorado")
	await _screenshot("juego_14_mapa_completo")

	await _click(map.get_marker(4))
	await _click(_level_view().get_play_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL_DONE, "una pista sin entregar se entrega desde la vista del nivel")
	var complete := _game.get_screen() as LevelCompleteScreen
	_check(complete.get_panels()[0].get_title() == "Fragmento de Maná" and complete.get_fragment().region == _expedition().get_clue_region(4),
		"entrega el fragmento de las Dunas")
	_check(complete.get_panels()[1].get_text() == "Las cinco pistas abren la búsqueda final."
		and complete.get_primary_button().get_title() == "¡Buscar tesoro!", "la última pista abre la búsqueda final")
	await _screenshot("juego_15_ultima_pista")
	await _click(complete.get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.CLUES_READY, "aparece «¡Las cinco pistas!»")
	var ready := _game.get_screen() as CluesReadyScreen
	_check(ready.get_header().get_title() == "¡Las cinco pistas!" and ready.get_hero_title() == "¡Ya puedes buscar el tesoro!",
		"anuncia la búsqueda del tesoro")
	_check(ready.get_collection().get_found() == [true, true, true, true, true], "la colección está completa")
	_check(ready.get_panels()[1].get_title() == "5 de 5 pistas encontradas", "el cuaderno está completo")
	_check_reward_layout(ready, "cinco pistas")
	await _screenshot("juego_16_cinco_pistas")
	await _click(ready.get_secondary_button())
	var notebook := _notebook()
	_check(notebook.get_count_text() == "5 de 5 pistas" and not notebook.get_primary_button().disabled
		and notebook.get_treasure_panel().get_title() == "¡La búsqueda te espera!", "el cuaderno completo habilita la búsqueda")
	_check(notebook.get_primary_button().get_title() == "Buscar tesoro", "el cuaderno ofrece «Buscar tesoro»")
	await _screenshot("juego_17_cuaderno_completo")
	await _click(notebook.get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.TREASURE_SEARCH, "el cuaderno lleva a la búsqueda del tesoro")
	await _click(_header_back())
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "«Volver» de la búsqueda lleva al mapa")
	await _click(_map().get_treasure_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.TREASURE_SEARCH, "el tesoro final del mapa lleva a la búsqueda")
	_game.show_clues_ready()
	await _wait_shield()
	await _click((_game.get_screen() as CluesReadyScreen).get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.TREASURE_SEARCH, "«¡Buscar tesoro!» abre la búsqueda del tesoro")


func _walk_sound() -> void:
	_game.show_title()
	await _wait_shield()
	var master := AudioServer.get_bus_index(&"Master")
	_check(_game.get_settings().sound_enabled and not AudioServer.is_bus_mute(master), "el sonido empieza activado")
	var sound := _find(&"SoundButton") as Button
	await _click(sound)
	_check(not _game.get_settings().sound_enabled and AudioServer.is_bus_mute(master), "el botón de sonido silencia el juego")
	_check(sound.icon == ScreenSound.SOUND_OFF_ICON, "el botón muestra el sonido desactivado")
	_check(not GameSettings.load_from(TEST_SETTINGS_PATH).sound_enabled, "el ajuste de sonido se guarda")
	await _click(_find(&"PlayButton") as Control)
	var right := _map().get_header().find_child("RightButton", true, false) as Button
	_check(right.icon == ScreenSound.SOUND_OFF_ICON, "el mapa muestra el mismo ajuste de sonido")
	await _reopen_game()
	_check(not _game.get_settings().sound_enabled and (_find(&"SoundButton") as Button).icon == ScreenSound.SOUND_OFF_ICON,
		"el ajuste de sonido sigue tras cerrar el juego")
	await _click(_find(&"SoundButton") as Control)
	_check(_game.get_settings().sound_enabled and not AudioServer.is_bus_mute(master), "el botón vuelve a activar el sonido")


func _cleanup() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), false)
	ProgressStore.new(TEST_PROGRESS_PATH).clear()
	GameSettings.new(TEST_SETTINGS_PATH).clear()


## Une los fragmentos con errores, recolocaciones y dobles toques, y busca el lugar del cofre.
func _walk_treasure_search() -> void:
	var search := _search()
	var board := search.get_board()
	_check(search.get_header().get_title() == "Búsqueda del tesoro" and search.get_header().get_progress_text() == "0 de 5 fragmentos",
		"la búsqueda empieza sin fragmentos puestos")
	_check(search.get_pieces().map(func(piece: PuzzlePiece) -> int: return piece.piece) == [2, 4, 0, 3, 1],
		"la bandeja trae los cinco fragmentos en el orden de los datos")
	_check(search.get_primary_button().get_title() == "Listo" and search.get_primary_button().disabled, "«Listo» espera las cinco piezas")
	_check(search.get_prompt() == "Toca una pieza y después su lugar en el mapa.", "la consigna explica cómo unir el mapa")
	_check(absf(board.size.x / board.size.y - 992.0 / 1585.0) < 0.01, "el mapa en fragmentos conserva la proporción del mapa general")
	_check(board.get_slots().all(func(slot: PuzzleSlot) -> bool: return slot.size.y >= MIN_TOUCH),
		"los espacios son cómodos de tocar")
	_check(search.get_pieces().all(func(piece: PuzzlePiece) -> bool: return piece.size.y >= MIN_TOUCH - 0.5),
		"las piezas son cómodas de tocar")
	_check_reward_layout(search, "búsqueda")
	await _screenshot("juego_18_busqueda")

	await _click(search.get_piece_button(3))
	_check(search.get_puzzle().get_selected_piece() == 3 and search.get_piece_button(3).selected, "tocar una pieza la elige")
	_check(board.get_slots().all(func(slot: PuzzleSlot) -> bool: return slot.mark == PuzzleSlot.Mark.HINT),
		"con una pieza elegida los espacios vacíos se marcan")
	_check(search.get_status_panel().get_text() == "Fragmento elegido. Ahora toca un espacio del mapa.", "el panel pide tocar un espacio")
	await _screenshot("juego_19_pieza_elegida")
	await _click(board.get_slots()[0])
	_check(search.get_puzzle().get_slot_piece(0) == 3 and search.get_header().get_progress_text() == "1 de 5 fragmentos",
		"la pieza queda en el espacio tocado")
	_check(board.get_slots()[0].get_fragment().visible and board.get_slots()[0].get_fragment().region == _expedition().get_clue_region(3),
		"el espacio muestra el tramo del mapa de la pieza")
	_double_click(board.get_slots()[0])
	await _frames()
	_check(search.get_puzzle().get_slot_piece(0) == 3, "un doble toque en el espacio no levanta la pieza recién puesta")
	await _wait_press_guard()
	await _click(board.get_slots()[0])
	_check(search.get_puzzle().get_slot_piece(0) == MapPuzzle.EMPTY and search.get_puzzle().get_selected_piece() == 3,
		"tocar un espacio lleno levanta su pieza para recolocarla")
	await _click(board.get_slots()[1])
	await _place(search, 4, 0)
	await _place(search, 2, 2)
	await _place(search, 1, 3)
	_check(search.get_primary_button().disabled, "con cuatro piezas «Listo» sigue desactivado")
	await _place(search, 0, 4)
	_check(not search.get_primary_button().disabled and search.get_primary_button().look == FooterAction.Look.GOLD,
		"con las cinco piezas se activa «Listo»")
	# Para equivocarse, intercambia las dos primeras.
	await _place(search, 3, 0)
	await _place(search, 4, 1)
	await _click(search.get_primary_button())
	_check(search.get_stage() == TreasureSearchScreen.Stage.ASSEMBLE and search.get_wrong_slot() == 0
		and board.get_slots()[0].mark == PuzzleSlot.Mark.WRONG, "«Listo» marca el primer espacio equivocado")
	_check(search.get_status_panel().get_text() == "Todavía hay piezas fuera de lugar. Revisa el espacio marcado.",
		"el panel pide revisar el espacio marcado")
	await _screenshot("juego_20_pieza_equivocada")
	await _place(search, 4, 0)
	_check(search.get_wrong_slot() == MapPuzzle.EMPTY and board.get_slots()[0].mark != PuzzleSlot.Mark.WRONG,
		"al recolocar se quita la marca")
	_check(not search.get_puzzle().is_piece_placed(3) and search.get_piece_button(3).modulate.a == 1.0,
		"la pieza desplazada vuelve a la bandeja")
	await _place(search, 3, 1)
	await _wait_shield()
	_double_click(search.get_primary_button())
	await _frames()
	_check(search.get_stage() == TreasureSearchScreen.Stage.LOCATE, "con el mapa bien unido aparece la búsqueda del lugar")
	_check(not _dialog().is_open(), "un doble toque en «Listo» no abre también la pista")
	_check(not search.find_child("Tray", true, false).visible and search.get_primary_button().get_title() == "Ver pista",
		"con el mapa unido se oculta la bandeja y el pie ofrece «Ver pista»")
	_check(search.get_prompt() == "¡Mapa unido! Busca los relieves de alas." and search.get_status_panel().get_text()
		== "¡El camino está completo! Busca los relieves de alas.", "anuncia el mapa unido y qué buscar")
	var treasure := _expedition().treasure
	var spots := board.get_spots()
	_check(spots.size() == 3, "el mapa unido muestra los tres lugares")
	var placed := true
	for spot in spots:
		placed = placed and spot.get_global_rect().get_center().distance_to(board.fraction_to_global(treasure.spot_positions[spot.spot_index])) < 1.0
		placed = placed and board.get_global_rect().encloses(spot.get_global_rect()) and spot.size.x >= MIN_TOUCH
	_check(placed, "los lugares quedan en sus posiciones del mapa, dentro de él y cómodos de tocar")
	_check(board.get_slots().all(func(slot: PuzzleSlot) -> bool: return slot.disabled), "el mapa unido ya no se puede desarmar")
	_check_reward_layout(search, "mapa unido")
	await _screenshot("juego_21_mapa_unido")

	await get_tree().create_timer(TreasureSearchScreen.PRESS_GUARD_MSEC / 1000.0).timeout
	await _click(search.get_primary_button())
	_check(_dialog().is_open() and _dialog().get_title() == "Los relieves de alas"
		and _dialog().get_text() == treasure.place_hint, "«Ver pista» explica qué buscar")
	await _close_dialog()
	await _click(spots[0])
	_check(search.get_stage() == TreasureSearchScreen.Stage.LOCATE
		and search.get_status_panel().get_text() == treasure.near_miss_text, "otro lugar dice «¡Casi!»")
	_check(not _saved().is_treasure_found(), "un lugar equivocado no guarda nada")

	await _click(_header_back())
	await _click(_map().get_treasure_button())
	_check(_search().get_puzzle().count_placed() == 0 and _search().get_stage() == TreasureSearchScreen.Stage.ASSEMBLE,
		"al volver la búsqueda empieza de nuevo")
	await _resize_window(WIDE_SIZE)
	_check_reward_layout(_search(), "búsqueda en ancho")
	_check(absf(_search().get_board().size.x / _search().get_board().size.y - 992.0 / 1585.0) < 0.01,
		"en ancho el mapa en fragmentos conserva su proporción")
	await _screenshot("juego_22_busqueda_ancha")
	await _resize_window(PORTRAIT_SIZE)
	search = _search()
	for slot in 5:
		await _place(search, 4 - slot, slot)
	await _click(search.get_primary_button())
	_check(search.get_stage() == TreasureSearchScreen.Stage.LOCATE, "el mapa se vuelve a unir")
	var target := search.get_board().get_spots()[treasure.treasure_spot]
	await _wait_shield()
	_double_click(target)
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.CHEST, "tocar los relieves de alas descubre el cofre")
	_check(_saved().is_treasure_found(), "el tesoro encontrado queda guardado")


## El cofre, su mensaje, el resumen final y la consulta posterior.
func _walk_treasure_found() -> void:
	var chest := _game.get_screen() as ChestScreen
	_check(chest.get_header().get_title() == "¡Encontraste el cofre!" and chest.get_hero_title() == "¡Lo encontraste!",
		"anuncia el cofre encontrado")
	_check(not chest.get_chest().open and chest.get_chest().get_art_rect().texture.resource_path.ends_with("treasure-chest.png"),
		"el cofre aparece cerrado")
	_check(chest.get_panels()[0].get_title() == "5 pistas encontradas" and chest.get_panels()[0].has_mark(),
		"recuerda las cinco pistas")
	_check(chest.get_primary_button().get_title() == "¡Abrir cofre!", "el pie ofrece «¡Abrir cofre!»")
	_check_reward_layout(chest, "cofre")
	await _screenshot("juego_23_cofre")
	await _click(_header_back())
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP and _map().get_treasure_button().get_detail() == "Descubierto",
		"el mapa marca el tesoro como descubierto")
	await _click(_map().get_treasure_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.TREASURE_MESSAGE, "el tesoro descubierto del mapa abre el mensaje")

	var message := _game.get_screen() as TreasureMessageScreen
	var treasure := _expedition().treasure
	_check(message.get_header().get_title() == "¡Tesoro descubierto!" and message.get_hero_title() == treasure.reveal_title,
		"el cofre abierto muestra el título del tesoro")
	_check(message.get_chest().open and message.get_chest().get_art_rect().texture.resource_path.ends_with("logo-exploradores.webp"),
		"el cofre abierto muestra a los exploradores")
	_check(message.get_message_title() == treasure.message_title and message.get_message_text() == treasure.message_text,
		"muestra el mensaje de los datos")
	_check(message.get_primary_button().get_title() == "¡Terminar!" and message.get_secondary_button().get_title() == "Mi cuaderno",
		"el pie ofrece «Mi cuaderno» y «¡Terminar!»")
	_check_reward_layout(message, "mensaje")
	_check(message.get_listen_button().size.y >= MIN_TOUCH, "«Escuchar mensaje» es cómodo de tocar")
	await _screenshot("juego_24_mensaje")
	await _click(message.get_listen_button())
	_check(PromptNarrator.is_available() != _dialog().is_open(),
		"«Escuchar mensaje» lee el mensaje o explica que no hay audio")
	DisplayServer.tts_stop()
	if _dialog().is_open():
		await _close_dialog()

	await _click(message.get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.SUMMARY, "«¡Terminar!» muestra el resumen final")
	var summary := _game.get_screen() as ExpeditionSummaryScreen
	_check(summary.get_header().get_title() == "¡Expedición completada!" and summary.get_hero_title() == "¡Lo lograste!",
		"anuncia la expedición completada")
	_check(summary.get_stat_texts() == ["5 / 5", "5 / 5"], "cuenta los cinco niveles y las cinco pistas")
	_check(summary.get_themes() == ["Reverencia", "Perdón", "Amor y respeto", "Servicio y liderazgo", "Confianza y gratitud"],
		"recuerda el tema de cada nivel")
	_check_reward_layout(summary, "resumen")
	await _screenshot("juego_25_resumen")
	await _resize_window(WIDE_SIZE)
	_check_reward_layout(summary, "resumen en ancho")
	await _resize_window(PORTRAIT_SIZE)

	await _click(summary.get_secondary_button())
	var notebook := _notebook()
	_check(notebook.get_treasure_panel().get_title() == "¡Tesoro descubierto!" and notebook.get_primary_button().get_title() == "Ver mensaje",
		"el cuaderno ofrece volver a ver el mensaje")
	await _screenshot("juego_26_cuaderno_tesoro")
	await _reopen_game()
	_check(_game.get_progress().is_treasure_found(), "el tesoro sigue encontrado tras cerrar el juego")
	_game.show_notebook()
	await _wait_shield()
	await _click(_notebook().get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.TREASURE_MESSAGE, "«Ver mensaje» abre el mensaje sin repetir la búsqueda")
	await _click((_game.get_screen() as TreasureMessageScreen).get_primary_button())
	await _click((_game.get_screen() as ExpeditionSummaryScreen).get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE, "«Volver al inicio» lleva a la portada")


# --- Comprobaciones de composición ----------------------------------------------

## Cada medallón queda centrado en su posición de la ilustración visible, dentro de ella, sin
## tocar a los demás y con una zona táctil cómoda.
func _check_level_layout(view: LevelView, context: String) -> void:
	var level := view.get_level()
	var board := view.get_board()
	var shown := Rect2(board.get_global_transform() * board.get_shown_rect().position, board.get_shown_rect().size)
	var centered := true
	var inside := true
	var comfortable := true
	for point_index in level.get_point_count():
		var rect := view.get_marker(point_index).get_global_rect()
		centered = centered and rect.get_center().distance_to(board.fraction_to_global(level.point_positions[point_index])) < 1.0
		inside = inside and shown.encloses(rect)
		comfortable = comfortable and rect.size.x >= MIN_TOUCH and rect.size.y >= MIN_TOUCH
	_check(centered, "%s: los medallones quedan en sus posiciones de la ilustración" % context)
	_check(inside, "%s: los medallones caben en la ilustración visible" % context)
	_check(comfortable, "%s: los medallones son cómodos de tocar" % context)
	_check(_none_overlap(view.get_markers()), "%s: los medallones no se tocan" % context)
	_check(_art_keeps_ratio(board), "%s: la ilustración conserva su proporción" % context)
	_check_header_and_footer(view, context)


func _check_map_layout(context: String) -> void:
	var map := _map()
	var board := map.get_board()
	var shown := Rect2(board.get_global_transform() * board.get_shown_rect().position, board.get_shown_rect().size)
	var placed := true
	var inside := true
	for level_index in 5:
		var rect := map.get_marker(level_index).get_global_rect()
		var anchor := board.fraction_to_global(Vector2(0.36 if level_index % 2 == 0 else 0.64, _expedition().map_heights[level_index]))
		var edge_x := rect.position.x if level_index % 2 == 0 else rect.end.x
		placed = placed and absf(edge_x - anchor.x) < 1.0 and absf(rect.get_center().y - anchor.y) < 1.0
		inside = inside and shown.encloses(rect) and rect.size.y >= MIN_TOUCH
	_check(placed, "%s: los niveles quedan a la altura aprobada y alternan de lado" % context)
	_check(inside, "%s: los niveles caben en el mapa visible y son cómodos de tocar" % context)
	_check(_none_overlap(map.get_markers()), "%s: los niveles no se tocan" % context)
	_check(_art_keeps_ratio(board), "%s: el mapa conserva su proporción" % context)
	_check_header_and_footer(map, context)


## Cabecera y pie en la ventana, contenido sin barra de desplazamiento y botones del pie cómodos.
func _check_reward_layout(screen: RewardScreen, context: String) -> void:
	_check_header_and_footer(screen, context)
	var scroll := screen.find_child("Scroll", true, false) as ScrollContainer
	_check(not scroll.get_v_scroll_bar().visible, "%s: el contenido cabe sin desplazarse" % context)
	for button: Control in [screen.get_secondary_button(), screen.get_primary_button()]:
		_check(button.size.y >= MIN_TOUCH and get_viewport().get_visible_rect().encloses(button.get_global_rect()),
			"%s: «%s» es cómodo de tocar" % [context, (button as FooterAction).get_title()])


func _art_keeps_ratio_in(image: RoundedImage) -> bool:
	var source := image.get_source_rect()
	return absf(source.size.x / source.size.y - image.size.x / image.size.y) < 0.01


func _check_header_and_footer(screen: Control, context: String) -> void:
	var header := screen.find_child("Header", true, false) as Control
	var footer := screen.find_child("Footer", true, false) as Control
	_check(header.get_global_rect().position.y >= -0.5, "%s: la cabecera no sale por arriba" % context)
	_check(footer.get_global_rect().end.y <= get_viewport().get_visible_rect().size.y + 0.5, "%s: el pie cabe en la ventana" % context)


func _check_inside_screen(control: Control, context: String) -> void:
	_check(get_viewport().get_visible_rect().encloses(control.get_global_rect()), "%s cabe en la ventana" % context)


func _art_keeps_ratio(board: ImageBoard) -> bool:
	var shown := board.get_shown_rect().size
	var texture := board.texture.get_size()
	return absf(shown.x / shown.y - texture.x / texture.y) < 0.01


func _none_overlap(controls: Array) -> bool:
	for i in controls.size():
		for j in range(i + 1, controls.size()):
			if (controls[i] as Control).get_global_rect().intersects((controls[j] as Control).get_global_rect()):
				return false
	return true


# --- Ayudantes -------------------------------------------------------------------

func _open_game() -> void:
	_game = GAME_SCENE.instantiate() as GameFlow
	_game.progress_path = TEST_PROGRESS_PATH
	_game.settings_path = TEST_SETTINGS_PATH
	add_child(_game)
	await _frames()


## Simula cerrar y volver a abrir el juego con los mismos archivos.
func _reopen_game() -> void:
	remove_child(_game)
	_game.queue_free()
	await _open_game()


## Espera lo que esperaría un niño: que pase el instante tras cambiar de pantalla o de
## ejercicio y que la ronda acepte toques.
func _click(target: Control) -> void:
	await _wait_shield()
	await super(target)


func _wait_shield() -> void:
	while _game.get_tap_shield().is_blocking():
		await get_tree().process_frame
	var session := _session()
	if session != null:
		var shield := session.find_child("TapShield", true, false) as TapShield
		while shield.is_blocking():
			await get_tree().process_frame
	var trivia_round := _round()
	if trivia_round != null:
		while not trivia_round.is_accepting_input():
			await get_tree().process_frame
	await _frames()


func _close_dialog() -> void:
	await get_tree().create_timer(InfoDialog.CLOSE_GUARD_MSEC / 1000.0).timeout
	await _click(_dialog().get_close_button())
	_check(not _dialog().is_open(), "el aviso se cierra")


## Resuelve el ejercicio actual por su entrada normal y pulsa «Continuar».
func _solve_and_continue() -> void:
	var exercise := _session_exercise()
	if exercise is SelectAllExerciseData:
		for option_index in (exercise as SelectAllExerciseData).correct_indices:
			await _click(_choice_cards()[option_index])
		await _click(_find(&"PrimaryButton") as Control)
	elif exercise is ChoiceExerciseData:
		await _click(_choice_cards()[(exercise as ChoiceExerciseData).correct_index])
	elif exercise is CountShareExerciseData:
		var baskets := _find(&"Baskets").get_children().filter(func(node: Node) -> bool: return node is CountBasket)
		for basket_index in baskets.size():
			for token in (exercise as CountShareExerciseData).basket_targets[basket_index]:
				await get_tree().create_timer(CountShareExerciseView.PRESS_GUARD_MSEC / 1000.0 + 0.02).timeout
				await _click((baskets[basket_index] as CountBasket).get_plus_button())
		await _click(_find(&"PrimaryButton") as Control)
	else:
		_check(false, "la prueba sabe resolver «%s»" % exercise.get_format_name())
	await _click(_find(&"PrimaryButton") as Control)
	await _frames()


func _complete_points(progress: ExpeditionProgress, level: LevelData, point_count: int) -> void:
	for point_index in point_count:
		for exercise_index in level.get_point(point_index).get_exercise_count():
			progress.record_exercise(level, point_index, exercise_index)


func _save() -> void:
	ProgressStore.new(TEST_PROGRESS_PATH).save(_game.get_progress())


func _saved() -> ExpeditionProgress:
	return ProgressStore.new(TEST_PROGRESS_PATH).load_progress()


func _point_looks(view: LevelView) -> Array:
	return view.get_markers().map(func(marker: PointMarker) -> Look: return marker.get_look())


func _choice_cards() -> Array[ChoiceCard]:
	var cards: Array[ChoiceCard] = []
	for child in _find(&"Cards").get_children():
		if child is ChoiceCard and not child.is_queued_for_deletion():
			cards.append(child)
	return cards


func _find(node_name: StringName) -> Node:
	return _game.get_screen().find_child(node_name, true, false)


func _expedition() -> ExpeditionData:
	return _game.expedition


func _level(level_index: int) -> LevelData:
	return _expedition().get_level(level_index)


func _dialog() -> InfoDialog:
	return _game.get_dialog()


func _map() -> WorldMap:
	return _game.get_screen() as WorldMap


func _level_view() -> LevelView:
	return _game.get_screen() as LevelView


func _point_done() -> PointCompleteScreen:
	return _game.get_screen() as PointCompleteScreen


func _notebook() -> NotebookScreen:
	return _game.get_screen() as NotebookScreen


func _row_clues(notebook: NotebookScreen) -> Array:
	return notebook.get_rows().map(func(row: NotebookRow) -> bool: return row.has_clue)


func _session() -> PointSession:
	return _game.get_screen() as PointSession


func _round() -> TriviaRound:
	var session := _session()
	return session.get_round() if session != null else null


func _session_exercise() -> TriviaExerciseData:
	var session := _session()
	return session.get_level().get_point(session.get_point_index()).get_exercise(session.get_exercise_index())


func _search() -> TreasureSearchScreen:
	return _game.get_screen() as TreasureSearchScreen


func _header_back() -> Control:
	return _game.get_screen().find_child("LeftButton", true, false) as Control


## Elige la pieza y toca el espacio. Si la pieza ya está elegida no la vuelve a tocar.
func _place(search: TreasureSearchScreen, piece: int, slot_index: int) -> void:
	if search.get_puzzle().get_selected_piece() != piece:
		await _wait_press_guard()
		await _click(search.get_piece_button(piece))
	await _wait_press_guard()
	await _click(search.get_board().get_slots()[slot_index])


## Un toque repetido sobre el mismo control se ignora durante un instante.
func _wait_press_guard() -> void:
	await get_tree().create_timer(TreasureSearchScreen.PRESS_GUARD_MSEC / 1000.0 + 0.02).timeout
