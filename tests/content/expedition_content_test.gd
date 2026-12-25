class_name ExpeditionContentTest
extends FlowTestBase
## Juega con clics los 15 retos de una zona de la expedición real, en Fácil y en Normal, en una
## sesión de desafío como la del juego. En cada uno comprueba, en vertical y en ancho, que la
## plantilla cabe, que ningún texto se corta y que cada zona táctil responde en su lugar.
## Ejecutar: godot --path . res://tests/content/contenido_nivel_1_test.tscn (y 2 a 5; hasta tres a
## la vez). Guarda una captura por reto con el prefijo «contenido_».

const EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
const SESSION_SCENE: PackedScene = preload("res://scenes/point/point_session.tscn")
const COLUMN_WIDTH := 720.0
const POINTS_PER_LEVEL := 5
const EXERCISES_PER_POINT := 3
## Los formatos dinámicos aparecen una vez en cada zona.
const DYNAMIC_FORMATS: Array[String] = ["Atrapa en la canasta", "Revienta burbujas", "Inspector con sello",
	"Busca en la oscuridad", "Excavación de arena", "Memorama", "Candado antiguo", "Flujo de agua", "Rompecabezas"]

@export_range(1, 5) var level_number: int = 1

var _session: PointSession
var _finished_points: int = 0


func _run() -> void:
	_check_structure()
	var level := EXPEDITION.get_level(level_number - 1)
	for difficulty in Difficulty.ALL:
		var progress := ExpeditionProgress.new()
		progress.difficulty = difficulty
		for point_index in level.get_point_count():
			await _play_point(level, point_index, progress)
		_check(progress.is_level_completed(level), "%s: la zona queda completada" % difficulty)
	_check(_finished_points == POINTS_PER_LEVEL * Difficulty.ALL.size(), "se terminan los diez desafíos")
	_run_finished = true


func _check_structure() -> void:
	_check(EXPEDITION.is_valid(), "la expedición real es válida")
	var game := (load("res://scenes/game/game.tscn") as PackedScene).instantiate() as GameFlow
	_check(game.expedition == EXPEDITION, "el juego abre la expedición real")
	game.free()
	var level := EXPEDITION.get_level(level_number - 1)
	_check(level.number == level_number and not String(level.id).begins_with("prueba"), "la zona tiene su número y un identificador propio")
	for difficulty in Difficulty.ALL:
		var points := level.get_points_for(difficulty)
		var complete := points.size() == POINTS_PER_LEVEL
		for point in points:
			complete = complete and point.get_exercise_count() == EXERCISES_PER_POINT
			for exercise in point.exercises:
				_check(not exercise.explanation.is_empty() and not exercise.prompt.contains("[") and not exercise.prompt.contains("___"),
						"%s: consigna limpia y con explicación" % _file_id(exercise))
		_check(complete, "%s: cinco desafíos de tres retos" % difficulty)
	_check_shared_bank(level)


## Los dos modos juegan los mismos retos; solo cambian las piezas y las diferencias.
func _check_shared_bank(level: LevelData) -> void:
	var formats := PackedStringArray()
	for point_index in level.get_point_count():
		for exercise_index in EXERCISES_PER_POINT:
			var easy := level.get_point_for(point_index, Difficulty.JUNIOR).get_exercise(exercise_index)
			var hard := level.get_point_for(point_index, Difficulty.SENIOR).get_exercise(exercise_index)
			formats.append(easy.get_format_name())
			var id := _file_id(easy)
			_check(easy.get_script() == hard.get_script() and easy.prompt == hard.prompt and easy.hint == hard.hint
					and easy.explanation == hard.explanation and not easy.hint.is_empty(), "%s: los dos modos comparten formato y textos" % id)
			if easy is JigsawExerciseData:
				_check((easy as JigsawExerciseData).get_piece_count() == 4 and (hard as JigsawExerciseData).get_piece_count() == 9,
						"%s: 4 piezas en Fácil y 9 en Normal" % id)
			elif easy is SpotDifferenceExerciseData:
				_check((easy as SpotDifferenceExerciseData).get_target_count() == 3 and (hard as SpotDifferenceExerciseData).get_target_count() == 5,
						"%s: 3 diferencias en Fácil y 5 en Normal" % id)
			else:
				_check(easy == hard, "%s: es el mismo reto en los dos modos" % id)
	for format in DYNAMIC_FORMATS:
		_check(formats.count(format) == 1, "«%s» aparece una vez en la zona" % format)


func _play_point(level: LevelData, point_index: int, progress: ExpeditionProgress) -> void:
	_session = SESSION_SCENE.instantiate() as PointSession
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.976, 0.898, 0.745)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_session.add_child(backdrop)
	_session.move_child(backdrop, 0)
	add_child(_session)
	_session.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_session.anchor_bottom = 1.0
	_session.offset_left = -COLUMN_WIDTH / 2.0
	_session.offset_right = COLUMN_WIDTH / 2.0
	_session.offset_bottom = 0.0
	var done := [false]
	_session.point_completed.connect(func(_was_replay: bool) -> void: done[0] = true)
	_session.start(level, point_index, progress, null)
	for exercise_index in _session.get_exercise_count():
		await _frames()
		var exercise := level.get_point_for(point_index, progress.difficulty).get_exercise(exercise_index)
		var id := _file_id(exercise)
		if id.count("_") == 2:
			id += "_facil" if progress.difficulty == Difficulty.JUNIOR else "_reto"
		await _resize_window(WIDE_SIZE)
		_check_layout("%s ancho" % id, exercise)
		if _is_visual(exercise):
			await _screenshot("contenido_%s_ancho" % id)
		await _resize_window(PORTRAIT_SIZE)
		_check_layout(id, exercise)
		await _screenshot("contenido_%s" % id)
		await _solve(exercise)
		_check(_session.get_round().is_solved(), "%s: se resuelve con la solución del guion" % id)
		_check_layout("%s resuelto" % id, exercise)
		await _wait(0.4)
		if _is_visual(exercise) or _is_dynamic(exercise) or exercise is WordOrderExerciseData or exercise is StoryOrderExerciseData or exercise is CountShareExerciseData:
			await _screenshot("contenido_%s_resuelto" % id)
		if exercise is StampSortExerciseData:
			# Avanza solo tras mostrar la explicación.
			var solved_round := _session.get_round()
			while not done[0] and _session.get_round() == solved_round:
				await get_tree().process_frame
		else:
			await _click(_find("PrimaryButton"))
		await _frames()
	_finished_points += 1 if done[0] else 0
	remove_child(_session)
	_session.queue_free()


# --- Composición -----------------------------------------------------------------

func _check_layout(context: String, exercise: TriviaExerciseData) -> void:
	var window := get_viewport().get_visible_rect()
	var header := _find("Header").get_global_rect()
	var footer := _find("Footer").get_global_rect()
	_check(header.position.y >= -0.5 and footer.end.y <= window.size.y + 0.5,
			"%s: la plantilla cabe en la ventana (pie en %d de %d)" % [context, footer.end.y, window.size.y])
	var problems := PackedStringArray()
	for button: Button in _exercise_buttons():
		var content := button.get_node_or_null("Content") as Control
		if content != null and (content.position.y < -1.0 or content.get_rect().end.y > button.size.y + 1.0):
			problems.append("«%s» sobresale %.1f px arriba y %.1f abajo" % [_first_text(button), -content.position.y, content.get_rect().end.y - button.size.y])
		for label: Label in button.find_children("*", "Label", true, false):
			if label.is_visible_in_tree() and _has_broken_word(label):
				problems.append("«%s» parte una palabra" % label.text)
	_check(problems.is_empty(), "%s: los textos caben en sus tarjetas %s" % [context, "; ".join(problems)])
	if exercise is SceneSearchExerciseData and not exercise is LanternSearchExerciseData:
		_check_targets(context)


## Una palabra más ancha que su etiqueta se cortaría a mitad.
func _has_broken_word(label: Label) -> bool:
	if label.autowrap_mode == TextServer.AUTOWRAP_OFF:
		return false
	var font := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	for word in label.text.split(" ", false):
		if font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > label.size.x + 0.5:
			return true
	return false


## Cada objetivo tiene un lugar propio y solo él responde ahí: ninguna zona agrandada de otro lo tapa.
func _check_targets(context: String) -> void:
	var view := _exercise_view() as SceneSearchExerciseView
	var layer := view.find_child("Targets", true, false) as Control
	var shown := view.get_shown_image_rect()
	var data := view._data
	for target_index in data.get_target_count():
		var spot := _own_spot(data, target_index, shown)
		var owner_index := -1
		for child in layer.get_children():
			var target := child as SceneTarget
			if target != null and target.visible and target.target_index >= 0 and target._has_point(spot - target.position):
				owner_index = target.target_index
		_check(owner_index == target_index, "%s: «%s» se toca en su lugar" % [context, data.target_names[target_index]])


## El centro del objetivo o, si lo ocupa otro más pequeño (el fuego dentro de la nube), el primer
## lugar de su zona fuera de los demás.
func _own_spot(data: SceneSearchExerciseData, target_index: int, shown: Rect2) -> Vector2:
	var area := ImageFitting.to_shown(data.target_areas[target_index], shown)
	var smaller: Array[Rect2] = []
	for other in data.target_areas:
		if other.get_area() < data.target_areas[target_index].get_area():
			smaller.append(ImageFitting.to_shown(other, shown))
	for fraction: Vector2 in [Vector2(0.5, 0.5), Vector2(0.12, 0.4), Vector2(0.88, 0.4), Vector2(0.5, 0.12), Vector2(0.5, 0.88)]:
		var spot := area.position + area.size * fraction
		if not smaller.any(func(other: Rect2) -> bool: return other.has_point(spot)):
			return spot
	return area.get_center()


# --- Solución por formato -----------------------------------------------------------

func _solve(exercise: TriviaExerciseData) -> void:
	if exercise is ChoiceExerciseData:
		await _click(_children("Cards")[(exercise as ChoiceExerciseData).correct_index])
	elif exercise is SelectAllExerciseData:
		for option_index in (exercise as SelectAllExerciseData).correct_indices:
			await _click(_children("Cards")[option_index])
		await _click(_find("PrimaryButton"))
	elif exercise is PairingExerciseData:
		for pair_index in (exercise as PairingExerciseData).get_pair_count():
			for column: String in ["LeftColumn", "RightColumn"]:
				for item: PairingItem in _children(column):
					if item.item_index == pair_index:
						await _click(item)
	elif exercise is WordOrderExerciseData or exercise is StoryOrderExerciseData:
		await _solve_ordering(exercise)
	elif exercise is ArcadeExerciseData:
		await _solve_arcade()
	elif exercise is StampSortExerciseData:
		await _solve_stamps(exercise as StampSortExerciseData)
	elif exercise is LanternSearchExerciseData:
		await _solve_lantern(exercise as LanternSearchExerciseData)
	elif exercise is ExcavationExerciseData:
		await _solve_excavation(exercise as ExcavationExerciseData)
	elif exercise is MemoryExerciseData:
		await _solve_memory()
	elif exercise is CombinationLockExerciseData:
		await _solve_lock(exercise as CombinationLockExerciseData)
	elif exercise is WaterPathExerciseData:
		await _solve_water()
	elif exercise is JigsawExerciseData:
		await _solve_jigsaw()
	elif exercise is SceneSearchExerciseData:
		await _solve_search(exercise as SceneSearchExerciseData)
	elif exercise is SceneBuildExerciseData:
		await _solve_build(exercise as SceneBuildExerciseData)
	elif exercise is CountShareExerciseData:
		var data := exercise as CountShareExerciseData
		for basket_index in data.get_basket_count():
			for token in data.basket_targets[basket_index]:
				await _wait(CountShareExerciseView.PRESS_GUARD_MSEC / 1000.0 + 0.02)
				await _click((_exercise_view() as CountShareExerciseView).get_basket(basket_index).get_plus_button())
		await _click(_find("PrimaryButton"))


func _solve_ordering(exercise: TriviaExerciseData) -> void:
	var texts := (exercise as WordOrderExerciseData).get_letters() if exercise is WordOrderExerciseData \
			else (exercise as StoryOrderExerciseData).captions
	for text in texts:
		for box: OrderBox in _children("Tray"):
			if box.shown_text == text and box.state == OrderBox.State.FILLED:
				await _click(box)
				break
	await _click(_find("PrimaryButton"))


func _solve_search(data: SceneSearchExerciseData) -> void:
	var view := _exercise_view() as SceneSearchExerciseView
	var image := view.find_child("SceneImage", true, false) as Control
	for target_index in data.get_target_count():
		var spot := _own_spot(data, target_index, view.get_shown_image_rect())
		await _wait_ready()
		await _click_at(image.get_global_transform() * spot)


## Arrastra cada pieza que va en la escena; los distractores se quedan en la bandeja.
func _solve_build(data: SceneBuildExerciseData) -> void:
	for slot_index in data.get_slot_count():
		for piece_index in data.get_piece_count():
			var tile := _children("Tray")[piece_index] as OrderBox
			if data.fits(piece_index, slot_index) and tile.state != OrderBox.State.USED:
				var slot := _children("Slots")[slot_index] as Control
				await _wait_ready()
				await _drag(tile.get_global_rect().get_center(), slot.get_global_rect().get_center())
				_check(tile.state == OrderBox.State.USED, "«%s» queda en la escena" % data.piece_names[piece_index])
				break
	await _click(_find("PrimaryButton"))


func _drag(from: Vector2, to: Vector2) -> void:
	_push_mouse_motion_at(from)
	_push_mouse_button_at(from, true)
	for step in 5:
		await get_tree().process_frame
		_push_drag(from.lerp(to, (step + 1.0) / 5.0))
	_push_mouse_button_at(to, false)
	await _frames()


## El reloj lo mueve la prueba. Los objetos aparecen de los datos; todos deben poder mostrarse.
func _solve_arcade() -> void:
	var view := _exercise_view() as ArcadeExerciseView
	view.set_process(false)
	await _wait_ready()
	await _click_at(_at(view._field, view._field.size * Vector2(0.5, 0.3)))
	for step in 80:
		view.advance(0.05)
	await _screenshot("contenido_%s_jugando" % _file_id(view._data))
	_check(view.is_running() and not view.get_items().is_empty(), "%s: los objetos entran en juego" % _file_id(view._data))
	view._clear_items()
	view._score = 0
	view._spawn_wait = 1000.0
	var guard := 12
	while not _session.get_round().is_solved() and guard > 0:
		guard -= 1
		view._kind_bag = [true]
		view._spawn()
		var item := view.get_items()[0]
		await _wait_ready()
		if view is CatchExerciseView:
			var mouth := (view as CatchExerciseView).get_mouth_rect()
			item.position = Vector2(mouth.get_center().x - item.size.x / 2.0, mouth.position.y - item.size.y - 2.0)
			view.advance(0.05)
			view.advance(0.05)
		else:
			item.position.y = 120.0
			await _click_at(_at(item, item.size / 2.0))


func _solve_stamps(data: StampSortExerciseData) -> void:
	var view := _exercise_view() as StampSortExerciseView
	for card_index in data.cards.size():
		await _click(view._buttons[data.card_sides[card_index]])
		await _wait(StampSortExerciseView.CLASSIFY_GUARD_MSEC / 1000.0 + 0.02)


## Lleva la luz a cada objetivo y lo toca cuando ya se ve.
func _solve_lantern(data: LanternSearchExerciseData) -> void:
	var view := _exercise_view() as LanternSearchExerciseView
	for target_index in data.get_target_count():
		var spot := _own_spot(data, target_index, view.get_shown_image_rect())
		for tap in 2:
			await _wait_ready()
			if not view._progress.is_found(target_index):
				await _click_at(_at(view._stage, spot))
		_check(view._progress.is_found(target_index), "la linterna descubre «%s»" % data.target_names[target_index])


func _solve_excavation(data: ExcavationExerciseData) -> void:
	var view := _exercise_view() as ExcavationExerciseView
	var mound := view.get_items()[data.correct_index]
	await _wait_ready()
	var last := _at(mound, Vector2(12.0, mound.size.y * 0.1))
	_push_mouse_button_at(last, true)
	for row in 7:
		var y := mound.size.y * (0.08 + row * 0.13)
		for step in 5:
			var fraction := step / 4.0 if row % 2 == 0 else 1.0 - step / 4.0
			last = _at(mound, Vector2(lerpf(12.0, mound.size.x - 12.0, fraction), y))
			_push_drag(last)
			await get_tree().process_frame
	_push_mouse_button_at(last, false)
	await _wait(0.4)
	_check(mound.is_excavated, "frotar desentierra «%s»" % data.item_names[data.correct_index])
	await _click_at(_at(mound, mound.size / 2.0))


func _solve_memory() -> void:
	var view := _exercise_view() as MemoryExerciseView
	while view.is_showing():
		await get_tree().process_frame
	while not view.get_board().is_complete():
		for slot: int in view.get_board().next_pair():
			await _click(view._cards[slot])


func _solve_lock(data: CombinationLockExerciseData) -> void:
	var view := _exercise_view() as CombinationLockExerciseView
	for wheel_index in data.wheels.size():
		while not view._is_wheel_right(wheel_index):
			await _click(view.get_wheels()[wheel_index].get_down_button())
	if data.has_sentence():
		var text := data.sentence
		for wheel_index in data.wheels.size():
			var gap := text.find(FillBlankExerciseData.BLANK)
			text = text.substr(0, gap) + data.wheels[wheel_index][data.solution_indices[wheel_index]] \
					+ text.substr(gap + FillBlankExerciseData.BLANK.length())
		_check(view.get_sentence_text() == text, "el candado forma la frase «%s»" % text)
	await _click(_find("PrimaryButton"))


func _solve_water() -> void:
	var view := _exercise_view() as WaterPathExerciseView
	var guard := 60
	while not view.get_board().is_solved() and guard > 0:
		guard -= 1
		await _click(view._tiles[view.get_board().next_wrong_cell()])


func _solve_jigsaw() -> void:
	var view := _exercise_view() as JigsawExerciseView
	for piece_index in view.get_pieces().size():
		var piece := view.get_pieces()[piece_index]
		await _wait(0.3)
		await _wait_ready()
		await _click_at(_at(piece, piece.size / 2.0))
		await _click(view.get_cells()[piece_index])
	await _wait(0.3)
	await _click(_find("PrimaryButton"))


# --- Ayudantes ----------------------------------------------------------------------

func _click(target: Control) -> void:
	await _wait_ready()
	await super(target)


## Espera lo que esperaría un niño: el instante tras cambiar de reto.
func _wait_ready() -> void:
	var shield := _session.find_child("TapShield", true, false) as TapShield
	while shield.is_blocking() or not _session.get_round().is_accepting_input():
		await get_tree().process_frame
	await _frames()


func _file_id(exercise: TriviaExerciseData) -> String:
	return exercise.resource_path.get_file().get_basename()


## Punto de un control en coordenadas de la pantalla.
func _at(control: Control, local: Vector2) -> Vector2:
	return control.get_global_transform() * local


func _push_drag(position: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = position
	event.global_position = position
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(event, true)


func _is_dynamic(exercise: TriviaExerciseData) -> bool:
	return DYNAMIC_FORMATS.has(exercise.get_format_name())


func _is_visual(exercise: TriviaExerciseData) -> bool:
	return exercise is SceneSearchExerciseData or exercise is SceneBuildExerciseData


func _find(node_name: String) -> Control:
	return _session.get_round().find_child(node_name, true, false) as Control


func _exercise_view() -> TriviaExerciseView:
	return _find("ExerciseHolder").get_child(0) as TriviaExerciseView


func _children(node_name: String) -> Array[Node]:
	return _exercise_view().find_child(node_name, true, false).get_children()


func _exercise_buttons() -> Array[Node]:
	return _exercise_view().find_children("*", "Button", true, false).filter(
			func(node: Node) -> bool: return (node as Button).is_visible_in_tree())


func _first_text(button: Button) -> String:
	for label: Label in button.find_children("*", "Label", true, false):
		if label.is_visible_in_tree() and label.text.length() > 1:
			return label.text
	return button.name
