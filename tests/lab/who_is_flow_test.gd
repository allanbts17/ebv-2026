extends LabFlowTest
## Recorre «¿Quién es?» en el laboratorio con clics de ratón enviados al viewport. Las reglas de
## la tarjeta son las de «Escoge» (choice_flow_test); aquí se comprueban los retratos, la fila
## de tarjetas, el catálogo desplazable y el flujo completo con este formato.
## Ejecutar: godot --path . res://tests/lab/who_is_flow_test.tscn

const WHO_IS_SAMPLE := 6

const S := ChoiceCard.State


func _run() -> void:
	_check_data()
	await _frames()
	await _check_scrollable_catalog()
	await _open_sample(WHO_IS_SAMPLE)
	_check(_round() != null and _label_text("FormatLabel") == "¿Quién es?", "abre «¿Quién es?» desde el catálogo")
	await _check_portrait_row()
	await _walk_error_help_and_success()
	await _walk_restart_and_continue()
	get_window().size = WIDE_SIZE
	await _open_sample(WHO_IS_SAMPLE)
	await _frames(6)
	await _screenshot("quien_06_ventana_ancha")
	get_window().size = PORTRAIT_SIZE
	_run_finished = true


func _check_scrollable_catalog() -> void:
	var scroll := _lab.find_child("CatalogScroll", true, false) as ScrollContainer
	_check(_sample_list().size.y > scroll.size.y, "el catálogo tiene más ejemplos de los que caben en pantalla")
	scroll.scroll_vertical = int(_sample_list().size.y)
	await _frames()
	var last_button := _sample_list().get_child(_sample_list().get_child_count() - 1) as Control
	_check(scroll.get_global_rect().encloses(last_button.get_global_rect()), "al desplazar se ve el último ejemplo")
	_check(_lab.find_child("StatusLabel", true, false).get_global_rect().position.y < scroll.get_global_rect().position.y,
			"el resultado queda fuera de la lista desplazable")
	await _screenshot("quien_01_catalogo_desplazado")


func _check_portrait_row() -> void:
	var cards := _cards()
	var sample := _sample()
	_check(cards.size() == 3, "muestra un retrato por personaje")
	var all_portraits := true
	var all_names := true
	for index in cards.size():
		var portrait := cards[index].find_child("PortraitImage", true, false) as TextureRect
		all_portraits = all_portraits and portrait.visible and portrait.texture == sample.option_images[index]
		all_names = all_names and (cards[index].find_child("OptionText", true, false) as Label).text == sample.options[index]
	_check(all_portraits, "cada tarjeta muestra su retrato")
	_check(all_names, "cada retrato lleva su nombre visible")
	_check(is_equal_approx(cards[0].global_position.y, cards[2].global_position.y), "los retratos van en una fila")
	var row := _lab.find_child("Cards", true, false) as Control
	_check(row.get_combined_minimum_size().x <= row.size.x + 0.5, "la fila de retratos cabe en vertical")
	await _screenshot("quien_02_ronda")


func _walk_error_help_and_success() -> void:
	var correct := _sample().correct_index
	await _click(_cards()[0])
	_check(_cards()[0].state == S.WRONG, "marca el retrato equivocado")
	_check(_label_text("Message").contains(_sample().hint), "muestra la pista")
	_check(not _button("HelpButton").visible, "no ofrece ayuda tras un solo error")
	await _screenshot("quien_03_error")
	await _click(_cards()[correct])
	_check(_cards()[correct].state == S.NORMAL, "ignora toques antes de reintentar")

	await _click(_button("RetryButton"))
	await _click(_cards()[2])
	_check(_button("HelpButton").visible, "ofrece ayuda tras dos errores")
	await _click(_button("HelpButton"))
	_check(_cards()[correct].state == S.HINTED, "la ayuda señala el retrato correcto")
	await _screenshot("quien_04_ayuda")

	await _click(_cards()[correct])
	_check(_cards()[correct].state == S.CORRECT, "marca el acierto")
	_check(_label_text("Message") == _sample().explanation, "muestra la explicación")
	_check(_button("ContinueButton").visible, "habilita «Continuar» tras el acierto")
	await _screenshot("quien_05_acierto")


func _walk_restart_and_continue() -> void:
	await _click(_button("RestartButton"))
	var all_clean := true
	for card in _cards():
		all_clean = all_clean and card.state == S.NORMAL and not card.disabled
	_check(not _feedback().visible and all_clean and _cards().size() == 3, "el reinicio deja los retratos limpios y activos")
	_double_click(_cards()[_sample().correct_index])
	await _frames()
	_check(_button("ContinueButton").visible, "acierto directo tras reiniciar")
	await _wait_feedback_guard()
	_double_click(_button("ContinueButton"))
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible() and _label_text("StatusLabel").contains("sin ayuda"), "vuelve al catálogo sin ayuda registrada")


func _check_data() -> void:
	var texture := PlaceholderTexture2D.new()
	var data := WhoIsExerciseData.new()
	data.prompt = "Prueba"
	data.options = PackedStringArray(["A", "B"])
	_check(not data.is_valid(), "«¿Quién es?» exige retratos")
	data.option_images = [texture, texture]
	_check(data.is_valid(), "«¿Quién es?» con un retrato por opción es válido")
	var choice := ChoiceExerciseData.new()
	choice.prompt = "Prueba"
	choice.options = PackedStringArray(["A", "B"])
	_check(choice.is_valid() and not choice.has_images(), "«Escoge» sigue funcionando solo con texto")
	choice.option_images = [texture]
	_check(not choice.is_valid(), "rechaza dibujos que no coinciden con las opciones")


# --- Ayudantes ---------------------------------------------------------------

func _sample() -> WhoIsExerciseData:
	return _lab.samples[WHO_IS_SAMPLE] as WhoIsExerciseData


func _cards() -> Array[ChoiceCard]:
	var cards: Array[ChoiceCard] = []
	for child in _lab.find_child("Cards", true, false).get_children():
		if child is ChoiceCard and not child.is_queued_for_deletion():
			cards.append(child)
	return cards
