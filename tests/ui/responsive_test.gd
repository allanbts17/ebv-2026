extends FlowTestBase
## En cualquier proporción de ventana, lo que cubre la pantalla la cubre entera (diálogos, avisos,
## velo y bloqueo de toques) y su contenido sigue centrado sobre la columna de juego.
## Ejecutar: godot --path . res://tests/ui/responsive_test.tscn

const SIZES: Array[Vector2i] = [
	Vector2i(360, 560), Vector2i(390, 844), Vector2i(768, 1024), Vector2i(1024, 768),
	Vector2i(1280, 610), Vector2i(1280, 540),
]

var _game: GameFlow


func _setup() -> void:
	_game = load("res://scenes/game/game.tscn").instantiate() as GameFlow
	_game.progress_path_format = "user://responsive_test_%s.json"
	_game.settings_path = "user://responsive_test_settings.json"
	add_child(_game)
	await _frames()


func _run() -> void:
	for window_size in SIZES:
		await _resize_window(window_size)
		var tag := "%dx%d" % [window_size.x, window_size.y]
		await _check_title(tag)
		await _check_dialogue(tag)
		await _check_pause(tag)
	await _check_labs()
	_run_finished = true


func _check_title(tag: String) -> void:
	_game.show_title()
	await _frames()
	var title := _game.get_screen() as TitleScreen
	var is_wide := _window().size.x > title.size.x + 1.0
	var landscape := _game.find_child("MapLandscape", true, false) as ColorRect
	_check((title.get_node("%Scenery") as Control).visible != is_wide and landscape.visible == is_wide,
			"%s: la portada muestra un solo paisaje" % tag)
	_check((_game.get_node("%Column") as Panel).get_theme_stylebox(&"panel") is StyleBoxEmpty,
			"%s: la columna no tapa el paisaje de la portada" % tag)
	var dust := title.get_node("%Dust") as CPUParticles2D
	_check(absf(dust.emission_rect_extents.x * 2.0 - _window().size.x) < 1.0, "%s: el polvo llega a los lados" % tag)
	var return_button := title.get_node("%Biblia360Navigation") as Button
	var back_rect := return_button.get_global_rect()
	var dialogues_rect := (title.get_node("%DialoguesButton") as Button).get_global_rect()
	var sound_rect := (title.get_node("%SoundButton") as Button).get_global_rect()
	_check(return_button.visible and _column().encloses(back_rect) and _is_centered(return_button),
			"%s: Regresar a Biblia360 queda centrado y dentro de la portada" % tag)
	_check(not back_rect.intersects(dialogues_rect) and not back_rect.intersects(sound_rect),
			"%s: Regresar a Biblia360 no se superpone con los botones superiores" % tag)
	_check(return_button.pressed.is_connected(title._return_to_biblia360) and TitleScreen.BIBLIA360_URL == "https://biblia360.org/",
			"%s: Regresar a Biblia360 tiene la acción y el destino correctos" % tag)
	await _screenshot("adaptacion_portada_" + tag)


func _check_dialogue(tag: String) -> void:
	_game.show_map()
	var overlay := _game.get_dialogue()
	overlay.play(_game.expedition.dialogues.get_sequence(DialogueCatalog.INTRO))
	await _frames()
	_check(_covers(overlay.get_node("%Dim") as Control), "%s: el diálogo oscurece toda la ventana" % tag)
	_check(_covers(_game.get_tap_shield()) and _covers(_game.get_node("%TransitionVeil") as Control),
			"%s: el velo y el bloqueo de toques cubren la ventana" % tag)
	_check(_is_centered(overlay.get_box()), "%s: la ventana del diálogo queda centrada" % tag)
	_check(_column().encloses(overlay.get_skip_button().get_global_rect()), "%s: «Saltar» queda en la columna" % tag)
	await _screenshot("adaptacion_dialogo_" + tag)
	while not overlay.is_accepting_input() or _game.get_tap_shield().is_blocking():
		await get_tree().process_frame
	var was_typing := overlay.is_typing()
	await _click_at(Vector2(6.0, _window().size.y / 2.0))
	_check(was_typing and not overlay.is_typing(), "%s: un toque en el borde también completa el texto" % tag)
	overlay.stop()


func _check_pause(tag: String) -> void:
	_game.show_level(0)
	_game.get_dialogue().stop()
	_game.open_point(0)
	await _frames()
	(_game.get_screen() as PointSession).pause_requested.emit()
	await _frames()
	var dialog := _game.get_dialog()
	_check(dialog.is_open() and _covers(dialog.get_node("Dim") as Control), "%s: la pausa oscurece toda la ventana" % tag)
	_check(_is_centered(dialog.get_node("Center/Card") as Control), "%s: la tarjeta de pausa queda centrada" % tag)


func _check_labs() -> void:
	_game.queue_free()
	await _frames()
	await _resize_window(WIDE_SIZE)
	for path: String in ["res://scenes/lab/dialogue_lab.tscn", "res://scenes/lab/trivia_lab.tscn"]:
		var lab := (load(path) as PackedScene).instantiate() as Control
		add_child(lab)
		await _frames()
		var overlay := lab.get_node_or_null("%DialogueOverlay") as Control
		if overlay == null:
			overlay = lab.get_node("%InfoDialog") as Control
		_check(_covers(overlay), "%s: sus avisos cubren la ventana" % path.get_file())
		lab.queue_free()
		await _frames()


func _window() -> Rect2:
	return get_viewport().get_visible_rect()


func _column() -> Rect2:
	return (_game.get_node("%Column") as Control).get_global_rect()


func _covers(control: Control) -> bool:
	return control.get_global_rect().grow(1.0).encloses(_window())


func _is_centered(control: Control) -> bool:
	return absf(control.get_global_rect().get_center().x - _window().get_center().x) < 2.0
