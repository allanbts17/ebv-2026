class_name InfoDialog
extends Control
## Aviso modal sobre la pantalla (los <dialog> de los prototipos): ilustración opcional, título,
## texto, un control opcional debajo del texto (el sello de una zona) y un botón para cerrar, o
## varias acciones (`open_choices`). Oscurece y bloquea lo que hay debajo. Durante un instante tras
## abrirse ignora los botones, para que el segundo toque de un doble toque no lo cierre sin leerlo.

## El niño lo cerró con cualquiera de sus botones. Se emite antes de ejecutar la acción elegida.
signal closed


## Un botón de `open_choices`. Sin `action`, solo cierra el aviso.
class Choice:
	var text: String
	var look: FooterAction.Look
	var action: Callable

	func _init(choice_text: String, choice_look: FooterAction.Look, choice_action := Callable()) -> void:
		text = choice_text
		look = choice_look
		action = choice_action


const CLOSE_GUARD_MSEC := 350

var _opened_at_msec: int = 0
var _choice_buttons: Array[FooterAction] = []

@onready var _card: Control = find_child("Card")
@onready var _image: TextureRect = %Image
@onready var _title_label: Label = %TitleLabel
@onready var _text_label: Label = %TextLabel
@onready var _extra: CenterContainer = %Extra
@onready var _close_button: Button = %CloseButton
@onready var _choices: VBoxContainer = %Choices


func _ready() -> void:
	visible = false
	_close_button.pressed.connect(_on_close_pressed)
	JuiceFx.attach_button_feel(_close_button)


## `extra` pasa a ser del aviso y se libera al volver a abrirlo.
func open(title: String, text: String, button_text: String, image: Texture2D = null, extra: Control = null) -> void:
	_show_content(title, text, image, extra)
	_close_button.text = button_text
	_set_choices([])


## Aviso con varias acciones, una debajo de otra y la principal primero.
func open_choices(title: String, text: String, choices: Array[Choice], image: Texture2D = null, extra: Control = null) -> void:
	_show_content(title, text, image, extra)
	_set_choices(choices)


func _show_content(title: String, text: String, image: Texture2D, extra: Control) -> void:
	for child in _extra.get_children():
		_extra.remove_child(child)
		child.queue_free()
	if extra != null:
		_extra.add_child(extra)
	_extra.visible = extra != null
	_title_label.text = title
	_text_label.text = text
	_image.texture = image
	_image.visible = image != null
	_opened_at_msec = Time.get_ticks_msec()
	visible = true
	JuiceFx.fade_in(self, 0.0, 0.16)
	JuiceFx.pop_in(_card, 0.0, 0.26, 0.9)
	AudioManager.play_sfx(&"ui_open")


## Cierra sin avisar, al cambiar de pantalla.
func dismiss() -> void:
	visible = false


func is_open() -> bool:
	return visible


func get_title() -> String:
	return _title_label.text


func get_text() -> String:
	return _text_label.text


## El control que acompaña al texto, o nulo.
func get_extra() -> Control:
	return _extra.get_child(0) as Control if _extra.get_child_count() > 0 else null


func get_close_button() -> Button:
	return _close_button


## Los botones de `open_choices`, en orden.
func get_choice_buttons() -> Array[FooterAction]:
	return _choice_buttons


func _set_choices(choices: Array[Choice]) -> void:
	for button in _choice_buttons:
		_choices.remove_child(button)
		button.queue_free()
	_choice_buttons.clear()
	for choice in choices:
		var button := FooterAction.new()
		button.set_look(choice.look)
		button.set_display_title(true, 34 if choice.look == FooterAction.Look.GOLD else 28)
		button.set_texts(choice.text, "")
		button.pressed.connect(_on_choice_pressed.bind(choice.action))
		_choices.add_child(button)
		_choice_buttons.append(button)
	_choices.visible = not choices.is_empty()
	_close_button.visible = choices.is_empty()


func _on_close_pressed() -> void:
	_close()


func _on_choice_pressed(action: Callable) -> void:
	if _close() and action.is_valid():
		action.call()


func _close() -> bool:
	if not visible or Time.get_ticks_msec() - _opened_at_msec < CLOSE_GUARD_MSEC:
		return false
	visible = false
	AudioManager.play_sfx(&"ui_close")
	closed.emit()
	return true
