extends LabFlowTest
## Recorre «Cuenta y reparte» en el laboratorio con clics de ratón enviados al viewport.
## Ejecutar: godot --path . res://tests/lab/count_share_flow_test.tscn

const ONE_BASKET_SAMPLE := 17
const TWO_BASKET_SAMPLE := 18
const COLUMN_TOP_MARGIN := 40.0

const B := CountBasket.State
const T := CountToken.State


func _run() -> void:
	_check_data_and_state()
	await _frames()
	await _open_sample(ONE_BASKET_SAMPLE)
	_check(_round() != null and _label_text("FormatLabel") == "Cuenta y reparte", "abre el formato desde el catálogo")
	await _check_one_basket_start()
	await _walk_adding_and_returning()
	await _walk_missing_then_extra()
	await _walk_help_removes_extra()
	await _walk_help_adds_missing()
	await _walk_restart_and_double_taps()
	await _walk_two_baskets()
	_run_finished = true


func _check_one_basket_start() -> void:
	_check(_baskets().size() == 1, "muestra una canasta")
	_check(_tray().size() == _sample().get_token_count(), "la bandeja trae las fichas pedidas y algunas de sobra")
	_check(_label_text("TrayLabel").contains("«Mochila»"), "con una sola canasta ya está elegida")
	_check(_baskets()[0].state == B.NORMAL and _status_of(_baskets()[0]).is_empty(), "una sola canasta no muestra «elegida»")
	_check(_button("ReadyButton").disabled, "«Listo» espera al menos una ficha")
	_check(_tray()[0].size.x >= 64.0 and _tray()[0].size.y >= 64.0, "las fichas son cómodas de tocar")
	await _screenshot("cuenta_01_ronda")


func _walk_adding_and_returning() -> void:
	await _click(_tray()[0])
	_check(_view().get_counts() == [1], "tocar una ficha la pone en la canasta")
	_check(_basket_count_text(0) == "Llevas 1 ficha" and _tray()[0].state == T.HOLE, "el contador avanza y la ficha deja su hueco")
	_check(not _button("ReadyButton").disabled, "«Listo» se activa con una ficha")
	await _click(_tray()[0])
	_check(_view().get_counts() == [1], "tocar un hueco no añade fichas")
	await _click(_tray()[1])
	await _click(_tray()[2])
	_check(_basket_count_text(0) == "Llevas 3 fichas" and _baskets()[0].get_visible_tokens().size() == 3, "la canasta muestra sus fichas")
	await _click(_baskets()[0].get_visible_tokens()[0])
	_check(_view().get_counts() == [2], "tocar una ficha de la canasta la devuelve")
	_check(_tray()[0].state == T.NORMAL and _tray()[2].state == T.HOLE, "la ficha devuelta ocupa el primer hueco")


func _walk_missing_then_extra() -> void:
	await _click(_button("ReadyButton"))
	_check(_feedback().visible and _button("RetryButton").visible, "comprueba con «Listo» y ofrece reintentar")
	_check(_label_text("Message").contains("En «Mochila» faltan fichas."), "la pista dice que faltan fichas")
	_check(not _label_text("Message").contains("2"), "la pista no dice cuántas faltan")
	_check(_label_text("Message").contains(_sample().hint), "muestra la pista del ejercicio")
	_check(_baskets()[0].state == B.WRONG and _status_of(_baskets()[0]) == "faltan fichas", "la canasta se marca para revisar")
	_check(not _button("HelpButton").visible, "no ofrece ayuda tras un solo error")
	await _screenshot("cuenta_02_faltan")
	await _click(_tray()[3])
	_check(_view().get_counts() == [2], "ignora toques antes de reintentar")

	await _click(_button("RetryButton"))
	_check(_view().get_counts() == [2] and _baskets()[0].state == B.NORMAL, "al reintentar las fichas siguen en la canasta")
	# Huecos 1 y 2 vacíos: se toman 0, 3 y 4 para pasar de 2 a 5 fichas.
	for slot in [0, 3, 4]:
		await _click(_tray()[slot])
	await _click(_button("ReadyButton"))
	_check(_label_text("Message").contains("En «Mochila» sobran fichas."), "la pista dice que sobran fichas")
	_check(_button("HelpButton").visible, "ofrece ayuda tras dos errores")


func _walk_help_removes_extra() -> void:
	await _click(_button("HelpButton"))
	var basket := _baskets()[0]
	var hinted := basket.get_visible_tokens().filter(func(token: CountToken) -> bool: return token.state == T.HINTED)
	_check(_status_of(basket) == "quita una", "la canasta pide quitar una ficha")
	_check(basket.state == B.HINTED and hinted.size() == 1 and (hinted[0] as CountToken).text == "quita", "la ayuda señala una ficha que sobra")
	_check(_label_text("Message").contains("sobran fichas"), "el panel explica que hay que devolverla")
	await _screenshot("cuenta_03_ayuda_quitar")
	await _click(hinted[0])
	_check(_view().get_counts() == [4] and basket.state == B.NORMAL, "al seguir la ayuda la marca desaparece")
	await _click(_button("ReadyButton"))
	_check(_button("ContinueButton").visible and _label_text("Message") == _sample().explanation, "acierta y muestra la explicación")
	_check(basket.state == B.CORRECT and _status_of(basket) == "bien", "marca la canasta correcta")
	await _screenshot("cuenta_04_acierto")
	await _click(_tray()[0])
	_check(_view().get_counts() == [4], "ignora toques después del acierto")


func _walk_help_adds_missing() -> void:
	await _click(_button("RestartButton"))
	await _click(_tray()[0])
	await _click(_button("ReadyButton"))
	await _click(_button("RetryButton"))
	await _click(_button("ReadyButton"))
	await _click(_button("HelpButton"))
	_check(_baskets()[0].state == B.HINTED and _status_of(_baskets()[0]) == "aquí", "sin fichas de sobra, la ayuda señala la canasta")
	_check(_tray()[1].state == T.HINTED and _tray()[1].text == "toca", "y una ficha de la bandeja para añadir")
	_check(_label_text("Message").contains("faltan fichas"), "el panel explica que hay que añadirla")
	await _click(_tray()[1])
	_check(_view().get_counts() == [2] and _baskets()[0].state == B.NORMAL, "al añadirla la marca desaparece")


func _walk_restart_and_double_taps() -> void:
	await _click(_button("RestartButton"))
	var tray_full := _tray().all(func(token: CountToken) -> bool: return token.state == T.NORMAL and not token.disabled)
	_check(not _feedback().visible and _view().get_counts() == [0] and tray_full, "el reinicio vacía la canasta y llena la bandeja")
	_double_click(_tray()[0])
	await _frames()
	_check(_view().get_counts() == [1], "un doble toque en una ficha añade solo esa ficha")
	for slot in [1, 2, 3]:
		await _click(_tray()[slot])
	_double_click(_button("ReadyButton"))
	await _frames()
	_check(_button("ContinueButton").visible, "doble toque en «Listo»: acierto")
	await _wait_feedback_guard()
	_double_click(_button("ContinueButton"))
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible() and _label_text("StatusLabel").contains("sin ayuda"), "vuelve al catálogo sin ayuda registrada")


func _walk_two_baskets() -> void:
	await _open_sample(TWO_BASKET_SAMPLE)
	var ana := _baskets()[0]
	var beto := _baskets()[1]
	_check(is_equal_approx(ana.global_position.y, beto.global_position.y), "las canastas van lado a lado")
	_check(_label_text("TrayLabel") == "Toca una canasta para elegirla", "con varias canastas pide elegir una")
	await _click(_tray()[0])
	_check(_view().get_counts() == [0, 0], "sin canasta elegida las fichas no se mueven")
	await _click(ana)
	_check(ana.state == B.ACTIVE and _status_of(ana) == "elegida" and _label_text("TrayLabel").contains("«Ana»"), "tocar una canasta la elige")
	for slot in [0, 1, 2]:
		await _click(_tray()[slot])
	await _click(beto)
	_check(beto.state == B.ACTIVE and ana.state == B.NORMAL, "tocar otra canasta cambia la elección")
	for slot in [3, 4, 5]:
		await _click(_tray()[slot])
	_check(_view().get_counts() == [3, 3], "cada canasta recibe sus fichas")
	await _screenshot("cuenta_05_dos_canastas")
	await _click(_button("ReadyButton"))
	_check(ana.state == B.CORRECT and beto.state == B.WRONG and _status_of(beto) == "sobran fichas", "marca cada canasta por separado")
	_check(_label_text("Message").contains("En «Beto» sobran fichas.") and not _label_text("Message").contains("«Ana»"),
			"la pista nombra solo la canasta por revisar")
	await _frames(4)
	var viewport_height := get_viewport().get_visible_rect().size.y
	_check(_feedback().get_global_rect().end.y <= viewport_height + 0.5, "dos canastas, la bandeja y el panel de error caben en vertical")
	_check(_button("BackButton").get_global_rect().position.y >= COLUMN_TOP_MARGIN - 0.5, "el contenido no empuja el margen superior")
	await _screenshot("cuenta_06_vertical_error")
	await _click(_button("RetryButton"))
	await _click(beto.get_visible_tokens()[0])
	_check(_view().get_counts() == [3, 2] and beto.state == B.ACTIVE, "devolver una ficha elige su canasta")
	await _click(_button("ReadyButton"))
	_check(_button("ContinueButton").visible, "acierta el reparto")
	get_window().size = WIDE_SIZE
	await _frames(6)
	await _screenshot("cuenta_07_ventana_ancha")
	get_window().size = PORTRAIT_SIZE
	await _click(_button("BackButton"))


func _check_data_and_state() -> void:
	var data := CountShareExerciseData.new()
	data.prompt = "Prueba"
	_check(not data.is_valid(), "exige al menos una canasta")
	data.basket_names = PackedStringArray(["a", "b"])
	data.basket_targets = PackedInt32Array([2])
	_check(not data.is_valid(), "exige una cantidad por canasta")
	data.basket_targets = PackedInt32Array([2, 0])
	_check(not data.is_valid(), "cada canasta pide al menos una ficha")
	data.basket_targets = PackedInt32Array([2, 3])
	_check(data.is_valid() and data.get_token_count() == 7, "cuenta las fichas de la bandeja con las de sobra")
	var counts: Array[int] = [2, 3]
	_check(data.is_distribution_correct(counts), "reconoce el reparto justo")
	_check(data.get_difference(0, 1) == -1 and data.get_difference(1, 4) == 1, "distingue si faltan o sobran")

	var state := CountBaskets.new(2, 3)
	_check(state.take(1, 0) and not state.take(1, 1), "una ficha solo se toma una vez")
	_check(state.give_back(0) and not state.give_back(0), "no se devuelven fichas de una canasta vacía")
	state.take(0, 1)
	state.take(2, 1)
	state.give_back(1)
	_check(state.has_token_at(0) and not state.has_token_at(2) and state.placed_count() == 1, "la ficha devuelta ocupa el primer hueco")


# --- Ayudantes ---------------------------------------------------------------

func _sample() -> CountShareExerciseData:
	return _lab.samples[ONE_BASKET_SAMPLE] as CountShareExerciseData


func _view() -> CountShareExerciseView:
	return _lab.find_child("CountShareExercise", true, false) as CountShareExerciseView


func _baskets() -> Array[CountBasket]:
	var baskets: Array[CountBasket] = []
	for child in _lab.find_child("Baskets", true, false).get_children():
		if child is CountBasket and not child.is_queued_for_deletion():
			baskets.append(child)
	return baskets


func _tray() -> Array[CountToken]:
	var tokens: Array[CountToken] = []
	for child in _lab.find_child("Tray", true, false).get_children():
		if child is CountToken and not child.is_queued_for_deletion():
			tokens.append(child)
	return tokens


func _basket_count_text(basket_index: int) -> String:
	return (_baskets()[basket_index].find_child("CountText", true, false) as Label).text


func _status_of(basket: CountBasket) -> String:
	var status := basket.find_child("StatusText", true, false) as Label
	return status.text if status.visible else ""
