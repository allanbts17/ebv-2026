class_name BuildSlot
extends Button
## Lugar de «Arma la escena» sobre la ilustración base. Vacío no se ve, para no delatar dónde va cada
## pieza; con una pieza, la dibuja en su zona real y se puede volver a arrastrar. Al comprobar, un
## borde de color dice si está bien, sin texto encima (OverlayZoneStyle).

enum State { EMPTY, FILLED, CORRECT, WRONG, HINTED }

const ZONES := {
	State.EMPTY: OverlayZoneStyle.Kind.NONE,
	State.FILLED: OverlayZoneStyle.Kind.NONE,
	State.CORRECT: OverlayZoneStyle.Kind.CORRECT,
	State.WRONG: OverlayZoneStyle.Kind.WRONG,
	State.HINTED: OverlayZoneStyle.Kind.HINT,
}

var slot_index: int = -1
var state: State = State.EMPTY
var shown_piece: Texture2D = null
var _own_area := Rect2()
var _all_areas: Array[Rect2] = []

@onready var _piece_image: TextureRect = %PieceImage


func setup(index: int) -> void:
	slot_index = index
	show_state(State.EMPTY)


## `piece` es el dibujo de la pieza colocada, o null si el lugar está vacío.
func show_state(new_state: State, piece: Texture2D = null) -> void:
	state = new_state
	shown_piece = piece
	_piece_image.texture = piece
	_piece_image.visible = piece != null
	OverlayZoneStyle.apply(self, ZONES[new_state])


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
	OverlayZoneStyle.draw_outline(self, ZONES[state])
