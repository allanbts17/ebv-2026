extends LabFlowTest
## Recorre «Encuentra en la escena» en el laboratorio con clics de ratón enviados al viewport.
## Ejecutar: godot --path . res://tests/lab/scene_search_flow_test.tscn
## Guarda capturas (prefijo «encuentra_») en user://test_screenshots y termina con código 0 si todo pasa.

const LANTERN_SAMPLE := 9
const SHELL_SAMPLE := 10
## Puntos de la imagen (en fracciones) donde no hay ningún objetivo.
const EMPTY_SKY := Vector2(0.45, 0.1)
const EMPTY_SAND := Vector2(0.55, 0.9)

const S := SceneTarget.State


func _run() -> void:
	_check_data_and_helpers()
	await _frames()
	await _open_sample(LANTERN_SAMPLE)
	_check(_view() != null and _label_text("FormatLabel") == "Encuentra en la escena", "abre «Encuentra en la escena» desde el catálogo")
	_check(_progress() == "Encontrados: 0 de 2", "muestra el contador en 0")
	_check(_targets().size() == 2 and _all_targets_in(S.HIDDEN), "los objetivos empiezan sin marca")
	_check(not _tag(_target(0)).visible, "una zona sin encontrar no muestra etiqueta")
	_check_image_fit()
	_check_targets_over_image()
	await _screenshot("encuentra_01_inicio")

	await _walk_find_and_repeat()
	await _walk_outside_image()
	await _walk_miss()
	await _walk_retry_and_help()
	await _walk_restart_and_double_taps()
	await _walk_small_targets_layout()
	get_window().size = WIDE_SIZE
	await _open_sample(LANTERN_SAMPLE)
	await _frames(6)
	_check_targets_over_image()
	await _screenshot("encuentra_07_ventana_ancha")
	get_window().size = PORTRAIT_SIZE
	_run_finished = true


func _check_image_fit() -> void:
	var shown := _view().get_shown_image_rect()
	var stage := _stage().size
	var image_size := _sample(LANTERN_SAMPLE).scene_image.get_size()
	_check(is_equal_approx(shown.size.x / shown.size.y, image_size.x / image_size.y), "la ilustración conserva su proporción")
	_check(is_equal_approx(shown.size.x, stage.x) and shown.size.y < stage.y - 1.0, "la ilustración ocupa el ancho en vertical")
	_check(absf(shown.get_center().y - stage.y / 2.0) < 1.0, "la ilustración queda centrada en el escenario")


func _check_targets_over_image() -> void:
	var shown := _view().get_shown_image_rect()
	var aligned := true
	for target in _targets():
		var area := ImageFitting.to_shown(_view()._data.target_areas[target.target_index], shown)
		aligned = aligned and target.position.distance_to(area.get_center() - target.size / 2.0) < 1.0
	_check(aligned, "cada zona táctil está centrada sobre su objetivo de la imagen")


func _walk_find_and_repeat() -> void:
	await _click(_target(0))
	_check(_target(0).state == S.FOUND, "tocar un objetivo lo marca como encontrado")
	_check(_tag(_target(0)).visible and _label_in(_target(0)) == "Hallazgo: lámpara", "el objetivo encontrado muestra su nombre")
	_check(_progress() == "Encontrados: 1 de 2", "el contador avanza")
	_check(not _feedback().visible, "un objetivo encontrado no termina el ejercicio")
	await _click(_target(0))
	_check(_progress() == "Encontrados: 1 de 2" and not _feedback().visible, "volver a tocar uno encontrado conserva el progreso")
	await _screenshot("encuentra_02_uno_encontrado")


func _walk_outside_image() -> void:
	var shown := _view().get_shown_image_rect()
	await _click_at(_stage().global_position + Vector2(shown.get_center().x, shown.position.y / 2.0))
	_check(not _feedback().visible and not _miss_mark().visible, "tocar fuera de la ilustración no cuenta")


func _walk_miss() -> void:
	await _click_at(_image_point(EMPTY_SKY))
	_check(_feedback().visible and _label_text("Message").contains(_sample(LANTERN_SAMPLE).hint), "tocar otra parte de la imagen muestra la pista")
	_check(_miss_mark().visible and _label_in(_miss_mark()) == "Aquí no", "marca dónde se tocó")
	_check(_miss_mark().get_global_rect().has_point(_image_point(EMPTY_SKY)), "la marca queda donde se tocó")
	_check(_target(0).state == S.FOUND and _progress() == "Encontrados: 1 de 2", "el error no borra lo encontrado")
	_check(not _button("HelpButton").visible, "no ofrece ayuda tras un solo error")
	await _screenshot("encuentra_03_error")
	await _click(_target(1))
	_check(_target(1).state == S.HIDDEN, "ignora toques antes de reintentar")


func _walk_retry_and_help() -> void:
	await _click(_button("RetryButton"))
	_check(not _miss_mark().visible and _target(0).state == S.FOUND, "reintentar quita la marca y conserva lo encontrado")
	await _click_at(_image_point(EMPTY_SAND))
	_check(_button("HelpButton").visible, "ofrece ayuda tras dos errores")
	await _click(_button("HelpButton"))
	_check(_target(1).state == S.HINTED and _label_in(_target(1)) == "Toca aquí", "la ayuda señala el siguiente objetivo")
	_check(not _miss_mark().visible, "la ayuda quita la marca de error")
	await _screenshot("encuentra_04_ayuda")
	await _click(_target(1))
	_check(_target(1).state == S.FOUND and _progress() == "Encontrados: 2 de 2", "encuentra el objetivo señalado")
	_check(_label_text("Message") == _sample(LANTERN_SAMPLE).explanation, "muestra la explicación al encontrar todos")
	_check(_button("ContinueButton").visible, "habilita «Continuar» tras el acierto")
	await _screenshot("encuentra_05_acierto")
	await _click_at(_image_point(EMPTY_SKY))
	_check(not _miss_mark().visible and _label_text("Message") == _sample(LANTERN_SAMPLE).explanation, "tras acertar, la imagen ignora los toques")


func _walk_restart_and_double_taps() -> void:
	await _click(_button("RestartButton"))
	_check(not _feedback().visible and _progress() == "Encontrados: 0 de 2", "el reinicio pone el contador en 0")
	var all_active := true
	for target in _targets():
		all_active = all_active and not target.disabled
	_check(_targets().size() == 2 and _all_targets_in(S.HIDDEN) and all_active, "el reinicio deja las zonas limpias y activas")
	_double_click(_target(0))
	await _frames()
	_check(_progress() == "Encontrados: 1 de 2" and not _feedback().visible, "doble toque en un objetivo cuenta una vez")
	_double_click(_target(1))
	await _frames()
	_check(_button("ContinueButton").visible, "acierto directo tras reiniciar")
	await _wait_feedback_guard()
	_double_click(_button("ContinueButton"))
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible() and _label_text("StatusLabel").contains("sin ayuda"), "vuelve al catálogo sin ayuda registrada")


## Objetivos muy pequeños en una imagen vertical: zonas cómodas y diseño con el panel de error.
func _walk_small_targets_layout() -> void:
	await _open_sample(SHELL_SAMPLE)
	_check(_targets().size() == 3 and _progress() == "Encontrados: 0 de 3", "abre el ejemplo de tres objetivos")
	var comfortable := true
	for target in _targets():
		comfortable = comfortable and target.size.x >= SceneSearchExerciseView.MIN_TOUCH_SIZE.x \
				and target.size.y >= SceneSearchExerciseView.MIN_TOUCH_SIZE.y
	_check(comfortable, "los objetivos pequeños tienen una zona táctil cómoda")
	await _click(_target(2))
	await _click_at(_image_point(Vector2(0.85, 0.08)))
	await _frames(4)
	_check(_feedback().visible and _miss_mark().visible, "error con el ejemplo vertical")
	_check_targets_over_image()
	var viewport_height := get_viewport().get_visible_rect().size.y
	_check(_feedback().get_global_rect().end.y <= viewport_height + 0.5, "la ilustración y el panel de error caben en vertical")
	_check(_view().get_shown_image_rect().size.y >= SceneSearchExerciseView.MIN_TOUCH_SIZE.y * 3.0, "la ilustración sigue visible con el panel abierto")
	var mark_center := _miss_mark().get_global_rect().get_center()
	_check(mark_center.distance_to(_image_point(Vector2(0.85, 0.08))) < 1.0, "la marca de error sigue el cambio de tamaño de la imagen")
	await _screenshot("encuentra_06_vertical_error")


func _check_data_and_helpers() -> void:
	var data := SceneSearchExerciseData.new()
	data.prompt = "Prueba"
	data.target_names = PackedStringArray(["a", "b"])
	data.target_areas = [Rect2(0.1, 0.1, 0.2, 0.2), Rect2(0.6, 0.6, 0.2, 0.2)]
	_check(not data.is_valid(), "exige una ilustración")
	data.scene_image = PlaceholderTexture2D.new()
	_check(data.is_valid(), "datos completos son válidos")
	data.target_areas = [Rect2(0.1, 0.1, 0.2, 0.2), Rect2(0.9, 0.6, 0.2, 0.2)]
	_check(not data.is_valid(), "rechaza una zona que sale de la imagen")
	data.target_areas = [Rect2(0.1, 0.1, 0.2, 0.2)]
	_check(not data.is_valid(), "rechaza nombres y zonas que no coinciden")
	data.target_names = PackedStringArray()
	data.target_areas = []
	_check(not data.is_valid(), "exige al menos un objetivo")

	var progress := SceneSearchProgress.new(3)
	progress.mark_found(1)
	progress.mark_found(1)
	_check(progress.found_count() == 1 and progress.first_unfound() == 0 and not progress.is_complete(), "el progreso cuenta cada objetivo una vez")
	progress.mark_found(0)
	progress.mark_found(2)
	_check(progress.is_complete() and progress.first_unfound() == SceneSearchProgress.NONE, "el progreso se completa con todos")

	var shown := ImageFitting.fit(Vector2(800, 600), Rect2(0, 0, 400, 600))
	_check(shown.is_equal_approx(Rect2(0, 150, 400, 300)), "ajusta una imagen ancha en un área vertical")
	var grown := ImageFitting.grow_to_min(Rect2(10, 10, 20, 200), Vector2(96, 96))
	_check(grown.is_equal_approx(Rect2(-28, 10, 96, 200)), "agranda una zona pequeña sin moverle el centro")


# --- Ayudantes ---------------------------------------------------------------

func _view() -> SceneSearchExerciseView:
	return _lab.find_child("SceneSearchExercise", true, false) as SceneSearchExerciseView


func _sample(index: int) -> SceneSearchExerciseData:
	return _lab.samples[index] as SceneSearchExerciseData


func _stage() -> Control:
	return _view().find_child("Stage", true, false) as Control


func _image_point(fraction: Vector2) -> Vector2:
	return _stage().global_position + ImageFitting.fraction_to_point(fraction, _view().get_shown_image_rect())


func _progress() -> String:
	return _label_text("ProgressLabel")


## Zonas de objetivo en el orden de los datos (sin la marca de error).
func _targets() -> Array[SceneTarget]:
	var targets: Array[SceneTarget] = []
	for child in _view().find_child("Targets", true, false).get_children():
		if child is SceneTarget and child.target_index != SceneSearchProgress.NONE and not child.is_queued_for_deletion():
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


func _label_in(marker: SceneTarget) -> String:
	return (marker.find_child("StatusText", true, false) as Label).text
