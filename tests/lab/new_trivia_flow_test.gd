class_name NewTriviaFlowTest
extends LabFlowTest
## Base de los recorridos de las pruebas dinámicas: abre sus ejemplos por nombre de archivo y
## añade el arrastre con el dedo.


func _open_new(sample_name: String, with_clues: bool = false) -> void:
	if _round() != null:
		await _leave()
	await _dismiss_result()
	await _wait(TriviaLab.TAP_GUARD_SECONDS)
	var clues := _lab.get_easy_switch()
	if clues.is_on != with_clues:
		await _show_in_catalog(clues)
		await _click(clues)
	var index := _new_index(sample_name)
	var button := _lab.find_child("NewSampleList", true, false).get_child(index) as Control
	await _show_in_catalog(button)
	await _click(button)
	_check(_round() != null and _view() != null, "abre «%s»%s" % [sample_name, " con pistas" if with_clues else ""])
	_round().completed.connect(func(_used_help: bool) -> void: _completed_count += 1)
	await _wait_shields()
	_check_round_fits(sample_name)


func _show_in_catalog(control: Control) -> void:
	(_lab.find_child("CatalogScroll", true, false) as ScrollContainer).ensure_control_visible(control)
	await _frames()


func _new_index(sample_name: String) -> int:
	for index in _lab.new_samples.size():
		if _lab.new_samples[index].resource_path.get_file() == "lab_%s.tres" % sample_name:
			return index
	_check(false, "existe el ejemplo «%s»" % sample_name)
	return 0


func _view() -> TriviaExerciseView:
	return _round()._view


## Punto de un control en coordenadas de la pantalla.
func _at(control: Control, local: Vector2) -> Vector2:
	return control.get_global_transform() * local


func _press_at(position: Vector2) -> void:
	_push_mouse_motion_at(position)
	_push_mouse_button_at(position, true)
	await get_tree().process_frame


func _release_at(position: Vector2) -> void:
	_push_drag_at(position)
	_push_mouse_button_at(position, false)
	await get_tree().process_frame


func _push_drag_at(position: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = position
	event.global_position = position
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(event, true)


func _drag(points: Array[Vector2], steps: int = 6) -> void:
	await _press_at(points[0])
	for index in range(1, points.size()):
		for step in steps:
			_push_drag_at(points[index - 1].lerp(points[index], (step + 1.0) / steps))
			await get_tree().process_frame
	await _release_at(points[-1])
	await _frames()


func _is_wrong() -> bool:
	return _feedback_state() == TriviaFeedback.State.WRONG


## Acierto, explicación y un solo avance con doble toque en «Continuar».
func _check_solved(context: String) -> void:
	_check(_round().is_solved() and _feedback_state() == TriviaFeedback.State.CORRECT, "%s: se resuelve" % context)
	_check(_feedback().get_message() == _round()._data.explanation, "%s: muestra la explicación" % context)
	var before := _completed_count
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_completed_count == before + 1 and _is_catalog_visible(), "%s: «Continuar» avanza una sola vez" % context)
