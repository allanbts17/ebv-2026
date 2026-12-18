class_name InfoDialog
extends Control
## Aviso modal sobre la pantalla (los <dialog> de los prototipos): ilustración opcional, título,
## texto, un control opcional debajo del texto (el fragmento de una pista) y un botón para cerrar. Oscurece y bloquea lo que hay debajo. Durante un instante tras
## abrirse ignora el botón, para que el segundo toque de un doble toque no lo cierre sin leerlo.

signal closed

const CLOSE_GUARD_MSEC := 350

var _opened_at_msec: int = 0

@onready var _image: TextureRect = %Image
@onready var _title_label: Label = %TitleLabel
@onready var _text_label: Label = %TextLabel
@onready var _extra: CenterContainer = %Extra
@onready var _close_button: Button = %CloseButton


func _ready() -> void:
	visible = false
	_close_button.pressed.connect(_on_close_pressed)


## `extra` pasa a ser del aviso y se libera al volver a abrirlo.
func open(title: String, text: String, button_text: String, image: Texture2D = null, extra: Control = null) -> void:
	for child in _extra.get_children():
		_extra.remove_child(child)
		child.queue_free()
	if extra != null:
		_extra.add_child(extra)
	_extra.visible = extra != null
	_title_label.text = title
	_text_label.text = text
	_close_button.text = button_text
	_image.texture = image
	_image.visible = image != null
	_opened_at_msec = Time.get_ticks_msec()
	visible = true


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


func _on_close_pressed() -> void:
	if Time.get_ticks_msec() - _opened_at_msec < CLOSE_GUARD_MSEC:
		return
	visible = false
	closed.emit()
