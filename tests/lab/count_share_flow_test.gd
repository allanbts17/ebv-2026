extends LabFlowTest
## Recorre «Cuenta y reparte» en el laboratorio con clics de ratón enviados al viewport. Cada
## canasta se maneja con sus botones «−» y «+», como en el prototipo aprobado.
## Ejecutar: godot --path . res://tests/lab/count_share_flow_test.tscn

const ONE_BASKET_SAMPLE := 17
const TWO_BASKET_SAMPLE := 18

const B := CountBasket.State


func _run() -> void:
	_check_data_and_state()
	await _frames()
	await _open_sample(ONE_BASKET_SAMPLE)
	_check(_round() != null and _round().get_title() == "Cuenta y reparte", "abre el formato desde el catálogo")
	await _check_one_basket_start()
	await _walk_adding_and_removing()
	await _walk_missing_then_extra()
	await _walk_help_removes_extra()
	await _walk_help_adds_missing()
	await _walk_restart_and_double_taps()
	await _walk_two_baskets()
	_run_finished = true


func _check_one_basket_start() -> void:
	_check(_baskets().size() == 1, "muestra una canasta")
	var basket := _baskets()[0]
	_check(_name_of(basket) == "Mochila" and basket.state == B.NORMAL and _status_of(basket).is_empty(), "la canasta muestra su nombre, sin marcas")
	_check(_number_of(basket) == "0" and _count_text(basket) == "Llevas 0 fichas", "empieza vacía")
	_check(_minus(0).disabled and not _plus(0).disabled, "«−» espera a que haya fichas; «+» está listo")
	_check(_pool_text() == "Quedan %d fichas por repartir" % _sample().get_token_count(), "dice cuántas fichas quedan")
	_check(_primary().text == "Listo" and _primary().disabled, "«Listo» espera al menos una ficha")
	_check(_plus(0).size.x >= 80.0 and _plus(0).size.y >= 80.0, "los botones «−» y «+» son cómodos de tocar")
	_check_round_fits("una canasta en vertical")
	await _screenshot("cuenta_01_ronda")


func _walk_adding_and_removing() -> void:
	await _tap(_plus(0))
	_check(_view().get_counts() == [1], "«+» pone una ficha en la canasta")
	_check(_count_text(_baskets()[0]) == "Llevas 1 ficha" and _number_of(_baskets()[0]) == "1", "el número y el texto avanzan")
	_check(_tokens_drawn(0) == 1, "la canasta dibuja su ficha")
	_check(not _minus(0).disabled and not _primary().disabled, "«−» y «Listo» se activan con una ficha")
	await _tap(_plus(0), 2)
	_check(_view().get_counts() == [3] and _tokens_drawn(0) == 3, "cada «+» añade una ficha")
	await _tap(_minus(0))
	_check(_view().get_counts() == [2], "«−» devuelve una ficha")
	_check(_pool_text() == "Quedan 4 fichas por repartir", "las fichas devueltas vuelven a quedar libres")
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL and _help().disabled, "contar no cuenta como intento")


func _walk_missing_then_extra() -> void:
	await _press_primary()
	_check(_feedback_state() == TriviaFeedback.State.WRONG and _button("RetryButton") == null, "comprueba con «Listo», sin botón de reintento")
	_check(_feedback().get_message().contains("En «Mochila» faltan fichas."), "la pista dice que faltan fichas")
	_check(not _feedback().get_message().contains("2"), "la pista no dice cuántas faltan")
	_check(_feedback().get_message().contains(_sample().hint), "muestra la pista del ejercicio")
	_check(_baskets()[0].state == B.WRONG and _status_of(_baskets()[0]) == "faltan fichas", "la canasta se marca para revisar")
	_check(_help().disabled, "no ofrece ayuda tras un solo error")
	_check(_view().get_counts() == [2], "tras el error las fichas siguen en la canasta")
	await _screenshot("cuenta_02_faltan")

	await _tap(_plus(0))
	_check(_baskets()[0].state == B.NORMAL and _feedback_state() == TriviaFeedback.State.NEUTRAL, "el siguiente toque quita la marca")
	await _tap(_plus(0), 2)
	_check(_view().get_counts() == [5], "llega a cinco fichas")
	await _press_primary()
	_check(_feedback().get_message().contains("En «Mochila» sobran fichas."), "la pista dice que sobran fichas")
	_check(not _help().disabled, "ofrece ayuda tras dos errores")


func _walk_help_removes_extra() -> void:
	await _press_help()
	var basket := _baskets()[0]
	_check(basket.state == B.HINTED and _status_of(basket) == "toca «−»", "la canasta pide quitar una ficha")
	_check(basket.hint == CountBasket.Hint.REMOVE and _minus(0).theme_type_variation == &"GoldButton", "la ayuda resalta «−»")
	_check(_plus(0).theme_type_variation == &"BlueButton", "y deja «+» como estaba")
	_check(_feedback().get_message().contains("sobran fichas") and _feedback().get_message().contains("«−»"), "el panel explica qué tocar")
	await _screenshot("cuenta_03_ayuda_quitar")
	await _tap(_minus(0))
	_check(_view().get_counts() == [4] and basket.state == B.NORMAL and basket.hint == CountBasket.Hint.NONE, "al seguir la ayuda la marca desaparece")
	await _press_primary()
	_check(_round().is_solved() and _primary().text == "Continuar" and _feedback().get_message() == _sample().explanation,
			"acierta y muestra la explicación")
	_check(basket.state == B.CORRECT and _status_of(basket) == "bien", "marca la canasta correcta")
	_check(_plus(0).disabled and _minus(0).disabled, "tras el acierto los botones se bloquean")
	await _screenshot("cuenta_04_acierto")


func _walk_help_adds_missing() -> void:
	await _click(_restart_button())
	await _tap(_plus(0))
	await _press_primary()
	await _press_primary()
	_check(not _help().disabled, "dos comprobaciones fallidas habilitan la ayuda")
	await _press_help()
	_check(_baskets()[0].state == B.HINTED and _status_of(_baskets()[0]) == "toca «+»", "sin fichas de sobra, la ayuda pide añadir")
	_check(_plus(0).theme_type_variation == &"GoldButton", "la ayuda resalta «+»")
	_check(_feedback().get_message().contains("faltan fichas"), "el panel explica que hay que añadir")
	await _tap(_plus(0))
	_check(_view().get_counts() == [2] and _baskets()[0].state == B.NORMAL, "al añadir la marca desaparece")


func _walk_restart_and_double_taps() -> void:
	await _click(_restart_button())
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL and _view().get_counts() == [0], "el reinicio vacía la canasta")
	_check(_minus(0).disabled and not _plus(0).disabled, "el reinicio deja «+» activo")
	await _wait_round_guard()
	_double_click(_plus(0))
	await _frames()
	_check(_view().get_counts() == [1], "un doble toque en «+» añade una sola ficha")
	await _tap(_plus(0), 3)
	_check(_view().get_counts() == [4], "llega a la cantidad justa")
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_round().is_solved() and _completed_count == 0, "doble toque en «Listo»: acierto sin avanzar")
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible() and _label_text("StatusLabel").contains("sin ayuda"), "vuelve al catálogo sin ayuda registrada")


func _walk_two_baskets() -> void:
	await _open_sample(TWO_BASKET_SAMPLE)
	var ana := _baskets()[0]
	var beto := _baskets()[1]
	_check(is_equal_approx(ana.global_position.y, beto.global_position.y), "las canastas van lado a lado")
	_check(_name_of(ana) == "Ana" and _name_of(beto) == "Beto", "cada canasta muestra su nombre")
	await _tap(_plus(0), 3)
	await _tap(_plus(1), 3)
	_check(_view().get_counts() == [3, 3], "cada canasta tiene su propio «+»")
	await _screenshot("cuenta_05_dos_canastas")
	await _press_primary()
	_check(ana.state == B.CORRECT and beto.state == B.WRONG and _status_of(beto) == "sobran fichas", "marca cada canasta por separado")
	_check(_feedback().get_message().contains("En «Beto» sobran fichas.") and not _feedback().get_message().contains("«Ana»"),
			"la pista nombra solo la canasta por revisar")
	await _frames(4)
	_check_round_fits("dos canastas con el panel de error")
	await _screenshot("cuenta_06_vertical_error")
	await _tap(_plus(1))
	_check(_view().get_counts() == [3, 4] and _pool_text() == "Ya no quedan fichas", "se pueden repartir todas las fichas")
	_check(_plus(0).disabled and _plus(1).disabled, "sin fichas libres, «+» se bloquea")
	await _tap(_minus(1), 2)
	_check(_view().get_counts() == [3, 2] and not _plus(0).disabled, "«−» libera fichas y reactiva «+»")
	await _press_primary()
	_check(_round().is_solved(), "acierta el reparto")
	get_window().size = WIDE_SIZE
	await _frames(6)
	_check_round_fits("«Cuenta y reparte» ancho")
	await _screenshot("cuenta_07_ventana_ancha")
	get_window().size = PORTRAIT_SIZE
	await _click(_back())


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
	_check(data.is_valid() and data.get_token_count() == 7, "cuenta las fichas disponibles con las de sobra")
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

## Toca un botón «−» o «+» varias veces, al ritmo de un niño: más espaciado que el doble toque
## que la vista ignora.
func _tap(button: Button, times: int = 1) -> void:
	for tap in times:
		await get_tree().create_timer(CountShareExerciseView.PRESS_GUARD_MSEC / 1000.0 + 0.02).timeout
		await _click(button)


func _sample() -> CountShareExerciseData:
	return _lab.samples[ONE_BASKET_SAMPLE] as CountShareExerciseData


func _view() -> CountShareExerciseView:
	return _lab.find_child("CountShareExercise", true, false) as CountShareExerciseView


func _baskets() -> Array[CountBasket]:
	var baskets: Array[CountBasket] = []
	for child in _view().find_child("Baskets", true, false).get_children():
		if child is CountBasket and not child.is_queued_for_deletion():
			baskets.append(child)
	return baskets


func _plus(basket_index: int) -> Button:
	return _baskets()[basket_index].get_plus_button()


func _minus(basket_index: int) -> Button:
	return _baskets()[basket_index].get_minus_button()


func _tokens_drawn(basket_index: int) -> int:
	return (_baskets()[basket_index].find_child("Tokens", true, false) as BasketTokens).count


func _pool_text() -> String:
	return (_view().find_child("PoolLabel", true, false) as Label).text


func _name_of(basket: CountBasket) -> String:
	return (basket.find_child("NameText", true, false) as Label).text


func _number_of(basket: CountBasket) -> String:
	return (basket.find_child("NumberText", true, false) as Label).text


func _count_text(basket: CountBasket) -> String:
	return (basket.find_child("CountText", true, false) as Label).text


func _status_of(basket: CountBasket) -> String:
	var status := basket.find_child("StatusText", true, false) as Label
	return status.text if status.visible else ""
