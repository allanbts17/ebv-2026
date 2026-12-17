class_name TriviaFeedback
extends PanelContainer
## Panel de respuesta común a todos los formatos: acierto, error con pista y ayuda.
## Cada botón se desactiva al pulsarlo para que un toque repetido no avance dos veces. Además,
## los botones ignoran los toques durante un instante tras aparecer el panel: así el segundo
## toque de un doble toque en el ejercicio no cae en un botón que acaba de aparecer debajo.

signal retry_requested
signal help_requested
signal continue_requested

const PANEL_MARGIN := 24.0
const INPUT_GUARD_SECONDS := 0.35

var _shown_msec: int = 0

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
	_show("¡Correcto!", explanation, TriviaPalette.SUCCESS, [_continue_button])


## `detail` dice qué revisar en esta respuesta (ver TriviaExerciseView.get_error_detail()).
func show_error(hint: String, is_help_available: bool, detail: String = "") -> void:
	var buttons: Array[Button] = [_retry_button]
	if is_help_available:
		buttons.append(_help_button)
	var message := "Pista: %s" % hint
	if not detail.is_empty():
		message = "%s\n%s" % [detail, message]
	_show("Revisa tu respuesta", message, TriviaPalette.ERROR, buttons)


## Cada formato explica cómo seguir la ayuda (ver TriviaExerciseView.get_help_message()).
func show_help(message: String) -> void:
	_show("Ayuda", message, TriviaPalette.HELP, [])


func hide_feedback() -> void:
	visible = false


func _show(title: String, message: String, colors: Dictionary, buttons: Array[Button]) -> void:
	_title_label.text = title
	_title_label.add_theme_color_override("font_color", colors.border)
	_message_label.text = message
	add_theme_stylebox_override("panel", TriviaPalette.make_box(colors.fill, colors.border, PANEL_MARGIN))
	for button: Button in [_retry_button, _help_button, _continue_button]:
		button.visible = button in buttons
		button.disabled = false
	visible = true
	_shown_msec = Time.get_ticks_msec()


## Falso durante el instante que sigue a la aparición del panel.
func is_accepting_input() -> bool:
	return Time.get_ticks_msec() - _shown_msec >= int(INPUT_GUARD_SECONDS * 1000.0)


func _on_button_pressed(button: Button, request: Signal) -> void:
	if button.disabled or not is_accepting_input():
		return
	button.disabled = true
	request.emit()
