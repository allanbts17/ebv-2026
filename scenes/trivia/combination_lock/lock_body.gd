class_name LockBody
extends Control
## Cuerpo de madera y arco metálico del candado. `opening` levanta y gira el arco al resolverlo.

const SHACKLE_HEIGHT := 104.0
const METAL := Color("8d7a5c")
const METAL_LIGHT := Color("d9c79f")
const WOOD := Color("a8713f")
const WOOD_EDGE := Color("65411f")
const WOOD_LINE := Color("915d31")

var opening: float = 0.0:
	set(value):
		opening = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	var half := 105.0
	var hinge := Vector2(size.x / 2.0 + half, SHACKLE_HEIGHT + 24.0)
	draw_set_transform(hinge + Vector2(0.0, -14.0 * opening), 0.2 * opening)
	var points := PackedVector2Array([Vector2.ZERO])
	for step in 21:
		var angle := -PI * step / 20.0
		points.append(Vector2(-half + half * cos(angle), -28.0 + (SHACKLE_HEIGHT - 52.0) * sin(angle)))
	points.append(Vector2(-half * 2.0, 0.0))
	draw_polyline(points, METAL, 30.0, true)
	draw_polyline(points, METAL_LIGHT, 10.0, true)
	draw_set_transform(Vector2.ZERO)
	var body := Rect2(0.0, SHACKLE_HEIGHT, size.x, size.y - SHACKLE_HEIGHT)
	var box := TriviaPalette.make_box(WOOD, WOOD_EDGE)
	box.set_border_width_all(6)
	box.set_corner_radius_all(30)
	draw_style_box(box, body)
	for line in range(1, 5):
		var y := body.position.y + body.size.y * line / 5.0
		draw_line(Vector2(18.0, y), Vector2(size.x - 18.0, y), WOOD_LINE, 3.0)
