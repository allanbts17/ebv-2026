class_name TreasureSpot
extends Button
## Un lugar que se puede tocar en el mapa unido (recompensas.html, `.location`): círculo azul con
## borde blanco y «?». La zona táctil es más grande que el círculo.

const SYMBOL_FONT: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const FILL := Color("176c91")
const RING := Color("ffffff")
const SHADOW := Color(0.35, 0.26, 0.2, 0.5)
const TOUCH_SIZE := Vector2(100, 100)
const CIRCLE_DIAMETER := 76.0

var spot_index: int = -1


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = TOUCH_SIZE
	size = TOUCH_SIZE
	var empty := StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, empty)


func _draw() -> void:
	var center := size / 2.0
	if is_pressed():
		center.y += 3.0
	var radius := CIRCLE_DIAMETER / 2.0
	draw_circle(center + Vector2(0, 5), radius, SHADOW)
	draw_circle(center, radius, RING)
	draw_circle(center, radius - 5.0, FILL)
	var font_size := 40
	var text_size := SYMBOL_FONT.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var baseline := center.y + (SYMBOL_FONT.get_ascent(font_size) - SYMBOL_FONT.get_descent(font_size)) / 2.0
	draw_string(SYMBOL_FONT, Vector2(center.x - text_size.x / 2.0, baseline), "?",
			HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, RING)
