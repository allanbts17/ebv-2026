class_name ImageBoard
extends Container
## Muestra una ilustración completa sin deformarla, centrada en el espacio disponible, y ubica
## a sus hijos sobre la parte visible. Cada hijo se ancla a un punto de la ilustración medido en
## fracciones (de 0 a 1): el `pivot` del hijo (también en fracciones de su propio tamaño) queda
## sobre ese punto. Así los medallones siguen en su sitio al cambiar el tamaño de la ventana.

const META_ANCHOR := &"board_anchor"
const META_PIVOT := &"board_pivot"
const META_WIDTH := &"board_width"
const SOFIA: Texture2D = preload("res://assets/personajes/sofia/base.webp")
const MATEO: Texture2D = preload("res://assets/personajes/mateo/base.webp")
const FRAME_COLOR := Color("c49b5c")
## Ancho máximo, en cada lado del mapa, en el que se funde con el paisaje lateral.
const EDGE_BLEND := 44.0
const EXTENSION_SHADER = preload("res://scenes/ui/map_extension.gdshader")

var _extension_layer: ColorRect
var _extension_material: ShaderMaterial
var _extension: Texture2D
var _external_landscape := false
## Nubes y aves; siempre el primer hijo, debajo de medallones y etiquetas.
var _ambient: MapAmbientLayer

@export var map_frame: bool = false
@export var show_guides: bool = false

@export var texture: Texture2D:
	set(value):
		texture = value
		if is_node_ready():
			_load_extension()
		queue_sort()
		queue_redraw()


func _ready() -> void:
	if not map_frame:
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
	_ambient = MapAmbientLayer.new()
	add_child(_ambient)
	move_child(_ambient, 0)


func _load_extension() -> void:
	if _extension_layer == null:
		return
	_extension = null
	if texture != null:
		var path := "res://assets/mapa/extensiones/" + texture.resource_path.get_file()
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
		_ambient.reaches_window = enabled


func get_side_extension() -> Texture2D:
	return _extension


## Capa de nubes y aves; nula si el tablero no es un mapa.
func get_ambient_layer() -> MapAmbientLayer:
	return _ambient


func _update_extension() -> void:
	if _extension == null or _extension_layer == null:
		return
	var shown := get_shown_rect()
	_extension_layer.position = Vector2.ZERO
	_extension_layer.size = size
	_extension_material.set_shader_parameter("extended_map", _extension)
	_extension_material.set_shader_parameter("board_size", size)
	_extension_material.set_shader_parameter("core_position", shown.position)
	_extension_material.set_shader_parameter("core_size", shown.size)
	_extension_material.set_shader_parameter("extension_ratio", float(_extension.get_width()) / _extension.get_height())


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
		if show_guides:
			var guides := get_guide_rects()
			for index in guides.size():
				var area: Rect2 = guides[index]
				if area.has_area():
					draw_texture_rect(SOFIA if index == 0 else MATEO, area, false)


## Ancho del fundido con el paisaje lateral: 0 si el mapa llena el ancho o no tiene paisaje.
func get_edge_blend() -> float:
	if not map_frame or _extension == null:
		return 0.0
	return clampf(get_shown_rect().position.x, 0.0, EDGE_BLEND)


## El mapa completo; si tiene paisaje a los lados, sus bordes se vuelven transparentes hacia él.
func _draw_map(shown: Rect2) -> void:
	var blend := get_edge_blend()
	if blend <= 0.0:
		draw_texture_rect(texture, shown, false)
		return
	var clear := Color(1, 1, 1, 0)
	var inner := blend / shown.size.x
	_draw_map_strip(shown, 0.0, inner, clear, Color.WHITE)
	_draw_map_strip(shown, inner, 1.0 - inner, Color.WHITE, Color.WHITE)
	_draw_map_strip(shown, 1.0 - inner, 1.0, Color.WHITE, clear)


func _draw_map_strip(shown: Rect2, from: float, to: float, from_color: Color, to_color: Color) -> void:
	var uvs := PackedVector2Array([Vector2(from, 0), Vector2(to, 0), Vector2(to, 1), Vector2(from, 1)])
	var points := PackedVector2Array()
	for uv in uvs:
		points.append(shown.position + uv * shown.size)
	draw_polygon(points, PackedColorArray([from_color, to_color, to_color, from_color]), uvs, texture)


func _layout_children() -> void:
	var shown := get_shown_rect()
	if _ambient != null:
		# Quien reordena los hijos (p. ej. el «Campamento» al fondo) no debe dejarla encima.
		if _ambient.get_index() != 0:
			move_child(_ambient, 0)
		fit_child_in_rect(_ambient, Rect2(Vector2.ZERO, size))
		_ambient.set_map_rect(shown)
	for node in get_children():
		var child := node as Control
		if child == null or not child.visible or not child.has_meta(META_ANCHOR):
			continue
		fit_child_in_rect(child, _anchored_rect(child, shown))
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

