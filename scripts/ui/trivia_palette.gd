class_name TriviaPalette
extends RefCounted
## Colores y cajas compartidos por las tarjetas y paneles de trivia.
## Cada estado lleva su propio texto en la escena que lo usa; el color solo lo refuerza.

const BROWN := Color("7a4a22")
const NEUTRAL := {"fill": Color("fff8ea"), "border": BROWN}
const NEUTRAL_HOVER_FILL := Color("fdebc8")
const SUCCESS := {"fill": Color("d8efd3"), "border": Color("2e7d32")}
const ERROR := {"fill": Color("f6d5cf"), "border": Color("b23a2a")}
const HELP := {"fill": Color("fff1b8"), "border": Color("c99a00")}
const SELECTED := {"fill": Color("dbe8f7"), "border": Color("2f6db5")}

const BORDER_WIDTH := 4
const CORNER_RADIUS := 18


static func make_box(fill: Color, border: Color, content_margin: float = -1.0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(BORDER_WIDTH)
	box.set_corner_radius_all(CORNER_RADIUS)
	if content_margin >= 0.0:
		box.set_content_margin_all(content_margin)
	return box


## Aplica la misma caja a todos los estados de un botón para que el color no dependa del ratón.
static func apply_to_button(button: Button, fill: Color, border: Color) -> void:
	var box := make_box(fill, border)
	for style_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(style_name, box)
	if fill == NEUTRAL.fill:
		button.add_theme_stylebox_override("hover", make_box(NEUTRAL_HOVER_FILL, border))
