class_name ExpeditionContentTest
extends FlowTestBase
## Juega con clics los 30 ejercicios de un nivel de la expedición real (dos dificultades), en una
## sesión de punto como la del juego. En cada uno comprueba, en vertical y en ancho, que la
## plantilla cabe, que ningún texto se corta y que cada zona táctil responde en su lugar.
## Ejecutar: godot --path . res://tests/content/contenido_nivel_1_test.tscn (y 2 a 5; hasta tres a
## la vez). Guarda una captura por ejercicio con el prefijo «contenido_».

const EXPEDITION: ExpeditionData = preload("res://data/expedicion/expedicion.tres")
const SESSION_SCENE: PackedScene = preload("res://scenes/point/point_session.tscn")
const COLUMN_WIDTH := 720.0
const POINTS_PER_LEVEL := 5
const EXERCISES_PER_POINT := 3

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
		_check(progress.is_level_completed(level), "%s: el nivel queda completado" % difficulty)
	_check(_finished_points == POINTS_PER_LEVEL * Difficulty.ALL.size(), "se terminan los diez puntos")
	_run_finished = true


func _check_structure() -> void:
	_check(EXPEDITION.is_valid(), "la expedición real es válida")
	var game := (load("res://scenes/game/game.tscn") as PackedScene).instantiate() as GameFlow
	_check(game.expedition == EXPEDITION, "el juego abre la expedición real")
	game.free()
	var level := EXPEDITION.get_level(level_number - 1)
	_check(level.number == level_number and not String(level.id).begins_with("prueba"), "el nivel tiene su número y un identificador propio")
	for difficulty in Difficulty.ALL:
		var points := level.get_points_for(difficulty)
		var complete := points.size() == POINTS_PER_LEVEL
		for point in points:
			complete = complete and point.get_exercise_count() == EXERCISES_PER_POINT
			for exercise in point.exercises:
				_check(not exercise.explanation.is_empty() and not exercise.prompt.contains("[") and not exercise.prompt.contains("___"),
						"%s: consigna limpia y con explicación" % _file_id(exercise))
		_check(complete, "%s: cinco puntos de tres ejercicios" % difficulty)
	_check(level.senior_points != level.points, "cada dificultad tiene sus ejercicios")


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
		if _is_visual(exercise) or exercise is WordOrderExerciseData or exercise is StoryOrderExerciseData or exercise is CountShareExerciseData:
			await _screenshot("contenido_%s_resuelto" % id)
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
	if exercise is SceneSearchExerciseData:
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


## Pone cada pieza que va en la escena; los distractores se quedan en la bandeja.
func _solve_build(data: SceneBuildExerciseData) -> void:
	for slot_index in data.get_slot_count():
		for piece_index in data.get_piece_count():
			var tile := _children("Tray")[piece_index] as OrderBox
			if data.fits(piece_index, slot_index) and tile.state != OrderBox.State.USED:
				await _click(tile)
				await _click(_children("Slots")[slot_index])
				break
	await _click(_find("PrimaryButton"))


# --- Ayudantes ----------------------------------------------------------------------

func _click(target: Control) -> void:
	await _wait_ready()
	await super(target)


## Espera lo que esperaría un niño: el instante tras cambiar de ejercicio.
func _wait_ready() -> void:
	var shield := _session.find_child("TapShield", true, false) as TapShield
	while shield.is_blocking() or not _session.get_round().is_accepting_input():
		await get_tree().process_frame
	await _frames()


func _file_id(exercise: TriviaExerciseData) -> String:
	return exercise.resource_path.get_file().get_basename()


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
