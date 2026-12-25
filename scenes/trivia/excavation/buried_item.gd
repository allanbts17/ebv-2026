class_name BuriedItem
extends Control
## Objeto enterrado de «Excavación de arena»: solo su dibujo, sin recuadro ni nombre. Una ilustración
## con fondo propio (un paisaje) se recorta en círculo, para que tampoco parezca una tarjeta.

const CIRCLE_SEGMENTS := 48
const CIRCLE_EDGE := Color("8a6233")

var item_name: String = ""
var is_excavated: bool = false
## Giro del dibujo, en radianes.
var tilt: float = 0.0
## Marca que se dibuja encima de la arena.
var mark := OvalMark.new()

var _image: Texture2D
var _is_round: bool


func _init(new_name: String, image: Texture2D, is_round: bool = false) -> void:
	item_name = new_name
	accessibility_name = new_name
	_image = image
	_is_round = is_round
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func place(rect: Rect2) -> void:
	position = rect.position
	size = rect.size
	pivot_offset = size / 2.0
	mark.position = position
	mark.size = size


func _draw() -> void:
	draw_set_transform(size / 2.0, tilt)
	var half := size / 2.0
	if not _is_round:
		draw_texture_rect(_image, ImageFitting.fit(_image.get_size(), Rect2(-half, size)), false)
		return
	var radius := minf(half.x, half.y) - 3.0
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	for index in CIRCLE_SEGMENTS:
		var direction := Vector2.from_angle(TAU * index / CIRCLE_SEGMENTS)
		points.append(direction * radius)
		uvs.append(Vector2(0.5, 0.5) + direction * 0.5)
	draw_colored_polygon(points, Color.WHITE, uvs, _image)
	points.append(points[0])
	draw_polyline(points, CIRCLE_EDGE, 5.0, true)
