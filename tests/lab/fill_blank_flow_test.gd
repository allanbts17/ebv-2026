extends LabFlowTest
## Recorre «Completa la frase» en el laboratorio con clics de ratón enviados al viewport. Las
## reglas de la tarjeta son las de «Escoge» (choice_flow_test); aquí se comprueban la frase con
## su espacio, la fila de palabras y la frase completa al acertar.
## Ejecutar: godot --path . res://tests/lab/fill_blank_flow_test.tscn

const THREE_WORD_SAMPLE := 15
const TWO_WORD_SAMPLE := 16

const S := ChoiceCard.State


func _run() -> void:
	_check_data()
	await _frames()
	await _open_sample(THREE_WORD_SAMPLE)
	_check(_round() != null and _round().get_title() == "Completa la frase", "abre el formato desde el catálogo")
	await _check_layout()
	await _walk_error_help_and_success()
	await _walk_restart_and_double_taps()
	await _check_two_words_and_fit()
	_run_finished = true


func _check_layout() -> void:
	var cards := _choice_cards()
	_check(cards.size() == 3, "muestra una tarjeta por palabra")
	var blank_sentence := _sample().sentence.replace(FillBlankExerciseData.BLANK, FillBlankExerciseView.BLANK_TEXT)
	_check(_sentence() == blank_sentence, "muestra la frase con el espacio por llenar")
	_check(cards[1].global_position.y > cards[0].global_position.y and is_equal_approx(cards[0].global_position.x, cards[2].global_position.x),
			"las palabras van en una columna, como en el prototipo")
	_check_round_fits("«Completa» vertical")
	_check(_lab.find_child("SentenceText", true, false).get_global_rect().end.y < cards[0].global_position.y, "la frase va sobre las palabras")
	await _screenshot("completa_01_ronda")


func _walk_error_help_and_success() -> void:
	var correct := _sample().correct_index
	await _click(_choice_cards()[1])
	_check(_choice_cards()[1].state == S.WRONG, "marca la palabra equivocada")
	_check(_feedback().get_message().contains(_sample().hint), "muestra la pista")
	_check(_sentence().contains("___") and not _sentence().contains(_sample().options[1]), "el error no llena el espacio")
	_check(_help().disabled, "no ofrece ayuda tras un solo error")
	await _screenshot("completa_02_error")

	await _click(_choice_cards()[2])
	_check(_choice_cards()[1].state == S.NORMAL, "el siguiente toque limpia la marca anterior")
	_check(not _help().disabled, "ofrece ayuda tras dos errores")
	await _press_help()
	_check(_choice_cards()[correct].state == S.HINTED, "la ayuda señala la palabra correcta")
	await _screenshot("completa_03_ayuda")

	await _click(_choice_cards()[correct])
	_check(_choice_cards()[correct].state == S.CORRECT, "marca el acierto")
	_check(_sentence() == _sample().get_filled_sentence(), "al acertar muestra la frase entera")
	_check(_feedback().get_message() == _sample().explanation and not _primary().disabled, "muestra la explicación y «Continuar»")
	await _screenshot("completa_04_acierto")
	await _click(_choice_cards()[1])
	_check(_choice_cards()[1].state == S.NORMAL, "ignora toques después del acierto")


func _walk_restart_and_double_taps() -> void:
	await _click(_restart_button())
	var all_clean := true
	for card in _choice_cards():
		all_clean = all_clean and card.state == S.NORMAL and not card.disabled
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL and all_clean and _choice_cards().size() == 3,
			"el reinicio deja las palabras limpias y activas")
	_check(_sentence().contains("___"), "el reinicio vuelve a mostrar el espacio")
	await _wait_round_guard()
	_double_click(_choice_cards()[_sample().correct_index])
	await _frames()
	_check(not _primary().disabled, "acierto directo tras reiniciar")
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible() and _label_text("StatusLabel").contains("con ayuda"), "vuelve al catálogo; reiniciar no borra la ayuda usada")


func _check_two_words_and_fit() -> void:
	await _open_sample(TWO_WORD_SAMPLE)
	var sample := _lab.samples[TWO_WORD_SAMPLE] as FillBlankExerciseData
	_check(_choice_cards().size() == 2, "el segundo ejemplo tiene dos palabras")
	var wrong := 1 - sample.correct_index
	await _click(_choice_cards()[wrong])
	await _frames(4)
	_check_round_fits("frase, palabras y panel de error")
	await _screenshot("completa_05_vertical_error")
	await _click(_choice_cards()[sample.correct_index])
	_check(_sentence() == sample.get_filled_sentence(), "el segundo ejemplo también muestra la frase entera")
	get_window().size = WIDE_SIZE
	await _frames(6)
	_check_round_fits("«Completa» ancho")
	await _screenshot("completa_06_ventana_ancha")
	get_window().size = PORTRAIT_SIZE
	await _leave()


func _check_data() -> void:
	var data := FillBlankExerciseData.new()
	data.prompt = "Prueba"
	data.options = PackedStringArray(["a", "b"])
	data.sentence = "Sin espacio."
	_check(not data.is_valid(), "exige un espacio en la frase")
	data.sentence = "Dos ___ y ___."
	_check(not data.is_valid(), "rechaza más de un espacio")
	data.sentence = "Un ___ aquí."
	_check(data.is_valid(), "acepta una frase con un espacio")
	data.correct_index = 1
	_check(data.get_filled_sentence() == "Un b aquí.", "llena la frase con la palabra correcta")
	var texture := PlaceholderTexture2D.new()
	data.option_images = [texture, texture]
	_check(not data.is_valid(), "las palabras no llevan dibujos")
	data.option_images = []
	var view := TriviaViewFactory.create_view(data)
	_check(view is FillBlankExerciseView, "la fábrica elige la escena de la frase")
	view.free()


# --- Ayudantes ---------------------------------------------------------------

func _sample() -> FillBlankExerciseData:
	return _lab.samples[THREE_WORD_SAMPLE] as FillBlankExerciseData


func _sentence() -> String:
	return (_lab.find_child("FillBlankExercise", true, false) as FillBlankExerciseView).get_sentence_text()
