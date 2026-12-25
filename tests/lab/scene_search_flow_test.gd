extends LabFlowTest
## Recorre «Encuentra en la escena» en el laboratorio con clics de ratón enviados al viewport.
## Ejecutar: godot --path . res://tests/lab/scene_search_flow_test.tscn
## Guarda capturas (prefijo «encuentra_») en user://test_screenshots y termina con código 0 si todo pasa.

const LANTERN_SAMPLE := 9
const SHELL_SAMPLE := 10
const ARCA_SAMPLE := 19
## Puntos de la imagen (en fracciones) donde no hay ningún objetivo.
const EMPTY_SKY := Vector2(0.45, 0.1)
const EMPTY_SAND := Vector2(0.55, 0.9)

const S := SceneTarget.State


func _run() -> void:
	_check_data_and_helpers()
	await _frames()
	await _open_sample(LANTERN_SAMPLE)
	_check(_view() != null and _round().get_title() == "Encuentra en la escena", "abre «Encuentra en la escena» desde el catálogo")
	_check(_progress() == "0 de 2 encontrados", "muestra el contador en 0")
	_check(_targets().size() == 2 and _all_targets_in(S.HIDDEN), "los objetivos empiezan sin marca")
	_check_image_fit()
	_check_targets_over_image()
	await _screenshot("encuentra_01_inicio")

	await _walk_find_and_repeat()
	await _walk_outside_image()
	await _walk_miss()
	await _walk_retry_and_help()
	await _walk_miss_then_target()
	await _walk_restart_and_double_taps()
	await _walk_small_targets_layout()
	await _walk_arca_sample()
	get_window().size = WIDE_SIZE
	await _open_sample(LANTERN_SAMPLE)
	await _frames(6)
	_check_targets_over_image()
	_check_round_fits("«Encuentra» ancho")
	await _screenshot("encuentra_07_ventana_ancha")
	get_window().size = PORTRAIT_SIZE
	_run_finished = true


func _check_image_fit() -> void:
	var shown := _view().get_shown_image_rect()
	var stage := _stage().size
	var image_size := _sample(LANTERN_SAMPLE).scene_image.get_size()
	_check(is_equal_approx(shown.size.x / shown.size.y, image_size.x / image_size.y), "la ilustración conserva su proporción")
	var fills_width := is_equal_approx(shown.size.x, stage.x) and shown.size.y <= stage.y + 0.5
	var fills_height := is_equal_approx(shown.size.y, stage.y) and shown.size.x <= stage.x + 0.5
	_check(fills_width or fills_height, "la ilustración se ajusta al escenario sin recortarse")
	_check(shown.get_center().distance_to(stage / 2.0) < 1.0, "la ilustración queda centrada en el escenario")


## Solo un óvalo ajustado al objetivo: ni texto ni símbolos encima de la ilustración.
func _check_clean_mark(marker: SceneTarget, what: String) -> void:
	_check(marker.get_child_count() == 0, "%s se marca sin texto ni símbolos" % what)
	var oval := marker.get_oval_rect()
	_check(oval.size.is_equal_approx(marker._own_area.size * SceneTarget.OVAL_SCALE)
			and (marker.position + oval.get_center()).distance_to(marker._own_area.get_center()) < 1.0, "%s lleva un óvalo ajustado" % what)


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
	_check_clean_mark(_target(0), "el objetivo encontrado")
	_check(_progress() == "1 de 2 encontrados", "el contador avanza")
	_check(not _round().is_solved() and _feedback_state() == TriviaFeedback.State.NEUTRAL, "un objetivo encontrado no termina el reto")
	await _click(_target(0))
	_check(_progress() == "1 de 2 encontrados" and _help().disabled, "volver a tocar uno encontrado conserva el progreso")
	await _screenshot("encuentra_02_uno_encontrado")


func _walk_outside_image() -> void:
	await _click_at(_outside_image_point())
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL and not _miss_mark().visible, "tocar fuera de la ilustración no cuenta")


func _walk_miss() -> void:
	await _click_at(_image_point(EMPTY_SKY))
	_check(_feedback_state() == TriviaFeedback.State.WRONG and _feedback().get_message().contains(_sample(LANTERN_SAMPLE).hint),
			"tocar otra parte de la imagen muestra la pista")
	_check(_miss_mark().visible, "marca dónde se tocó")
	_check_clean_mark(_miss_mark(), "el error")
	_check(_miss_mark().get_global_rect().has_point(_image_point(EMPTY_SKY)), "la marca queda donde se tocó")
	_check(_target(0).state == S.FOUND and _progress() == "1 de 2 encontrados", "el error no borra lo encontrado")
	_check(_help().disabled, "no ofrece ayuda tras un solo error")
	await _screenshot("encuentra_03_error")


func _walk_retry_and_help() -> void:
	await _wait_round_guard()
	await _click_at(_image_point(EMPTY_SAND))
	_check(_miss_mark().get_global_rect().has_point(_image_point(EMPTY_SAND)), "el segundo error mueve la marca")
	_check(not _help().disabled, "ofrece ayuda tras dos errores")
	await _press_help()
	_check(_target(1).state == S.HINTED, "la ayuda señala el siguiente objetivo")
	_check(not _miss_mark().visible, "la ayuda quita la marca de error")
	await _screenshot("encuentra_04_ayuda")
	await _click(_target(1))
	_check(_target(1).state == S.FOUND and _progress() == "2 de 2 encontrados", "encuentra el objetivo señalado")
	_check(_feedback().get_message() == _sample(LANTERN_SAMPLE).explanation, "muestra la explicación al encontrar todos")
	_check(not _primary().disabled and _primary().text == "Continuar", "habilita «Continuar» tras el acierto")
	await _screenshot("encuentra_05_acierto")
	await _wait_round_guard()
	await _click_at(_image_point(EMPTY_SKY))
	_check(not _miss_mark().visible and _feedback().get_message() == _sample(LANTERN_SAMPLE).explanation, "tras acertar, la imagen ignora los toques")


## Tras un error, el siguiente toque en un objetivo quita la marca roja.
func _walk_miss_then_target() -> void:
	await _click(_restart_button())
	await _click_at(_image_point(EMPTY_SKY))
	_check(_miss_mark().visible, "marca el error antes de seguir")
	await _click(_target(0))
	_check(not _miss_mark().visible and _target(0).state == S.FOUND, "el siguiente toque quita la marca y cuenta el hallazgo")
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL, "el panel vuelve a la instrucción")


func _walk_restart_and_double_taps() -> void:
	await _click(_restart_button())
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL and _progress() == "0 de 2 encontrados", "el reinicio pone el contador en 0")
	var all_active := true
	for target in _targets():
		all_active = all_active and not target.disabled
	_check(_targets().size() == 2 and _all_targets_in(S.HIDDEN) and all_active, "el reinicio deja las zonas limpias y activas")
	_double_click(_target(0))
	await _frames()
	_check(_progress() == "1 de 2 encontrados" and not _round().is_solved(), "doble toque en un objetivo cuenta una vez")
	_double_click(_target(1))
	await _frames()
	_check(_round().is_solved() and not _primary().disabled, "acierto directo tras reiniciar")
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible() and _label_text("StatusLabel").contains("con ayuda"), "vuelve al catálogo; reiniciar no borra la ayuda usada")


## Objetivos muy pequeños en una imagen vertical: zonas cómodas y diseño con el panel de error.
func _walk_small_targets_layout() -> void:
	await _open_sample(SHELL_SAMPLE)
	_check(_targets().size() == 3 and _progress() == "0 de 3 encontrados", "abre el ejemplo de tres objetivos")
	var comfortable := true
	for target in _targets():
		comfortable = comfortable and target.size.x >= SceneSearchExerciseView.MIN_TOUCH_SIZE.x - 0.01 \
				and target.size.y >= SceneSearchExerciseView.MIN_TOUCH_SIZE.y - 0.01
	_check(comfortable, "los objetivos pequeños tienen una zona táctil cómoda")
	await _click(_target(2))
	await _click_at(_image_point(Vector2(0.85, 0.08)))
	await _frames(4)
	_check(_feedback_state() == TriviaFeedback.State.WRONG and _miss_mark().visible, "error con el ejemplo vertical")
	_check_targets_over_image()
	_check_round_fits("ilustración vertical con el panel de error")
	_check(_view().get_shown_image_rect().size.y >= SceneSearchExerciseView.MIN_TOUCH_SIZE.y * 3.0, "la ilustración sigue visible con el panel abierto")
	var mark_center := _miss_mark().get_global_rect().get_center()
	_check(mark_center.distance_to(_image_point(Vector2(0.85, 0.08))) < 1.0, "la marca de error sigue el cambio de tamaño de la imagen")
	await _screenshot("encuentra_06_vertical_error")
	await _leave()


## Ilustración aprobada del Arca con los dos querubines como objetivos (datos de prueba).
func _walk_arca_sample() -> void:
	await _open_sample(ARCA_SAMPLE)
	var sample := _sample(ARCA_SAMPLE)
	_check(sample.scene_image.resource_path == "res://assets/arca/arca-ilustracion.webp", "usa la ilustración aprobada del Arca")
	_check(_targets().size() == 2 and _progress() == "0 de 2 encontrados", "el Arca tiene dos querubines por encontrar")
	_check_targets_over_image()
	await _click_at(_image_point(Vector2(0.5, 0.8)))
	_check(_feedback_state() == TriviaFeedback.State.WRONG, "tocar la caja del Arca no es un querubín")
	await _click(_target(0))
	await _click(_target(1))
	_check(_round().is_solved(), "encuentra los dos querubines")
	await _screenshot("encuentra_08_arca")
	await _leave()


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


## Un punto del escenario fuera de la imagen: una franja libre a un lado, o el margen de la tarjeta.
func _outside_image_point() -> Vector2:
	var shown := _view().get_shown_image_rect()
	if shown.position.x > 8.0:
		return _stage().global_position + Vector2(shown.position.x / 2.0, shown.get_center().y)
	if shown.position.y > 8.0:
		return _stage().global_position + Vector2(shown.get_center().x, shown.position.y / 2.0)
	return _stage().global_position + Vector2(shown.get_center().x, -12.0)


func _image_point(fraction: Vector2) -> Vector2:
	return _stage().global_position + ImageFitting.fraction_to_point(fraction, _view().get_shown_image_rect())


func _progress() -> String:
	return (_view().find_child("ProgressLabel", true, false) as Label).text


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
