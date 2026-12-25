extends LabFlowTest
## Recorre «¿Quién o qué es?» en el laboratorio con clics de ratón enviados al viewport. Las reglas de
## la tarjeta son las de «Escoge» (choice_flow_test); aquí se comprueban los retratos, su
## composición en desorden, el catálogo desplazable y el flujo completo con este formato.
## Ejecutar: godot --path . res://tests/lab/who_is_flow_test.tscn

const WHO_IS_SAMPLE := 6
const WHAT_IS_SAMPLE := 25

const S := ChoiceCard.State


func _run() -> void:
	_check_data()
	await _frames()
	await _check_scrollable_catalog()
	await _open_sample(WHO_IS_SAMPLE)
	_check(_round() != null and _round().get_title() == "¿Quién o qué es?", "abre «¿Quién o qué es?» desde el catálogo")
	await _check_portraits()
	await _walk_error_help_and_success()
	await _walk_restart_and_continue()
	await _walk_object_sample()
	get_window().size = WIDE_SIZE
	await _open_sample(WHO_IS_SAMPLE)
	await _frames(6)
	_check_round_fits("«¿Quién o qué es?» ancho")
	await _screenshot("quien_06_ventana_ancha")
	get_window().size = PORTRAIT_SIZE
	_run_finished = true


func _check_scrollable_catalog() -> void:
	var scroll := _lab.find_child("CatalogScroll", true, false) as ScrollContainer
	_check(_sample_list().size.y > scroll.size.y, "el catálogo tiene más ejemplos de los que caben en pantalla")
	# Hasta el final del catálogo: encima de esta lista hay otras secciones.
	scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)
	await _frames()
	var last_button := _sample_list().get_child(_sample_list().get_child_count() - 1) as Control
	_check(scroll.get_global_rect().encloses(last_button.get_global_rect()), "al desplazar se ve el último ejemplo")
	_check(_lab.find_child("StatusLabel", true, false).get_global_rect().position.y < scroll.get_global_rect().position.y,
			"el resultado queda fuera de la lista desplazable")
	await _screenshot("quien_01_catalogo_desplazado")


func _check_portraits() -> void:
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
	_check_scatter("inicio")
	await _screenshot("quien_02_ronda")


## Tarjetas grandes a distinta altura; se montan un poco sin tapar ningún nombre ni salirse.
func _check_scatter(context: String) -> void:
	var cards := _cards()
	var area := Rect2(Vector2.ZERO, (_lab.find_child("Cards", true, false) as Control).size)
	var heights := {}
	var fits := true
	var overlap := 0.0
	var covers_name := false
	for index in cards.size():
		heights[int(cards[index].position.y)] = true
		fits = fits and area.grow(1.0).encloses(cards[index].get_rect())
		var name_label := cards[index].find_child("OptionText", true, false) as Label
		var name_rect := Rect2(cards[index].position + name_label.global_position - cards[index].global_position, name_label.size)
		for front in range(index + 1, cards.size()):
			overlap = maxf(overlap, cards[index].get_rect().intersection(cards[front].get_rect()).get_area() / cards[index].get_rect().get_area())
			covers_name = covers_name or cards[front].get_rect().intersects(name_rect)
	_check(heights.size() == cards.size(), "%s: cada tarjeta está a una altura distinta" % context)
	_check(fits, "%s: las tarjetas no se salen del área" % context)
	_check(overlap < 0.2 and not covers_name, "%s: el solape es leve (%.2f) y no tapa ningún nombre" % [context, overlap])
	_check((cards[0].find_child("PortraitImage", true, false) as Control).size.y > 200.0, "%s: las imágenes son grandes" % context)


func _walk_error_help_and_success() -> void:
	var correct := _sample().correct_index
	await _click(_cards()[0])
	_check(_cards()[0].state == S.WRONG, "marca el retrato equivocado")
	_check(_feedback().get_message().contains(_sample().hint), "muestra la pista")
	_check(_help().disabled, "no ofrece ayuda tras un solo error")
	await _screenshot("quien_03_error")

	await _click(_cards()[2])
	_check(_cards()[0].state == S.NORMAL and _cards()[2].state == S.WRONG, "el siguiente toque cambia la marca de error")
	_check(not _help().disabled, "ofrece ayuda tras dos errores")
	await _press_help()
	_check(_cards()[correct].state == S.HINTED, "la ayuda señala el retrato correcto")
	await _screenshot("quien_04_ayuda")

	await _click(_cards()[correct])
	_check(_cards()[correct].state == S.CORRECT, "marca el acierto")
	_check(_feedback().get_message() == _sample().explanation, "muestra la explicación")
	_check(not _primary().disabled, "habilita «Continuar» tras el acierto")
	await _screenshot("quien_05_acierto")


func _walk_restart_and_continue() -> void:
	await _click(_restart_button())
	var all_clean := true
	for card in _cards():
		all_clean = all_clean and card.state == S.NORMAL and not card.disabled
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL and all_clean and _cards().size() == 3,
			"el reinicio deja los retratos limpios y activos")
	await _wait_round_guard()
	_double_click(_cards()[_sample().correct_index])
	await _frames()
	_check(not _primary().disabled, "acierto directo tras reiniciar")
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible() and _label_text("StatusLabel").contains("con ayuda"), "vuelve al catálogo; reiniciar no borra la ayuda usada")


## Objetos y lugares con el mismo formato, sin pista escrita.
func _walk_object_sample() -> void:
	await _open_sample(WHAT_IS_SAMPLE)
	var data := _lab.samples[WHAT_IS_SAMPLE] as WhoIsExerciseData
	_check(data != null and _round().get_title() == "¿Quién o qué es?", "abre el ejemplo de objetos y lugares")
	_check(_feedback().get_message() == "Toca la imagen que corresponde a la descripción.",
			"la instrucción sirve para personajes, objetos y lugares")
	var shown := true
	for index in _cards().size():
		var image := _cards()[index].find_child("PortraitImage", true, false) as TextureRect
		shown = shown and image.visible and image.texture == data.option_images[index]
	_check(shown, "cada objeto o lugar muestra su imagen")
	_check_round_fits("objetos en vertical")
	_check_scatter("objetos")
	await _screenshot("quien_07_objetos")
	await _click(_cards()[1])
	_check(_cards()[1].state == S.WRONG and not _feedback().get_message().is_empty(), "un lugar equivocado se marca con un ánimo")
	await _click(_cards()[data.correct_index])
	_check(_cards()[data.correct_index].state == S.CORRECT and _feedback().get_message() == data.explanation, "reconoce el objeto correcto")
	await _wait_round_guard()
	await _click(_primary())
	_check(_is_catalog_visible(), "vuelve al catálogo")


func _check_data() -> void:
	var texture := PlaceholderTexture2D.new()
	var data := WhoIsExerciseData.new()
	data.prompt = "Prueba"
	data.options = PackedStringArray(["A", "B"])
	_check(not data.is_valid(), "«¿Quién o qué es?» exige retratos")
	data.option_images = [texture, texture]
	_check(data.is_valid(), "«¿Quién o qué es?» con un retrato por opción es válido")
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
	return _choice_cards()
