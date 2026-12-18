@tool
class_name ChestScene
extends RoundedImage
## El recuadro del cofre (recompensas.html, `.chest-scene`): cerrado, el cofre sobre un fondo
## dorado con rayos; abierto, la ilustración del tesoro sobre papel claro. El fondo es un
## degradado radial recortado con esquinas redondeadas; la ilustración va en un hijo para poder
## mezclarla por multiplicación (el logo tiene fondo claro).

const CLOSED_COLORS := [Color("ffedb0"), Color("d49a48"), Color("a26938")]
const OPEN_COLORS := [Color("fffdf4"), Color("fff1cc"), Color("f5d69c")]
const CLOSED_EDGE := Color("b08047")
const OPEN_EDGE := Color("d8bb8a")
const RAY_COLOR := Color(1.0, 0.96, 0.77, 0.19)
const RAY_STEP_DEGREES := 24.0
const RAY_WIDTH_DEGREES := 9.0

@export var open: bool = false:
	set(value):
		open = value
		_update_look()
@export var art: Texture2D:
	set(value):
		art = value
		if _art_rect != null:
			_art_rect.texture = value
## Fracción del recuadro que ocupa la ilustración.
@export_range(0.3, 1.0) var art_scale: float = 0.86:
	set(value):
		art_scale = value
		_layout_art()

var _art_rect: TextureRect


func _init() -> void:
	super()
	corner_radius = 34.0
	border_width = 3.0
	_art_rect = TextureRect.new()
	_art_rect.name = "Art"
	_art_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(_art_rect)
	_update_look()


func get_art_rect() -> TextureRect:
	return _art_rect


func _notification(what: int) -> void:
	super(what)
	if what == NOTIFICATION_RESIZED:
		_layout_art()


func _draw() -> void:
	super()
	if open or size.x <= 0.0:
		return
	var center := size / 2.0
	var reach := size.length() / 2.0
	var angle := deg_to_rad(9.0)
	var outer := Color(RAY_COLOR, 0.0)
	while angle < TAU + deg_to_rad(9.0):
		var end_angle := angle + deg_to_rad(RAY_WIDTH_DEGREES)
		var points := PackedVector2Array([center, center + Vector2.from_angle(angle) * reach,
				center + Vector2.from_angle(end_angle) * reach])
		draw_polygon(points, PackedColorArray([RAY_COLOR, outer, outer]))
		angle += deg_to_rad(RAY_STEP_DEGREES)


func _update_look() -> void:
	var colors: Array = OPEN_COLORS if open else CLOSED_COLORS
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.65, 1.0])
	gradient.colors = PackedColorArray(colors)
	var fill := GradientTexture2D.new()
	fill.gradient = gradient
	fill.fill = GradientTexture2D.FILL_RADIAL
	fill.fill_from = Vector2(0.5, 0.36 if open else 0.5)
	fill.fill_to = Vector2(1.05, 1.0)
	texture = fill
	border_color = OPEN_EDGE if open else CLOSED_EDGE
	if _art_rect != null:
		var multiply := CanvasItemMaterial.new()
		multiply.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
		_art_rect.material = multiply if open else null
	queue_redraw()


func _layout_art() -> void:
	if _art_rect == null:
		return
	var art_size := size * art_scale
	_art_rect.position = (size - art_size) / 2.0
	_art_rect.size = art_size
