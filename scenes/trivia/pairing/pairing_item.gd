class_name PairingItem
extends Button
## Tarjeta táctil de una columna del Pareo. Su estado se lee en el texto y se refuerza con color.
## Las dos tarjetas de una pareja unida muestran el mismo número.

enum State { NORMAL, SELECTED, JOINED, WRONG, HINTED }

const STATE_LOOKS := {
	State.NORMAL: {"colors": TriviaPalette.NEUTRAL, "status": ""},
	State.SELECTED: {"colors": TriviaPalette.SELECTED, "status": "Elegida: toca su pareja"},
	State.JOINED: {"colors": TriviaPalette.SUCCESS, "status": "Pareja %d: ¡unidas!"},
	State.WRONG: {"colors": TriviaPalette.ERROR, "status": "No van juntas"},
	State.HINTED: {"colors": TriviaPalette.HELP, "status": "Ayuda: une esta pareja"},
}

## Índice de la tarjeta en su columna de datos (no su posición en pantalla).
var item_index: int = -1
var state: State = State.NORMAL
var pair_number: int = 0

@onready var _item_label: Label = %ItemText
@onready var _status_label: Label = %StatusText


func setup(index: int, item_text: String) -> void:
	item_index = index
	_item_label.text = item_text
	set_state(State.NORMAL)


## `number` es el número visible de la pareja (desde 1); solo se usa en JOINED.
func set_state(new_state: State, number: int = 0) -> void:
	state = new_state
	pair_number = number
	var look: Dictionary = STATE_LOOKS[new_state]
	var colors: Dictionary = look.colors
	TriviaPalette.apply_to_button(self, colors.fill, colors.border)
	var status: String = look.status
	_status_label.text = status % number if status.contains("%d") else status
	_status_label.add_theme_color_override("font_color", colors.border)
	_status_label.visible = not status.is_empty()
