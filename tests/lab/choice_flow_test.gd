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

	# Error con pista; aún no hay ayuda.
	await _click(_cards()[wrong_index])
	_check(_cards()[wrong_index].state == ChoiceCard.State.WRONG, "marca la tarjeta equivocada")
	_check(_feedback().visible and _button("RetryButton").visible, "ofrece reintentar tras el error")
	_check(not _button("HelpButton").visible, "no ofrece ayuda tras un solo error")
	_check(_label_text("Message").contains(sample.hint), "muestra la pista")
	await _screenshot("02_error_pista")

	# Las tarjetas quedan bloqueadas hasta reintentar.
	await _click(_cards()[sample.correct_index])
	_check(_cards()[sample.correct_index].state == ChoiceCard.State.NORMAL, "ignora toques antes de reintentar")

	# Reintento y segundo error: aparece «Ver ayuda».
	await _click(_button("RetryButton"))
	_check(not _feedback().visible, "oculta el panel al reintentar")
	_check(_cards()[wrong_index].state == ChoiceCard.State.NORMAL, "limpia la marca al reintentar")
	await _click(_cards()[wrong_index])
	_check(_button("HelpButton").visible, "ofrece ayuda tras dos errores")
	await _screenshot("03_segundo_error")

	await _click(_button("HelpButton"))
	_check(_cards()[sample.correct_index].state == ChoiceCard.State.HINTED, "la ayuda señala la respuesta")
	await _screenshot("04_ayuda")

	# Acierto: explicación y «Continuar». Un toque extra no cambia nada.
	await _click(_cards()[sample.correct_index])
	_check(_cards()[sample.correct_index].state == ChoiceCard.State.CORRECT, "marca el acierto")
	_check(_button("ContinueButton").visible, "habilita «Continuar» tras el acierto")
	_check(_label_text("Message") == sample.explanation, "muestra la explicación")
	await _click(_cards()[wrong_index])
	_check(_cards()[wrong_index].state == ChoiceCard.State.NORMAL, "ignora toques después del acierto")
	await _screenshot("05_acierto")

	# Reinicio de la ronda y acierto directo.
	await _click(_button("RestartButton"))
	_check(not _feedback().visible, "el reinicio oculta el panel")
	for card in _cards():
		_check(card.state == ChoiceCard.State.NORMAL and not card.disabled, "el reinicio deja tarjetas limpias y activas")
	await _click(_cards()[sample.correct_index])
	_check(_button("ContinueButton").visible, "acierto directo tras reiniciar")

	# Doble pulsación de «Continuar»: un solo avance.
	await _wait_feedback_guard()
	_double_click(_button("ContinueButton"))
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
	await _screenshot("07_ventana_ancha")
	await _click(_button("BackButton"))
	_check(_is_catalog_visible(), "«Volver» regresa al catálogo")
	_run_finished = true


# --- Ayudantes ---------------------------------------------------------------

func _cards() -> Array[ChoiceCard]:
	var cards: Array[ChoiceCard] = []
	var view := _lab.find_child("Cards", true, false)
	for child in view.get_children():
		if child is ChoiceCard and not child.is_queued_for_deletion():
			cards.append(child)
	return cards
