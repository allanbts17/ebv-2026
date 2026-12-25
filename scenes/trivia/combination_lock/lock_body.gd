class_name LockBody
extends Control
## Cuerpo de madera y arco metálico del candado. `opening` levanta y gira el arco al resolverlo.

const SHACKLE_HEIGHT := 104.0
const METAL := Color("8d7a5c")
const METAL_LIGHT := Color("d9c79f")
const WOOD := Color("a8713f")
const WOOD_EDGE := Color("65411f")
const WOOD_LINE := Color("915d31")
const WOOD_LIGHT := Color("c48c4b")
const RIVET := Color("e7b75f")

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
	draw_polyline(points, METAL.darkened(0.32), 32.0, true)
	draw_polyline(points, METAL, 27.0, true)
	draw_polyline(points, METAL_LIGHT, 9.0, true)
	draw_set_transform(Vector2.ZERO)
	var body := Rect2(0.0, SHACKLE_HEIGHT, size.x, size.y - SHACKLE_HEIGHT)
	var box := TriviaPalette.make_box(WOOD, WOOD_EDGE)
	box.set_border_width_all(6)
	box.set_corner_radius_all(30)
	draw_style_box(box, body)
	var highlight := TriviaPalette.make_box(Color.TRANSPARENT, WOOD_LIGHT)
	highlight.set_corner_radius_all(22)
	highlight.set_border_width_all(3)
	draw_style_box(highlight, body.grow(-12.0))
	for line in range(1, 5):
		var y := body.position.y + body.size.y * line / 5.0
		draw_line(Vector2(18.0, y), Vector2(size.x - 18.0, y), WOOD_LINE, 3.0, true)
	for x: float in [25.0, size.x - 25.0]:
		for y: float in [body.position.y + 25.0, body.end.y - 25.0]:
			draw_circle(Vector2(x, y), 8.0, WOOD_EDGE, true, -1.0, true)
			draw_circle(Vector2(x, y - 1.0), 5.0, RIVET, true, -1.0, true)

