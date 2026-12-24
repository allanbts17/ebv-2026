class_name StarRow
extends Control
## Las estrellas de un punto: las ganadas en dorado y las que faltan vacías. Dibujo provisional por
## código, hasta el estilo visual nuevo.

const TOTAL := 3
const EMPTY_FILL := Color("fff6de")
const INNER_RATIO := 0.5
const GAP_RATIO := 0.12

var star_size: float = 40.0:
	set(value):
		star_size = value
		update_minimum_size()
		queue_redraw()
var filled: int = 0:
	set(value):
		filled = clampi(value, 0, TOTAL)
		queue_redraw()


func _init(count: int = 0, size_of_star: float = 40.0) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	filled = count
	star_size = size_of_star


func _get_minimum_size() -> Vector2:
	return Vector2(star_size * (TOTAL + GAP_RATIO * (TOTAL - 1)), star_size)


func _draw() -> void:
	var origin := (size - _get_minimum_size()) / 2.0
	for index in TOTAL:
		var center := origin + Vector2(star_size * (0.5 + index * (1.0 + GAP_RATIO)), star_size * 0.53)
		var points := PackedVector2Array()
		for corner in 10:
			var radius := star_size * 0.48 * (1.0 if corner % 2 == 0 else INNER_RATIO)
			points.append(center + Vector2.UP.rotated(TAU * corner / 10.0) * radius)
		var gold: Dictionary = UiPalette.BUTTONS.gold
		draw_colored_polygon(points, gold.bottom if index < filled else EMPTY_FILL)
		points.append(points[0])
		draw_polyline(points, gold.edge, maxf(star_size * 0.06, 2.0), true)
