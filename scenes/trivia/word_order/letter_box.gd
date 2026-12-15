class_name LetterBox
extends Button
## Ficha o casilla de «Ordena la palabra». Muestra una letra grande y, debajo, un estado breve.

enum State { EMPTY, LETTER, USED, CORRECT, WRONG, HINTED }

const EMPTY_COLORS := {"fill": Color("fffdf6"), "border": Color("c9b18f")}
const USED_COLORS := {"fill": Color("eadfca"), "border": Color("d8c6a8")}
const STATE_LOOKS := {
	State.EMPTY: {"colors": EMPTY_COLORS, "status": ""},
	State.LETTER: {"colors": TriviaPalette.NEUTRAL, "status": ""},
	## Ficha que ya está en una casilla: su hueco queda en la bandeja.
	State.USED: {"colors": USED_COLORS, "status": ""},
	State.CORRECT: {"colors": TriviaPalette.SUCCESS, "status": "bien"},
	State.WRONG: {"colors": TriviaPalette.ERROR, "status": "revisa"},
	State.HINTED: {"colors": TriviaPalette.HELP, "status": ""},
}

var state: State = State.EMPTY
var letter: String = ""

@onready var _letter_label: Label = %LetterText
@onready var _status_label: Label = %StatusText


func setup(box_size: Vector2) -> void:
	custom_minimum_size = box_size
	show_state(State.EMPTY)


## `status` reemplaza el texto por defecto del estado; HINTED lo necesita («aquí», «toca»).
func show_state(new_state: State, shown_letter: String = "", status: String = "") -> void:
	state = new_state
	letter = shown_letter
	var look: Dictionary = STATE_LOOKS[new_state]
	var colors: Dictionary = look.colors
	TriviaPalette.apply_to_button(self, colors.fill, colors.border)
	_letter_label.text = shown_letter
	var status_text: String = status if not status.is_empty() else look.status
	_status_label.text = status_text
	_status_label.add_theme_color_override("font_color", colors.border)
	_status_label.visible = not status_text.is_empty()
