extends NewTriviaFlowTest
## Recorre las pruebas nuevas de acción y de gesto: canasta, burbujas, sello y linterna.
## Ejecutar: godot --path . res://tests/lab/new_action_flow_test.tscn (capturas «nueva_»).

const STEP := 0.05


func _run() -> void:
	_check_samples()
	await _frames()
	await _screenshot("nueva_00_catalogo")
	await _walk_catch()
	await _walk_catch_clues()
	await _walk_bubbles()
	await _walk_stamps()
	await _walk_lantern()
	_run_finished = true


func _check_samples() -> void:
	var formats := {}
	for sample in _lab.new_samples:
		formats[sample.get_format_name()] = true
		_check(sample.is_valid() and sample.prompt.begins_with("[Prueba]"), "«%s» es válido y ficticio" % sample.resource_path.get_file())
	_check(formats.size() == 9, "hay ejemplos de los 9 formatos nuevos")
	var data := CatchExerciseData.new()
	data.prompt = "P"
	data.good_items = PackedStringArray(["A"])
	data.bad_items = PackedStringArray(["B"])
	_check(data.is_valid(), "canasta: acepta datos completos")
	data.bad_items = PackedStringArray(["A"])
	_check(not data.is_valid(), "canasta: rechaza un objeto en los dos grupos")
	var cards := StampSortExerciseData.new()
	cards.prompt = "P"
	cards.left_label = "Sí"
	cards.right_label = "No"
	cards.cards = PackedStringArray(["A", "B", "C"])
	cards.card_sides = PackedInt32Array([0, 0, 0])
	_check(not cards.is_valid(), "sello: rechaza una pila de un solo grupo")


# --- Acción --------------------------------------------------------------------

## Coloca un objeto justo sobre la boca de la canasta y avanza hasta que cae dentro.
func _drop_in_basket(is_good: bool) -> void:
	var view := _view() as CatchExerciseView
	var item := ArcadeItem.new("Prueba", is_good, null, ArcadeItem.Shape.CARD)
	view._items.append(item)
	view._item_layer.add_child(item)
	var mouth := view.get_mouth_rect()
	item.position = Vector2(mouth.get_center().x - item.size.x / 2.0, mouth.position.y - item.size.y - 2.0)
	view.advance(STEP)
	view.advance(STEP)


## Deja solo la prueba en marcha: el reloj lo mueve la propia prueba.
func _start_manually() -> ArcadeExerciseView:
	var view := _view() as ArcadeExerciseView
	_check(not view.is_running(), "espera el primer toque para empezar")
	view.set_process(false)
	await _click_at(_at(view._field, view._field.size * Vector2(0.5, 0.3)))
	_check(view.is_running(), "empieza al tocar")
	return view


func _walk_catch() -> void:
	await _open_new("atrapa_actitudes")
	await _screenshot("nueva_01_canasta_inicio")
	var view := await _start_manually() as CatchExerciseView
	var field := view._field
	await _drag([_at(field, Vector2(field.size.x * 0.5, field.size.y - 20.0)), _at(field, Vector2(5.0, field.size.y - 20.0))])
	for i in 30:
		view.advance(STEP)
	_check(view._basket.position.x < 8.0, "la canasta sigue al dedo y no sale del área")
	for i in 60:
		view.advance(STEP)
	await _screenshot("nueva_02_canasta_jugando")
	view._clear_items()
	view._score = 0
	view._spawn_wait = 1000.0
	_drop_in_basket(false)
	await _frames()
	_check(view.get_score() == 0 and _is_wrong(), "un distractor con el contador en cero no baja de cero")
	_drop_in_basket(true)
	_drop_in_basket(true)
	await _frames()
	_check(view.get_score() == 2 and not _is_wrong(), "atrapar lo correcto suma y limpia el error")
	_drop_in_basket(false)
	await _frames()
	_check(view.get_score() == 1 and _is_wrong(), "un distractor resta 1")
	_check(not _help().disabled, "ofrece ayuda tras dos errores")
	await _screenshot("nueva_03_canasta_error")
	await _press_help()
	view._spawn_wait = 0.0
	for i in 4:
		view._spawn()
	_check(view.get_items().all(func(item: ArcadeItem) -> bool: return (item.state == ArcadeItem.State.GLOWING) == item.is_good),
			"la ayuda hace brillar solo lo que encaja")
	view._clear_items()
	view._spawn_wait = 1000.0
	var item := ArcadeItem.new("Se escapa", true, null, ArcadeItem.Shape.CARD)
	view._items.append(item)
	view._item_layer.add_child(item)
	item.position = Vector2(field.size.x - 200.0, field.size.y - 40.0)
	for i in 10:
		view.advance(STEP)
	_check(view.get_items().is_empty() and view.get_score() == 1, "lo que cae al suelo no penaliza")
	await _click(_restart_button())
	_check(view.get_score() == 0 and not view.is_running() and _help().disabled, "reiniciar deja todo en cero")
	await _click_at(_at(field, field.size * 0.5))
	view._spawn_wait = 1000.0
	for i in 5:
		_drop_in_basket(true)
	await _frames()
	await _check_solved("canasta")


func _walk_catch_clues() -> void:
	await _open_new("atrapa_arca", true)
	var view := await _start_manually()
	for i in 90:
		view.advance(STEP)
	_check(view.get_items().size() > 1, "caen varios objetos a la vez")
	await _screenshot("nueva_04_canasta_pistas")


func _walk_bubbles() -> void:
	await _open_new("burbujas_confianza")
	var view := await _start_manually()
	for i in 110:
		view.advance(STEP)
	await _screenshot("nueva_05_burbujas")
	view._spawn_wait = 1000.0
	view._clear_items()
	view._kind_bag = [false, true]
	view._spawn()
	view._spawn()
	var good := view.get_items()[0]
	var bad := view.get_items()[1]
	good.position.y = 80.0
	bad.position.y = 300.0
	await _click_at(_at(good, good.size / 2.0))
	_check(view.get_score() == 1 and view.get_items().size() == 1, "tocar la correcta la revienta y suma")
	await _click_at(_at(bad, bad.size / 2.0))
	_check(view.get_score() == 0 and _is_wrong() and bad.state == ArcadeItem.State.WRONG, "tocar la equivocada resta y la marca")
	await _screenshot("nueva_06_burbujas_error")
	await _wait_round_guard()
	await _click_at(_at(bad, bad.size / 2.0))
	_check(_help().disabled, "tocar otra vez la misma no cuenta como otro error")
	for i in 5:
		view._clear_items()
		view._kind_bag = [true]
		view._spawn()
		var bubble := view.get_items()[0]
		bubble.position.y = 200.0
		await _click_at(_at(bubble, bubble.size / 2.0))
	await _check_solved("burbujas")


# --- Sello ---------------------------------------------------------------------

func _walk_stamps() -> void:
	await _open_new("sello_arca")
	await _screenshot("nueva_07_sello")
	var view := _view() as StampSortExerciseView
	var data := view._data
	var center := _at(view._stage, view._stage.size / 2.0)
	await _drag([center, center + Vector2(30, 0)])
	_check(view.get_card_index() == 0 and not _is_wrong(), "un desliz corto devuelve la tarjeta sin error")
	await _drag([center, center + Vector2(170, 0)])
	_check(_is_wrong() and view.get_card_index() == 0, "deslizar al lado equivocado es un error y la tarjeta se queda")
	await _wait(0.35)
	await _screenshot("nueva_08_sello_error")
	await _click(view._buttons[1])
	_check(not _help().disabled, "ofrece ayuda tras dos errores")
	await _press_help()
	_check(HintOutline.is_marked(view._buttons[0]) and not HintOutline.is_marked(view._buttons[1]), "la ayuda señala el sello correcto")
	await _screenshot("nueva_09_sello_ayuda")
	await _wait_round_guard()
	await _drag([center, center - Vector2(170, 0)])
	_check(view.get_card_index() == 1 and view._card.visible, "acertar muestra la siguiente tarjeta sin esperar la animación")
	await _screenshot("nueva_10_sello_estampado")
	for index in range(1, data.cards.size()):
		await _wait(StampSortExerciseView.CLASSIFY_GUARD_MSEC / 1000.0 + 0.02)
		_double_click(view._buttons[data.card_sides[index]])
		await get_tree().process_frame
		_check(view.get_card_index() == index + 1, "doble toque clasifica una sola tarjeta (%d)" % (index + 1))
	_check(_round().is_solved() and _feedback_state() == TriviaFeedback.State.CORRECT, "sello: se resuelve con la última tarjeta")
	var before := _completed_count
	await _wait(TriviaRound.AUTO_FINISH_SECONDS + 0.3)
	_check(_completed_count == before + 1 and _is_catalog_visible(), "sello: termina solo, sin «Continuar», y avanza una vez")
	await _open_new("sello_actitudes", true)
	view = _view() as StampSortExerciseView
	_check(not HintOutline.is_marked(view._buttons[0]), "con pistas, primero deja pensar")
	await _wait(ClueExerciseView.CLUE_DELAY + 0.3)
	_check(HintOutline.is_marked(view._buttons[0]), "con pistas, señala el sello si el niño se detiene")
	await _screenshot("nueva_11_sello_texto_pistas")


# --- Linterna ------------------------------------------------------------------

func _walk_lantern() -> void:
	await _open_new("linterna_campamento")
	await _screenshot("nueva_12_linterna")
	var view := _view() as LanternSearchExerciseView
	await _click_at(_scene_point(Vector2(0.3, 0.12)))
	_check(not _is_wrong() and view.is_lit(_scene_local(Vector2(0.3, 0.12))), "tocar en la oscuridad solo mueve la luz")
	await _click_at(_scene_point(Vector2(0.32, 0.12)))
	_check(_is_wrong(), "tocar algo iluminado que no es objetivo es un error")
	await _wait_round_guard()
	await _click_at(_scene_point(Vector2(0.3, 0.12)))
	_check(not _help().disabled, "ofrece ayuda tras dos errores")
	await _press_help()
	await _screenshot("nueva_13_linterna_ayuda")
	await _wait_round_guard()
	await _click_at(_scene_point(Vector2(0.3, 0.83)))
	_check(view._progress.found_count() == 1, "tocar el objetivo señalado lo descubre")
	await _press_at(_scene_point(Vector2(0.4, 0.4)))
	_push_drag_at(_scene_point(Vector2(0.765, 0.75)))
	await _wait(0.3)
	_check(view._progress.found_count() == 1, "pasar la luz un instante no basta")
	await _wait(0.6)
	_check(view._progress.found_count() == 2, "mantener la luz descubre el objetivo")
	await _screenshot("nueva_14_linterna_hallazgo")
	_push_drag_at(_scene_point(Vector2(0.69, 0.26)))
	await _wait(0.8)
	await _release_at(_scene_point(Vector2(0.69, 0.26)))
	await _wait(0.8)
	_check(view._darkness.modulate.a < 0.01, "al terminar se ilumina toda la escena")
	await _screenshot("nueva_15_linterna_final")
	await _check_solved("linterna")
	await _open_new("linterna_vara", true)
	await _wait(0.6)
	await _screenshot("nueva_16_linterna_pistas")
	await _resize_window(WIDE_SIZE)
	await _screenshot("nueva_17_linterna_ancha")
	_check_round_fits("linterna ancha")
	await _resize_window(PORTRAIT_SIZE)


func _scene_local(fraction: Vector2) -> Vector2:
	return ImageFitting.fraction_to_point(fraction, (_view() as LanternSearchExerciseView).get_shown_image_rect())


func _scene_point(fraction: Vector2) -> Vector2:
	return _at((_view() as LanternSearchExerciseView)._stage, _scene_local(fraction))
