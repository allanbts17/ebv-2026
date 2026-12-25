class_name LabFlowTest
extends FlowTestBase
## Base de los recorridos del laboratorio: abre la escena del laboratorio y cuenta los avances
## de cada ronda. Cada prueba implementa `_run()`.

const LAB_SCENE: PackedScene = preload("res://scenes/lab/trivia_lab.tscn")

var _lab: TriviaLab
var _completed_count: int = 0


## Archivo de avance propio de cada prueba: no toca el que usa una persona ni el de otra prueba
## abierta a la vez.
func _progress_path() -> String:
	return "user://%s_progreso.json" % (get_script() as Script).resource_path.get_file().get_basename()


func _settings_path() -> String:
	return "user://%s_ajustes.json" % (get_script() as Script).resource_path.get_file().get_basename()


## Sin reloj, para que una comprobación larga no agote la arena; `lab_game_test` lo prueba.
func _setup() -> void:
	ProgressStore.new(_progress_path()).clear()
	var settings := GameSettings.new(_settings_path())
	settings.timer_enabled = false
	settings.save()
	_add_lab()


func _add_lab() -> void:
	_lab = LAB_SCENE.instantiate() as TriviaLab
	_lab.progress_path = _progress_path()
	_lab.settings_path = _settings_path()
	add_child(_lab)


## Abre un ejemplo del catálogo y cuenta los avances de su ronda.
func _open_sample(sample_index: int) -> void:
	await _dismiss_result()
	await _wait(TriviaLab.TAP_GUARD_SECONDS)
	var button := _sample_list().get_child(sample_index) as Control
	(_lab.find_child("CatalogScroll", true, false) as ScrollContainer).ensure_control_visible(button)
	await _frames()
	await _click(button)
	if _round() != null:
		_round().completed.connect(func(_used_help: bool) -> void: _completed_count += 1)


## Tras un error o un cambio de la acción principal, la ronda ignora los toques un instante; el
## clic espera ese instante, como haría un niño que lee el panel. `_double_click` no espera.
func _click(target: Control) -> void:
	await _wait_shields()
	if _round() != null and _round().is_ancestor_of(target):
		await _wait_round_guard()
	await _click_at(target.get_global_rect().get_center())


## Tras abrir un reto o cerrar un aviso los toques se ignoran un instante.
func _wait_shields() -> void:
	for shield: TapShield in _lab.find_children("*", "TapShield", true, false):
		while shield.is_blocking():
			await get_tree().process_frame


func _choose(choice_index: int) -> void:
	await _wait(InfoDialog.CLOSE_GUARD_MSEC / 1000.0)
	await _click(_lab.get_dialog().get_choice_buttons()[choice_index])


## Cierra el resultado del reto anterior, si sigue en pantalla: la última acción vuelve al catálogo.
func _dismiss_result() -> void:
	if _lab.get_dialog().is_open():
		await _choose(_lab.get_dialog().get_choice_buttons().size() - 1)


## Sale del reto por la pausa, como en el juego.
func _leave() -> void:
	await _click(_back())
	await _choose(2)
	await _wait_shields()


func _wait_round_guard() -> void:
	await _wait_shields()
	while not _round().is_accepting_input():
		await get_tree().process_frame
	# La vista se reactiva al terminar la espera de la ronda, en el mismo instante.
	await _frames()


## Pulsa la acción principal del pie («Listo» o «Continuar»).
func _press_primary() -> void:
	await _click(_primary())


func _press_help() -> void:
	await _click(_help())


## Comprueba que el reto y su plantilla caben en la ventana: la cabecera no sale por arriba
## ni el pie por abajo.
func _check_round_fits(context: String) -> void:
	var viewport_height := get_viewport().get_visible_rect().size.y
	var header := _lab.find_child("Header", true, false) as Control
	var footer := _lab.find_child("Footer", true, false) as Control
	_check(header.get_global_rect().position.y >= -0.5, "%s: la cabecera no sale por arriba" % context)
	_check(footer.get_global_rect().end.y <= viewport_height + 0.5, "%s: el pie cabe en la ventana" % context)


# --- Búsqueda de nodos ---------------------------------------------------------

func _round() -> TriviaRound:
	return _lab.find_child("TriviaRound", true, false) as TriviaRound


func _sample_list() -> Node:
	return _lab.find_child("SampleList", true, false)


func _feedback() -> TriviaFeedback:
	return _lab.find_child("Feedback", true, false) as TriviaFeedback


func _primary() -> Button:
	return _button("PrimaryButton")


func _help() -> Button:
	return _button("HelpButton")


## «Pausa» de la cabecera de la ronda.
func _back() -> Button:
	return _round().find_child("LeftButton", true, false) as Button


## «Reiniciar» de la cabecera de la ronda.
func _restart_button() -> Button:
	return _round().find_child("RightButton", true, false) as Button


func _feedback_state() -> TriviaFeedback.State:
	return _feedback().state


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
