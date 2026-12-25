extends LabFlowTest
## Recorre «Ordena la palabra» en el laboratorio con clics de ratón enviados al viewport.
## Ejecutar: godot --path . res://tests/lab/word_order_flow_test.tscn
## Guarda capturas (prefijo «ordena_») en user://test_screenshots y termina con código 0 si todo pasa.

const MAPA_SAMPLE := 4
const BRUJULA_SAMPLE := 5

const S := OrderBox.State

## Letra de cada ficha en el orden de la bandeja, leída al abrir o reiniciar.
var _tile_letters: Array[String] = []


func _run() -> void:
	_check_data_and_slots()
	await _frames()
	await _open_sample(MAPA_SAMPLE)
	_check(_view() != null, "abre «Ordena la palabra» desde el catálogo")
	_read_tile_letters()
	_check(_slot_boxes().size() == 4 and _tile_boxes().size() == 4, "muestra cuatro casillas y cuatro fichas")
	_check("".join(PackedStringArray(_tile_letters)) != "MAPA", "mezcla las fichas")
	_check(_all_slots_are(S.EMPTY), "empieza con las casillas vacías")
	_check(_ready_button().disabled, "«Listo» espera a que se llenen las casillas")
	await _screenshot("ordena_01_inicio")

	await _walk_placing_and_returning()
	await _walk_first_error()
	await _walk_retry_and_help()
	await _walk_success()
	await _walk_restart_and_continue()
	await _walk_layout()
	_run_finished = true


func _walk_placing_and_returning() -> void:
	var m := _tile("M")
	var p := _tile("P")
	await _click(_tile_boxes()[m])
	_check(_slot(0).shown_text == "M" and _tile_boxes()[m].state == S.USED, "una ficha va a la primera casilla libre")
	_check(_tile_boxes()[m].disabled, "una ficha colocada no se puede volver a tocar")
	await _click(_tile_boxes()[p])
	_check(_slot(1).shown_text == "P", "la siguiente ficha ocupa la siguiente casilla")
	await _click(_slot(0))
	_check(_slot(0).state == S.EMPTY and _tile_boxes()[m].state == S.FILLED, "tocar una casilla devuelve su letra a la bandeja")
	_check(_slot(1).shown_text == "P", "las demás casillas no se mueven")
	await _click(_tile_boxes()[m])
	_check(_slot(0).shown_text == "M", "una ficha llena el primer hueco")
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL and _help().disabled, "colocar y quitar no cuenta como intento")
	await _click(_slot(0))
	await _click(_slot(1))


## «AMPA»: las dos primeras casillas están mal y las dos últimas bien.
func _walk_first_error() -> void:
	await _type_word("AMPA")
	_check(not _ready_button().disabled, "habilita «Listo» con todas las casillas llenas")
	await _screenshot("ordena_02_llena")
	await _press_primary()
	_check(_slot(0).state == S.WRONG and _slot(1).state == S.WRONG, "marca las letras mal colocadas")
	_check(_slot(2).state == S.CORRECT and _slot(3).state == S.CORRECT, "marca las letras bien colocadas")
	_check(_feedback_state() == TriviaFeedback.State.WRONG and _button("RetryButton") == null, "muestra el error sin botón de reintento")
	_check(_help().disabled, "no ofrece ayuda tras un solo error")
	_check(_feedback().get_message().contains(_sample().hint), "muestra la pista")
	_check(_slot(0).shown_text == "A" and _slot(1).shown_text == "M", "las letras mal colocadas se quedan en su casilla")
	await _screenshot("ordena_03_error")


func _walk_retry_and_help() -> void:
	await _click(_slot(0))
	_check(_slot(0).state == S.EMPTY and _slot(1).state == S.FILLED, "tocar una casilla «revisa» la devuelve y quita las marcas")
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL, "el panel vuelve a la instrucción")
	await _click(_slot(1))
	_check(_slot(2).state == S.CORRECT and _slot(3).state == S.CORRECT, "conserva fijas las letras bien colocadas")
	await _click(_slot(2))
	_check(_slot(2).shown_text == "P", "una letra fija no se puede quitar")

	await _type_word("AM")
	await _press_primary()
	_check(not _help().disabled, "ofrece ayuda tras dos errores")
	await _press_help()
	_check(_feedback().get_message() == _view().get_help_message(), "explica cómo seguir la ayuda")
	var hinted := _hinted_tiles()
	_check(_slot(0).state == S.HINTED and _slot(1).state == S.EMPTY, "la ayuda devuelve las letras no fijas y señala la siguiente casilla")
	_check(hinted.size() == 1 and _tile_letters[hinted[0]] == "M", "la ayuda marca la ficha que va ahí")
	await _screenshot("ordena_04_ayuda")


func _walk_success() -> void:
	await _click(_tile_boxes()[_hinted_tiles()[0]])
	_check(_slot(0).shown_text == "M" and _hinted_tiles().is_empty(), "coloca la ficha marcada y quita la ayuda")
	await _type_word("A")
	await _press_primary()
	_check(_all_slots_are(S.CORRECT), "marca la palabra completa como correcta")
	_check(_round().is_solved() and _primary().text == "Continuar" and not _primary().disabled, "habilita «Continuar» tras el acierto")
	_check(_feedback().get_message() == _sample().explanation, "muestra la explicación")
	await _click(_slot(1))
	_check(_slot(1).state == S.CORRECT, "ignora toques después del acierto")
	await _screenshot("ordena_05_acierto")


## Coloca las dos A en el orden contrario para comprobar que son intercambiables.
func _walk_restart_and_continue() -> void:
	await _click(_restart_button())
	_read_tile_letters()
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL, "el reinicio vuelve a la instrucción")
	_check(_slot_boxes().size() == 4 and _tile_boxes().size() == 4, "el reinicio no duplica fichas ni casillas")
	_check(_all_slots_are(S.EMPTY) and _ready_button().disabled, "el reinicio vacía las casillas")
	var all_tiles_free := true
	for box in _tile_boxes():
		all_tiles_free = all_tiles_free and box.state == S.FILLED and not box.disabled
	_check(all_tiles_free, "el reinicio devuelve todas las fichas a la bandeja")

	var a_tiles := _tiles_with("A")
	await _click(_tile_boxes()[_tile("M")])
	await _click(_tile_boxes()[a_tiles[1]])
	await _click(_tile_boxes()[_tile("P")])
	await _click(_tile_boxes()[a_tiles[0]])
	await _wait_round_guard()
	_double_click(_ready_button())
	await _frames()
	_check(_round().is_solved() and _completed_count == 0, "acepta las letras repetidas en cualquier orden")
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible(), "vuelve al catálogo")
	_check(_label_text("StatusLabel").contains("con ayuda"), "reiniciar no borra la ayuda usada, como en el juego")


func _walk_layout() -> void:
	await _open_sample(BRUJULA_SAMPLE)
	_read_tile_letters()
	_check(_tile_letters.has("Ú"), "la tilde se muestra en la ficha")
	await _type_word("BRÚJULA".reverse())
	await _press_primary()
	_check_round_fits("siete letras con el panel de error")
	await _screenshot("ordena_06_siete_letras")

	var longest := WordOrderExerciseData.new()
	longest.prompt = "[Prueba] Palabra de ocho letras."
	longest.word = "LINTERNA"
	await _dismiss_result()
	_lab.open_sample(longest)
	await _frames()
	var slot_row := _view().find_child("SlotRow", true, false) as Control
	_check(slot_row.get_combined_minimum_size().x <= _view().size.x, "ocho casillas caben en una fila")
	await _screenshot("ordena_07_ocho_letras")
	get_window().size = WIDE_SIZE
	await _frames(6)
	_check_round_fits("«Ordena la palabra» ancho")
	await _screenshot("ordena_08_ventana_ancha")
	await _leave()
	get_window().size = PORTRAIT_SIZE
	_check(_is_catalog_visible(), "«Volver» regresa al catálogo")


func _check_data_and_slots() -> void:
	var data := WordOrderExerciseData.new()
	data.prompt = "Prueba"
	data.word = "MANÁ"
	_check(data.is_valid() and data.get_letters() == PackedStringArray(["M", "A", "N", "Á"]), "separa una ficha por letra, con tilde")
	_check(data.is_letter_correct(3, "Á") and not data.is_letter_correct(3, "A"), "la tilde cuenta al comprobar")
	data.word = "A"
	_check(not data.is_valid(), "rechaza palabras de una letra")
	data.word = "ARQUEÓLOGO"
	_check(not data.is_valid(), "rechaza palabras de más de ocho letras")
	data.word = "LA FE"
	_check(not data.is_valid(), "rechaza espacios")

	var slots := OrderSlots.new(3)
	slots.place(2)
	slots.place(0)
	slots.remove(0)
	_check(slots.first_empty_slot() == 0 and slots.place(1) == 0, "las casillas se llenan por el primer hueco")
	_check(slots.place(1) == OrderSlots.EMPTY, "una ficha no ocupa dos casillas")
	slots.lock(1)
	slots.clear_unlocked()
	_check(slots.tile_at(1) == 0 and slots.tile_at(0) == OrderSlots.EMPTY, "vaciar respeta las casillas fijas")


# --- Ayudantes ---------------------------------------------------------------

## Toca, en orden, una ficha libre por cada letra.
func _type_word(letters: String) -> void:
	for letter in letters:
		await _click(_tile_boxes()[_tile(letter)])


func _read_tile_letters() -> void:
	_tile_letters.clear()
	for box in _tile_boxes():
		_tile_letters.append(box.shown_text)


## Primera ficha libre con esa letra.
func _tile(letter: String) -> int:
	for tile_index in _tiles_with(letter):
		if _tile_boxes()[tile_index].state != S.USED:
			return tile_index
	return -1


func _tiles_with(letter: String) -> Array[int]:
	var indices: Array[int] = []
	for tile_index in _tile_letters.size():
		if _tile_letters[tile_index] == letter:
			indices.append(tile_index)
	return indices


func _hinted_tiles() -> Array[int]:
	var indices: Array[int] = []
	for tile_index in _tile_boxes().size():
		if _tile_boxes()[tile_index].state == S.HINTED:
			indices.append(tile_index)
	return indices


func _all_slots_are(state: OrderBox.State) -> bool:
	for box in _slot_boxes():
		if box.state != state:
			return false
	return true


func _sample() -> WordOrderExerciseData:
	return _lab.samples[MAPA_SAMPLE] as WordOrderExerciseData


func _view() -> WordOrderExerciseView:
	return _lab.find_child("WordOrderExercise", true, false) as WordOrderExerciseView


func _ready_button() -> Button:
	return _primary()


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
