class_name TriviaFeedback
extends PanelContainer
## Panel de respuesta común a todos los formatos, siempre visible bajo el reto: orienta antes
## de responder, muestra la pista tras un error, explica la ayuda y celebra el acierto. Cada
## estado tiene título, símbolo y color propios; el texto basta para entenderlo.

enum State { NEUTRAL, WRONG, HELP, CORRECT }

const LOOKS := {
	State.NEUTRAL: {"fill": UiPalette.CREAM, "border": UiPalette.PAPER_EDGE, "text": UiPalette.INK,
			"badge": StateBadge.Kind.NEUTRAL},
	State.WRONG: {"fill": UiPalette.CARDS.wrong.fill, "border": UiPalette.CARDS.wrong.edge,
			"text": UiPalette.CARDS.wrong.text, "badge": StateBadge.Kind.WRONG},
	State.HELP: {"fill": UiPalette.CARDS.help.fill, "border": UiPalette.CARDS.help.edge,
			"text": UiPalette.CARDS.help.text, "badge": StateBadge.Kind.HELP},
	State.CORRECT: {"fill": UiPalette.CARDS.correct.fill, "border": UiPalette.CARDS.correct.edge,
			"text": UiPalette.CARDS.correct.text, "badge": StateBadge.Kind.CORRECT},
}
## Ánimo que reemplaza a la pista cuando el reto no la lleva.
const ENCOURAGEMENT := "¡Casi! Piénsalo con calma."
## Un aviso largo usa letra más pequeña para no quitarle sitio al reto.
const LONG_MESSAGE_CHARS := 60
const LONG_MESSAGE_SIZE := 28
const PANEL_RADIUS := 26
const PANEL_MARGIN := 18.0

var state: State = State.NEUTRAL

@onready var _badge: StateBadge = %Badge
@onready var _title_label: Label = %Title
@onready var _message_label: Label = %Message


## Antes de responder: cómo se juega el formato.
func show_intro(message: String) -> void:
	_show(State.NEUTRAL, "¡Observa con atención!", message)


## Tras un cambio en el reto, cuando el niño sigue armando su respuesta.
func show_neutral(message: String) -> void:
	_show(State.NEUTRAL, "¡Sigue explorando!", message)


## `detail` dice qué revisar en esta respuesta (ver TriviaExerciseView.get_error_detail()). La
## pista es opcional: sin ella queda solo el detalle o, si tampoco hay, un mensaje de ánimo.
func show_error(hint: String, detail: String = "") -> void:
	var lines := PackedStringArray()
	for text: String in [detail.strip_edges(), hint.strip_edges()]:
		if not text.is_empty():
			lines.append(text)
	if lines.is_empty():
		lines.append(ENCOURAGEMENT)
	_show(State.WRONG, "¡Inténtalo otra vez!", "\n".join(lines))


## Cada formato explica cómo seguir la ayuda (ver TriviaExerciseView.get_help_message()).
func show_help(message: String) -> void:
	_show(State.HELP, "Una pequeña ayuda", message)


func show_success(explanation: String) -> void:
	_show(State.CORRECT, "¡Muy bien!", explanation)


func get_title() -> String:
	return _title_label.text


func get_message() -> String:
	return _message_label.text


func _show(new_state: State, title: String, message: String) -> void:
	if new_state != state and is_inside_tree():
		JuiceFx.pop_in(self, 0.0, 0.2, 0.96)
	state = new_state
	var look: Dictionary = LOOKS[new_state]
	var box := StyleBoxFlat.new()
	box.bg_color = look.fill
	box.border_color = look.border
	box.set_border_width_all(3)
	box.set_corner_radius_all(PANEL_RADIUS)
	box.set_content_margin_all(PANEL_MARGIN)
	box.shadow_color = Color(look.border, 0.40)
	box.shadow_size = 1
	box.shadow_offset = Vector2(0, 4)
	add_theme_stylebox_override("panel", box)
	_badge.kind = look.badge
	_title_label.text = title
	_message_label.text = message
	_message_label.remove_theme_font_size_override("font_size")
	if message.length() > LONG_MESSAGE_CHARS:
		_message_label.add_theme_font_size_override("font_size", LONG_MESSAGE_SIZE)
	for label: Label in [_title_label, _message_label]:
		label.add_theme_color_override("font_color", look.text)

