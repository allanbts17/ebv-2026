class_name TriviaFeedback
extends PanelContainer
## Panel de respuesta común a todos los formatos: acierto, error con pista y ayuda.
## Cada botón se desactiva al pulsarlo para que un toque repetido no avance dos veces.

signal retry_requested
signal help_requested
signal continue_requested

const SUCCESS_COLORS := {"fill": Color("d8efd3"), "border": Color("2e7d32")}
const ERROR_COLORS := {"fill": Color("f6d5cf"), "border": Color("b23a2a")}
const HELP_COLORS := {"fill": Color("fff1b8"), "border": Color("c99a00")}

@onready var _title_label: Label = %Title
@onready var _message_label: Label = %Message
@onready var _retry_button: Button = %RetryButton
@onready var _help_button: Button = %HelpButton
@onready var _continue_button: Button = %ContinueButton


func _ready() -> void:
	_retry_button.pressed.connect(_on_button_pressed.bind(_retry_button, retry_requested))
	_help_button.pressed.connect(_on_button_pressed.bind(_help_button, help_requested))
	_continue_button.pressed.connect(_on_button_pressed.bind(_continue_button, continue_requested))
	hide_feedback()


func show_success(explanation: String) -> void:
	_show("¡Correcto!", explanation, SUCCESS_COLORS, [_continue_button])


func show_error(hint: String, is_help_available: bool) -> void:
	var buttons: Array[Button] = [_retry_button]
	if is_help_available:
		buttons.append(_help_button)
	_show("Revisa tu respuesta", "Pista: %s" % hint, ERROR_COLORS, buttons)


func show_help() -> void:
	_show("Ayuda", "La respuesta está marcada. Tócala para continuar.", HELP_COLORS, [])


func hide_feedback() -> void:
	visible = false


func _show(title: String, message: String, colors: Dictionary, buttons: Array[Button]) -> void:
	_title_label.text = title
	_title_label.add_theme_color_override("font_color", colors.border)
	_message_label.text = message
	add_theme_stylebox_override("panel", _make_panel_box(colors.fill, colors.border))
	for button: Button in [_retry_button, _help_button, _continue_button]:
		button.visible = button in buttons
		button.disabled = false
	visible = true


func _make_panel_box(fill: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(4)
	box.set_corner_radius_all(18)
	box.set_content_margin_all(24)
	return box


func _on_button_pressed(button: Button, request: Signal) -> void:
	if button.disabled:
		return
	button.disabled = true
	request.emit()
