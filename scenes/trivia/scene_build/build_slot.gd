class_name BuildSlot
extends Button
## Lugar táctil de «Arma la escena» sobre la ilustración base. Vacío se ve punteado con su
## número; con una pieza, la dibuja en su zona real. El estado se lee en la etiqueta y se refuerza
## con color (OverlayZoneStyle).

enum State { EMPTY, TARGETABLE, FILLED, CORRECT, WRONG, HINTED }

const STATE_LOOKS := {
	State.EMPTY: {"zone": OverlayZoneStyle.Kind.EMPTY, "status": ""},
	## Hay una pieza elegida: el lugar invita a tocarlo.
	State.TARGETABLE: {"zone": OverlayZoneStyle.Kind.TARGETABLE, "status": ""},
	State.FILLED: {"zone": OverlayZoneStyle.Kind.NONE, "status": ""},
	State.CORRECT: {"zone": OverlayZoneStyle.Kind.CORRECT, "status": "bien"},
	State.WRONG: {"zone": OverlayZoneStyle.Kind.WRONG, "status": "revisa"},
	State.HINTED: {"zone": OverlayZoneStyle.Kind.HINT, "status": "aquí"},
}

var slot_index: int = -1
var state: State = State.EMPTY
var shown_piece: Texture2D = null
var _own_area := Rect2()
var _all_areas: Array[Rect2] = []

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
	OverlayZoneStyle.apply(self, look.zone)
	OverlayZoneStyle.style_tag(_tag, _status_label, look.zone)
	_number_label.add_theme_color_override("font_color", OverlayZoneStyle.text_color(look.zone))


## `touch_rect` es la zona táctil (agrandada si hace falta) y `piece_rect`, la zona real de la
## pieza; ambas en coordenadas del padre.
func place(touch_rect: Rect2, piece_rect: Rect2) -> void:
	position = touch_rect.position
	size = touch_rect.size
	_piece_image.position = piece_rect.position - touch_rect.position
	_piece_image.size = piece_rect.size


## Zonas reales, en coordenadas del padre: la propia y las de todas. Un toque en la zona real de
## una vecina le corresponde a ella, aunque esta zona agrandada la cubra.
func set_touch_areas(own: Rect2, all_areas: Array[Rect2]) -> void:
	_own_area = own
	_all_areas = all_areas


func _has_point(point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).has_point(point) and ImageFitting.owns_point(point + position, _own_area, _all_areas)


func _draw() -> void:
	OverlayZoneStyle.draw_outline(self, STATE_LOOKS[state].zone)
