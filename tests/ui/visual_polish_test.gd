extends FlowTestBase
## Verifica que la extensión lateral es puramente decorativa: misma imagen,
## proporción y coordenadas de toque, incluso fuera de la columna.
var _game: GameFlow

func _setup() -> void:
	_game = load("res://scenes/game/game.tscn").instantiate() as GameFlow
	_game.progress_path_format = "user://visual_polish_test_%s.json"
	_game.settings_path = "user://visual_polish_test_settings.json"
	var expedition := _game.expedition.duplicate() as ExpeditionData
	expedition.dialogues = null
	_game.expedition = expedition
	add_child(_game)
	await _frames()

func _run() -> void:
	for viewport: Vector2i in [Vector2i(390, 844), Vector2i(768, 1024), WIDE_SIZE, Vector2i(1920, 1080)]:
		get_window().size = viewport
		await _frames()
		_game.show_title()
		await _frames()
		var title := _game.get_screen()
		var logo := title.get_node("%Logo") as TitleLogo
		_check(logo.get_boy().has_modular_face() and logo.get_girl().has_modular_face(), "portada usa los rigs de los diálogos")
		_check((title.get_node("%PlayButton") as Button).focus_mode == Control.FOCUS_ALL, "inicio admite foco de teclado")
		_game.show_map()
		await _frames()
		var map := _game.get_screen() as WorldMap
		_check_board(map.get_board(), _game.expedition.map_background, viewport)
		var markers_ok := true
		for index in _game.expedition.get_level_count():
			var marker := map.get_marker(index)
			var anchor := map.get_board().fraction_to_global(Vector2(0.36 if index % 2 == 0 else 0.64, _game.expedition.map_heights[index]))
			var rect := marker.get_global_rect()
			var edge_x := rect.position.x if index % 2 == 0 else rect.end.x
			markers_ok = markers_ok and absf(edge_x - anchor.x) < 1.0 and absf(rect.get_center().y - anchor.y) < 1.0
		_check(markers_ok, "%s: mapa general mantiene todos sus anclajes" % viewport)
		for index in _game.expedition.get_level_count():
			_game.show_level(index)
			await _frames()
			var view := _game.get_screen() as LevelView
			var level := _game.expedition.get_level(index)
			_check_board(view.get_board(), level.background, viewport)
			var aligned := true
			for i in level.get_point_count():
				aligned = aligned and view.get_marker(i).get_global_rect().get_center().distance_to(
					view.get_board().fraction_to_global(level.point_positions[i])) < 1.0
			_check(aligned, "%s: zona %d conserva las posiciones táctiles" % [viewport, index + 1])
		_game.show_options()
		await _frames()
		var landscape := _game.find_child("MapLandscape", true, false) as ColorRect
		_check(not landscape.visible, "la extensión no invade opciones")
	_run_finished = true

func _check_board(board: ImageBoard, original: Texture2D, viewport: Vector2i) -> void:
	var shown := board.get_shown_rect()
	_check(board.texture == original and absf(shown.size.aspect() - original.get_size().aspect()) < 0.01,
		"%s: conserva textura y proporción originales" % viewport)
	_check(board.get_side_extension() != null and board.get_side_extension() != original,
		"%s: capa decorativa separada" % viewport)
	var landscape := _game.find_child("MapLandscape", true, false) as ColorRect
	_check(landscape.visible and landscape.mouse_filter == Control.MOUSE_FILTER_IGNORE
		and absf(landscape.size.x - _game.size.x) < 1.0, "paisaje a todo el ancho, sin capturar toques")
	_check((landscape.material as ShaderMaterial).get_shader_parameter("extended_map") == board.get_side_extension(),
		"el paisaje pinta la extensión de este mapa")
	_check(is_equal_approx(board.get_edge_blend(), clampf(shown.position.x, 0.0, ImageBoard.EDGE_BLEND)),
		"%s: el borde del mapa solo se funde si hay espacio a los lados" % viewport)
