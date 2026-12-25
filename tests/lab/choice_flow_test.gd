extends LabFlowTest
## Recorre «Escoge la mejor opción» en el laboratorio con clics de ratón enviados al viewport.
## Ejecutar: godot --path . res://tests/lab/choice_flow_test.tscn
## Guarda capturas en user://test_screenshots y termina con código 0 si todo pasa.


func _run() -> void:
	await _frames()
	await _screenshot("00_catalogo")
	var sample := _lab.samples[0] as ChoiceExerciseData
	var wrong_index := 0 if sample.correct_index != 0 else 1

	await _open_sample(0)
	_check(_round() != null, "abre la ronda desde el catálogo")
	_check(_cards().size() == sample.options.size(), "muestra una tarjeta por opción")
	await _screenshot("01_ronda")

	_check(_round().get_title() == "Escoge la mejor opción", "la cabecera nombra el formato")
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL, "el panel empieza con la instrucción")
	_check(_primary().text == "Continuar" and _primary().disabled, "«Continuar» espera la respuesta")
	_check_round_fits("ronda vertical")

	# Error con pista; aún no hay ayuda. La ronda sigue activa, sin botón de reintento.
	await _click(_cards()[wrong_index])
	_check(_cards()[wrong_index].state == ChoiceCard.State.WRONG, "marca la tarjeta equivocada")
	_check(_feedback_state() == TriviaFeedback.State.WRONG, "el panel muestra el error")
	_check(_button("RetryButton") == null, "no hay botón de reintento")
	_check(_help().disabled, "no ofrece ayuda tras un solo error")
	_check(_feedback().get_message().contains(sample.hint), "muestra la pista")
	await _screenshot("02_error_pista")

	# Un doble toque sobre otra tarjeta equivocada cuenta un solo error.
	var other_wrong := _other_wrong(sample, wrong_index)
	await _wait_round_guard()
	_double_click(_cards()[other_wrong])
	await _frames()
	_check(_cards()[wrong_index].state == ChoiceCard.State.NORMAL, "el siguiente toque limpia la marca anterior")
	_check(_cards()[other_wrong].state == ChoiceCard.State.WRONG, "marca el segundo error")
	_check(not _help().disabled, "ofrece ayuda tras dos errores")
	await _screenshot("03_segundo_error")

	await _press_help()
	_check(_feedback_state() == TriviaFeedback.State.HELP, "el panel muestra la ayuda")
	_check(_cards()[sample.correct_index].state == ChoiceCard.State.HINTED, "la ayuda señala la respuesta")
	await _screenshot("04_ayuda")

	# Acierto: explicación y «Continuar». Un toque extra no cambia nada.
	await _click(_cards()[sample.correct_index])
	_check(_cards()[sample.correct_index].state == ChoiceCard.State.CORRECT, "marca el acierto")
	_check(_feedback_state() == TriviaFeedback.State.CORRECT, "el panel celebra el acierto")
	_check(not _primary().disabled and _help().disabled, "habilita «Continuar» y retira la ayuda")
	_check(_feedback().get_message() == sample.explanation, "muestra la explicación")
	await _click(_cards()[wrong_index])
	_check(_cards()[wrong_index].state == ChoiceCard.State.NORMAL, "ignora toques después del acierto")
	await _screenshot("05_acierto")

	# Reinicio de la ronda y acierto directo.
	await _click(_restart_button())
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL, "el reinicio vuelve a la instrucción")
	_check(_help().disabled and _primary().disabled, "el reinicio bloquea ayuda y «Continuar»")
	for card in _cards():
		_check(card.state == ChoiceCard.State.NORMAL and not card.disabled, "el reinicio deja tarjetas limpias y activas")
	await _click(_cards()[sample.correct_index])
	_check(not _primary().disabled, "acierto directo tras reiniciar")

	# Doble pulsación de «Continuar»: un solo avance.
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible(), "vuelve al catálogo")
	_check(_label_text("StatusLabel").contains("con ayuda"), "reiniciar no borra la ayuda usada, como en el juego")
	await _click(_sample_list().get_child(0))
	_check(_is_catalog_visible(), "el catálogo ignora un toque inmediato tras volver")
	await _screenshot("06_catalogo_resultado")

	# Segundo ejemplo con dos opciones y diseño en ventana ancha.
	await _open_sample(1)
	_check(_cards().size() == 2, "el segundo ejemplo tiene dos tarjetas")
	get_window().size = WIDE_SIZE
	await _frames(6)
	var column := _lab.find_child("Column", true, false) as Control
	var center_offset: float = absf(column.get_global_rect().get_center().x - _lab.size.x / 2.0)
	_check(center_offset < 1.0, "centra la columna en ventana ancha")
	_check_round_fits("ronda ancha")
	await _screenshot("07_ventana_ancha")
	await _leave()
	_check(_is_catalog_visible(), "«Volver» regresa al catálogo")
	get_window().size = PORTRAIT_SIZE
	await _frames(6)
	await _check_long_texts()
	_run_finished = true


## Los textos reales más largos de `docs/Planificacion_Trivias_EBV_2026.md` (N2-P3-E3 Difícil y
## N5-P4-E2 Fácil) caben en vertical y en ventana ancha sin tapar texto ni salirse de la columna.
func _check_long_texts() -> void:
	var n2_hard := ChoiceExerciseData.new()
	n2_hard.prompt = "En la analogía de Las Gafas del Perdón, ¿por qué se compara la presencia de Dios con el sol?"
	n2_hard.options = PackedStringArray([
		"Porque está demasiado lejos para escucharnos",
		"Porque es tan santa y brillante que necesitamos a Jesús como intercesor para acercarnos",
		"Porque solo podemos orar cuando es de día.",
	])
	n2_hard.correct_index = 1
	n2_hard.hint = "Recuerda por qué no podemos mirar al sol directamente sin protección."
	n2_hard.explanation = "¡Brillante! A través de Jesús podemos disfrutar de la presencia, el amor y el perdón de Dios sin temor."
	await _check_long_exercise(n2_hard, "N2-P3-E3 Difícil", "08_largo_n2_p3_e3_dificil")

	var n5_easy := ChoiceExerciseData.new()
	n5_easy.prompt = "¿Por qué no debemos desperdiciar la comida que tenemos en casa?"
	n5_easy.options = PackedStringArray([
		"Porque es una bendición de Dios y muchas personas en el mundo pasan hambre",
		"Porque la comida nunca se acaba.",
	])
	n5_easy.correct_index = 0
	n5_easy.hint = ""
	n5_easy.explanation = "¡Correcto! Cada fruta y cada plato es fruto del trabajo, de la tierra y de la bendición de Dios."
	await _check_long_exercise(n5_easy, "N5-P4-E2 Fácil", "09_largo_n5_p4_e2_facil")


func _check_long_exercise(data: ChoiceExerciseData, context: String, capture: String) -> void:
	var wrong_index := 0 if data.correct_index != 0 else 1
	get_window().size = PORTRAIT_SIZE
	await _dismiss_result()
	_lab.open_sample(data)
	await _frames(6)
	_check_long_layout("%s en vertical" % context)
	await _click(_cards()[wrong_index])
	await _frames(4)
	_check_long_layout("%s en vertical, con error" % context)
	if not data.hint.is_empty():
		_check(_feedback().get_message().contains(data.hint), "%s: muestra la pista" % context)
	await _click(_cards()[data.correct_index])
	await _frames(4)
	_check(_round().is_solved(), "%s: se resuelve" % context)
	_check_long_layout("%s en vertical, con acierto" % context)
	await _screenshot(capture)
	get_window().size = WIDE_SIZE
	await _frames(6)
	_check_long_layout("%s en ancho" % context)
	await _screenshot("%s_ancho" % capture)
	await _leave()
	get_window().size = PORTRAIT_SIZE
	await _frames(4)


func _check_long_layout(context: String) -> void:
	_check_round_fits(context)
	var texts_fit := true
	var inside_width := true
	var badges_clear := true
	for card in _cards():
		var content := card.find_child("Content", true, false) as Control
		texts_fit = texts_fit and card.get_global_rect().grow(0.5).encloses(content.get_global_rect())
		inside_width = inside_width and _round().get_global_rect().grow(0.5).encloses(card.get_global_rect())
		var badge := card.find_child("Badge", true, false) as Control
		var text := card.find_child("OptionText", true, false) as Control
		badges_clear = badges_clear and not badge.get_global_rect().intersects(text.get_global_rect())
	_check(badges_clear, "%s: la marca no tapa el texto" % context)
	_check(texts_fit, "%s: cada texto cabe en su tarjeta" % context)
	_check(inside_width, "%s: las tarjetas no se salen de la columna" % context)


## Otra opción equivocada; si solo hay una, la misma.
func _other_wrong(sample: ChoiceExerciseData, wrong_index: int) -> int:
	for index in sample.options.size():
		if index != wrong_index and index != sample.correct_index:
			return index
	return wrong_index


func _cards() -> Array[ChoiceCard]:
	return _choice_cards()
