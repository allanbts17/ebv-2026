class_name TriviaPalette
extends RefCounted
## Estados de las tarjetas y paneles de los retos con los colores aprobados (UiPalette).
## Cada estado lleva su propio texto o ícono en la escena que lo usa; el color solo lo refuerza.
## Cada look tiene `fill`, `border`, `text` y `card` (el SVG aprobado de la tarjeta).

const INK := UiPalette.INK
## Alias histórico del texto principal.
const BROWN := UiPalette.INK

const NEUTRAL := {
	"fill": UiPalette.CARDS.normal.fill, "border": UiPalette.CARDS.normal.edge,
	"text": UiPalette.CARDS.normal.text, "card": "res://assets/ui/cards/normal.svg",
}
const SELECTED := {
	"fill": UiPalette.CARDS.selected.fill, "border": UiPalette.CARDS.selected.edge,
	"text": UiPalette.CARDS.selected.text, "card": "res://assets/ui/cards/selected.svg",
}
const SUCCESS := {
	"fill": UiPalette.CARDS.correct.fill, "border": UiPalette.CARDS.correct.edge,
	"text": UiPalette.CARDS.correct.text, "card": "res://assets/ui/cards/correct.svg",
}
const ERROR := {
	"fill": UiPalette.CARDS.wrong.fill, "border": UiPalette.CARDS.wrong.edge,
	"text": UiPalette.CARDS.wrong.text, "card": "res://assets/ui/cards/wrong.svg",
}
const HELP := {
	"fill": UiPalette.CARDS.help.fill, "border": UiPalette.CARDS.help.edge,
	"text": UiPalette.CARDS.help.text, "card": "res://assets/ui/cards/help.svg",
}
## Tonos oscuros para marcas de estado (círculo con ✓ o !) sobre fondos claros.
const MARK_CORRECT := UiPalette.BUTTONS.green.top
const MARK_WRONG := UiPalette.BUTTONS.coral.bottom
const MARK_SELECTED := UiPalette.FOCUS

const BORDER_WIDTH := 3
const CORNER_RADIUS := 22

## Márgenes de nueve segmentos de los SVG de tarjeta importados a escala 1,5 (420 × 108):
## las esquinas (radio 15 en el SVG) y el relieve inferior no se deforman al estirar.
const CARD_TEXTURE_MARGINS := {"left": 26.0, "top": 26.0, "right": 26.0, "bottom": 33.0}
## Márgenes del contenido: el relieve inferior ocupa unos 6 px.
const CARD_CONTENT_MARGINS := {"left": 16.0, "top": 10.0, "right": 16.0, "bottom": 16.0}
## Al pulsar, la cara de la tarjeta baja como en el prototipo (translateY).
const CARD_PRESS_OFFSET := 3.0

static var _card_cache: Dictionary = {}


static func make_box(fill: Color, border: Color, content_margin: float = -1.0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(BORDER_WIDTH)
	box.set_corner_radius_all(CORNER_RADIUS)
	if content_margin >= 0.0:
		box.set_content_margin_all(content_margin)
	return box


## Caja de nueve segmentos con el SVG aprobado de la tarjeta del estado. `pressed` baja la cara.
static func make_card_box(look: Dictionary, pressed: bool = false) -> StyleBoxTexture:
	var key := "%s|%s" % [look.card, pressed]
	if _card_cache.has(key):
		return _card_cache[key]
	var box := StyleBoxTexture.new()
	box.texture = load(look.card) as Texture2D
	for side: String in CARD_TEXTURE_MARGINS:
		box.set("texture_margin_" + side, CARD_TEXTURE_MARGINS[side])
		box.set("content_margin_" + side, CARD_CONTENT_MARGINS[side])
	if pressed:
		box.expand_margin_top = -CARD_PRESS_OFFSET
		box.content_margin_top += CARD_PRESS_OFFSET
		box.content_margin_bottom -= CARD_PRESS_OFFSET
	_card_cache[key] = box
	return box


## Viste un botón como tarjeta del estado dado: SVG aprobado y color de texto propio.
## Todos los estados del botón usan la misma cara para que el color no dependa del ratón.
static func apply_look(button: Button, look: Dictionary) -> void:
	var face := make_card_box(look)
	for style_name: String in ["normal", "hover", "disabled", "focus"]:
		button.add_theme_stylebox_override(style_name, face)
	button.add_theme_stylebox_override("pressed", make_card_box(look, true))
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color",
			"font_disabled_color", "font_focus_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(color_name, look.text)


## Caja plana con los colores del estado (para paneles y marcas que no son tarjetas).
static func apply_to_button(button: Button, fill: Color, border: Color) -> void:
	var box := make_box(fill, border)
	for style_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(style_name, box)
