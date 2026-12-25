extends FlowTestBase
## Nubes y aves de los mapas (`MapAmbientLayer`): solo en tableros con marco de mapa, sin
## capturar toques, debajo de medallones y etiquetas, en movimiento y quietas con «Menos movimiento».
## Ejecutar: godot --audio-driver Dummy --path . res://tests/ui/map_ambient_test.tscn

const MAP: Texture2D = preload("res://assets/mapa/mapa-general.webp")

var _host: Control
var _game: GameFlow


func _setup() -> void:
	JuiceFx.reduce_motion = false
	_host = Control.new()
	_host.size = Vector2(720, 1280)
	add_child(_host)
	await _frames()


func _run() -> void:
	await _check_board_layer()
	await _check_simulation()
	await _check_reduced_motion()
	await _check_game_maps()
	JuiceFx.reduce_motion = false
	_run_finished = true


func _make_board(is_map: bool) -> ImageBoard:
	var board := ImageBoard.new()
	board.map_frame = is_map
	board.clip_contents = true
	board.texture = MAP
	_host.add_child(board)
	board.size = Vector2(540, 960)
	return board


func _check_board_layer() -> void:
	var plain := _make_board(false)
	_check(plain.get_ambient_layer() == null, "un tablero que no es mapa no lleva nubes ni aves")
	plain.free()
	var board := _make_board(true)
	var button := Button.new()
	button.custom_minimum_size = Vector2(160, 120)
	board.place(button, Vector2(0.5, 0.5))
	await _frames()
	var layer := board.get_ambient_layer()
	_check(layer != null and layer.get_parent() == board, "un mapa crea su capa de nubes y aves")
	_check(layer.mouse_filter == Control.MOUSE_FILTER_IGNORE, "la capa no recibe toques")
	_check(layer.get_index() < button.get_index(), "la capa queda debajo de los botones")
	_check(layer.size.is_equal_approx(board.size) and layer.position == Vector2.ZERO, "la capa cubre el tablero")
	board.move_child(button, 0)
	await _frames()
	_check(layer.get_index() == 0, "si se reordenan los hijos, la capa vuelve al fondo")
	var presses := [0]
	button.pressed.connect(func() -> void: presses[0] += 1)
	layer.launch_flock(3)
	await _click(button)
	_check(presses[0] == 1, "un toque atraviesa nubes y aves")
	board.free()


func _check_simulation() -> void:
	var board := _make_board(true)
	await _frames()
	var layer := board.get_ambient_layer()
	layer.set_process(false)
	layer.advance(0.0)
	_check(layer.get_cloud_count() >= 4 and layer.get_cloud_count() <= 6, "hay entre 4 y 6 nubes sobre el mapa (%d)" % layer.get_cloud_count())
	var before := layer.get_cloud_centers()
	layer.advance(2.0)
	var after := layer.get_cloud_centers()
	var drifted := true
	for index in before.size():
		drifted = drifted and absf(after[index].x - before[index].x) > 1.0 and is_equal_approx(after[index].y, before[index].y)
	_check(drifted, "las nubes derivan de lado a lado")
	var flown := false
	var limit := MapAmbientLayer.FIRST_FLOCK_DELAY.y + 0.2
	var elapsed := 2.0
	while elapsed < limit and not flown:
		layer.advance(0.1)
		elapsed += 0.1
		flown = layer.get_bird_count() > 0
	_check(flown, "la primera bandada sale en los primeros segundos")
	var next := layer.get_seconds_to_next_flock()
	_check(next >= MapAmbientLayer.FLOCK_DELAY.x - 0.2 and next <= MapAmbientLayer.FLOCK_DELAY.y,
		"la siguiente bandada espera entre 7 y 16 s (%.1f)" % next)
	var count := layer.get_bird_count()
	_check(count >= 1 and count <= 3, "una bandada tiene de una a tres aves (%d)" % count)
	var most := 0
	var emptied := false
	for step in 240:
		layer.advance(0.5)
		most = maxi(most, layer.get_bird_count())
		emptied = emptied or layer.get_bird_count() == 0
	_check(emptied and most <= 6, "las aves cruzan y se van, sin acumularse (máximo %d)" % most)
	var sky := layer.get_sky_rect()
	var inside := true
	for center in layer.get_cloud_centers():
		inside = inside and center.y >= sky.position.y and center.y <= sky.end.y
	_check(inside, "las nubes siguen a la altura del mapa")
	board.free()


func _check_reduced_motion() -> void:
	var board := _make_board(true)
	await _frames()
	var layer := board.get_ambient_layer()
	layer.launch_flock(2)
	JuiceFx.reduce_motion = true
	await _frames()
	var before := layer.get_cloud_centers()
	await _wait(0.4)
	_check(layer.is_still() and layer.get_bird_count() == 0, "con «Menos movimiento» no hay aves")
	_check(layer.get_cloud_centers() == before, "con «Menos movimiento» las nubes se quedan quietas")
	layer.launch_flock(3)
	_check(layer.get_bird_count() == 0, "con «Menos movimiento» no se lanzan bandadas")
	JuiceFx.reduce_motion = false
	await _wait(0.4)
	_check(not layer.is_still() and layer.get_cloud_centers() != before, "al quitarlo, el cielo vuelve a moverse")
	board.free()


func _check_game_maps() -> void:
	_host.free()
	_game = load("res://scenes/game/game.tscn").instantiate() as GameFlow
	_game.progress_path_format = "user://map_ambient_test_%s.json"
	_game.settings_path = "user://map_ambient_test_settings.json"
	var expedition := _game.expedition.duplicate() as ExpeditionData
	expedition.dialogues = null
	_game.expedition = expedition
	add_child(_game)
	await _frames()
	for viewport: Vector2i in [PORTRAIT_SIZE, WIDE_SIZE]:
		await _resize_window(viewport)
		_game.show_map()
		await _frames(4)
		var map := _game.get_screen() as WorldMap
		var layer := map.get_board().get_ambient_layer()
		var camp := map.get_node("%Camp") as Control
		var below := layer != null and layer.get_index() < camp.get_index()
		for marker in map.get_markers():
			below = below and layer.get_index() < marker.get_index()
		_check(below, "%s: en el mapa general, debajo del campamento y de las zonas" % viewport)
		_check_sides(layer, viewport)
		_put_cloud_on_edge(layer)
		layer.launch_flock(3)
		await _wait(1.0)
		await _screenshot("ambiente_mapa_%dx%d" % [viewport.x, viewport.y])
		_game.show_level(0)
		await _frames(4)
		var view := _game.get_screen() as LevelView
		var level_layer := view.get_board().get_ambient_layer()
		var under := level_layer != null
		for marker in view.get_markers():
			under = under and level_layer.get_index() < marker.get_index()
		_check(under, "%s: en la zona, debajo de los desafíos" % viewport)
		_check_sides(level_layer, viewport)
		level_layer.launch_flock(2)
		await _wait(1.0)
		await _screenshot("ambiente_zona_%dx%d" % [viewport.x, viewport.y])
	_game.show_options()
	await _frames()
	var hidden := true
	for side_name: String in ["SkyLeft", "SkyRight"]:
		hidden = hidden and not (_game.find_child(side_name, true, false) as Control).visible
	_check(hidden, "fuera de los mapas no hay cielo a los lados")


## Para la captura: una nube grande y opaca sobre el borde izquierdo de la columna, donde se
## unen el tablero y el lado; no debe verse una línea en la unión.
func _put_cloud_on_edge(layer: MapAmbientLayer) -> void:
	var sky := layer.get_sky_rect()
	var cloud: MapAmbientLayer.Cloud = layer._clouds[0]
	cloud.scale = 1.0
	cloud.alpha = 0.65
	cloud.speed = 0.0
	cloud.fraction = Vector2(-sky.position.x / sky.size.x, 0.3)
	var right: MapAmbientLayer.Cloud = layer._clouds[1]
	right.scale = 1.0
	right.alpha = 0.65
	right.speed = 0.0
	right.fraction = Vector2((layer.size.x - sky.position.x) / sky.size.x, 0.5)


## En pantalla ancha, el cielo sigue sobre el paisaje lateral sin capturar toques.
func _check_sides(layer: MapAmbientLayer, viewport: Vector2i) -> void:
	var sides: Array[MapAmbientMirror] = []
	for side_name: String in ["SkyLeft", "SkyRight"]:
		sides.append(_game.find_child(side_name, true, false) as MapAmbientMirror)
	var wide := float(viewport.x) / viewport.y > 1.0
	var ignore := sides.all(func(side: MapAmbientMirror) -> bool: return side.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	if wide:
		var shown := layer.get_global_rect()
		var ok := sides.all(func(side: MapAmbientMirror) -> bool: return side.visible and side.source == layer)
		_check(ok and ignore and layer.reaches_window and layer.get_sky_rect().size.x > shown.size.x + 1.0,
			"%s: nubes y aves siguen sobre el paisaje lateral" % viewport)
	else:
		_check(sides.all(func(side: MapAmbientMirror) -> bool: return not side.visible),
			"%s: sin paisaje lateral no hay cielo fuera del mapa" % viewport)
