extends LabFlowTest
## Recorre «Encuentra las diferencias» en el laboratorio con clics de ratón enviados al viewport:
## tres diferencias con pista y cinco sin pista, en ventana vertical y ancha.
## Ejecutar: godot --path . res://tests/lab/spot_difference_flow_test.tscn
## Guarda capturas (prefijo «diferencias_») en user://test_screenshots.

const THREE_SAMPLE := 23
const FIVE_SAMPLE := 24
## Punto de la ilustración modificada (en fracciones) sin ninguna diferencia.
const SAME_IN_BOTH := Vector2(0.5, 0.92)

const S := SceneTarget.State


func _run() -> void:
	_check_data()
	await _frames()
	await _walk_find_and_ignore_original()
	await _walk_miss_and_help()
	await _walk_restart_and_double_taps()
	await _walk_five()
	await _walk_wide()
	_run_finished = true


func _check_data() -> void:
	var data := SpotDifferenceExerciseData.new()
	data.prompt = "Prueba"
	data.scene_image = PlaceholderTexture2D.new()
	_set_differences(data, 3)
	_check(not data.is_valid(), "exige la ilustración original")
	data.original_image = PlaceholderTexture2D.new()
	_check(data.is_valid(), "tres diferencias son válidas")
	_set_differences(data, 5)
	_check(data.is_valid(), "cinco diferencias son válidas")
	for count: int in [1, 4, 6]:
		_set_differences(data, count)
		_check(not data.is_valid(), "rechaza %d diferencias" % count)
	_set_differences(data, 3)
	(data.original_image as PlaceholderTexture2D).size = Vector2(20, 10)
	_check(not data.is_valid(), "rechaza ilustraciones de distinto tamaño")
	for sample_index: int in [THREE_SAMPLE, FIVE_SAMPLE]:
		_check(_sample(sample_index) != null and _sample(sample_index).is_valid(), "el ejemplo %d es válido" % sample_index)


func _set_differences(data: SpotDifferenceExerciseData, count: int) -> void:
	data.target_names = PackedStringArray()
	data.target_areas = []
	for index in count:
		data.target_names.append("d%d" % index)
		data.target_areas.append(Rect2(0.1 * index, 0.1, 0.1, 0.1))


func _walk_find_and_ignore_original() -> void:
	await _open_sample(THREE_SAMPLE)
	var sample := _sample(THREE_SAMPLE)
	_check(_view() != null and _round().get_title() == "Encuentra las diferencias", "abre «Encuentra las diferencias» desde el catálogo")
	_check(_original().texture == sample.original_image and _modified().texture == sample.scene_image, "muestra la original y la modificada")
	_check(not _view().is_side_by_side() and _original().get_global_rect().end.y <= _modified().global_position.y, "en vertical, la original va arriba")
	_check(_progress() == "0 de 3 diferencias" and _all_targets_in(S.HIDDEN), "empieza sin diferencias marcadas")
	_check_layout("vertical")
	await _screenshot("diferencias_01_inicio")

	await _click(_original())
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL and not _miss_mark().visible and _help().disabled, "tocar la original no cuenta como error")
	await _click(_target(0))
	_check(_target(0).state == S.FOUND and _progress() == "1 de 3 diferencias", "tocar una diferencia la marca y suma")
	_check(_badge(_target(0)).visible and not _tag(_target(0)).visible, "la diferencia lleva ✓ sin una etiqueta que tape la ilustración")
	await _click(_target(0))
	_check(_progress() == "1 de 3 diferencias" and _help().disabled, "volver a tocarla conserva el progreso")
	await _screenshot("diferencias_02_una")


func _walk_miss_and_help() -> void:
	var sample := _sample(THREE_SAMPLE)
	await _wait_round_guard()
	await _click_at(_image_point(SAME_IN_BOTH))
	_check(_feedback_state() == TriviaFeedback.State.WRONG and _feedback().get_message() == sample.hint, "tocar algo igual en ambas muestra la pista")
	_check(_miss_mark().visible and _miss_mark().get_global_rect().has_point(_image_point(SAME_IN_BOTH)), "marca dónde se tocó")
	_check(_progress() == "1 de 3 diferencias" and _help().disabled, "el error conserva lo encontrado y aún no da ayuda")
	await _screenshot("diferencias_03_error")
	await _click(_target(1))
	_check(not _miss_mark().visible and _progress() == "2 de 3 diferencias" and _feedback_state() == TriviaFeedback.State.NEUTRAL,
			"el segundo intento quita la marca y suma")
	await _click_at(_image_point(SAME_IN_BOTH))
	_check(not _help().disabled, "ofrece ayuda tras dos errores")
	await _press_help()
	_check(_target(2).state == S.HINTED and _tag(_target(2)).visible, "la ayuda señala la diferencia que falta")
	await _screenshot("diferencias_04_ayuda")
	await _click(_target(2))
	_check(_round().is_solved() and _progress() == "3 de 3 diferencias", "se resuelve al marcar todas")
	_check(_feedback().get_message() == sample.explanation and _primary().text == "Continuar" and not _primary().disabled, "explica y habilita «Continuar»")
	_check_layout("vertical con acierto")
	await _screenshot("diferencias_05_acierto")
	await _wait_round_guard()
	await _click_at(_image_point(SAME_IN_BOTH))
	_check(not _miss_mark().visible and _feedback_state() == TriviaFeedback.State.CORRECT, "tras acertar ignora los toques")


func _walk_restart_and_double_taps() -> void:
	await _click(_restart_button())
	_check(_progress() == "0 de 3 diferencias" and _all_targets_in(S.HIDDEN) and _targets().size() == 3 and _help().disabled, "el reinicio borra las marcas")
	await _wait_round_guard()
	var point := _image_point(SAME_IN_BOTH)
	_push_mouse_motion_at(point)
	for is_pressed: bool in [true, false, true, false]:
		_push_mouse_button_at(point, is_pressed)
	await _frames()
	_check(_feedback_state() == TriviaFeedback.State.WRONG and _help().disabled, "un doble toque equivocado cuenta un solo error")
	await _wait_round_guard()
	_double_click(_target(0))
	await _frames()
	_check(_progress() == "1 de 3 diferencias", "un doble toque en una diferencia suma una vez")
	await _click(_target(1))
	await _click(_target(2))
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_completed_count == 1 and _is_catalog_visible(), "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_label_text("StatusLabel").contains("con ayuda"), "vuelve al catálogo; reiniciar no borra la ayuda usada")


func _walk_five() -> void:
	await _open_sample(FIVE_SAMPLE)
	_check(_targets().size() == 5 and _progress() == "0 de 5 diferencias", "abre el ejemplo de cinco diferencias")
	_check_layout("cinco en vertical")
	_check_targets_apart("cinco en vertical")
	await _wait_round_guard()
	await _click_at(_image_point(SAME_IN_BOTH))
	_check(_feedback().get_message() == TriviaFeedback.ENCOURAGEMENT, "sin pista, el error muestra solo el ánimo")
	for index in 5:
		await _click(_target(index))
	_check(_round().is_solved() and _progress() == "5 de 5 diferencias", "se resuelve con las cinco")
	await _screenshot("diferencias_06_cinco")
	await _leave()


func _walk_wide() -> void:
	await _open_sample(FIVE_SAMPLE)
	await _click(_target(0))
	await _resize_window(WIDE_SIZE)
	await _frames(6)
	_check(_view().is_side_by_side() and is_equal_approx(_original().global_position.y, _modified().global_position.y)
			and _original().get_global_rect().end.x <= _modified().global_position.x, "al ensanchar la ventana quedan lado a lado")
	_check(_progress() == "1 de 5 diferencias" and _target(0).state == S.FOUND, "cambiar de tamaño conserva lo encontrado")
	_check_layout("ancho")
	_check_targets_apart("ancho")
	await _screenshot("diferencias_07_ancho")
	for index in range(1, 5):
		await _click(_target(index))
	_check(_round().is_solved(), "se resuelve en ancho")
	await _resize_window(PORTRAIT_SIZE)
	await _frames(6)
	_check(not _view().is_side_by_side(), "al volver a vertical quedan una sobre otra")
	_check_layout("de vuelta en vertical")
	await _leave()


# --- Ayudantes ---------------------------------------------------------------

## La plantilla cabe, ambas ilustraciones se ven del mismo tamaño y cada zona está en su lugar.
func _check_layout(context: String) -> void:
	_check_round_fits(context)
	_check(_original().size.distance_to(_modified().size) < 2.0, "%s: las dos ilustraciones miden lo mismo" % context)
	var shown := _view().get_shown_image_rect()
	var image_size := _modified().texture.get_size()
	_check(absf(shown.size.aspect() - image_size.aspect()) < 0.01, "%s: la ilustración conserva su proporción" % context)
	var aligned := true
	for target in _targets():
		var area := ImageFitting.to_shown(_view()._data.target_areas[target.target_index], shown)
		aligned = aligned and target.get_rect().get_center().distance_to(area.get_center()) < 1.0 \
				and target.size.x >= SceneSearchExerciseView.MIN_TOUCH_SIZE.x - 0.01 \
				and target.size.y >= SceneSearchExerciseView.MIN_TOUCH_SIZE.y - 0.01
	_check(aligned, "%s: cada zona es cómoda y está centrada en su diferencia" % context)


## El centro de cada diferencia no queda tapado por la zona de otra.
func _check_targets_apart(context: String) -> void:
	var apart := true
	for target in _targets():
		for other in _targets():
			if other != target and other.get_rect().has_point(target.get_rect().get_center()):
				apart = false
	_check(apart, "%s: ninguna zona tapa el centro de otra" % context)


func _view() -> SpotDifferenceExerciseView:
	return _lab.find_child("SpotDifferenceExercise", true, false) as SpotDifferenceExerciseView


func _sample(index: int) -> SpotDifferenceExerciseData:
	return _lab.samples[index] as SpotDifferenceExerciseData


func _original() -> TextureRect:
	return _view().find_child("OriginalImage", true, false) as TextureRect


func _modified() -> TextureRect:
	return _view().find_child("SceneImage", true, false) as TextureRect


func _image_point(fraction: Vector2) -> Vector2:
	return _modified().global_position + ImageFitting.fraction_to_point(fraction, _view().get_shown_image_rect())


func _progress() -> String:
	return (_view().find_child("ProgressLabel", true, false) as Label).text


## Zonas en el orden de los datos (sin la marca de error).
func _targets() -> Array[SceneTarget]:
	var targets: Array[SceneTarget] = []
	for child in _view().find_child("Targets", true, false).get_children():
		if child is SceneTarget and child.target_index != SceneSearchProgress.NONE:
			targets.append(child)
	targets.sort_custom(func(a: SceneTarget, b: SceneTarget) -> bool: return a.target_index < b.target_index)
	return targets


func _target(index: int) -> SceneTarget:
	return _targets()[index]


func _miss_mark() -> SceneTarget:
	for child in _view().find_child("Targets", true, false).get_children():
		if child is SceneTarget and child.target_index == SceneSearchProgress.NONE:
			return child
	return null


func _all_targets_in(state: SceneTarget.State) -> bool:
	for target in _targets():
		if target.state != state:
			return false
	return true


func _tag(marker: SceneTarget) -> Control:
	return marker.find_child("Tag", true, false) as Control


func _badge(marker: SceneTarget) -> Control:
	return marker.find_child("Badge", true, false) as Control
