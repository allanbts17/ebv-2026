class_name StarRow
extends Control
## Estrellas de puntuación: ilustraciones vectoriales con silueta igual y estados contrastados.

const TOTAL := 3
const EARNED: Texture2D = preload("res://assets/ui/dynamics/star-earned.svg")
const EMPTY: Texture2D = preload("res://assets/ui/dynamics/star-empty.svg")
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
		var top_left := origin + Vector2(star_size * index * (1.0 + GAP_RATIO), 0.0)
		draw_texture_rect(EARNED if index < filled else EMPTY, Rect2(top_left, Vector2.ONE * star_size), false)

