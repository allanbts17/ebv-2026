class_name LabFlowTest
extends Node
## Base de los recorridos del laboratorio: abre la escena, envía clics de ratón al viewport,
## guarda capturas en user://test_screenshots y termina con el número de fallas como código.
## Cada prueba implementa `_run()`.

const LAB_SCENE: PackedScene = preload("res://scenes/lab/trivia_lab.tscn")
const SCREENSHOT_DIR := "user://test_screenshots"
const PORTRAIT_SIZE := Vector2i(540, 960)
const WIDE_SIZE := Vector2i(1280, 720)

var _lab: TriviaLab
var _failures: Array[String] = []
var _completed_count: int = 0
var _run_finished: bool = false
var _error_counter := ScriptErrorCounter.new()


## Cuenta los errores de script. Un error dentro de una función con `await` no detiene el
## recorrido, así que sin este contador una prueba podría terminar «pasando».
class ScriptErrorCounter extends Logger:
	var count: int = 0

	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_SCRIPT:
			count += 1


func _ready() -> void:
	OS.add_logger(_error_counter)
	DirAccess.make_dir_recursive_absolute(SCREENSHOT_DIR)
	get_window().size = PORTRAIT_SIZE
	_lab = LAB_SCENE.instantiate() as TriviaLab
	add_child(_lab)
	await _run()
	_report()


func _run() -> void:
	push_error("La prueba debe implementar _run().")


## Abre un ejemplo del catálogo y cuenta los avances de su ronda.
func _open_sample(sample_index: int) -> void:
	await get_tree().create_timer(TriviaLab.TAP_GUARD_SECONDS).timeout
	var button := _sample_list().get_child(sample_index) as Control
	(_lab.find_child("CatalogScroll", true, false) as ScrollContainer).ensure_control_visible(button)
	await _frames()
	await _click(button)
	if _round() != null:
		_round().completed.connect(func(_used_help: bool) -> void: _completed_count += 1)


# --- Entrada -------------------------------------------------------------------

## Un botón del panel de respuesta solo acepta toques un instante después de aparecer; el clic
## espera ese instante, como haría un niño que lee el panel.
func _click(target: Control) -> void:
	if _feedback() != null and _feedback().is_ancestor_of(target):
		await _wait_feedback_guard()
	await _click_at(target.get_global_rect().get_center())


func _wait_feedback_guard() -> void:
	while not _feedback().is_accepting_input():
		await get_tree().process_frame


## Clic en un punto de la pantalla, para tocar zonas que no son un control propio.
func _click_at(position: Vector2) -> void:
	for is_pressed: bool in [true, false]:
		_push_mouse_button_at(position, is_pressed)
		await get_tree().process_frame
	await _frames()


## Dos pulsaciones completas dentro del mismo fotograma.
func _double_click(target: Control) -> void:
	for is_pressed: bool in [true, false, true, false]:
		_push_mouse_button(target, is_pressed)


func _push_mouse_button(target: Control, is_pressed: bool) -> void:
	_push_mouse_button_at(target.get_global_rect().get_center(), is_pressed)


func _push_mouse_button_at(position: Vector2, is_pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = is_pressed
	event.position = position
	event.global_position = position
	get_viewport().push_input(event, true)


func _frames(count: int = 3) -> void:
	for i in count:
		await get_tree().process_frame


# --- Resultados ----------------------------------------------------------------

func _screenshot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.save_png("%s/%s.png" % [SCREENSHOT_DIR, file_name])


func _check(condition: bool, description: String) -> void:
	print(("  ok   " if condition else "  FALLA ") + description)
	if not condition:
		_failures.append(description)


func _report() -> void:
	_check(_run_finished, "el recorrido llega al final")
	_check(_error_counter.count == 0, "sin errores de script (errores: %d)" % _error_counter.count)
	print("Capturas: %s" % ProjectSettings.globalize_path(SCREENSHOT_DIR))
	print("Resultado: %s" % ("TODO PASA" if _failures.is_empty() else "%d fallas" % _failures.size()))
	get_tree().quit(_failures.size())


# --- Búsqueda de nodos ---------------------------------------------------------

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


## Tarjetas de los formatos de selección, en orden, sin las que se están borrando.
func _choice_cards() -> Array[ChoiceCard]:
	var cards: Array[ChoiceCard] = []
	for child in _lab.find_child("Cards", true, false).get_children():
		if child is ChoiceCard and not child.is_queued_for_deletion():
			cards.append(child)
	return cards


func _is_catalog_visible() -> bool:
	return (_lab.find_child("Catalog", true, false) as Control).visible
