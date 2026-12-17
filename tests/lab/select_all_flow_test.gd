extends LabFlowTest
## Recorre «Elige todas las que encajan» en el laboratorio con clics de ratón enviados al viewport.
## Ejecutar: godot --path . res://tests/lab/select_all_flow_test.tscn

const COUNTED_SAMPLE := 13
const UNCOUNTED_SAMPLE := 14

const S := ChoiceCard.State


func _run() -> void:
	_check_data()
	await _frames()
	await _open_sample(COUNTED_SAMPLE)
	_check(_round() != null and _round().get_title() == "Elige todas las que encajan", "abre el formato desde el catálogo")
	await _check_layout()
	await _walk_toggling()
	await _walk_missing_then_extra()
	await _walk_help_removes_extra()
	await _walk_help_adds_missing()
	await _walk_restart_and_double_taps()
	await _check_error_panel_fits()
	await _check_uncounted_sample()
	_run_finished = true


func _check_layout() -> void:
	var cards := _choice_cards()
	_check(cards.size() == _sample().options.size(), "muestra una tarjeta por opción")
	_check(is_equal_approx(cards[0].global_position.y, cards[1].global_position.y)
			and cards[2].global_position.y > cards[0].global_position.y, "las tarjetas van en dos columnas")
	_check(_label_text("CountLabel") == "Elegidas: 0 de 3", "el contador dice cuántas elegir")
	_check(_primary().text == "Listo" and _primary().disabled, "«Listo» espera al menos una tarjeta elegida")
	_check_round_fits("seis tarjetas en vertical")
	await _screenshot("elige_01_ronda")


func _walk_toggling() -> void:
	await _click(_choice_cards()[0])
	_check(_choice_cards()[0].state == S.SELECTED, "tocar una tarjeta la marca como elegida")
	_check(_label_text("CountLabel") == "Elegidas: 1 de 3" and not _primary().disabled, "el contador avanza y «Listo» se activa")
	await _wait_toggle_guard()
	await _click(_choice_cards()[0])
	_check(_choice_cards()[0].state == S.NORMAL and _label_text("CountLabel") == "Elegidas: 0 de 3", "volver a tocarla la desmarca")
	_check(_primary().disabled, "«Listo» se desactiva sin tarjetas elegidas")
	_double_click(_choice_cards()[1])
	await _frames()
	_check(_choice_cards()[1].state == S.SELECTED, "un doble toque deja la tarjeta elegida")
	await _wait_toggle_guard()
	await _click(_choice_cards()[1])
	_check(_view().get_selected().is_empty(), "la selección queda vacía")


func _walk_missing_then_extra() -> void:
	await _select([0, 2])
	await _press_primary()
	_check(_feedback_state() == TriviaFeedback.State.WRONG and _button("RetryButton") == null, "comprueba con «Listo», sin botón de reintento")
	_check(_feedback().get_message().contains("Falta 1 por elegir"), "la pista dice cuántas faltan")
	_check(_feedback().get_message().contains(_sample().hint), "muestra la pista del ejercicio")
	_check(_choice_cards()[0].state == S.SELECTED and _choice_cards()[2].state == S.SELECTED,
			"el error no señala qué tarjetas están bien")
	_check(_help().disabled, "no ofrece ayuda tras un solo error")
	_check(_view().get_selected() == [0, 2], "tras el error se conserva la selección")
	await _screenshot("elige_02_falta")
	await _select([1, 4])
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL, "al seguir jugando el panel vuelve a la instrucción")
	await _press_primary()
	_check(_feedback().get_message().contains("Sobra 1 tarjeta"), "la pista dice cuántas sobran")
	_check(not _help().disabled, "ofrece ayuda tras dos errores")
	await _screenshot("elige_03_sobra")


func _walk_help_removes_extra() -> void:
	await _press_help()
	var hinted := _choice_cards()[1]
	_check(hinted.state == S.HINTED and _status_of(hinted) == "Quita esta", "la ayuda señala la tarjeta que sobra")
	_check(_feedback().get_message().contains("no encaja"), "el panel explica que hay que quitarla")
	_check(_count_in_state(S.HINTED) == 1, "la ayuda resuelve un solo paso")
	await _screenshot("elige_04_ayuda_quitar")
	await _click(hinted)
	_check(hinted.state == S.NORMAL and _count_in_state(S.HINTED) == 0, "al seguir la ayuda la marca desaparece")
	await _press_primary()
	_check(_round().is_solved() and _primary().text == "Continuar" and _feedback().get_message() == _sample().explanation,
			"acierta y muestra la explicación")
	_check(_count_in_state(S.CORRECT) == 3 and _status_of(_choice_cards()[0]) == "Encaja", "marca las tarjetas que encajan")
	await _screenshot("elige_05_acierto")
	await _click(_choice_cards()[5])
	_check(_choice_cards()[5].state == S.NORMAL, "ignora toques después del acierto")


func _walk_help_adds_missing() -> void:
	await _click(_restart_button())
	await _select([0])
	for attempt in 2:
		await _press_primary()
	_check(_feedback().get_message().contains("Faltan 2 por elegir"), "cuenta en plural las que faltan")
	await _press_help()
	var hinted := _choice_cards()[2]
	_check(hinted.state == S.HINTED and _status_of(hinted) == "Elige esta", "sin tarjetas que sobren, la ayuda señala una que falta")
	_check(_feedback().get_message().contains("también encaja"), "el panel explica que hay que elegirla")
	await _click(hinted)
	_check(hinted.state == S.SELECTED, "la tarjeta señalada queda elegida")
	await _press_primary()
	_check(_feedback().get_message().contains("Falta 1 por elegir"), "tras un paso de ayuda aún se puede fallar")
	await _select([4])
	await _press_primary()
	_check(_round().is_solved(), "acierta al completar la selección")


func _walk_restart_and_double_taps() -> void:
	await _click(_restart_button())
	var all_clean := true
	for card in _choice_cards():
		all_clean = all_clean and card.state == S.NORMAL and not card.disabled
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL and all_clean and _choice_cards().size() == 6,
			"el reinicio deja las tarjetas limpias y activas")
	_check(_label_text("CountLabel") == "Elegidas: 0 de 3" and _primary().disabled, "el reinicio vacía la selección")
	await _select([0, 2, 4])
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_round().is_solved() and _completed_count == 0, "doble toque en «Listo»: acierto sin avanzar")
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible() and _label_text("StatusLabel").contains("sin ayuda"), "vuelve al catálogo sin ayuda registrada")


func _check_error_panel_fits() -> void:
	await _open_sample(COUNTED_SAMPLE)
	await _select([0, 1, 3])
	await _press_primary()
	await _press_primary()
	_check(_feedback().get_message().contains("Sobran 2 tarjetas y faltan 2 por elegir"), "combina las que sobran y las que faltan")
	await _frames(4)
	_check_round_fits("seis tarjetas y el panel de error")
	await _screenshot("elige_06_vertical_error")
	await _click(_back())


func _check_uncounted_sample() -> void:
	await _open_sample(UNCOUNTED_SAMPLE)
	var sample := _lab.samples[UNCOUNTED_SAMPLE] as SelectAllExerciseData
	_check(_choice_cards().size() == 4 and _label_text("CountLabel") == "Elegidas: 0", "sin cantidad anunciada solo cuenta las elegidas")
	await _select(Array(sample.correct_indices))
	_check(_label_text("CountLabel") == "Elegidas: 2", "el contador sigue la selección")
	await _press_primary()
	_check(_round().is_solved(), "acierta el segundo ejemplo")
	get_window().size = WIDE_SIZE
	await _frames(6)
	_check_round_fits("«Elige todas» ancho")
	await _screenshot("elige_07_ventana_ancha")
	get_window().size = PORTRAIT_SIZE
	await _click(_back())


func _check_data() -> void:
	var data := SelectAllExerciseData.new()
	data.prompt = "Prueba"
	data.options = PackedStringArray(["a", "b", "c"])
	_check(not data.is_valid(), "exige al menos una tarjeta que encaje")
	data.correct_indices = PackedInt32Array([0, 1, 2])
	_check(not data.is_valid(), "exige al menos una tarjeta que no encaje")
	data.correct_indices = PackedInt32Array([0, 0])
	_check(not data.is_valid(), "rechaza posiciones repetidas")
	data.correct_indices = PackedInt32Array([0, 3])
	_check(not data.is_valid(), "rechaza posiciones fuera de las opciones")
	data.correct_indices = PackedInt32Array([0, 2])
	_check(data.is_valid(), "acepta tres opciones con dos que encajan")
	data.options = PackedStringArray(["a", "b"])
	_check(not data.is_valid(), "rechaza menos de tres opciones")
	data.options = PackedStringArray(["a", "b", "c"])
	var selection: Array[int] = [2, 1]
	_check(data.count_missing(selection) == 1 and data.count_extra(selection) == 1, "cuenta las que faltan y las que sobran")
	selection = [2, 0]
	_check(data.is_selection_correct(selection), "el orden de la selección no importa")
	_check(SelectAllExerciseView.describe_problem(1, 0) == "Falta 1 por elegir.", "texto: falta una")
	_check(SelectAllExerciseView.describe_problem(0, 2) == "Sobran 2 tarjetas.", "texto: sobran dos")
	_check(SelectAllExerciseView.describe_problem(2, 1) == "Sobra 1 tarjeta y faltan 2 por elegir.", "texto: sobra una y faltan dos")
	_check(SelectAllExerciseView.describe_problem(0, 0).is_empty(), "texto vacío si no hay nada que revisar")


# --- Ayudantes ---------------------------------------------------------------

func _sample() -> SelectAllExerciseData:
	return _lab.samples[COUNTED_SAMPLE] as SelectAllExerciseData


func _view() -> SelectAllExerciseView:
	return _lab.find_child("SelectAllExercise", true, false) as SelectAllExerciseView


## Toca cada tarjeta indicada una vez.
func _select(option_indices: Array) -> void:
	for option_index: int in option_indices:
		await _click(_choice_cards()[option_index])


func _wait_toggle_guard() -> void:
	await get_tree().create_timer(SelectAllExerciseView.TOGGLE_GUARD_MSEC / 1000.0).timeout


func _status_of(card: ChoiceCard) -> String:
	var status := card.find_child("StatusText", true, false) as Label
	return status.text if status.visible else ""


func _count_in_state(state: ChoiceCard.State) -> int:
	var count := 0
	for card in _choice_cards():
		if card.state == state:
			count += 1
	return count
