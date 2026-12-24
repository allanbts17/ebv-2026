@tool
class_name StateBadge
extends Control
## Círculo de estado de los prototipos: ✓ en verde, ! en coral, ? en dorado o neutro, ✓ en azul
## para lo elegido. Refuerza un estado que también se dice con texto. El ✓ se dibuja con un ícono
## porque las fuentes podrían no incluir ese símbolo.

enum Kind { NEUTRAL, CORRECT, WRONG, HELP, SELECTED }

const CHECK_ICON: Texture2D = preload("res://assets/theme/icons/check_light.svg")
const SYMBOL_FONT: Font = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const LOOKS := {
	Kind.NEUTRAL: {"fill": Color("e7d5b5"), "symbol": "?", "ink": UiPalette.INK},
	Kind.CORRECT: {"fill": Color("397d32"), "symbol": "", "ink": Color.WHITE},
	Kind.WRONG: {"fill": Color("b3452b"), "symbol": "!", "ink": Color.WHITE},
	Kind.HELP: {"fill": Color("f5b83d"), "symbol": "?", "ink": UiPalette.INK},
	Kind.SELECTED: {"fill": Color("176c91"), "symbol": "", "ink": Color.WHITE},
}

@export var kind: Kind = Kind.NEUTRAL:
	set(value):
		kind = value
		queue_redraw()
## Borde blanco, como las marcas sobre tarjetas e ilustraciones.
@export var outlined: bool = false:
	set(value):
		outlined = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var look: Dictionary = LOOKS[kind]
	var radius := minf(size.x, size.y) / 2.0
	var center := size / 2.0
	if radius <= 4.0:
		return
	if outlined:
		draw_circle(center, radius, Color.WHITE, true, -1.0, true)
		radius -= maxf(2.0, radius * 0.1)
	var fill: Color = look.fill
	draw_circle(center, radius, fill, true, -1.0, true)
	draw_arc(center, radius - 1.0, 0.0, TAU, 32, fill.darkened(0.24), 2.0, true)
	draw_arc(center, radius - 3.0, PI * 1.15, PI * 1.75, 12, fill.lightened(0.25), 1.5, true)
	var symbol: String = look.symbol
	if symbol.is_empty():
		var icon_size := Vector2.ONE * radius * 1.5
		draw_texture_rect(CHECK_ICON, Rect2(center - icon_size / 2.0, icon_size), false)
		return
	var font_size := int(radius * 1.3)
	var text_size := SYMBOL_FONT.get_string_size(symbol, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var baseline := center.y + (SYMBOL_FONT.get_ascent(font_size) - SYMBOL_FONT.get_descent(font_size)) / 2.0
	draw_string(SYMBOL_FONT, Vector2(center.x - text_size.x / 2.0, baseline), symbol,
			HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, look.ink)

