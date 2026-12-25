extends LabFlowTest
## Recorre «¿Qué harías tú?» en el laboratorio con clics de ratón enviados al viewport: dos
## acciones con dibujo y sin pista, y tres acciones de texto con pista. También comprueba la pista
## opcional del panel de respuesta, común a todos los formatos.
## Ejecutar: godot --path . res://tests/lab/what_would_you_do_flow_test.tscn
## Guarda capturas (prefijo «que_harias_») en user://test_screenshots.

const PENCILS_SAMPLE := 21
const COMPASS_SAMPLE := 22

const S := ChoiceCard.State

var _sample_shown: WhatWouldYouDoExerciseData


func _run() -> void:
	_check_data()
	await _frames()
	_check_optional_hint()
	await _walk_two_actions()
	await _walk_restart_and_double_taps()
	await _walk_three_actions()
	await _check_longest_texts()
	get_window().size = WIDE_SIZE
	for sample_index: int in [PENCILS_SAMPLE, COMPASS_SAMPLE]:
		await _open_sample(sample_index)
		await _click(_choice_cards()[0])
		await _frames(6)
		_check_layout("ejemplo %d en ancho" % sample_index)
		await _screenshot("que_harias_08_ancho_%d" % sample_index)
		await _leave()
	get_window().size = PORTRAIT_SIZE
	_run_finished = true


func _check_data() -> void:
	var data := WhatWouldYouDoExerciseData.new()
	data.prompt = "Prueba"
	data.options = PackedStringArray(["A"])
	_check(not data.is_valid(), "exige al menos dos acciones")
	data.options = PackedStringArray(["A", "B"])
	_check(data.is_valid() and not data.has_situation_image(), "la viñeta y los dibujos son opcionales")
	data.options = PackedStringArray(["A", "B", "C", "D"])
	_check(not data.is_valid(), "rechaza más de tres acciones")
	for sample_index: int in [PENCILS_SAMPLE, COMPASS_SAMPLE]:
		_check(_sample(sample_index) != null and _sample(sample_index).is_valid(), "el ejemplo %d es válido" % sample_index)


## Regla común del panel: la pista y el detalle son opcionales y no dejan líneas en blanco.
func _check_optional_hint() -> void:
	var panel := (load("res://scenes/trivia/trivia_feedback.tscn") as PackedScene).instantiate() as TriviaFeedback
	add_child(panel)
	panel.show_error("")
	_check(panel.get_message() == TriviaFeedback.ENCOURAGEMENT, "sin pista muestra un mensaje de ánimo")
	panel.show_error("  \n")
	_check(panel.get_message() == TriviaFeedback.ENCOURAGEMENT, "una pista con solo espacios cuenta como vacía")
	panel.show_error("", "Falta una.")
	_check(panel.get_message() == "Falta una.", "con detalle y sin pista no sobra un salto de línea")
	panel.show_error("Mira bien.")
	_check(panel.get_message() == "Mira bien.", "con pista y sin detalle muestra solo la pista")
	panel.show_error("Mira bien.", "Falta una.")
	_check(panel.get_message() == "Falta una.\nMira bien.", "con ambos muestra el detalle y la pista")
	remove_child(panel)
	panel.queue_free()


func _walk_two_actions() -> void:
	await _open_sample(PENCILS_SAMPLE)
	var sample := _sample(PENCILS_SAMPLE)
	var correct := sample.correct_index
	_check(_view() != null and _round().get_title() == "¿Qué harías tú?", "abre «¿Qué harías tú?» desde el catálogo")
	_check(_situation().is_visible_in_tree() and _situation().texture == sample.situation_image, "muestra la viñeta de la situación")
	var cards := _choice_cards()
	_check(cards.size() == 2 and is_equal_approx(cards[0].global_position.y, cards[1].global_position.y), "las dos acciones con dibujo van en una fila")
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL and _primary().disabled, "empieza con la instrucción y sin «Continuar»")
	_check_layout("dos acciones")
	await _screenshot("que_harias_01_inicio")

	await _click(cards[0])
	_check(cards[0].state == S.WRONG and _status(cards[0]) == WhatWouldYouDoExerciseView.WRONG_STATUS, "marca la acción equivocada")
	_check(_feedback_state() == TriviaFeedback.State.WRONG and _feedback().get_message() == TriviaFeedback.ENCOURAGEMENT,
			"sin pista, el error muestra solo el ánimo")
	_check(_help().disabled and _primary().disabled, "un error no da ayuda ni deja continuar")
	await _screenshot("que_harias_02_error_sin_pista")

	await _wait_round_guard()
	_double_click(cards[0])
	await _frames()
	_check(not _help().disabled, "ofrece ayuda tras el segundo error")
	await _press_help()
	_check(cards[0].state == S.NORMAL and cards[correct].state == S.HINTED, "la ayuda señala la buena acción")
	await _screenshot("que_harias_03_ayuda")
	await _click(cards[correct])
	_check(cards[correct].state == S.CORRECT and _status(cards[correct]) == WhatWouldYouDoExerciseView.CORRECT_STATUS, "marca la buena decisión")
	_check(_feedback().get_message() == sample.explanation and not _primary().disabled, "muestra la explicación y habilita «Continuar»")
	_check_layout("dos acciones con acierto")
	await _screenshot("que_harias_04_acierto")
	await _click(cards[0])
	_check(cards[0].state == S.NORMAL, "ignora toques después del acierto")


func _walk_restart_and_double_taps() -> void:
	await _click(_restart_button())
	var all_clean := true
	for card in _choice_cards():
		all_clean = all_clean and card.state == S.NORMAL and not card.disabled
	_check(all_clean and _choice_cards().size() == 2 and _help().disabled and _primary().disabled, "el reinicio deja todo limpio")
	await _click(_choice_cards()[0])
	await _click(_choice_cards()[1])
	_check(_choice_cards()[0].state == S.NORMAL and _round().is_solved(), "acierta en el segundo intento")
	await _click(_restart_button())
	await _wait_round_guard()
	_double_click(_choice_cards()[0])
	await _frames()
	_check(_help().disabled, "un doble toque equivocado cuenta un solo error")
	await _wait_round_guard()
	_double_click(_choice_cards()[1])
	await _frames()
	_check(_round().is_solved() and _completed_count == 0, "un doble toque en la buena acción no avanza solo")
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible() and _label_text("StatusLabel").contains("con ayuda"), "vuelve al catálogo; reiniciar no borra la ayuda usada")


func _walk_three_actions() -> void:
	await _open_sample(COMPASS_SAMPLE)
	var sample := _sample(COMPASS_SAMPLE)
	var cards := _choice_cards()
	_check(cards.size() == 3 and cards[0].global_position.y < cards[1].global_position.y, "las tres acciones de texto van en columna")
	_check_layout("tres acciones")
	await _screenshot("que_harias_05_tres")
	await _click(cards[0])
	_check(_feedback().get_message() == sample.hint, "con pista, el error la muestra")
	_check_layout("tres acciones con error")
	await _screenshot("que_harias_06_tres_error")
	await _click(cards[2])
	_check(cards[0].state == S.NORMAL and cards[2].state == S.WRONG, "el segundo intento cambia la marca")
	await _press_help()
	await _click(cards[sample.correct_index])
	_check(_round().is_solved(), "resuelve con ayuda")
	_check_layout("tres acciones con acierto")
	await _screenshot("que_harias_07_tres_acierto")
	await _press_primary()
	_check(_completed_count == 2 and _label_text("StatusLabel").contains("con ayuda"), "registra que usó ayuda")


## Los textos más largos previstos en `docs/Planificacion_Trivias_EBV_2026.md` (N1-P4-E2) también
## caben: dos acciones con viñeta y dibujos, y tres acciones solo con texto, como en el plan.
func _check_longest_texts() -> void:
	var easy := _sample(PENCILS_SAMPLE).duplicate() as WhatWouldYouDoExerciseData
	easy.prompt = "Empieza la oración en la iglesia, pero un amigo te hace gestos para que te rías. ¿Qué harías tú?"
	easy.options = PackedStringArray(["Cierro mis ojos, guardo silencio y oro con respeto", "Me río fuerte y empiezo a jugar con él"])
	easy.correct_index = 0
	easy.explanation = "¡Gran decisión! Guardar silencio y orar con respeto es una forma hermosa de adorar a Dios."
	await _check_long_exercise(easy, "texto largo en Fácil", "que_harias_09_largo_facil")
	var hard := WhatWouldYouDoExerciseData.new()
	hard.prompt = "Mientras lees la Biblia o escuchas la historia en la iglesia, te llegan mensajes y videojuegos al celular. ¿Qué harías tú?"
	hard.options = PackedStringArray(["Pongo el celular en silencio y enfoco mi atención en Dios",
			"Lo reviso a escondidas mientras finjo que escucho", "Le muestro el juego a quien está a mi lado"])
	hard.explanation = "¡Excelente! La reverencia es callar las distracciones afuera y adentro para escuchar la voz de Dios."
	await _check_long_exercise(hard, "texto largo en Difícil", "que_harias_10_largo_dificil")


func _check_long_exercise(data: WhatWouldYouDoExerciseData, context: String, capture: String) -> void:
	_sample_shown = data
	await _dismiss_result()
	_lab.open_sample(data)
	await _frames(6)
	_check_layout(context)
	await _click(_choice_cards()[1])
	await _frames(4)
	_check_layout("%s, con error" % context)
	await _click(_choice_cards()[data.correct_index])
	await _frames(4)
	_check(_round().is_solved(), "%s: se resuelve" % context)
	_check_layout("%s, con acierto" % context)
	await _screenshot(capture)
	await _leave()


# --- Ayudantes ---------------------------------------------------------------

## Todo cabe en la ventana, los textos caben en sus tarjetas y la viñeta sigue visible.
func _check_layout(context: String) -> void:
	_check_round_fits(context)
	var texts_fit := true
	var inside_width := true
	var badges_clear := true
	for card in _choice_cards():
		var content := card.find_child("Content", true, false) as Control
		texts_fit = texts_fit and card.get_global_rect().grow(0.5).encloses(content.get_global_rect())
		inside_width = inside_width and _round().get_global_rect().grow(0.5).encloses(card.get_global_rect())
	for card in _choice_cards():
		var badge := card.find_child("Badge", true, false) as Control
		var text := card.find_child("OptionText", true, false) as Control
		badges_clear = badges_clear and not badge.get_global_rect().intersects(text.get_global_rect())
	_check(badges_clear, "%s: la marca no tapa el texto" % context)
	_check(texts_fit, "%s: cada texto cabe en su tarjeta" % context)
	_check(inside_width, "%s: las tarjetas no se salen de la columna" % context)
	_check(not _sample_shown.has_situation_image() or _situation().size.y >= 65.5, "%s: la viñeta se sigue viendo" % context)


func _view() -> WhatWouldYouDoExerciseView:
	return _lab.find_child("WhatWouldYouDoExercise", true, false) as WhatWouldYouDoExerciseView


func _sample(index: int) -> WhatWouldYouDoExerciseData:
	return _lab.samples[index] as WhatWouldYouDoExerciseData


## Abre un ejemplo del catálogo y recuerda sus datos para las comprobaciones de diseño.
func _open_sample(sample_index: int) -> void:
	_sample_shown = _sample(sample_index)
	await super(sample_index)


func _situation() -> TextureRect:
	return _view().find_child("SituationImage", true, false) as TextureRect


func _status(card: ChoiceCard) -> String:
	return (card.find_child("StatusText", true, false) as Label).text
