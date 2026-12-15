class_name PairingItem
extends Button
## Elemento táctil de una columna del Pareo. Su estado se lee en el texto y se refuerza con color.
## Las dos mitades de una pareja muestran el mismo número.

enum State { NORMAL, SELECTED, PAIRED, WRONG, CORRECT, HINTED }

## Tonos de relleno para distinguir parejas formadas; el número las identifica.
## Evitan el verde, rojo, amarillo y azul de los estados de acierto, error, ayuda y elección.
const PAIR_FILLS: Array[Color] = [Color("f8dcc0"), Color("e6d6ef"), Color("d5dde8"), Color("eadbb8")]
const STATE_LOOKS := {
	State.NORMAL: {"colors": TriviaPalette.NEUTRAL, "status": ""},
	State.SELECTED: {"colors": TriviaPalette.SELECTED, "status": "Elegido: toca su pareja"},
	State.PAIRED: {"colors": TriviaPalette.NEUTRAL, "status": "Pareja %d"},
	State.WRONG: {"colors": TriviaPalette.ERROR, "status": "Pareja %d: no van juntos"},
	State.CORRECT: {"colors": TriviaPalette.SUCCESS, "status": "Pareja %d: ¡bien!"},
	State.HINTED: {"colors": TriviaPalette.HELP, "status": "Ayuda: forma la pareja %d"},
}

## Índice del elemento en su columna de datos (no su posición en pantalla).
var item_index: int = -1
var state: State = State.NORMAL
var pair_number: int = 0

@onready var _item_label: Label = %ItemText
@onready var _status_label: Label = %StatusText


func setup(index: int, item_text: String) -> void:
	item_index = index
	_item_label.text = item_text
	set_state(State.NORMAL)


## `number` es el número visible de la pareja (desde 1); se ignora en NORMAL y SELECTED.
func set_state(new_state: State, number: int = 0) -> void:
	state = new_state
	pair_number = number
	var look: Dictionary = STATE_LOOKS[new_state]
	var colors: Dictionary = look.colors
	TriviaPalette.apply_to_button(self, _fill_for(new_state, colors), colors.border)
	var status: String = look.status
	_status_label.text = status % number if status.contains("%d") else status
	_status_label.add_theme_color_override("font_color", colors.border)
	_status_label.visible = not status.is_empty()


func _fill_for(new_state: State, colors: Dictionary) -> Color:
	if new_state == State.PAIRED:
		return PAIR_FILLS[(pair_number - 1) % PAIR_FILLS.size()]
	return colors.fill
