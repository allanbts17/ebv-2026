class_name ChoiceCard
extends Button
## Tarjeta táctil de «Escoge la mejor opción». Su estado se reconoce por color y por texto.

enum State { NORMAL, WRONG, CORRECT, HINTED }

const STATE_LOOKS := {
	State.NORMAL: {"colors": TriviaPalette.NEUTRAL, "status": ""},
	State.WRONG: {"colors": TriviaPalette.ERROR, "status": "No es esta"},
	State.CORRECT: {"colors": TriviaPalette.SUCCESS, "status": "¡Esta es!"},
	State.HINTED: {"colors": TriviaPalette.HELP, "status": "Toca esta tarjeta"},
}

var state: State = State.NORMAL

@onready var _option_label: Label = %OptionText
@onready var _status_label: Label = %StatusText


func setup(option_text: String) -> void:
	_option_label.text = option_text
	set_state(State.NORMAL)


func set_state(new_state: State) -> void:
	state = new_state
	var look: Dictionary = STATE_LOOKS[new_state]
	var colors: Dictionary = look.colors
	TriviaPalette.apply_to_button(self, colors.fill, colors.border)
	_status_label.text = look.status
	_status_label.add_theme_color_override("font_color", colors.border)
	_status_label.visible = not String(look.status).is_empty()
