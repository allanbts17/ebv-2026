@tool
class_name FoundSlots
extends Control
## Círculos del contador de «Encuentra en la escena» (.slots): numerados mientras faltan y
## verdes con ✓ cuando se encontraron. Acompañan al texto «1 de 2 encontrados».

const CHECK_ICON: Texture2D = preload("res://assets/theme/icons/check_light.svg")
const NUMBER_FONT: Font = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const SIDE := 56.0
const GAP := 9.0
const EMPTY_FILL := Color("fff9e9")
const EMPTY_EDGE := Color("c49c60")
const EMPTY_TEXT := Color("8e6d43")
const FILLED_FILL := Color("397d32")
const FILLED_EDGE := Color("22551f")

@export_range(0, 8) var total: int = 2:
	set(value):
		total = value
		update_minimum_size()
		queue_redraw()
@export_range(0, 8) var found: int = 0:
	set(value):
		found = value
		queue_redraw()


func _get_minimum_size() -> Vector2:
	return Vector2(maxf(total * SIDE + (total - 1) * GAP, 0.0), SIDE)


func _draw() -> void:
	var radius := SIDE / 2.0
	for index in total:
		var center := Vector2(index * (SIDE + GAP) + radius, size.y / 2.0)
		var is_found := index < found
		draw_circle(center, radius, FILLED_EDGE if is_found else EMPTY_EDGE)
		draw_circle(center, radius - 3.0, FILLED_FILL if is_found else EMPTY_FILL)
		if is_found:
			var icon_size := Vector2.ONE * SIDE * 0.62
			draw_texture_rect(CHECK_ICON, Rect2(center - icon_size / 2.0, icon_size), false)
			continue
		var text := str(index + 1)
		var font_size := 32
		var text_size := NUMBER_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var baseline := center.y + (NUMBER_FONT.get_ascent(font_size) - NUMBER_FONT.get_descent(font_size)) / 2.0
		draw_string(NUMBER_FONT, Vector2(center.x - text_size.x / 2.0, baseline), text,
				HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, EMPTY_TEXT)
