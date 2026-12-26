extends NewTriviaFlowTest
## Recorre las pruebas nuevas de mecanismo: candado, excavación y flujo de agua.
## Ejecutar: godot --path . res://tests/lab/new_mechanism_flow_test.tscn (capturas «nueva_»).


func _run() -> void:
	_check_water_rules()
	await _frames()
	await _walk_lock()
	await _walk_excavation()
	await _walk_water()
	_run_finished = true


func _check_water_rules() -> void:
	_check(WaterPathBoard.turn_openings(WaterPathBoard.LEFT, 1) == WaterPathBoard.TOP, "agua: girar lleva la izquierda hacia arriba")
	for sample in _lab.new_samples:
		if not sample is WaterPathExerciseData:
			continue
		var board := WaterPathBoard.new(sample)
		var guard := 60
		while not board.is_solved() and guard > 0:
			board.rotate_tile(board.next_wrong_cell())
			guard -= 1
		_check(board.is_solved(), "agua: seguir la ayuda resuelve «%s»" % sample.resource_path.get_file())
	var blocked := (_lab.new_samples[_new_index("agua_corta")] as WaterPathExerciseData).duplicate() as WaterPathExerciseData
	var tiles := blocked.tiles.duplicate()
	tiles[3] = WaterPathBoard.Tile.ROCK
	tiles[5] = WaterPathBoard.Tile.ROCK
	blocked.tiles = tiles
	_check(not blocked.is_valid(), "agua: rechaza un tablero sin camino")


# --- Candado -------------------------------------------------------------------

func _walk_lock() -> void:
	await _open_new("candado_salmo")
	var view := _view() as CombinationLockExerciseView
	await _screenshot("nueva_29_candado")
	_check(_primary().disabled, "«Listo» espera a que se gire una rueda")
	_check(range(4).all(func(index: int) -> bool: return not view._is_wheel_right(index)), "ninguna rueda empieza resuelta")
	await _turn_to_solution(0)
	await _press_primary()
	_check(_is_wrong() and view.get_wheels()[0].state == LockWheel.State.CORRECT and view.get_wheels()[1].state == LockWheel.State.WRONG,
			"comprobar fija la rueda correcta y marca las demás")
	_check(_primary().disabled, "no se comprueba dos veces lo mismo")
	await _wait(0.4)
	await _screenshot("nueva_30_candado_error")
	var fixed := view.get_wheels()[0].selected
	await _click(view.get_wheels()[0].get_down_button())
	_check(view.get_wheels()[0].selected == fixed, "la rueda correcta no se mueve")
	var window := view.get_wheels()[1]._window
	var before := view.get_wheels()[1].selected
	await _drag([_at(window, window.size * Vector2(0.5, 0.7)), _at(window, window.size * Vector2(0.5, 0.7) - Vector2(0, 60))])
	_check(view.get_wheels()[1].selected == posmod(before + 1, 4), "deslizar gira la rueda")
	if view._is_wheel_right(1):
		await _click(view.get_wheels()[1].get_down_button())
	await _press_primary()
	await _press_help()
	_check(HintOutline.is_marked(view.get_wheels()[1]), "la ayuda señala la siguiente rueda")
	await _screenshot("nueva_31_candado_ayuda")
	for index in range(1, 4):
		await _turn_to_solution(index)
	await _press_primary()
	await _wait(0.7)
	await _screenshot("nueva_32_candado_abierto")
	await _check_solved("candado")
	await _open_new("candado_santuario")
	_check_wheel_text()
	await _screenshot("nueva_33_candado_tres")
	_check(not (_view() as CombinationLockExerciseView)._sentence_panel.visible, "sin frase no se muestra su recuadro")
	var data := _round()._data.duplicate() as CombinationLockExerciseData
	data.sentence = "Primero ___ y luego ___."
	_check(not data.is_valid(), "candado: la frase necesita un espacio por rueda")
	data.sentence = "Primero ___, luego ___ y al final ___."
	_check(data.is_valid(), "candado: acepta una frase con sus tres espacios")


## Con el alto mínimo del candado el texto conserva su tamaño y cabe en la rueda.
func _check_wheel_text() -> void:
	var wheel := (_view() as CombinationLockExerciseView).get_wheels()[2]
	var before := wheel.get_font_size("Lugar Santísimo")
	var full_size := wheel.size
	wheel.size.y = 240.0
	_check(wheel.get_font_size("Lugar Santísimo") == before and wheel._window.size.y >= LockWheel.FACE_HEIGHT - 4.0
			and wheel.get_down_button().size.y >= LockWheel.MIN_ARROW_HEIGHT, "con poco alto se encogen las flechas, no el texto")
	var tallest := wheel.get_tallest_text()
	wheel.size.y = LockWheel.FACE_HEIGHT + (tallest + LockWheel.GAP + LockWheel.MIN_ARROW_HEIGHT) * 2.0
	_check((wheel._window.size.y - LockWheel.FACE_HEIGHT) / 2.0 >= tallest - 0.5,
			"las flechas ceden alto para que se vean las opciones vecinas")
	wheel.size = full_size


func _turn_to_solution(index: int) -> void:
	var view := _view() as CombinationLockExerciseView
	var guard := 6
	while not view._is_wheel_right(index) and guard > 0:
		await _click(view.get_wheels()[index].get_down_button())
		guard -= 1


# --- Excavación ----------------------------------------------------------------

func _walk_excavation() -> void:
	await _open_new("excava_arca")
	var view := _view() as ExcavationExerciseView
	await _screenshot("nueva_34_excavacion")
	_check(view.find_children("*", "SandField", true, false).size() == 1 and view.find_children("*", "Label", true, false).is_empty(),
			"un solo terreno de arena, sin nombres")
	_check_buried_layout(view, "tres objetos")
	await _click_at(_item_center(1))
	_check(not _round().is_solved() and not view.get_items()[1].is_excavated, "tocar la arena sobre un objeto no responde")
	await _dig(0)
	_check(view.get_items()[0].is_excavated and not _is_wrong() and not _round().is_solved(), "frotar desentierra sin responder")
	_check(not view.get_items()[1].is_excavated, "los demás siguen enterrados")
	await _dig(2, 0.45)
	await _screenshot("nueva_35_excavacion_medias")
	await _click_at(_item_center(0))
	_check(_is_wrong() and view.get_items()[0].mark.kind == OvalMark.Kind.WRONG, "elegir el equivocado es un error")
	await _screenshot("nueva_36_excavacion_error")
	await _wait_round_guard()
	await _click_at(_item_center(0))
	await _press_help()
	_check(view.get_items()[1].mark.kind == OvalMark.Kind.HINT, "la ayuda señala dónde está el correcto")
	await _wait_round_guard()
	await _dig(1)
	await _click_at(_item_center(1))
	await _wait(0.4)
	await _screenshot("nueva_37_excavacion_final")
	await _check_solved("excavación")
	await _open_new("excava_luz")
	_check_buried_layout(_view() as ExcavationExerciseView, "cuatro objetos")
	await _screenshot("nueva_38_excavacion_cuatro")


## Los objetos caben en el terreno y ninguno cae encima de otro.
func _check_buried_layout(view: ExcavationExerciseView, context: String) -> void:
	var stage := Rect2(Vector2.ZERO, (view.find_child("Stage", true, false) as Control).size)
	var is_good := true
	for item in view.get_items():
		is_good = is_good and stage.encloses(item.get_rect())
		for other in view.get_items():
			is_good = is_good and (other == item or not item.get_rect().grow(-6.0).intersects(other.get_rect().grow(-6.0)))
	_check(is_good, "%s: caben en el terreno sin taparse" % context)


func _item_center(index: int) -> Vector2:
	var item := (_view() as ExcavationExerciseView).get_items()[index]
	return _at(item, item.size / 2.0)


func _dig(index: int, part: float = 1.0) -> void:
	var item := (_view() as ExcavationExerciseView).get_items()[index]
	var points: Array[Vector2] = []
	for row in 5:
		var y := item.size.y * part * (0.1 + row * 0.2)
		points.append(_at(item, Vector2(12.0 if row % 2 == 0 else item.size.x - 12.0, y)))
		points.append(_at(item, Vector2(item.size.x - 12.0 if row % 2 == 0 else 12.0, y)))
	await _drag(points, 4)
	await _wait(0.4)


# --- Agua ----------------------------------------------------------------------

func _walk_water() -> void:
	await _open_new("agua_perdon")
	var view := _view() as WaterPathExerciseView
	var board := view.get_board()
	await _screenshot("nueva_39_agua")
	_check(board.get_wet_cells() == [0], "el agua empieza en la primera loseta")
	await _wait(0.4)
	_check(view._stream.is_settled() and view._stream.has_reached(0), "el agua llena la primera loseta")
	await _click(view._tiles[6])
	_check(view._turn_count == 0, "la roca no gira")
	for i in WaterPathExerciseView.TURNS_BEFORE_HELP:
		await _click(view._tiles[12])
	_check(not _help().disabled and not _is_wrong(), "tras muchos giros ofrece ayuda, sin marcar errores")
	await _press_help()
	_check(HintOutline.is_marked(view._tiles[board.next_wrong_cell()]), "la ayuda señala una loseta del camino")
	var guard := 40
	while not board.is_solved() and guard > 0:
		await _click(view._tiles[board.next_wrong_cell()])
		if guard == 36:
			await _wait(0.3)
			await _screenshot("nueva_40_agua_a_medias")
		guard -= 1
	_check(not view._stream.is_settled() and is_zero_approx(view._goal.bloom), "el agua avanza hasta la meta, no aparece de golpe")
	await _wait(0.12)
	await _screenshot("nueva_40b_agua_avanza")
	_check(view._goal.get_index() > view._tile_layer.get_index() and view._goal.get_index() > view._stream.get_index(), "la meta va por delante de las losetas y del agua")
	var frames := 600
	while view._goal.bloom < 0.5 and frames > 0:
		await get_tree().process_frame
		frames -= 1
	await _screenshot("nueva_40c_agua_florece")
	await _wait(PathGoal.BLOOM_SECONDS)
	_check(view._stream.is_settled() and view._goal.bloom > 0.95, "al llegar el agua, la meta cobra vida")
	await _screenshot("nueva_41_agua_final")
	await _check_solved("agua")
	await _open_new("agua_corta")
	await _screenshot("nueva_42_agua_corta")
	await _resize_window(WIDE_SIZE)
	await _screenshot("nueva_43_agua_ancha")
	_check_round_fits("agua ancha")
	await _resize_window(PORTRAIT_SIZE)
