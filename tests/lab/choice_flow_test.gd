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
	_check(_label_text("StatusLabel").contains("sin ayuda"), "registra que el reinicio borró la ayuda")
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
	await _click(_back())
	_check(_is_catalog_visible(), "«Volver» regresa al catálogo")
	_run_finished = true


## Otra opción equivocada; si solo hay una, la misma.
func _other_wrong(sample: ChoiceExerciseData, wrong_index: int) -> int:
	for index in sample.options.size():
		if index != wrong_index and index != sample.correct_index:
			return index
	return wrong_index


func _cards() -> Array[ChoiceCard]:
	return _choice_cards()
