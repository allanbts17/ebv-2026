class_name SceneTarget
extends Button
## Zona táctil sobre la ilustración de «Encuentra en la escena». Sin marcar es invisible para no
## delatar el objetivo. Los demás estados se leen en la etiqueta y se refuerzan con color.
## La misma escena sirve para marcar dónde tocó el niño al equivocarse.

enum State { HIDDEN, FOUND, HINTED, MISSED }

const STATE_LOOKS := {
	State.HIDDEN: {"colors": {}, "status": ""},
	State.FOUND: {"colors": TriviaPalette.SUCCESS, "status": "Hallazgo: %s"},
	State.HINTED: {"colors": TriviaPalette.HELP, "status": "Toca aquí"},
	State.MISSED: {"colors": TriviaPalette.ERROR, "status": "Aquí no"},
}
## Opacidad del relleno para que la ilustración se siga viendo debajo de la marca.
const FILL_ALPHA := 0.35

## Índice del objetivo en los datos; NONE para la marca de error.
var target_index: int = SceneSearchProgress.NONE
var target_name: String = ""
var state: State = State.HIDDEN

@onready var _tag: PanelContainer = %Tag
@onready var _status_label: Label = %StatusText


func setup(index: int, name_text: String) -> void:
	target_index = index
	target_name = name_text
	set_state(State.HIDDEN)


func set_state(new_state: State) -> void:
	state = new_state
	var look: Dictionary = STATE_LOOKS[new_state]
	var status: String = look.status
	_status_label.text = status % target_name if status.contains("%s") else status
	_tag.visible = not status.is_empty()
	_apply_colors(look.colors)


func _apply_colors(colors: Dictionary) -> void:
	var ring: StyleBox = StyleBoxEmpty.new()
	if not colors.is_empty():
		var fill: Color = colors.fill
		ring = TriviaPalette.make_box(Color(fill, FILL_ALPHA), colors.border)
		_tag.add_theme_stylebox_override("panel", TriviaPalette.make_box(fill, colors.border, 8.0))
		_status_label.add_theme_color_override("font_color", colors.border)
	for style_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(style_name, ring)
