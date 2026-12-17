class_name DashedOutline
extends RefCounted
## Dibuja el contorno punteado de las casillas vacías y de las marcas de ayuda de los prototipos
## (border: dashed). Godot no tiene bordes punteados en StyleBox: los lados se dibujan con
## trazos y las esquinas redondeadas con arcos.

const DASH := 12.0
const ARC_POINTS := 8


static func draw(canvas: CanvasItem, rect: Rect2, color: Color, width: float = 3.0, radius: float = 18.0) -> void:
	var r := minf(radius, minf(rect.size.x, rect.size.y) / 2.0)
	var inset := rect.grow(-width / 2.0)
	var left := inset.position.x
	var top := inset.position.y
	var right := inset.end.x
	var bottom := inset.end.y
	canvas.draw_dashed_line(Vector2(left + r, top), Vector2(right - r, top), color, width, DASH)
	canvas.draw_dashed_line(Vector2(right, top + r), Vector2(right, bottom - r), color, width, DASH)
	canvas.draw_dashed_line(Vector2(right - r, bottom), Vector2(left + r, bottom), color, width, DASH)
	canvas.draw_dashed_line(Vector2(left, bottom - r), Vector2(left, top + r), color, width, DASH)
	canvas.draw_arc(Vector2(left + r, top + r), r, PI, PI * 1.5, ARC_POINTS, color, width)
	canvas.draw_arc(Vector2(right - r, top + r), r, PI * 1.5, TAU, ARC_POINTS, color, width)
	canvas.draw_arc(Vector2(right - r, bottom - r), r, 0.0, PI * 0.5, ARC_POINTS, color, width)
	canvas.draw_arc(Vector2(left + r, bottom - r), r, PI * 0.5, PI, ARC_POINTS, color, width)
