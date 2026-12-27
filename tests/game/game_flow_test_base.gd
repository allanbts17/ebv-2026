class_name GameFlowTestBase
extends FlowTestBase
## Base de las pruebas que recorren el juego completo (`scenes/game/game.tscn`): lo abre con
## archivos propios de cada prueba, para poder ejecutarlas a la vez, y reúne los ayudantes y las
## comprobaciones de composición.

const GAME_SCENE: PackedScene = preload("res://scenes/game/game.tscn")
## Datos ficticios y cortos: los retos reales se prueban en `tests/content/`.
const TEST_EXPEDITION: ExpeditionData = preload("res://data/expedicion_prueba/expedicion_prueba.tres")
const Look := MedalBadge.Look
## Un marcador debe ser cómodo de tocar (DESIGN.md §6, holgado en unidades lógicas).
const MIN_TOUCH := 96.0

var _game: GameFlow
## La configuración inicial se prueba en `setup_reset_test`; las demás empiezan en la portada.
var _skips_setup: bool = true


## Nombre corto de la prueba, para sus archivos.
func _test_id() -> String:
	return (get_script() as Script).resource_path.get_file().get_basename()


func _progress_format() -> String:
	return "user://%s_progreso_%%s.json" % _test_id()


func _settings_path() -> String:
	return "user://%s_ajustes.json" % _test_id()


func _setup() -> void:
	_clear_files()
	await _open_game()


func _clear_files() -> void:
	for difficulty in Difficulty.ALL:
		ProgressStore.for_difficulty(difficulty, _progress_format()).clear()
	GameSettings.new(_settings_path()).clear()


func _store(difficulty: StringName = Difficulty.JUNIOR) -> ProgressStore:
	return ProgressStore.for_difficulty(difficulty, _progress_format())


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
	var guide_count := 0
	var guides_clear := true
	for area: Rect2 in board.get_guide_rects():
		if not area.has_area():
			continue
		guide_count += 1
		guides_clear = guides_clear and Rect2(Vector2.ZERO, board.size).encloses(area)
		for marker: PointMarker in view.get_markers():
			guides_clear = guides_clear and not area.intersects(marker.get_rect())
	_check(board.show_guides and guide_count > 0 and guides_clear, "%s: los guías quedan fuera de los controles táctiles" % context)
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
	_check(placed, "%s: las zonas quedan a la altura aprobada y alternan de lado" % context)
	_check(inside, "%s: las zonas caben en el mapa visible y son cómodos de tocar" % context)
	_check(_none_overlap(map.get_markers()), "%s: las zonas no se tocan" % context)
	_check(_art_keeps_ratio(board), "%s: el mapa conserva su proporción" % context)
	_check_header_and_footer(map, context)


## Cabecera y pie en la ventana, contenido sin barra de desplazamiento y botones del pie cómodos.
func _check_reward_layout(screen: RewardScreen, context: String) -> void:
	_check_header_and_footer(screen, context)
	var scroll := screen.find_child("Scroll", true, false) as ScrollContainer
	_check(not scroll.get_v_scroll_bar().visible, "%s: el contenido cabe sin desplazarse" % context)
	for button: Control in [screen.get_secondary_button(), screen.get_primary_button()]:
		if not button.visible:
			continue
		_check(button.size.y >= MIN_TOUCH and get_viewport().get_visible_rect().encloses(button.get_global_rect()),
			"%s: «%s» es cómodo de tocar" % [context, (button as FooterAction).get_title()])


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


## La expedición que abre el juego.
func _get_expedition_data() -> ExpeditionData:
	return TEST_EXPEDITION


func _open_game() -> void:
	if _skips_setup:
		var settings := GameSettings.load_from(_settings_path())
		if not settings.setup_done:
			settings.setup_done = true
			settings.save()
	_game = GAME_SCENE.instantiate() as GameFlow
	_game.expedition = _get_expedition_data()
	_game.progress_path_format = _progress_format()
	_game.settings_path = _settings_path()
	add_child(_game)
	await _frames()


## Las mismas zonas sin las escenas de Sofía y Mateo, que se prueban en `dialogue_test`.
func _without_dialogues(source: ExpeditionData) -> ExpeditionData:
	var copy := source.duplicate() as ExpeditionData
	copy.dialogues = null
	return copy


## Simula cerrar y volver a abrir el juego con los mismos archivos.
func _reopen_game() -> void:
	remove_child(_game)
	_game.queue_free()
	await _open_game()


## Espera lo que esperaría un niño: que pase el instante tras cambiar de pantalla o de
## reto y que la ronda acepte toques.
func _click(target: Control) -> void:
	await _wait_shield()
	await super(target)


func _wait_ready() -> void:
	await _wait_shield()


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
	await _wait(InfoDialog.CLOSE_GUARD_MSEC / 1000.0)
	await _click(_dialog().get_close_button())
	_check(not _dialog().is_open(), "el aviso se cierra")


## Pulsa una de las acciones de un aviso (`InfoDialog.open_choices`).
func _choose(choice_index: int) -> void:
	await _wait(InfoDialog.CLOSE_GUARD_MSEC / 1000.0)
	await _click(_dialog().get_choice_buttons()[choice_index])


## Pausa → «Volver a la zona» → confirmar.
func _leave_point() -> void:
	await _click(_header_back())
	await _choose(2)
	await _choose(1)


## Resuelve el reto actual por su entrada normal y pulsa «Continuar».
func _solve_and_continue() -> void:
	await _solve()
	await _click(_find(&"PrimaryButton") as Control)
	await _frames()


func _solve() -> void:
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
				await _wait(CountShareExerciseView.PRESS_GUARD_MSEC / 1000.0 + 0.02)
				await _click((baskets[basket_index] as CountBasket).get_plus_button())
		await _click(_find(&"PrimaryButton") as Control)
	else:
		_check(false, "la prueba sabe resolver «%s»" % exercise.get_format_name())


func _complete_points(progress: ExpeditionProgress, level: LevelData, point_count: int) -> void:
	for point_index in point_count:
		for exercise_index in level.get_point_for(point_index, progress.difficulty).get_exercise_count():
			progress.record_exercise(level, point_index, exercise_index)


func _save() -> void:
	_store(_game.get_progress().difficulty).save(_game.get_progress())


func _saved(difficulty: StringName = Difficulty.JUNIOR) -> ExpeditionProgress:
	return _store(difficulty).load_progress()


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


func _session() -> PointSession:
	return _game.get_screen() as PointSession


func _round() -> TriviaRound:
	var session := _session()
	return session.get_round() if session != null else null


func _session_exercise() -> TriviaExerciseData:
	var session := _session()
	return session.get_level().get_point_for(session.get_point_index(), _game.get_progress().difficulty).get_exercise(session.get_exercise_index())


func _header_back() -> Control:
	return _game.get_screen().find_child("LeftButton", true, false) as Control

