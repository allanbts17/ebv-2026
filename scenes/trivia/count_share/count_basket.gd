class_name CountBasket
extends PanelContainer
## Canasta de «Cuenta y reparte»: nombre, fichas, contador y estado. Tocar la canasta la elige;
## tocar una de sus fichas la devuelve a la bandeja.

signal chosen
signal token_pressed

enum State { NORMAL, ACTIVE, CORRECT, WRONG, HINTED }

const STATE_LOOKS := {
	State.NORMAL: {"colors": TriviaPalette.NEUTRAL, "status": ""},
	State.ACTIVE: {"colors": TriviaPalette.SELECTED, "status": "elegida"},
	State.CORRECT: {"colors": TriviaPalette.SUCCESS, "status": "bien"},
	State.WRONG: {"colors": TriviaPalette.ERROR, "status": "revisa"},
	State.HINTED: {"colors": TriviaPalette.HELP, "status": "aquí"},
}
const PANEL_MARGIN := 16.0

var state: State = State.NORMAL
var _tokens: Array[CountToken] = []
var _is_interactive: bool = false

@onready var _name_label: Label = %NameText
@onready var _token_flow: HFlowContainer = %Tokens
@onready var _count_label: Label = %CountText
@onready var _status_label: Label = %StatusText


func _ready() -> void:
	gui_input.connect(_on_gui_input)


func setup(basket_name: String) -> void:
	_name_label.text = basket_name


## `status` reemplaza el texto por defecto del estado, como «faltan fichas».
## `hinted_token` señala la última ficha con «quita».
func show_basket(count: int, new_state: State, is_interactive: bool, status: String = "", hinted_token: bool = false) -> void:
	state = new_state
	_is_interactive = is_interactive
	_show_tokens(count, hinted_token)
	_count_label.text = "Llevas %d %s" % [count, "ficha" if count == 1 else "fichas"]
	var look: Dictionary = STATE_LOOKS[new_state]
	var colors: Dictionary = look.colors
	add_theme_stylebox_override("panel", TriviaPalette.make_box(colors.fill, colors.border, PANEL_MARGIN))
	var status_text: String = status if not status.is_empty() else look.status
	_status_label.text = status_text
	_status_label.add_theme_color_override("font_color", colors.border)
	_status_label.visible = not status_text.is_empty()


func get_visible_tokens() -> Array[CountToken]:
	return _tokens.filter(func(token: CountToken) -> bool: return token.visible)


## Reutiliza las fichas y oculta las que sobran: así una ficha no desaparece mientras se toca.
func _show_tokens(count: int, hinted_token: bool) -> void:
	while _tokens.size() < count:
		var token := CountToken.new()
		_token_flow.add_child(token)
		token.pressed.connect(_on_token_pressed)
		_tokens.append(token)
	for index in _tokens.size():
		var token := _tokens[index]
		token.visible = index < count
		token.disabled = not _is_interactive
		var is_hinted := hinted_token and index == count - 1
		token.show_state(CountToken.State.HINTED if is_hinted else CountToken.State.NORMAL, "quita" if is_hinted else "")


func _on_token_pressed() -> void:
	if _is_interactive:
		token_pressed.emit()


func _on_gui_input(event: InputEvent) -> void:
	var mouse_event := event as InputEventMouseButton
	if _is_interactive and mouse_event != null and mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		chosen.emit()
