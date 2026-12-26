class_name CountBasket
extends PanelContainer
## Canasta de «Cuenta y reparte» con los controles del prototipo: nombre, dibujo con sus fichas,
## botones «−» y «+» con el número en medio, contador en palabras y estado. La ayuda resalta el
## botón que conviene tocar.

signal add_requested
signal remove_requested

enum State { NORMAL, CORRECT, WRONG, HINTED }

const STATE_LOOKS := {
	State.NORMAL: {"colors": {}, "status": ""},
	State.CORRECT: {"colors": TriviaPalette.SUCCESS, "status": ""},
	State.WRONG: {"colors": TriviaPalette.ERROR, "status": ""},
	State.HINTED: {"colors": TriviaPalette.HELP, "status": ""},
}
const PANEL_MARGIN := 16.0
const SCENE_STYLE := &"ScenePanel"

enum Hint { NONE, ADD, REMOVE }

var state: State = State.NORMAL
var hint: Hint = Hint.NONE

@onready var _name_label: Label = %NameText
@onready var _tokens: BasketTokens = %Tokens
@onready var _minus_button: Button = %MinusButton
@onready var _plus_button: Button = %PlusButton
@onready var _number_label: Label = %NumberText
@onready var _count_label: Label = %CountText
@onready var _status_label: Label = %StatusText


func _ready() -> void:
	_minus_button.pressed.connect(remove_requested.emit)
	_plus_button.pressed.connect(add_requested.emit)
	for button: Button in [_minus_button, _plus_button]:
		JuiceFx.attach_button_feel(button)


func setup(basket_name: String) -> void:
	_name_label.text = basket_name


## `status` reemplaza el texto por defecto del estado, como «faltan fichas». `can_add` es falso
## cuando ya no quedan fichas para poner.
func show_basket(count: int, new_state: State, is_interactive: bool, can_add: bool,
		status: String = "", new_hint: Hint = Hint.NONE) -> void:
	state = new_state
	hint = new_hint
	_tokens.count = count
	_number_label.text = str(count)
	_count_label.text = "Llevas %d %s" % [count, "ficha" if count == 1 else "fichas"]
	_minus_button.disabled = not is_interactive or count == 0
	_plus_button.disabled = not is_interactive or not can_add
	_minus_button.theme_type_variation = &"GoldButton" if new_hint == Hint.REMOVE else &"BlueButton"
	_plus_button.theme_type_variation = &"GoldButton" if new_hint == Hint.ADD else &"BlueButton"
	var look: Dictionary = STATE_LOOKS[new_state]
	_apply_panel(look.colors)
	var status_text: String = status if not status.is_empty() else look.status
	_status_label.text = status_text
	_status_label.visible = not status_text.is_empty()


## La canasta recibe o entrega una ficha.
func play_change() -> void:
	AudioManager.play_sfx(&"basket_catch")
	JuiceFx.squash(_tokens)


## Centro de las fichas, en la pantalla.
func get_tokens_center() -> Vector2:
	return _tokens.get_global_rect().get_center()


func get_minus_button() -> Button:
	return _minus_button


func get_plus_button() -> Button:
	return _plus_button


func _apply_panel(colors: Dictionary) -> void:
	if colors.is_empty():
		remove_theme_stylebox_override("panel")
		theme_type_variation = SCENE_STYLE
		_status_label.add_theme_color_override("font_color", UiPalette.INK)
		return
	add_theme_stylebox_override("panel", TriviaPalette.make_box(colors.fill, colors.border, PANEL_MARGIN))
	_status_label.add_theme_color_override("font_color", colors.text)
