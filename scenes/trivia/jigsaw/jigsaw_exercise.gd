class_name JigsawExerciseView
extends TriviaExerciseView
## «Rompecabezas»: arrastrar cada pieza a una casilla, o tocar la pieza y luego la casilla. Se puede
## colocar en cualquiera; sobre una ocupada, las dos se intercambian, y fuera del tablero vuelve a la
## bandeja. Con el tablero lleno, «Listo» comprueba: las correctas quedan fijas y las demás se marcan.

const GAP := 8.0
const TRAY_GAP := 20.0
const TAP_MAX_MOVE := 14.0
const MOVE_SECONDS := 0.2

var _data: JigsawExerciseData
var _pieces: Array[JigsawPiece] = []
var _cells: Array[Button] = []
var _is_interactive: bool = false
var _selected: int = -1
var _dragged: JigsawPiece
var _grab_offset := Vector2.ZERO
var _press_point := Vector2.ZERO
var _has_moved: bool = false
## Hay algo nuevo que comprobar desde la última vez.
var _has_changed: bool = false
var _board_rect := Rect2()

@onready var _stage: Control = %Stage
@onready var _progress_label: Label = %ProgressLabel


func _ready() -> void:
	_stage.resized.connect(_layout)


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as JigsawExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	for node: Control in _pieces + _cells:
		_stage.remove_child(node)
		node.queue_free()
	_pieces.clear()
	_cells.clear()
	_selected = -1
	_dragged = null
	_has_changed = false
	var tray_order := range(_data.get_piece_count())
	tray_order.shuffle()
	var cell_box := StyleBoxFlat.new()
	cell_box.bg_color = Color("f7e8c8")
	cell_box.border_color = Color("c49c60")
	cell_box.set_border_width_all(2)
	for index in _data.get_piece_count():
		var cell := Button.new()
		for style_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
			cell.add_theme_stylebox_override(style_name, cell_box)
		cell.focus_mode = Control.FOCUS_NONE
		cell.accessibility_name = "Casilla %d" % (index + 1)
		cell.pressed.connect(_on_cell_pressed.bind(index))
		_stage.add_child(cell)
		_cells.append(cell)
	for index in _data.get_piece_count():
		var piece := JigsawPiece.new(index, _data.puzzle_image, _data.columns, _data.rows)
		piece.tray_slot = tray_order[index]
		piece.state = JigsawPiece.State.LOOSE
		piece.gui_input.connect(_on_piece_gui_input.bind(piece))
		_stage.add_child(piece)
		_pieces.append(piece)
	_refresh()
	_layout()


func set_interactive(enabled: bool) -> void:
	_is_interactive = enabled


func clear_marks() -> void:
	for piece in _pieces:
		if piece.state == JigsawPiece.State.WRONG:
			piece.state = JigsawPiece.State.LOOSE


func reveal_help() -> void:
	clear_marks()
	var next := _next_piece()
	_select(next)
	_mark_step(next)


func needs_confirmation() -> bool:
	return true


func is_ready_to_confirm() -> bool:
	return _is_interactive and _has_changed and placed_count() == _pieces.size()


func confirm() -> void:
	_has_changed = false
	_select(-1)
	_mark_step(-1)
	for piece in _pieces:
		if piece.cell != piece.piece_index:
			piece.state = JigsawPiece.State.WRONG
			JuiceFx.shake(piece, 0.04)
		elif piece.state != JigsawPiece.State.LOCKED:
			piece.state = JigsawPiece.State.LOCKED
			# Las fijas quedan detrás de las que aún se mueven.
			_stage.move_child(piece, _cells.size())
			TouchFx.burst(_stage, _cell_rect(piece.cell).get_center(), TouchFx.GOLD, 8)
	var is_complete := locked_count() == _pieces.size()
	if is_complete:
		JuiceFx.sweep(_stage, _board_rect)
		var glow := create_tween()
		glow.tween_property(_stage, "modulate", Color(1.25, 1.2, 1.05), 0.25)
		glow.tween_property(_stage, "modulate", Color.WHITE, 0.5)
	answered.emit(is_complete)


func get_error_detail() -> String:
	var right := locked_count()
	if right == 0:
		return "Ninguna pieza está en su lugar todavía."
	return "%s. Cambia las marcadas." % ("1 pieza está en su lugar" if right == 1 else "%d piezas están en su lugar" % right)


func get_help_message() -> String:
	var next := _next_piece()
	if next == -1:
		return "Todas las piezas están en su lugar. Pulsa «Listo»."
	if _piece_in(next) != null:
		return "Intercambia las dos piezas con contorno azul."
	return "Lleva la pieza con contorno azul a la casilla con contorno azul."


func get_intro_message() -> String:
	return "Coloca todas las piezas y pulsa «Listo». Puedes cambiarlas de lugar."


func get_pieces() -> Array[JigsawPiece]:
	return _pieces


func get_cells() -> Array[Button]:
	return _cells


## Piezas sobre el tablero, estén o no en su casilla.
func placed_count() -> int:
	return _pieces.filter(func(piece: JigsawPiece) -> bool: return piece.cell != -1).size()


## Piezas ya confirmadas.
func locked_count() -> int:
	return _pieces.filter(func(piece: JigsawPiece) -> bool: return piece.state == JigsawPiece.State.LOCKED).size()


# --- Interacción ---------------------------------------------------------------

func _on_piece_gui_input(event: InputEvent, piece: JigsawPiece) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed and _is_interactive and piece.state != JigsawPiece.State.LOCKED:
			piece.stop_motion()
			_dragged = piece
			_has_moved = false
			_press_point = _to_stage(piece, button.position)
			_grab_offset = button.position / piece.size
			piece.move_to_front()
		elif not button.pressed and _dragged == piece:
			_drop(piece, _to_stage(piece, button.position))
	elif event is InputEventMouseMotion and _dragged == piece:
		var at := _to_stage(piece, (event as InputEventMouseMotion).position)
		if not _has_moved and at.distance_to(_press_point) > TAP_MAX_MOVE:
			_has_moved = true
			piece.is_lifted = true
			clear_marks()
			# En la mano la pieza ya tiene el tamaño de su casilla.
			piece.size = _cell_size()
		if _has_moved:
			piece.position = at - _grab_offset * piece.size


func _drop(piece: JigsawPiece, at: Vector2) -> void:
	_dragged = null
	piece.is_lifted = false
	if not _has_moved:
		_tap(piece)
		return
	# Cuenta el centro de la pieza y, si queda fuera, el dedo.
	var cell := _cell_at(piece.position + piece.size / 2.0)
	if cell == -1:
		cell = _cell_at(at)
	if not _is_interactive or (cell != -1 and _is_locked(cell)):
		_send_home(piece)
	else:
		_place(piece, cell)


## Tocar una pieza la elige; con otra ya elegida, tocar una del tablero las intercambia.
func _tap(piece: JigsawPiece) -> void:
	_send_home(piece)
	if not _is_interactive:
		return
	clear_marks()
	if _selected != -1 and _selected != piece.piece_index and piece.cell != -1:
		_place(_pieces[_selected], piece.cell)
		return
	_select(-1 if _selected == piece.piece_index else piece.piece_index)
	interacted.emit()


func _on_cell_pressed(cell: int) -> void:
	if not _is_interactive or _selected == -1 or _is_locked(cell):
		return
	clear_marks()
	_pieces[_selected].move_to_front()
	_place(_pieces[_selected], cell)


## Lleva la pieza a una casilla, o a la bandeja con -1. Si la casilla está ocupada, su pieza pasa a
## donde estaba esta.
func _place(piece: JigsawPiece, cell: int) -> void:
	_select(-1)
	_mark_step(-1)
	if cell != piece.cell:
		var occupant := _piece_in(cell)
		if occupant != null:
			occupant.cell = piece.cell
			_send_home(occupant)
		piece.cell = cell
		_has_changed = true
		if cell != -1:
			AudioManager.play_sfx(&"piece_snap")
			JuiceFx.burst(_stage, _cell_rect(cell).get_center(), JuiceFx.GOLD, 6)
	_send_home(piece)
	_refresh()
	interacted.emit()


## Pieza que ocupa la casilla, o null.
func _piece_in(cell: int) -> JigsawPiece:
	for piece in _pieces:
		if cell != -1 and piece.cell == cell:
			return piece
	return null


func _is_locked(cell: int) -> bool:
	var piece := _piece_in(cell)
	return piece != null and piece.state == JigsawPiece.State.LOCKED


func _select(index: int) -> void:
	_selected = index
	for piece in _pieces:
		if piece.state != JigsawPiece.State.LOCKED:
			piece.state = JigsawPiece.State.SELECTED if piece.piece_index == index else JigsawPiece.State.LOOSE


## Señala una pieza y su destino: la casilla o, si está ocupada, la pieza que la ocupa.
func _mark_step(index: int) -> void:
	var occupant := _piece_in(index)
	for other in _pieces.size():
		var is_step := index != -1 and (other == index or _pieces[other] == occupant)
		HintOutline.mark(_pieces[other], is_step)
		HintOutline.mark(_cells[other], other == index and occupant == null)


func _next_piece() -> int:
	for piece in _pieces:
		if piece.cell != piece.piece_index:
			return piece.piece_index
	return -1


# --- Representación ------------------------------------------------------------

func _refresh() -> void:
	_progress_label.text = "Colocadas: %d de %d" % [placed_count(), _pieces.size()]


func _to_stage(piece: JigsawPiece, point: Vector2) -> Vector2:
	return piece.position + point


func _cell_size() -> Vector2:
	return _board_rect.size / Vector2(_data.columns, _data.rows)


func _cell_rect(cell: int) -> Rect2:
	var cell_size := _cell_size()
	return Rect2(_board_rect.position + Vector2(cell % _data.columns, cell / _data.columns) * cell_size, cell_size)


func _cell_at(point: Vector2) -> int:
	for cell in _cells.size():
		if _cell_rect(cell).has_point(point):
			return cell
	return -1


func _tray_columns() -> int:
	match _data.get_piece_count():
		4:
			return 4
		6:
			return 3
	return 5


## Las piezas de la bandeja no bajan de una altura cómoda; el tablero usa el resto.
func _tray_piece_size() -> Vector2:
	var image_size := _data.puzzle_image.get_size() / Vector2(_data.columns, _data.rows)
	var columns := _tray_columns()
	var fitted := ImageFitting.fit(image_size, Rect2(0.0, 0.0,
			(_stage.size.x - GAP * (columns - 1)) / columns, 124.0 if columns == 4 else 104.0))
	return fitted.size


func _tray_rect(slot: int) -> Rect2:
	var piece_size := _tray_piece_size()
	var columns := _tray_columns()
	var row := slot / columns
	var in_row := mini(_pieces.size() - row * columns, columns)
	var left := (_stage.size.x - piece_size.x * in_row - GAP * (in_row - 1)) / 2.0
	var top := _board_rect.end.y + TRAY_GAP + row * (piece_size.y + GAP)
	return Rect2(Vector2(left + slot % columns * (piece_size.x + GAP), top), piece_size)


func _home_rect(piece: JigsawPiece) -> Rect2:
	return _cell_rect(piece.cell) if piece.cell != -1 else _tray_rect(piece.tray_slot)


func _send_home(piece: JigsawPiece) -> void:
	_move(piece, _home_rect(piece))


func _move(piece: JigsawPiece, rect: Rect2) -> void:
	piece.stop_motion()
	piece.motion = piece.create_tween().set_parallel()
	piece.motion.tween_property(piece, "position", rect.position, MOVE_SECONDS).set_ease(Tween.EASE_OUT)
	piece.motion.tween_property(piece, "size", rect.size, MOVE_SECONDS)


func _layout() -> void:
	if _pieces.is_empty():
		return
	var tray_rows := ceili(float(_pieces.size()) / _tray_columns())
	var tray_height := tray_rows * _tray_piece_size().y + GAP * (tray_rows - 1)
	var room := Rect2(0.0, 0.0, _stage.size.x, maxf(_stage.size.y - tray_height - TRAY_GAP, 60.0))
	_board_rect = ImageFitting.fit(_data.puzzle_image.get_size(), room)
	for index in _cells.size():
		var rect := _cell_rect(index)
		_cells[index].position = rect.position
		_cells[index].size = rect.size
	for piece in _pieces:
		if piece == _dragged and _has_moved:
			continue
		# Un movimiento a medias llevaría la pieza a donde estaba su casilla antes del cambio.
		piece.stop_motion()
		var rect := _home_rect(piece)
		piece.position = rect.position
		piece.size = rect.size
