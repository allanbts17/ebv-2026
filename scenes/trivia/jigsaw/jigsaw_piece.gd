class_name JigsawPiece
extends Control
## Pieza del rompecabezas: una parte de la ilustración. Se puede mover hasta que «Listo»
## confirma que está en su casilla; entonces pierde el borde y queda fija.

enum State { LOOSE, SELECTED, WRONG, LOCKED }

var piece_index: int
var state: State = State.LOOSE:
	set(value):
		state = value
		mouse_filter = Control.MOUSE_FILTER_IGNORE if value == State.LOCKED else Control.MOUSE_FILTER_STOP
		queue_redraw()
## Casilla que ocupa, sea o no la suya; -1 si está en la bandeja.
var cell: int = -1
## Lugar en la bandeja.
var tray_slot: int = 0
## Movimiento en curso; se detiene al agarrar la pieza.
var motion: Tween

## En la mano: lleva sombra.
var is_lifted: bool = false:
	set(value):
		is_lifted = value
		queue_redraw()

var _image: Texture2D
var _region := Rect2()


func _init(index: int, image: Texture2D, columns: int, rows: int) -> void:
	piece_index = index
	_image = image
	var piece_size := image.get_size() / Vector2(columns, rows)
	_region = Rect2(Vector2(index % columns, index / columns) * piece_size, piece_size)
	resized.connect(queue_redraw)


func stop_motion() -> void:
	if motion != null:
		motion.kill()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	if is_lifted:
		draw_rect(Rect2(Vector2(7, 11), size), Color(0.2, 0.12, 0.05, 0.28))
	draw_texture_rect_region(_image, rect, _region)
	if state == State.LOCKED:
		return
	var color := UiPalette.WHITE
	if state == State.SELECTED:
		color = UiPalette.CARDS.selected.edge
	elif state == State.WRONG:
		color = UiPalette.CARDS.wrong.edge
	# Por dentro, para que dos piezas vecinas no se tapen el borde.
	var width := 4.0 if state == State.LOOSE else 9.0
	draw_rect(rect.grow(-width / 2.0), color, false, width)
