class_name CountToken
extends Button
## Ficha redonda de «Cuenta y reparte». En la bandeja, un hueco vacío conserva su lugar.
## Una ficha señalada por la ayuda muestra una palabra breve («toca», «quita»).

enum State { NORMAL, HOLE, HINTED }

const TOKEN_SIZE := 64.0
const TOKEN_COLORS := {"fill": Color("e8a83c"), "border": Color("7a4a22")}
const HOLE_COLORS := {"fill": Color("eadfca"), "border": Color("d8c6a8")}
const STATE_COLORS := {
	State.NORMAL: TOKEN_COLORS,
	State.HOLE: HOLE_COLORS,
	State.HINTED: TriviaPalette.HELP,
}

var state: State = State.NORMAL


func _init() -> void:
	custom_minimum_size = Vector2(TOKEN_SIZE, TOKEN_SIZE)
	focus_mode = Control.FOCUS_NONE
	add_theme_font_size_override("font_size", 18)
	add_theme_color_override("font_color", TriviaPalette.BROWN)
	add_theme_color_override("font_disabled_color", TriviaPalette.BROWN)
	show_state(State.NORMAL)


func show_state(new_state: State, word: String = "") -> void:
	state = new_state
	text = word
	var colors: Dictionary = STATE_COLORS[new_state]
	var box := TriviaPalette.make_box(colors.fill, colors.border)
	box.set_corner_radius_all(int(TOKEN_SIZE / 2.0))
	for style_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(style_name, box)
