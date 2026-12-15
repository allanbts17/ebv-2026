class_name OrderBox
extends Button
## Ficha o casilla de los formatos que colocan fichas, incluida la bandeja de «Arma la escena».
## Muestra un dibujo opcional, un texto (una letra, el pie de una viñeta o el nombre de una pieza)
## y, debajo, un estado breve.

enum State { EMPTY, FILLED, USED, CORRECT, WRONG, HINTED, SELECTED }

const EMPTY_COLORS := {"fill": Color("fffdf6"), "border": Color("c9b18f")}
const USED_COLORS := {"fill": Color("eadfca"), "border": Color("d8c6a8")}
const STATE_LOOKS := {
	State.EMPTY: {"colors": EMPTY_COLORS, "status": ""},
	State.FILLED: {"colors": TriviaPalette.NEUTRAL, "status": ""},
	## Ficha que ya está en una casilla: su hueco queda en la bandeja.
	State.USED: {"colors": USED_COLORS, "status": ""},
	State.CORRECT: {"colors": TriviaPalette.SUCCESS, "status": "bien"},
	State.WRONG: {"colors": TriviaPalette.ERROR, "status": "revisa"},
	State.HINTED: {"colors": TriviaPalette.HELP, "status": ""},
	## Pieza elegida en la bandeja, a la espera de que se toque su lugar.
	State.SELECTED: {"colors": TriviaPalette.SELECTED, "status": "elegida"},
}

var state: State = State.EMPTY
var shown_text: String = ""

@onready var _image: TextureRect = %ItemImage
@onready var _text_label: Label = %ItemText
@onready var _status_label: Label = %StatusText


func setup(box_size: Vector2, font_size: int) -> void:
	custom_minimum_size = box_size
	_text_label.add_theme_font_size_override("font_size", font_size)
	show_state(State.EMPTY)


## `status` reemplaza el texto por defecto del estado; HINTED lo necesita («aquí», «toca»).
## En una casilla vacía, `text` es una guía discreta, como el número de la posición.
func show_state(new_state: State, text: String = "", image: Texture2D = null, status: String = "") -> void:
	state = new_state
	shown_text = text
	var look: Dictionary = STATE_LOOKS[new_state]
	var colors: Dictionary = look.colors
	TriviaPalette.apply_to_button(self, colors.fill, colors.border)
	_image.texture = image
	_image.visible = image != null
	_text_label.text = text
	if new_state == State.EMPTY:
		_text_label.add_theme_color_override("font_color", colors.border)
	else:
		_text_label.remove_theme_color_override("font_color")
	var status_text: String = status if not status.is_empty() else look.status
	_status_label.text = status_text
	_status_label.add_theme_color_override("font_color", colors.border)
	_status_label.visible = not status_text.is_empty()
