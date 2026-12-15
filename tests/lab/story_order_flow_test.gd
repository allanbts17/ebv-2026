extends LabFlowTest
## Recorre «Ordena la historia» en el laboratorio con clics de ratón enviados al viewport.
## Ejecutar: godot --path . res://tests/lab/story_order_flow_test.tscn
## Guarda capturas (prefijo «historia_») en user://test_screenshots y termina con código 0 si todo pasa.

const FOUR_PANEL_SAMPLE := 7
const THREE_PANEL_SAMPLE := 8
## Margen superior de la columna del laboratorio (trivia_lab.tscn).
const COLUMN_TOP_MARGIN := 40.0

const S := OrderBox.State


func _run() -> void:
	_check_data()
	await _frames()
	await _open_sample(FOUR_PANEL_SAMPLE)
	_check(_view() != null, "abre «Ordena la historia» desde el catálogo")
	_check(_slot_boxes().size() == 4 and _tile_boxes().size() == 4, "muestra cuatro casillas y cuatro viñetas")
	_check(_slot(0).state == S.EMPTY and _slot(0).shown_text == "1" and _slot(3).shown_text == "4", "las casillas vacías muestran su posición")
	_check(_tray_order() != [0, 1, 2, 3], "mezcla las viñetas")
	var image := _tile_boxes()[0].find_child("ItemImage", true, false) as TextureRect
	_check(image.visible and image.texture != null, "cada viñeta muestra su dibujo")
	_check(_ready_button().disabled, "«Listo» espera a que se llene la fila")
	await _screenshot("historia_01_inicio")

	await _walk_placing_and_changing()
	await _walk_first_error()
	await _walk_retry_and_help()
	await _walk_success()
	await _walk_restart_and_continue()
	await _walk_layout()
	_run_finished = true


func _walk_placing_and_changing() -> void:
	await _place(0)
	await _place(2)
	_check(_slot_panel(0) == 0 and _slot_panel(1) == 2, "cada viñeta ocupa la siguiente casilla libre")
	await _click(_slot(0))
	_check(_slot(0).state == S.EMPTY and _tile_boxes()[_tile(0)].state == S.FILLED, "tocar una casilla devuelve la viñeta")
	await _place(1)
	_check(_slot_panel(0) == 1 and _slot_panel(1) == 2, "se puede cambiar una viñeta antes de «Listo»")
	_check(not _feedback().visible, "colocar y retirar no cuenta como intento")
	await _click(_slot(0))
	await _click(_slot(1))


## Orden 1-3-2-4: la segunda posición es la primera que conviene revisar.
func _walk_first_error() -> void:
	for panel in [0, 2, 1, 3]:
		await _place(panel)
	_check(not _ready_button().disabled, "habilita «Listo» con la fila llena")
	await _click(_ready_button())
	_check(_slot(1).state == S.WRONG, "señala la primera posición que conviene revisar")
	_check(_slot(0).state == S.CORRECT, "las viñetas anteriores se dan por buenas")
	_check(_slot(2).state == S.FILLED and _slot(3).state == S.FILLED, "no marca las posiciones posteriores")
	_check(_feedback().visible and _button("RetryButton").visible, "ofrece reintentar tras el error")
	_check(not _button("HelpButton").visible, "no ofrece ayuda tras un solo error")
	_check(_label_text("Message").contains(_sample().hint), "muestra la pista")
	await _screenshot("historia_02_error")
	var viewport_height := get_viewport().get_visible_rect().size.y
	_check(_feedback().get_global_rect().end.y <= viewport_height, "el panel de error cabe en vertical con cuatro viñetas")
	_check(_button("BackButton").get_global_rect().position.y >= COLUMN_TOP_MARGIN - 1.0, "la columna conserva su margen superior")
	await _click(_slot(2))
	_check(_slot(2).state == S.FILLED, "ignora toques antes de reintentar")


func _walk_retry_and_help() -> void:
	await _click(_button("RetryButton"))
	_check(not _feedback().visible, "oculta el panel al reintentar")
	_check(_slot(0).state == S.CORRECT and _slot(0).disabled, "la viñeta confirmada queda fija")
	var rest_empty := _slot(1).state == S.EMPTY and _slot(2).state == S.EMPTY and _slot(3).state == S.EMPTY
	_check(rest_empty, "desde la posición señalada, las viñetas vuelven a la bandeja")

	for panel in [2, 1, 3]:
		await _place(panel)
	await _click(_ready_button())
	_check(_button("HelpButton").visible, "ofrece ayuda tras dos errores")
	await _click(_button("HelpButton"))
	_check(_label_text("Message") == _view().get_help_message(), "explica cómo seguir la ayuda")
	_check(_slot(1).state == S.HINTED and _slot(2).state == S.EMPTY, "la ayuda señala la siguiente casilla")
	_check(_hinted_tiles() == [_tile(1)], "la ayuda marca la viñeta que va ahí")
	await _screenshot("historia_03_ayuda")


func _walk_success() -> void:
	await _place(1)
	_check(_hinted_tiles().is_empty(), "colocar la viñeta marcada quita la ayuda")
	await _place(2)
	await _place(3)
	await _click(_ready_button())
	var all_correct := true
	for box in _slot_boxes():
		all_correct = all_correct and box.state == S.CORRECT
	_check(all_correct, "marca la historia completa como correcta")
	_check(_button("ContinueButton").visible and _label_text("Message") == _sample().explanation, "muestra la explicación y «Continuar»")
	await _click(_slot(3))
	_check(_slot(3).state == S.CORRECT, "ignora toques después del acierto")
	await _screenshot("historia_04_acierto")


func _walk_restart_and_continue() -> void:
	await _click(_button("RestartButton"))
	_check(not _feedback().visible, "el reinicio oculta el panel")
	_check(_slot_boxes().size() == 4 and _tile_boxes().size() == 4, "el reinicio no duplica viñetas ni casillas")
	var all_clean := true
	for box in _slot_boxes():
		all_clean = all_clean and box.state == S.EMPTY
	for box in _tile_boxes():
		all_clean = all_clean and box.state == S.FILLED and not box.disabled
	_check(all_clean and _ready_button().disabled, "el reinicio vacía la fila y devuelve las viñetas")
	for panel in 4:
		await _place(panel)
	_double_click(_ready_button())
	await _frames()
	_check(_button("ContinueButton").visible, "acierto directo tras reiniciar")
	await _wait_feedback_guard()
	_double_click(_button("ContinueButton"))
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible() and _label_text("StatusLabel").contains("sin ayuda"), "vuelve al catálogo sin ayuda registrada")


func _walk_layout() -> void:
	await _open_sample(THREE_PANEL_SAMPLE)
	_check(_slot_boxes().size() == 3, "el segundo ejemplo tiene tres viñetas")
	for panel in [0, 2, 1]:
		await _place(panel)
	await _click(_ready_button())
	_check(_slot(1).state == S.WRONG and _slot(2).state == S.FILLED, "con tres viñetas también se señala solo la primera")
	await _screenshot("historia_05_tres_vinetas")
	get_window().size = WIDE_SIZE
	await _frames(6)
	await _screenshot("historia_06_ventana_ancha")
	await _click(_button("BackButton"))
	get_window().size = PORTRAIT_SIZE
	_check(_is_catalog_visible(), "«Volver» regresa al catálogo")


func _check_data() -> void:
	var data := StoryOrderExerciseData.new()
	data.prompt = "Prueba"
	data.captions = PackedStringArray(["a", "b", "c"])
	_check(data.is_valid(), "tres viñetas sin dibujo son válidas")
	data.captions = PackedStringArray(["a", "b"])
	_check(not data.is_valid(), "rechaza menos de tres viñetas")
	data.captions = PackedStringArray(["a", "b", "c", "d", "e"])
	_check(not data.is_valid(), "rechaza más de cuatro viñetas")
	data.captions = PackedStringArray(["a", " ", "c"])
	_check(not data.is_valid(), "rechaza pies vacíos")
	data.captions = PackedStringArray(["a", "b", "c"])
	data.images = [PlaceholderTexture2D.new()]
	_check(not data.is_valid(), "rechaza dibujos que no coinciden con las viñetas")


# --- Ayudantes ---------------------------------------------------------------

## Toca la viñeta libre de la bandeja que corresponde a ese paso de la historia.
func _place(panel: int) -> void:
	await _click(_tile_boxes()[_tile(panel)])


func _tile(panel: int) -> int:
	var caption := _sample_captions()[panel]
	for tile_index in _tile_boxes().size():
		var box := _tile_boxes()[tile_index]
		if box.state != S.USED and box.shown_text == caption:
			return tile_index
	return -1


func _slot_panel(slot_index: int) -> int:
	return _sample_captions().find(_slot(slot_index).shown_text)


func _tray_order() -> Array[int]:
	var order: Array[int] = []
	for box in _tile_boxes():
		order.append(_sample_captions().find(box.shown_text))
	return order


func _hinted_tiles() -> Array[int]:
	var indices: Array[int] = []
	for tile_index in _tile_boxes().size():
		if _tile_boxes()[tile_index].state == S.HINTED:
			indices.append(tile_index)
	return indices


## Pies del ejemplo abierto, en el orden correcto de la historia.
func _sample_captions() -> PackedStringArray:
	return (_round().get("_data") as StoryOrderExerciseData).captions


func _sample() -> StoryOrderExerciseData:
	return _lab.samples[FOUR_PANEL_SAMPLE] as StoryOrderExerciseData


func _view() -> StoryOrderExerciseView:
	return _lab.find_child("StoryOrderExercise", true, false) as StoryOrderExerciseView


func _ready_button() -> Button:
	return _button("ReadyButton")


func _slot(slot_index: int) -> OrderBox:
	return _slot_boxes()[slot_index]


func _slot_boxes() -> Array[OrderBox]:
	return _boxes_in("SlotRow")


func _tile_boxes() -> Array[OrderBox]:
	return _boxes_in("Tray")


func _boxes_in(container_name: String) -> Array[OrderBox]:
	var boxes: Array[OrderBox] = []
	for child in _view().find_child(container_name, true, false).get_children():
		if child is OrderBox and not child.is_queued_for_deletion():
			boxes.append(child)
	return boxes
