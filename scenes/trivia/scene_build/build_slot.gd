class_name BuildSlot
extends Button
## Lugar táctil de «Arma la escena» sobre la ilustración base. Vacío muestra su número; con una
## pieza, la dibuja en su zona real. El estado se lee en la etiqueta y se refuerza con color.

enum State { EMPTY, TARGETABLE, FILLED, CORRECT, WRONG, HINTED }

const EMPTY_COLORS := {"fill": Color("fffdf6"), "border": Color("c9b18f")}
const STATE_LOOKS := {
	State.EMPTY: {"colors": EMPTY_COLORS, "status": ""},
	## Hay una pieza elegida: el lugar invita a tocarlo.
	State.TARGETABLE: {"colors": TriviaPalette.SELECTED, "status": ""},
	State.FILLED: {"colors": {}, "status": ""},
	State.CORRECT: {"colors": TriviaPalette.SUCCESS, "status": "bien"},
	State.WRONG: {"colors": TriviaPalette.ERROR, "status": "revisa"},
	State.HINTED: {"colors": TriviaPalette.HELP, "status": "aquí"},
}
## Opacidad del relleno para que la ilustración se vea debajo.
const FILL_ALPHA := 0.45

var slot_index: int = -1
var state: State = State.EMPTY
var shown_piece: Texture2D = null

@onready var _piece_image: TextureRect = %PieceImage
@onready var _number_label: Label = %NumberText
@onready var _tag: PanelContainer = %Tag
@onready var _status_label: Label = %StatusText


func setup(index: int) -> void:
	slot_index = index
	_number_label.text = str(index + 1)
	show_state(State.EMPTY)


## `piece` es el dibujo de la pieza colocada, o null si el lugar está vacío.
func show_state(new_state: State, piece: Texture2D = null) -> void:
	state = new_state
	shown_piece = piece
	_piece_image.texture = piece
	_piece_image.visible = piece != null
	_number_label.visible = piece == null
	var look: Dictionary = STATE_LOOKS[new_state]
	var status: String = look.status
	_status_label.text = status
	_tag.visible = not status.is_empty()
	_apply_colors(look.colors)


## `touch_rect` es la zona táctil (agrandada si hace falta) y `piece_rect`, la zona real de la
## pieza; ambas en coordenadas del padre.
func place(touch_rect: Rect2, piece_rect: Rect2) -> void:
	position = touch_rect.position
	size = touch_rect.size
	_piece_image.position = piece_rect.position - touch_rect.position
	_piece_image.size = piece_rect.size


func _apply_colors(colors: Dictionary) -> void:
	var ring: StyleBox = StyleBoxEmpty.new()
	if not colors.is_empty():
		var fill: Color = colors.fill
		ring = TriviaPalette.make_box(Color(fill, FILL_ALPHA), colors.border)
		_tag.add_theme_stylebox_override("panel", TriviaPalette.make_box(fill, colors.border, 6.0))
		_status_label.add_theme_color_override("font_color", colors.border)
		_number_label.add_theme_color_override("font_color", colors.border)
	for style_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(style_name, ring)
