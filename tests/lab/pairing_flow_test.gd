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
	_check(_left(0) != null and _items("RightColumn").size() == 3, "muestra tres elementos por columna")
	_check(PackedInt32Array(_display_order("RightColumn")) != PackedInt32Array([0, 1, 2]), "mezcla la columna derecha")
	_check(_check_button().disabled and _check_button().text == PairingExerciseView.INCOMPLETE_TEXT,
			"«Comprobar» espera a que estén todas las parejas")
	await _screenshot("pareo_01_inicio")

	await _walk_selection()
	await _walk_first_error()
	await _walk_retry_and_help()
	await _walk_success()
	await _walk_restart_and_continue()
	await _walk_layout()
	_run_finished = true


func _walk_selection() -> void:
	await _click(_left(0))
	_check(_left(0).state == S.SELECTED, "toca un elemento y queda elegido")
	await _click(_left(1))
	_check(_left(1).state == S.SELECTED and _left(0).state == S.NORMAL, "otro de la misma columna cambia la elección")
	await _click(_left(1))
	_check(_left(1).state == S.NORMAL, "tocar el elegido lo suelta")

	await _click(_right(1))
	await _click(_left(1))
	_check(_is_pair(1, 1, S.PAIRED), "se puede empezar por la columna derecha")
	await _click(_left(0))
	await _click(_right(1))
	_check(_is_pair(0, 1, S.PAIRED) and _left(1).state == S.NORMAL, "una nueva pareja deshace la anterior")
	await _click(_left(0))
	_check(_left(0).state == S.SELECTED and _right(1).state == S.NORMAL, "tocar un elemento unido lo separa y lo elige")
	await _click(_left(0))


## Parejas 0-1 y 1-0 equivocadas; 2-2 correcta.
func _walk_first_error() -> void:
	await _pair(0, 1)
	await _pair(1, 0)
	await _pair(2, 2)
	_check(not _check_button().disabled and _check_button().text == PairingExerciseView.CHECK_TEXT,
			"habilita «Comprobar» con todas las parejas")
	await _screenshot("pareo_02_parejas")

	await _click(_check_button())
	_check(_is_pair(0, 1, S.WRONG) and _is_pair(1, 0, S.WRONG), "marca las parejas equivocadas")
	_check(_is_pair(2, 2, S.CORRECT), "marca la pareja correcta")
	_check(_feedback().visible and _button("RetryButton").visible, "ofrece reintentar tras el error")
	_check(not _button("HelpButton").visible, "no ofrece ayuda tras un solo error")
	_check(_label_text("Message").contains(_sample().hint), "muestra la pista")
	_check(_check_button().disabled, "bloquea «Comprobar» tras el error")
	await _screenshot("pareo_03_error")

	await _click(_left(0))
	_check(_left(0).state == S.WRONG, "ignora toques antes de reintentar")


func _walk_retry_and_help() -> void:
	await _click(_button("RetryButton"))
	_check(not _feedback().visible, "oculta el panel al reintentar")
	_check(_left(0).state == S.NORMAL and _right(1).state == S.NORMAL, "deshace las parejas equivocadas")
	_check(_is_pair(2, 2, S.CORRECT) and _right(2).disabled, "conserva fija la pareja correcta")
	await _click(_right(2))
	await _click(_left(0))
	_check(_is_pair(2, 2, S.CORRECT) and _left(0).state == S.SELECTED, "la pareja fija no se puede tocar")
	await _click(_left(0))

	await _pair(0, 1)
	await _pair(1, 0)
	await _click(_check_button())
	_check(_button("HelpButton").visible, "ofrece ayuda tras dos errores")
	await _click(_button("HelpButton"))
	_check(_label_text("Message").contains("mismo número"), "explica cómo seguir la ayuda del Pareo")
	_check(_left(0).state == S.HINTED and _right(0).state == S.HINTED and _right(0).pair_number == 1,
			"la ayuda numera la primera pareja que falta")
	_check(_left(1).pair_number == 2 and _right(1).state == S.HINTED and _right(1).pair_number == 2,
			"la ayuda numera la segunda pareja que falta")
	_check(_is_pair(2, 2, S.CORRECT), "la ayuda respeta la pareja fija")
	await _screenshot("pareo_04_ayuda")


func _walk_success() -> void:
	await _pair(0, 0)
	await _pair(1, 1)
	await _click(_check_button())
	_check(_is_pair(0, 0, S.CORRECT) and _is_pair(1, 1, S.CORRECT), "marca todas las parejas como correctas")
	_check(_button("ContinueButton").visible, "habilita «Continuar» tras el acierto")
	_check(_label_text("Message") == _sample().explanation, "muestra la explicación")
	await _click(_left(0))
	_check(_left(0).state == S.CORRECT, "ignora toques después del acierto")
	await _screenshot("pareo_05_acierto")


func _walk_restart_and_continue() -> void:
	await _click(_button("RestartButton"))
	_check(not _feedback().visible, "el reinicio oculta el panel")
	_check(_items("LeftColumn").size() == 3 and _items("RightColumn").size() == 3, "el reinicio no duplica elementos")
	var all_clean := true
	for item in _items("LeftColumn") + _items("RightColumn"):
		all_clean = all_clean and item.state == S.NORMAL and not item.disabled
	_check(all_clean, "el reinicio deja todos los elementos libres y activos")
	_check(_check_button().disabled, "el reinicio vuelve a bloquear «Comprobar»")

	for index in 3:
		await _pair(index, index)
	await _click(_check_button())
	_check(_button("ContinueButton").visible, "acierto directo tras reiniciar")
	_double_click(_button("ContinueButton"))
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible(), "vuelve al catálogo")
	_check(_label_text("StatusLabel").contains("sin ayuda"), "registra que el reinicio borró la ayuda")


## Cuatro parejas con el panel de error abierto deben caber en la pantalla vertical.
func _walk_layout() -> void:
	await _open_sample(FOUR_PAIR_SAMPLE)
	_check(_items("LeftColumn").size() == 4, "el segundo ejemplo tiene cuatro parejas")
	for index in 4:
		await _pair(index, (index + 1) % 4)
	await _click(_check_button())
	var viewport_height := get_viewport().get_visible_rect().size.y
	_check(_feedback().get_global_rect().end.y <= viewport_height, "el panel de error cabe en vertical con cuatro parejas")
	_check(_button("BackButton").get_global_rect().position.y >= COLUMN_TOP_MARGIN - 1.0,
			"la columna conserva su margen superior con cuatro parejas")
	await _screenshot("pareo_06_cuatro_parejas")
	get_window().size = WIDE_SIZE
	await _frames(6)
	await _screenshot("pareo_07_ventana_ancha")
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
	_check(not data.is_valid(), "rechaza columnas de distinto tamaño")
	data.right_items = PackedStringArray(["a", " "])
	_check(not data.is_valid(), "rechaza elementos vacíos")

	var board := PairingBoard.new(3)
	board.link(0, 1)
	board.link(2, 1)
	_check(board.right_for(0) == PairingBoard.NONE and board.left_for(1) == 2, "el tablero mueve un elemento a su nueva pareja")
	board.lock_left(2)
	board.link(0, 1)
	board.unlink_right(1)
	_check(board.left_for(1) == 2, "el tablero no deshace parejas fijas")


# --- Ayudantes ---------------------------------------------------------------

func _pair(left_index: int, right_index: int) -> void:
	await _click(_left(left_index))
	await _click(_right(right_index))


func _is_pair(left_index: int, right_index: int, state: PairingItem.State) -> bool:
	var left := _left(left_index)
	var right := _right(right_index)
	return left.state == state and right.state == state and left.pair_number == right.pair_number


func _sample() -> PairingExerciseData:
	return _lab.samples[THREE_PAIR_SAMPLE] as PairingExerciseData


func _view() -> PairingExerciseView:
	return _lab.find_child("PairingExercise", true, false) as PairingExerciseView


func _check_button() -> Button:
	return _button("CheckAnswerButton")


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
