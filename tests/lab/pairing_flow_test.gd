extends LabFlowTest
## Recorre «Pareo» en el laboratorio con clics de ratón enviados al viewport.
## Ejecutar: godot --path . res://tests/lab/pairing_flow_test.tscn
## Guarda capturas (prefijo «pareo_») en user://test_screenshots y termina con código 0 si todo pasa.

const THREE_PAIR_SAMPLE := 2
const FOUR_PAIR_SAMPLE := 3
## Margen superior de la columna del laboratorio (trivia_lab.tscn).
const COLUMN_TOP_MARGIN := 40.0

const S := PairingItem.State


func _run() -> void:
	_check_data_and_board()
	await _frames()
	await _open_sample(THREE_PAIR_SAMPLE)
	_check(_view() != null, "abre el Pareo desde el catálogo")
	_check(_items("LeftColumn").size() == 3 and _items("RightColumn").size() == 3, "muestra tres tarjetas por grupo")
	_check(PackedInt32Array(_display_order("RightColumn")) != PackedInt32Array([0, 1, 2]), "mezcla el grupo derecho")
	_check(_progress() == "Parejas unidas: 0 de 3", "muestra el contador en 0")
	await _screenshot("pareo_01_inicio")

	await _walk_selection()
	await _walk_correct_pair()
	await _walk_wrong_pair()
	await _walk_retry_and_help()
	await _walk_success()
	await _walk_restart_and_continue()
	await _walk_layout()
	_run_finished = true


func _walk_selection() -> void:
	await _click(_left(0))
	_check(_left(0).state == S.SELECTED, "toca una tarjeta y queda elegida")
	await _click(_left(1))
	_check(_left(1).state == S.SELECTED and _left(0).state == S.NORMAL, "otra del mismo grupo cambia la elección")
	await _click(_left(1))
	_check(_left(1).state == S.NORMAL, "tocar la elegida la suelta")
	_check(not _feedback().visible, "elegir no cuenta como intento")


## Empieza por el grupo derecho para comprobar que el orden no importa.
func _walk_correct_pair() -> void:
	await _pair_from_right(2, 2)
	_check(_is_pair(2, 2, S.JOINED) and _left(2).pair_number == 3, "una pareja correcta queda unida")
	_check(_left(2).disabled and _right(2).disabled, "las tarjetas unidas ya no se pueden tocar")
	_check(_progress() == "Parejas unidas: 1 de 3", "el contador avanza")
	_check(not _feedback().visible, "una pareja correcta no termina el ejercicio")
	await _click(_right(2))
	await _click(_left(0))
	_check(_is_pair(2, 2, S.JOINED) and _left(0).state == S.SELECTED, "tocar una unida no la separa")
	await _click(_left(0))


func _walk_wrong_pair() -> void:
	await _pair(0, 1)
	_check(_left(0).state == S.WRONG and _right(1).state == S.WRONG, "marca la combinación equivocada")
	_check(_feedback().visible and _button("RetryButton").visible, "ofrece reintentar tras el error")
	_check(not _button("HelpButton").visible, "no ofrece ayuda tras un solo error")
	_check(_label_text("Message").contains(_sample().hint), "muestra la pista")
	_check(_is_pair(2, 2, S.JOINED), "el error no deshace las parejas unidas")
	await _screenshot("pareo_02_error")
	await _click(_left(1))
	_check(_left(1).state == S.NORMAL, "ignora toques antes de reintentar")


func _walk_retry_and_help() -> void:
	await _click(_button("RetryButton"))
	_check(not _feedback().visible, "oculta el panel al reintentar")
	_check(_left(0).state == S.NORMAL and _right(1).state == S.NORMAL, "suelta la combinación equivocada")

	await _pair(1, 0)
	_check(_button("HelpButton").visible, "ofrece ayuda tras dos errores")
	await _click(_button("HelpButton"))
	_check(_label_text("Message") == _view().get_help_message(), "explica cómo seguir la ayuda del Pareo")
	_check(_left(0).state == S.HINTED and _right(0).state == S.HINTED, "la ayuda marca la siguiente pareja")
	_check(_left(1).state == S.NORMAL and _right(1).state == S.NORMAL, "la ayuda resuelve un solo paso")
	await _screenshot("pareo_03_ayuda")


func _walk_success() -> void:
	await _pair(0, 0)
	_check(_is_pair(0, 0, S.JOINED), "une la pareja marcada por la ayuda")
	_check(_progress() == "Parejas unidas: 2 de 3", "el contador sigue avanzando")
	await _pair(1, 1)
	_check(_is_pair(1, 1, S.JOINED) and _progress() == "Parejas unidas: 3 de 3", "une la última pareja")
	_check(_button("ContinueButton").visible, "habilita «Continuar» al unir todas")
	_check(_label_text("Message") == _sample().explanation, "muestra la explicación")
	await _screenshot("pareo_04_acierto")


func _walk_restart_and_continue() -> void:
	await _click(_button("RestartButton"))
	_check(not _feedback().visible, "el reinicio oculta el panel")
	_check(_items("LeftColumn").size() == 3 and _items("RightColumn").size() == 3, "el reinicio no duplica tarjetas")
	var all_clean := true
	for item in _items("LeftColumn") + _items("RightColumn"):
		all_clean = all_clean and item.state == S.NORMAL and not item.disabled
	_check(all_clean, "el reinicio deja todas las tarjetas libres y activas")
	_check(_progress() == "Parejas unidas: 0 de 3", "el reinicio pone el contador en 0")

	await _pair(0, 0)
	await _pair(1, 1)
	await _click(_left(2))
	_double_click(_right(2))
	await _frames()
	_check(_button("ContinueButton").visible, "acierto directo tras reiniciar")
	await _wait_feedback_guard()
	_double_click(_button("ContinueButton"))
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible(), "vuelve al catálogo")
	_check(_label_text("StatusLabel").contains("sin ayuda"), "registra que el reinicio borró la ayuda")


## Cuatro parejas con el panel de error abierto deben caber en la pantalla vertical.
func _walk_layout() -> void:
	await _open_sample(FOUR_PAIR_SAMPLE)
	_check(_items("LeftColumn").size() == 4, "el segundo ejemplo tiene cuatro parejas")
	await _pair(0, 0)
	await _pair(1, 2)
	var viewport_height := get_viewport().get_visible_rect().size.y
	_check(_feedback().get_global_rect().end.y <= viewport_height, "el panel de error cabe en vertical con cuatro parejas")
	_check(_button("BackButton").get_global_rect().position.y >= COLUMN_TOP_MARGIN - 1.0,
			"la columna conserva su margen superior con cuatro parejas")
	await _screenshot("pareo_05_cuatro_parejas")
	get_window().size = WIDE_SIZE
	await _frames(6)
	await _screenshot("pareo_06_ventana_ancha")
	await _click(_button("BackButton"))
	get_window().size = PORTRAIT_SIZE
	_check(_is_catalog_visible(), "«Volver» regresa al catálogo")


func _check_data_and_board() -> void:
	var data := PairingExerciseData.new()
	data.prompt = "Prueba"
	data.left_items = PackedStringArray(["A", "B"])
	data.right_items = PackedStringArray(["a", "b"])
	_check(data.is_valid(), "datos con dos parejas son válidos")
	data.right_items = PackedStringArray(["a"])
	_check(not data.is_valid(), "rechaza grupos de distinto tamaño")
	data.right_items = PackedStringArray(["a", " "])
	_check(not data.is_valid(), "rechaza tarjetas vacías")

	var board := PairingBoard.new(3)
	board.join(1, 1)
	_check(board.first_free_left() == 0 and board.get_joined_count() == 1, "el tablero cuenta las parejas unidas")
	board.join(0, 0)
	_check(board.first_free_left() == 2 and board.left_for(0) == 0, "el tablero señala la siguiente pareja libre")
	board.join(2, 2)
	_check(board.is_complete() and board.first_free_left() == PairingBoard.NONE, "el tablero se completa")


# --- Ayudantes ---------------------------------------------------------------

func _pair(left_index: int, right_index: int) -> void:
	await _click(_left(left_index))
	await _click(_right(right_index))


func _pair_from_right(right_index: int, left_index: int) -> void:
	await _click(_right(right_index))
	await _click(_left(left_index))


func _is_pair(left_index: int, right_index: int, state: PairingItem.State) -> bool:
	var left := _left(left_index)
	var right := _right(right_index)
	return left.state == state and right.state == state and left.pair_number == right.pair_number


func _progress() -> String:
	return _label_text("ProgressLabel")


func _sample() -> PairingExerciseData:
	return _lab.samples[THREE_PAIR_SAMPLE] as PairingExerciseData


func _view() -> PairingExerciseView:
	return _lab.find_child("PairingExercise", true, false) as PairingExerciseView


func _left(item_index: int) -> PairingItem:
	return _find_item("LeftColumn", item_index)


func _right(item_index: int) -> PairingItem:
	return _find_item("RightColumn", item_index)


func _find_item(column_name: String, item_index: int) -> PairingItem:
	for item in _items(column_name):
		if item.item_index == item_index:
			return item
	return null


func _items(column_name: String) -> Array[PairingItem]:
	var items: Array[PairingItem] = []
	var column := _view().find_child(column_name, true, false)
	for child in column.get_children():
		if child is PairingItem and not child.is_queued_for_deletion():
			items.append(child)
	return items


func _display_order(column_name: String) -> Array[int]:
	var order: Array[int] = []
	for item in _items(column_name):
		order.append(item.item_index)
	return order
