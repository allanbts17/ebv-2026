class_name ChoiceCard
extends Button
## Tarjeta táctil de «Escoge la mejor opción». Su estado se reconoce por color y por texto.

enum State { NORMAL, WRONG, CORRECT, HINTED }

const STATE_LOOKS := {
	State.NORMAL: {"fill": Color("fff8ea"), "border": Color("7a4a22"), "status": ""},
	State.WRONG: {"fill": Color("f6d5cf"), "border": Color("b23a2a"), "status": "No es esta"},
	State.CORRECT: {"fill": Color("d8efd3"), "border": Color("2e7d32"), "status": "¡Esta es!"},
	State.HINTED: {"fill": Color("fff1b8"), "border": Color("c99a00"), "status": "Toca esta tarjeta"},
}
const BORDER_WIDTH := 4
const CORNER_RADIUS := 18

var state: State = State.NORMAL

@onready var _option_label: Label = %OptionText
@onready var _status_label: Label = %StatusText


func setup(option_text: String) -> void:
	_option_label.text = option_text
	set_state(State.NORMAL)


func set_state(new_state: State) -> void:
	state = new_state
	var look: Dictionary = STATE_LOOKS[new_state]
	var box := _make_box(look.fill, look.border)
	for style_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(style_name, box)
	if new_state == State.NORMAL:
		add_theme_stylebox_override("hover", _make_box(Color("fdebc8"), look.border))
	_status_label.text = look.status
	_status_label.add_theme_color_override("font_color", look.border)
	_status_label.visible = not String(look.status).is_empty()


func _make_box(fill: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(BORDER_WIDTH)
	box.set_corner_radius_all(CORNER_RADIUS)
	return box
