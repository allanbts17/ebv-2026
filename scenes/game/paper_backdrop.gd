extends ColorRect
## Continúa horizontalmente la cabecera y el pie del juego. No cambia el ancho
## lógico de la columna, los nodos de interacción ni la geometría de los mapas.
const SAND := Color(0.976, 0.898, 0.745, 1)
const MAP_PAPER := Color("fff1d7")
const TITLE_PAPER := Color("fae5b6")
const EXTENSION_SHADER = preload("res://scenes/ui/map_extension.gdshader")
const TITLE_EXTENSION = preload("res://assets/mapa/extensiones/mapa-general.webp")
var _landscape: ColorRect
var _landscape_material: ShaderMaterial
var _haze: TextureRect
## Nubes y aves del mapa sobre el paisaje, a la izquierda y a la derecha de la columna.
var _sky_sides: Array[MapAmbientMirror] = []
var _board: ImageBoard
var _last_core := Rect2()
var _last_board := Rect2()
var _last_viewport := Vector2.ZERO
var _last_texture: Texture2D

var _screen: Control
var _last_header_rect := Rect2()
var _last_footer_rect := Rect2()

func show_screen(screen: Control) -> void:
	_screen = screen
	_board = null
	_last_core = Rect2()
	_last_board = Rect2()
	_last_viewport = Vector2.ZERO
	_last_texture = null
	if screen is WorldMap or screen is LevelView:
		_board = screen.get_board()
		_board.set_external_landscape(true)
		var region := _board.get_parent() as PanelContainer
		region.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	_landscape.hide()
	_haze.hide()
	for side in _sky_sides:
		side.source = _board.get_ambient_layer() if _board != null else null
		side.hide()
	_last_header_rect = Rect2()
	_last_footer_rect = Rect2()
	queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	_landscape = ColorRect.new()
	_landscape.name = "MapLandscape"
	_landscape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_landscape_material = ShaderMaterial.new()
	_landscape_material.shader = EXTENSION_SHADER
	_landscape.material = _landscape_material
	add_child(_landscape)
	_landscape.hide()
	for side_name: String in ["SkyLeft", "SkyRight"]:
		var side := MapAmbientMirror.new()
		side.name = side_name
		add_child(side)
		side.hide()
		_sky_sides.append(side)
	_haze = TextureRect.new()
	_haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_haze.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(_haze)
	_haze.hide()

func _process(_delta: float) -> void:
	if not is_instance_valid(_screen):
		return
	_update_landscape()
	# Un reto puede cambiar de cabecera o pie. Sólo redibuja cuando cambia su geometría.
	var header := _screen.find_child("Header", true, false) as Control
	var footer := _screen.find_child("Footer", true, false) as Control
	var h := header.get_global_rect() if header != null and header.is_visible_in_tree() else Rect2()
	var f := footer.get_global_rect() if footer != null and footer.is_visible_in_tree() else Rect2()
	if h != _last_header_rect or f != _last_footer_rect:
		_last_header_rect = h
		_last_footer_rect = f
		queue_redraw()

func _update_landscape() -> void:
	var art: Texture2D
	var extension: Texture2D
	var shown := Rect2()
	var bounds := Rect2()
	var covers_core := false
	if is_instance_valid(_board):
		art = _board.texture
		extension = _board.get_side_extension()
		bounds = _board.get_global_rect()
		shown = _board.get_shown_rect()
		shown.position += bounds.position
	elif _screen is TitleScreen:
		var scenery := _screen.get_node("%Scenery") as TextureRect
		art = scenery.texture
		extension = TITLE_EXTENSION
		shown = scenery.get_global_rect()
		bounds = _screen.get_global_rect()
		_haze.texture = (_screen.get_node("Haze") as TextureRect).texture
		_haze.position = Vector2.ZERO
		_haze.size = size
		covers_core = size.x > bounds.size.x + 1.0
		_haze.visible = covers_core
		(_screen as TitleScreen).set_external_landscape(covers_core)
	else:
		_landscape.hide()
		return
	if art == null or extension == null or not shown.has_area() or not bounds.has_area():
		_landscape.hide()
		for side in _sky_sides:
			side.hide()
		return
	if shown == _last_core and bounds == _last_board and size == _last_viewport and art == _last_texture:
		return
	_last_core = shown
	_last_board = bounds
	_last_viewport = size
	_last_texture = art
	_landscape.position = Vector2(0.0, bounds.position.y - global_position.y)
	_landscape.size = Vector2(size.x, bounds.size.y)
	_landscape_material.set_shader_parameter("extended_map", extension)
	_landscape_material.set_shader_parameter("board_size", _landscape.size)
	_landscape_material.set_shader_parameter("core_position", shown.position - global_position - _landscape.position)
	_landscape_material.set_shader_parameter("core_size", shown.size)
	_landscape_material.set_shader_parameter("extension_ratio", float(extension.get_width()) / extension.get_height())
	_landscape.show()
	_layout_sky_sides(Rect2(bounds.position - global_position, bounds.size))

## Fuera de la columna, el cielo del mapa sigue sobre el paisaje (el tablero recorta el suyo).
func _layout_sky_sides(board: Rect2) -> void:
	_sky_sides[0].cover(Rect2(0.0, board.position.y, maxf(0.0, board.position.x), board.size.y), true)
	_sky_sides[1].cover(Rect2(board.end.x, board.position.y, maxf(0.0, size.x - board.end.x), board.size.y), false)

func _draw() -> void:
	if not is_instance_valid(_screen):
		return
	if _screen is TitleScreen:
		draw_rect(Rect2(Vector2.ZERO, size), TITLE_PAPER)
		return
	var paper := MAP_PAPER if _screen is WorldMap or _screen is LevelView else SAND
	draw_rect(Rect2(Vector2.ZERO, size), paper)
	var header := _screen.find_child("Header", true, false) as Control
	var footer := _screen.find_child("Footer", true, false) as Control
	if _screen is RewardScreen and header != null and footer != null:
		var top := header.get_global_rect().end.y - global_position.y
		var bottom := footer.get_global_rect().position.y - global_position.y
		var body := _screen.find_child("Body", false, false) as PanelContainer
		if body != null:
			draw_style_box(body.get_theme_stylebox(&"panel"), Rect2(0, top, size.x, maxf(0.0, bottom - top)))
	if header is PanelContainer and header.is_visible_in_tree():
		var h := header.get_global_rect()
		draw_style_box(header.get_theme_stylebox(&"panel"), Rect2(0, h.position.y - global_position.y, size.x, h.size.y))
	if footer is PanelContainer and footer.is_visible_in_tree():
		var f := footer.get_global_rect()
		draw_style_box(footer.get_theme_stylebox(&"panel"), Rect2(0, f.position.y - global_position.y, size.x, f.size.y))
