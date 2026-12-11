extends Node
## Recorre «Escoge la mejor opción» en el laboratorio con clics de ratón enviados al viewport.
## Ejecutar: godot --path . res://tests/lab/choice_flow_test.tscn
## Guarda capturas en user://test_screenshots y termina con código 0 si todo pasa.

const LAB_SCENE: PackedScene = preload("res://scenes/lab/trivia_lab.tscn")
const SCREENSHOT_DIR := "user://test_screenshots"
const PORTRAIT_SIZE := Vector2i(540, 960)
const WIDE_SIZE := Vector2i(1280, 720)

var _lab: TriviaLab
var _failures: Array[String] = []
var _completed_count: int = 0
var _run_finished: bool = false


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SCREENSHOT_DIR)
	get_window().size = PORTRAIT_SIZE
	_lab = LAB_SCENE.instantiate() as TriviaLab
	add_child(_lab)
	await _run()
	_report()


func _run() -> void:
	await _frames()
	await _screenshot("00_catalogo")
	var sample := _lab.samples[0] as ChoiceExerciseData
	var wrong_index := 0 if sample.correct_index != 0 else 1

	await _click(_sample_list().get_child(0))
	_check(_round() != null, "abre la ronda desde el catálogo")
	_round().completed.connect(func(_used_help: bool) -> void: _completed_count += 1)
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
	_double_click(_button("ContinueButton"))
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_lab.find_child("Catalog", true, false).visible, "vuelve al catálogo")
	_check(_label_text("StatusLabel").contains("sin ayuda"), "registra que el reinicio borró la ayuda")
	await _screenshot("06_catalogo_resultado")

	# Segundo ejemplo con dos opciones y diseño en ventana ancha.
	await _click(_sample_list().get_child(1))
	_check(_cards().size() == 2, "el segundo ejemplo tiene dos tarjetas")
	get_window().size = WIDE_SIZE
	await _frames(6)
	var column := _lab.find_child("Column", true, false) as Control
	var center_offset: float = absf(column.get_global_rect().get_center().x - _lab.size.x / 2.0)
	_check(center_offset < 1.0, "centra la columna en ventana ancha")
	await _screenshot("07_ventana_ancha")
	await _click(_button("BackButton"))
	_check(_lab.find_child("Catalog", true, false).visible, "«Volver» regresa al catálogo")
	_run_finished = true


# --- Ayudantes ---------------------------------------------------------------

func _click(target: Control) -> void:
	for is_pressed: bool in [true, false]:
		_push_mouse_button(target, is_pressed)
		await get_tree().process_frame
	await _frames()


## Dos pulsaciones completas dentro del mismo fotograma.
func _double_click(target: Control) -> void:
	for is_pressed: bool in [true, false, true, false]:
		_push_mouse_button(target, is_pressed)


func _push_mouse_button(target: Control, is_pressed: bool) -> void:
	var position := target.get_global_rect().get_center()
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = is_pressed
	event.position = position
	event.global_position = position
	get_viewport().push_input(event, true)


func _frames(count: int = 3) -> void:
	for i in count:
		await get_tree().process_frame


func _screenshot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.save_png("%s/%s.png" % [SCREENSHOT_DIR, file_name])


func _check(condition: bool, description: String) -> void:
	print(("  ok   " if condition else "  FALLA ") + description)
	if not condition:
		_failures.append(description)


func _report() -> void:
	_check(_run_finished, "el recorrido llega al final sin errores de script")
	print("Capturas: %s" % ProjectSettings.globalize_path(SCREENSHOT_DIR))
	print("Resultado: %s" % ("TODO PASA" if _failures.is_empty() else "%d fallas" % _failures.size()))
	get_tree().quit(_failures.size())


func _round() -> TriviaRound:
	return _lab.find_child("TriviaRound", true, false) as TriviaRound


func _sample_list() -> Node:
	return _lab.find_child("SampleList", true, false)


func _feedback() -> TriviaFeedback:
	return _lab.find_child("Feedback", true, false) as TriviaFeedback


func _button(node_name: String) -> Button:
	return _lab.find_child(node_name, true, false) as Button


func _label_text(node_name: String) -> String:
	return (_lab.find_child(node_name, true, false) as Label).text


func _cards() -> Array[ChoiceCard]:
	var cards: Array[ChoiceCard] = []
	var view := _lab.find_child("ChoiceExercise", true, false)
	for child in view.get_children():
		if child is ChoiceCard and not child.is_queued_for_deletion():
			cards.append(child)
	return cards
