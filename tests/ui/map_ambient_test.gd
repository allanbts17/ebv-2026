extends FlowTestBase
## Ambiente de los mapas: nubes y aves (`MapAmbientLayer`), viento y arena sin nubes en El
## Santuario, agua animada en el Valle y el Oasis (`MapWaterLayer`) y Sofía y Mateo
## (`MapGuideLayer`) encima del cielo. Solo en tableros con marco de mapa, sin capturar toques,
## debajo de medallones y etiquetas, en movimiento y quietos con «Menos movimiento».
## Ejecutar: godot --audio-driver Dummy --path . res://tests/ui/map_ambient_test.tscn

const MAP: Texture2D = preload("res://assets/mapa/mapa-general.webp")
const SANCTUARY: Texture2D = preload("res://assets/mapa/mapa-santuario.webp")
const WATER_MAPS: Array[Texture2D] = [
	preload("res://assets/mapa/mapa-valle-aguas.webp"),
	preload("res://assets/mapa/mapa-oasis-escondido.webp"),
]
const DRY_MAPS: Array[Texture2D] = [
	preload("res://assets/mapa/mapa-general.webp"),
	preload("res://assets/mapa/mapa-campamento-base.webp"),
	preload("res://assets/mapa/mapa-cumbre-piedra.webp"),
	preload("res://assets/mapa/mapa-santuario.webp"),
]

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
	await _check_desert()
	await _check_water()
	await _check_guides()
	await _check_game_maps()
	JuiceFx.reduce_motion = false
	_run_finished = true


func _make_board(is_map: bool, map: Texture2D = MAP, guides := false) -> ImageBoard:
	var board := ImageBoard.new()
	board.map_frame = is_map
	board.show_guides = guides
	board.clip_contents = true
	board.texture = map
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
	_check(board.get_water_layer().get_index() == 0 and layer.get_index() == 1,
		"si se reordenan los hijos, la capa vuelve al fondo, justo encima del agua")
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


func _check_desert() -> void:
	var board := _make_board(true, SANCTUARY)
	await _frames()
	var layer := board.get_ambient_layer()
	layer.set_process(false)
	_check(layer.weather == MapAmbientLayer.Weather.DESERT_WIND, "El Santuario tiene viento del desierto")
	var gusted := false
	var before := PackedVector2Array()
	for step in 40:
		layer.advance(0.1)
		gusted = gusted or layer.get_gust_count() > 0
		if step == 0:
			before = layer.get_mote_positions()
	_check(layer.get_cloud_count() == 0, "en El Santuario no hay nubes")
	_check(gusted, "en El Santuario soplan ráfagas de viento")
	var after := layer.get_mote_positions()
	var blown := layer.get_mote_count() >= MapAmbientLayer.SAND_COUNT and after.size() == before.size()
	var downwind := 0
	for index in mini(before.size(), after.size()):
		if after[index].distance_to(before[index]) > 1.0:
			downwind += 1
	_check(blown and downwind > before.size() / 2, "la arena se mueve con el viento (%d motas)" % layer.get_mote_count())
	var most := 0
	for step in 200:
		layer.advance(0.25)
		most = maxi(most, layer.get_gust_count())
	_check(most <= MapAmbientLayer.GUST_MAX and layer.get_cloud_count() == 0,
		"las ráfagas no se acumulan y siguen sin nubes (máximo %d)" % most)
	layer.set_process(true)
	layer.launch_flock(2)
	JuiceFx.reduce_motion = true
	await _frames()
	_check(layer.is_still() and layer.get_gust_count() == 0 and layer.get_mote_count() == 0
		and layer.get_bird_count() == 0, "con «Menos movimiento» no hay viento, arena ni aves")
	await _wait(0.4)
	layer.launch_gust()
	_check(layer.get_gust_count() == 0 and layer.get_mote_count() == 0, "con «Menos movimiento» no vuelve el viento")
	JuiceFx.reduce_motion = false
	await _wait(0.4)
	_check(not layer.is_still() and layer.get_mote_count() > 0 and layer.get_cloud_count() == 0,
		"al quitarlo, vuelve la arena, todavía sin nubes")
	board.texture = MAP
	await _frames()
	_check(layer.weather == MapAmbientLayer.Weather.CLOUDS and layer.get_mote_count() == 0,
		"al cambiar a un mapa con cielo, vuelven las nubes y se va la arena")
	board.free()


func _check_water() -> void:
	for map in WATER_MAPS:
		var board := _make_board(true, map)
		await _frames()
		var water := board.get_water_layer()
		var map_name := map.resource_path.get_file()
		_check(water != null and water.visible and water.get_mask() != null
			and water.get_mask() == load(MapWaterLayer.WATER_MASKS[map_name]), "%s: agua animada con su máscara" % map_name)
		_check(water.get_mask().get_size() == map.get_size(), "%s: la máscara mide lo mismo que el mapa" % map_name)
		_check(water.get_rect().is_equal_approx(board.get_shown_rect()), "%s: el agua cubre justo el mapa visible" % map_name)
		_check(water.mouse_filter == Control.MOUSE_FILTER_IGNORE, "%s: el agua no recibe toques" % map_name)
		_check(water.get_index() < board.get_ambient_layer().get_index(), "%s: el agua queda debajo del cielo" % map_name)
		var start := water.get_phase()
		await _wait(0.3)
		_check(water.get_phase() > start, "%s: el agua se mueve" % map_name)
		JuiceFx.reduce_motion = true
		await _frames()
		var frozen := water.get_phase()
		await _wait(0.3)
		_check(water.is_still() and is_equal_approx(water.get_phase(), frozen), "%s: con «Menos movimiento» el agua se queda quieta" % map_name)
		JuiceFx.reduce_motion = false
		board.free()
	for map in DRY_MAPS:
		var board := _make_board(true, map)
		await _frames()
		_check(not board.get_water_layer().visible and board.get_water_layer().get_mask() == null,
			"%s: sin agua animada" % map.resource_path.get_file())
		board.free()


func _check_guides() -> void:
	var plain := _make_board(true)
	_check(plain.get_guide_layer() == null, "sin `show_guides` no hay capa de guías")
	plain.free()
	var board := _make_board(true, WATER_MAPS[0], true)
	var button := Button.new()
	button.custom_minimum_size = Vector2(160, 120)
	board.place(button, Vector2(0.5, 0.5))
	await _frames()
	var guides := board.get_guide_layer()
	var layer := board.get_ambient_layer()
	_check(guides != null and guides.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Sofía y Mateo no reciben toques")
	_check(layer.get_index() < guides.get_index() and board.get_water_layer().get_index() < guides.get_index(),
		"Sofía y Mateo quedan encima del agua, las nubes y el viento")
	_check(guides.get_index() < button.get_index(), "Sofía y Mateo quedan debajo de los botones")
	board.move_child(button, 0)
	await _frames()
	_check(board.get_water_layer().get_index() == 0 and layer.get_index() == 1 and guides.get_index() == 2,
		"si se reordenan los hijos, las capas decorativas vuelven al fondo en orden")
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
	for viewport: Vector2i in [PORTRAIT_SIZE, Vector2i(768, 1024), WIDE_SIZE]:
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
		for level_index in _game.expedition.get_level_count():
			await _check_level(level_index, viewport)
	_game.show_options()
	await _frames()
	_check(_game.find_child("MapAmbient", true, false) == null, "fuera de los mapas no hay cielo a los lados")


## Cada zona: capas decorativas debajo de los desafíos, Sofía y Mateo encima del cielo, agua solo
## en el Valle y el Oasis, y viento sin nubes en El Santuario.
func _check_level(level_index: int, viewport: Vector2i) -> void:
	_game.show_level(level_index)
	await _frames(4)
	var view := _game.get_screen() as LevelView
	var board := view.get_board()
	var context := "%s zona %d" % [viewport, level_index + 1]
	var level_layer := board.get_ambient_layer()
	var guides := board.get_guide_layer()
	var under := level_layer != null and guides != null and level_layer.get_index() < guides.get_index()
	for marker in view.get_markers():
		under = under and guides.get_index() < marker.get_index()
	_check(under, "%s: cielo debajo de Sofía y Mateo, y ellos debajo de los desafíos" % context)
	_check_sides(level_layer, viewport)
	var map_name := board.texture.resource_path.get_file()
	var watery := MapWaterLayer.WATER_MASKS.has(map_name)
	_check(board.get_water_layer().visible == watery, "%s: agua animada solo donde hay río (%s)" % [context, watery])
	var desert := map_name in MapAmbientLayer.DESERT_MAPS
	_check(level_layer.weather == (MapAmbientLayer.Weather.DESERT_WIND if desert else MapAmbientLayer.Weather.CLOUDS)
		and (level_layer.get_cloud_count() == 0) == desert, "%s: %s" % [context, "viento sin nubes" if desert else "con nubes"])
	level_layer.launch_flock(2)
	if desert:
		for count in 3:
			level_layer.launch_gust()
	await _wait(1.0)
	await _screenshot("ambiente_zona%d_%dx%d" % [level_index + 1, viewport.x, viewport.y])


## Para la captura: una nube grande y opaca sobre el borde izquierdo de la columna, donde se
## unen el tablero y el lado; no debe verse una línea en la unión.
func _put_cloud_on_edge(layer: MapAmbientLayer) -> void:
	var sky := layer.get_sky_rect()
	var cloud: MapAmbientLayer.Cloud = layer._clouds[0]
	cloud.scale = 1.0
	cloud.alpha = 0.65
	cloud.speed = 0.0
	cloud.fraction = Vector2(((layer.get_parent() as Control).global_position.x - layer.global_position.x - sky.position.x) / sky.size.x, 0.3)
	var right: MapAmbientLayer.Cloud = layer._clouds[1]
	right.scale = 1.0
	right.alpha = 0.65
	right.speed = 0.0
	right.fraction = Vector2(cloud.fraction.x + (layer.get_parent() as Control).size.x / sky.size.x, 0.5)


## Un solo cielo cubre el mapa y su paisaje lateral, sin capturar toques. Si la ventana es más
## ancha que el paisaje, el cielo termina con él y se desvanece igual.
func _check_sides(layer: MapAmbientLayer, viewport: Vector2i) -> void:
	var board := layer.get_parent() as ImageBoard
	var window := board.get_viewport_rect().size
	var area := layer.get_global_rect()
	var shown := board.get_shown_rect()
	shown.position += board.global_position
	var reach := ImageBoard.get_side_reach(board.get_side_extension(), shown)
	_check(absf(area.position.x - maxf(0.0, shown.position.x - reach)) < 1.0
		and absf(area.end.x - minf(window.x, shown.end.x + reach)) < 1.0
		and absf(area.size.y - board.size.y) < 1.0 and layer.mouse_filter == Control.MOUSE_FILTER_IGNORE,
		"%s: el cielo cubre el paisaje visible y no pasa de él" % viewport)
	_check(layer.get_sky_rect().position.x >= -0.1 and layer.get_sky_rect().end.x <= layer.size.x + 0.1,
		"%s: nubes, aves y viento se quedan sobre el paisaje" % viewport)
	_check(layer.clip_contents and not board.clip_contents and layer.covers_landscape,
		"%s: el cielo se recorta una sola vez, sin unión en el borde del tablero" % viewport)
	var landscape := (_game.find_child("MapLandscape", true, false) as ColorRect).material as ShaderMaterial
	var feather: float = landscape.get_shader_parameter("feather")
	_check((feather > 0.0) == (shown.position.x > reach + 0.01) and absf(layer.get_side_feather() - feather) < 0.5,
		"%s: los lados y el cielo se desvanecen juntos, solo si sobra pantalla" % viewport)
	var watery := board.get_water_layer().visible
	_check(landscape.get_shader_parameter("has_water") == watery
		and (not watery or is_equal_approx(landscape.get_shader_parameter("phase"), board.get_water_layer().get_phase())),
		"%s: el agua del paisaje lateral sigue el ritmo de la del mapa" % viewport)
