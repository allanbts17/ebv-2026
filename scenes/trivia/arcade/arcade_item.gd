class_name ArcadeItem
extends Control
## Objeto que cae o sube en las pruebas de acción: ficha de papel o burbuja, con texto y dibujo
## opcional. Lo mueve la vista cambiando `position`, sin redibujarlo.

enum Shape { CARD, BUBBLE }
enum State { NORMAL, GLOWING, WRONG }

const FONT: Font = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const CARD_SIZE := Vector2(196, 92)
const IMAGE_CARD_SIZE := Vector2(156, 170)
const BUBBLE_SIZE := Vector2(172, 172)
const MAX_FONT_SIZE := 29
const MIN_FONT_SIZE := 18

var text: String
var is_good: bool
var shape: Shape
var lane: int = 0
var state: State = State.NORMAL:
	set(value):
		state = value
		queue_redraw()

var _label: Label


func _init(item_text: String, item_is_good: bool, image: Texture2D, item_shape: Shape) -> void:
	text = item_text
	is_good = item_is_good
	shape = item_shape
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if shape == Shape.BUBBLE:
		size = BUBBLE_SIZE
	else:
		size = CARD_SIZE if image == null else IMAGE_CARD_SIZE
	pivot_offset = size / 2.0
	var margin := 20.0 if shape == Shape.BUBBLE else 10.0
	var text_area := Rect2(Vector2.ONE * margin, size - Vector2.ONE * margin * 2.0)
	if image != null:
		var picture := TextureRect.new()
		picture.texture = image
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var text_height := 40.0
		picture.position = text_area.position
		picture.size = text_area.size - Vector2(0.0, text_height)
		add_child(picture)
		text_area = Rect2(text_area.position.x, text_area.end.y - text_height, text_area.size.x, text_height)
	_label = Label.new()
	_label.text = text
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_override("font", FONT)
	_label.add_theme_font_size_override("font_size", fit_font_size(text, text_area.size))
	_label.add_theme_constant_override("line_spacing", -6)
	add_child(_label)
	_label.position = text_area.position
	_label.size = text_area.size


## El mayor tamaño con que cabe el texto partido por palabras, sin cortar ninguna.
static func fit_font_size(value: String, area: Vector2, largest: int = MAX_FONT_SIZE) -> int:
	for font_size in range(largest, MIN_FONT_SIZE, -1):
		var fits := true
		for word in value.split(" ", false):
			fits = fits and FONT.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= area.x
		var block := FONT.get_multiline_string_size(value, HORIZONTAL_ALIGNMENT_CENTER, area.x, font_size)
		if fits and block.y <= area.y + font_size * 0.4:
			return font_size
	return MIN_FONT_SIZE


## Radio táctil de la burbuja, un poco mayor que el dibujo.
func is_touched(point: Vector2) -> bool:
	return point.distance_to(position + size / 2.0) <= size.x / 2.0 * 1.12


func _draw() -> void:
	if shape == Shape.BUBBLE:
		_draw_bubble()
	else:
		_draw_card()


func _draw_card() -> void:
	var look: Dictionary = UiPalette.CARDS.wrong if state == State.WRONG else UiPalette.CARDS.normal
	var box := TriviaPalette.make_box(look.fill, look.edge)
	box.shadow_color = Color(0.35, 0.22, 0.1, 0.25)
	box.shadow_size = 5
	box.shadow_offset = Vector2(0, 4)
	if state == State.GLOWING:
		box.border_color = TouchFx.GOLD
		box.set_border_width_all(6)
		box.shadow_color = Color(1.0, 0.8, 0.25, 0.65)
		box.shadow_size = 16
		box.shadow_offset = Vector2.ZERO
	draw_style_box(box, Rect2(Vector2.ZERO, size))


func _draw_bubble() -> void:
	var center := size / 2.0
	var radius := size.x / 2.0
	var fill := Color(0.95, 0.99, 1.0, 0.9)
	var rim := Color("36a5ce")
	if state == State.WRONG:
		fill = UiPalette.CARDS.wrong.fill
		rim = UiPalette.CARDS.wrong.edge
	elif state == State.GLOWING:
		fill = Color("fffbe6")
		rim = TouchFx.GOLD
		draw_circle(center, radius + 9.0, Color(1.0, 0.83, 0.3, 0.45))
	draw_circle(center, radius, fill, true, -1.0, true)
	draw_arc(center, radius - 9.0, 0.18, PI * 0.82, 24, Color(rim, 0.18), 10.0, true)
	draw_arc(center, radius - 3.0, 0.0, TAU, 48, rim, 5.0, true)
	draw_arc(center, radius - 15.0, PI * 1.08, PI * 1.38, 12, Color(1, 1, 1, 0.95), 7.0, true)
	draw_circle(center + Vector2(-0.53, -0.42) * radius, 4.0, Color(1, 1, 1, 0.95), true, -1.0, true)

