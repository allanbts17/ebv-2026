class_name ImageBoard
extends Container
## Muestra una ilustración completa sin deformarla, centrada en el espacio disponible, y ubica
## a sus hijos sobre la parte visible. Cada hijo se ancla a un punto de la ilustración medido en
## fracciones (de 0 a 1): el `pivot` del hijo (también en fracciones de su propio tamaño) queda
## sobre ese punto. Así los medallones siguen en su sitio al cambiar el tamaño de la ventana.

const META_ANCHOR := &"board_anchor"
const META_PIVOT := &"board_pivot"
const META_WIDTH := &"board_width"
const SOFIA: Texture2D = MapGuideLayer.SOFIA
const MATEO: Texture2D = MapGuideLayer.MATEO
const FRAME_COLOR := Color("c49b5c")
const PANORAMA_PATH := "res://assets/mapa/panoramas/"
## Franja de cada borde del mapa, en fracciones de su ancho, en la que se ve el panorama en lugar
## del original: ahí va la unión con el paisaje lateral (`BAND` de `tools/generar_panoramas.py`).
## Entre x e y aparece el original, donde los dos son iguales y el fundido no se nota.
const SEAM_BAND := Vector2(140.0 / 756.0, 160.0 / 756.0)
## Ancho máximo del desvanecido hacia el papel en cada extremo del panorama, en pantallas más
## anchas que él.
const SIDE_FEATHER := 220.0
const EXTENSION_SHADER = preload("res://scenes/ui/map_extension.gdshader")

var _extension_layer: ColorRect
var _extension_material: ShaderMaterial
var _extension: Texture2D
var _external_landscape := false
## Capas decorativas, siempre los primeros hijos y en este orden, debajo de medallones y
## etiquetas: agua animada, cielo (nubes, aves o viento) y Sofía y Mateo.
var _water: MapWaterLayer
var _ambient: MapAmbientLayer
var _guides: MapGuideLayer

@export var map_frame: bool = false
@export var show_guides: bool = false

@export var texture: Texture2D:
	set(value):
		texture = value
		if is_node_ready():
			_load_extension()
			_apply_map_effects()
		queue_sort()
		queue_redraw()


func _ready() -> void:
	if show_guides:
		_guides = MapGuideLayer.new(self)
		add_child(_guides)
	if not map_frame:
		_order_layers()
		return
	_extension_layer = ColorRect.new()
	_extension_layer.name = "SideLandscape"
	_extension_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_extension_layer.show_behind_parent = true
	_extension_material = ShaderMaterial.new()
	_extension_material.shader = EXTENSION_SHADER
	_extension_layer.material = _extension_material
	add_child(_extension_layer)
	_load_extension()
	_water = MapWaterLayer.new()
	_water.add_landscape(_extension_material)
	add_child(_water)
	_ambient = MapAmbientLayer.new()
	add_child(_ambient)
	_order_layers()
	_apply_map_effects()


## Agua y clima propios de la ilustración actual.
func _apply_map_effects() -> void:
	if _water != null:
		_water.set_map(texture)
	if _ambient != null:
		_ambient.weather = MapAmbientLayer.weather_for(texture)


## Las capas decorativas, al fondo y en orden; quien reordena los hijos (p. ej. el «Campamento»
## al fondo) no debe dejarlas encima.
func _order_layers() -> void:
	var index := 0
	for layer: Control in [_water, _ambient, _guides]:
		if layer == null:
			continue
		if layer.get_index() != index:
			move_child(layer, index)
		index += 1


func _load_extension() -> void:
	if _extension_layer == null:
		return
	_extension = null
	if texture != null:
		var path := PANORAMA_PATH + texture.resource_path.get_file()
		if ResourceLoader.exists(path, "Texture2D"):
			_extension = load(path) as Texture2D
	_extension_layer.visible = _extension != null and not _external_landscape
	_update_extension()


## GameFlow puede dibujar la misma extensión en todo el ancho de la ventana.
## La capa propia sigue disponible cuando ImageBoard se usa independientemente.
func set_external_landscape(enabled: bool) -> void:
	_external_landscape = enabled
	if _extension_layer != null:
		_extension_layer.visible = _extension != null and not enabled
	if _ambient != null:
		# El cielo sale del tablero hasta donde llega el paisaje y se recorta él mismo.
		clip_contents = not enabled
		_ambient.clip_contents = enabled
		_ambient.covers_landscape = enabled
		queue_sort()


func get_side_extension() -> Texture2D:
	return _extension


## Capa de nubes y aves; nula si el tablero no es un mapa.
func get_ambient_layer() -> MapAmbientLayer:
	return _ambient


## Capa de agua animada; nula si el tablero no es un mapa (oculta si el mapa no tiene agua).
func get_water_layer() -> MapWaterLayer:
	return _water


## Capa de Sofía y Mateo; nula sin `show_guides`.
func get_guide_layer() -> MapGuideLayer:
	return _guides


## Lo que el panorama cubre a cada lado del mapa `core`.
static func get_side_reach(panorama: Texture2D, core: Rect2) -> float:
	return maxf(0.0, (core.size.y * panorama.get_size().aspect() - core.size.x) * 0.5)


## Ancho del desvanecido en los extremos del panorama. Es 0 mientras cubra `layer_width` y crece
## poco a poco cuando la pantalla lo supera, para que no aparezca de golpe.
static func get_side_feather(panorama: Texture2D, layer_width: float, core: Rect2) -> float:
	var reach := get_side_reach(panorama, core)
	var gap := maxf(core.position.x, layer_width - core.end.x)
	return clampf((gap - reach) * 4.0, 0.0, minf(SIDE_FEATHER, reach))


## Prepara `material` (`EXTENSION_SHADER`) para pintar `panorama` en una capa de `layer_size`, con
## el mapa en `core`.
static func setup_landscape(material: ShaderMaterial, panorama: Texture2D, layer_size: Vector2, core: Rect2) -> void:
	material.set_shader_parameter("panorama", panorama)
	material.set_shader_parameter("panorama_pixels", panorama.get_size())
	material.set_shader_parameter("board_size", layer_size)
	material.set_shader_parameter("core_position", core.position)
	material.set_shader_parameter("core_size", core.size)
	material.set_shader_parameter("feather", get_side_feather(panorama, layer_size.x, core))
	var mask := MapWaterLayer.panorama_mask_for(panorama)
	material.set_shader_parameter("water_mask", mask)
	material.set_shader_parameter("has_water", mask != null)


func _update_extension() -> void:
	if _extension == null or _extension_layer == null:
		return
	var shown := get_shown_rect()
	_extension_layer.position = Vector2.ZERO
	_extension_layer.size = size
	setup_landscape(_extension_material, _extension, size, shown)


## Coloca `child` con su `pivot` sobre `anchor`. Con `width_fraction` mayor que 0, el hijo toma
## ese ancho en fracciones de la ilustración visible; si no, su tamaño mínimo.
func place(child: Control, anchor: Vector2, pivot := Vector2(0.5, 0.5), width_fraction: float = 0.0) -> void:
	child.set_meta(META_ANCHOR, anchor)
	child.set_meta(META_PIVOT, pivot)
	child.set_meta(META_WIDTH, width_fraction)
	if child.get_parent() != self:
		add_child(child)
	queue_sort()


## Rectángulo de la ilustración visible, en coordenadas locales.
func get_shown_rect() -> Rect2:
	if texture == null:
		return Rect2(Vector2.ZERO, size)
	return ImageFitting.fit(texture.get_size(), Rect2(Vector2.ZERO, size))


## Punto de la ilustración visible en coordenadas globales.
func fraction_to_global(fraction: Vector2) -> Vector2:
	return get_global_transform() * ImageFitting.fraction_to_point(fraction, get_shown_rect())


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		_layout_children()
	elif what == NOTIFICATION_RESIZED:
		_update_extension()
		queue_redraw()


func _draw() -> void:
	if texture != null:
		var shown := get_shown_rect()
		if map_frame and _extension == null:
			draw_rect(shown.grow(3.0).intersection(Rect2(Vector2.ZERO, size)), FRAME_COLOR)
		_draw_map(shown)
		if map_frame and _extension == null:
			draw_rect(shown, FRAME_COLOR, false, 2.0, true)


## Fracciones del ancho entre las que el mapa aparece sobre su panorama (`SEAM_BAND`); cero si el
## mapa llena el ancho o no tiene paisaje.
func get_seam_fade() -> Vector2:
	if not map_frame or _extension == null or get_shown_rect().position.x <= 0.0:
		return Vector2.ZERO
	return SEAM_BAND


## El mapa completo; si tiene paisaje a los lados, sus bordes los pinta el panorama.
func _draw_map(shown: Rect2) -> void:
	var fade := get_seam_fade()
	if fade.y <= 0.0:
		draw_texture_rect(texture, shown, false)
		return
	var clear := Color(1, 1, 1, 0)
	_draw_map_strip(shown, fade.x, fade.y, clear, Color.WHITE)
	_draw_map_strip(shown, fade.y, 1.0 - fade.y, Color.WHITE, Color.WHITE)
	_draw_map_strip(shown, 1.0 - fade.y, 1.0 - fade.x, Color.WHITE, clear)


func _draw_map_strip(shown: Rect2, from: float, to: float, from_color: Color, to_color: Color) -> void:
	var uvs := PackedVector2Array([Vector2(from, 0), Vector2(to, 0), Vector2(to, 1), Vector2(from, 1)])
	var points := PackedVector2Array()
	for uv in uvs:
		points.append(shown.position + uv * shown.size)
	draw_polygon(points, PackedColorArray([from_color, to_color, to_color, from_color]), uvs, texture)


func _layout_children() -> void:
	var shown := get_shown_rect()
	_order_layers()
	if _water != null:
		fit_child_in_rect(_water, shown)
		_water.set_edge_fade(get_seam_fade())
	if _ambient != null:
		var sky := Rect2(Vector2.ZERO, size)
		var feather := 0.0
		if _external_landscape:
			var window_width := get_viewport_rect().size.x
			sky.position.x = minf(-global_position.x, 0.0)
			sky.end.x = maxf(window_width - global_position.x, size.x)
			if _extension != null:
				# Nada vuela sobre el papel: el cielo termina donde termina el paisaje.
				var core := Rect2(shown.position + global_position, shown.size)
				feather = get_side_feather(_extension, window_width, core)
				if feather > 0.0:
					var reach := get_side_reach(_extension, shown)
					sky.position.x = maxf(sky.position.x, shown.position.x - reach)
					sky.end.x = minf(sky.end.x, shown.end.x + reach)
		fit_child_in_rect(_ambient, sky)
		_ambient.set_map_rect(Rect2(shown.position - sky.position, shown.size))
		_ambient.set_side_feather(feather)
	for node in get_children():
		var child := node as Control
		if child == null or not child.visible or not child.has_meta(META_ANCHOR):
			continue
		fit_child_in_rect(child, _anchored_rect(child, shown))
	if _guides != null:
		fit_child_in_rect(_guides, Rect2(Vector2.ZERO, size))
		_guides.queue_redraw()
	queue_redraw()


func _anchored_rect(child: Control, shown: Rect2) -> Rect2:
	var child_size := child.get_combined_minimum_size()
	var width_fraction: float = child.get_meta(META_WIDTH, 0.0)
	if width_fraction > 0.0:
		child_size.x = maxf(child_size.x, shown.size.x * width_fraction)
	var anchor_point := ImageFitting.fraction_to_point(child.get_meta(META_ANCHOR), shown)
	var pivot: Vector2 = child.get_meta(META_PIVOT, Vector2(0.5, 0.5))
	return Rect2(anchor_point - child_size * pivot, child_size)


## Guías puramente decorativos: nunca ocupan una zona de toque. En un tablero
## estrecho se reducen o se omiten; se conserva exactamente la geometría del mapa.
func get_guide_rects() -> Array[Rect2]:
	var result: Array[Rect2] = []
	var shown := get_shown_rect()
	var bounds := Rect2(Vector2.ZERO, size).grow(-8.0)
	var occupied: Array[Rect2] = []
	for node in get_children():
		var child := node as Control
		if child != null and child.visible and child.has_meta(META_ANCHOR):
			occupied.append(_anchored_rect(child, shown).grow(8.0))
	for index in 2:
		var portrait: Texture2D = SOFIA if index == 0 else MATEO
		var area := Rect2()
		for factor: float in [1.0, 0.85, 0.70]:
			var height := minf(shown.size.y * 0.25, 270.0) * factor
			if height < 100.0 or not bounds.has_area():
				continue
			var width := height * portrait.get_width() / portrait.get_height()
			var x := bounds.position.x if index == 0 else bounds.end.x - width
			var candidate := Rect2(x, minf(shown.end.y, bounds.end.y) - height, width, height)
			if not bounds.encloses(candidate):
				continue
			var blocked := false
			for hitbox in occupied:
				if hitbox.intersects(candidate):
					blocked = true
					break
			if not blocked:
				area = candidate
				occupied.append(area.grow(8.0))
				break
		result.append(area)
	return result

