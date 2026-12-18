class_name MapPuzzleBoard
extends Control
## El mapa general en fragmentos (recompensas.html, `.puzzle`): una columna de espacios, uno por
## franja del mapa, dentro de un marco. Debe tener la proporción del mapa (lo asegura un
## `AspectRatioContainer`): así el mapa unido no se deforma y los lugares del tesoro caen en su
## sitio. Con el mapa unido dibuja el mapa entero, sin cortes entre franjas, y encima los lugares
## que se pueden tocar. Solo muestra el estado y avisa lo que se tocó.

signal slot_pressed(slot_index: int)
signal spot_pressed(spot_index: int)

const FRAME_FILL := Color("fff9e9")
const FRAME_EDGE := Color("9d7547")
const FRAME_RADIUS := 14
const FRAME_WIDTH := 3

var _expedition: ExpeditionData
var _slots: Array[PuzzleSlot] = []
var _spots: Array[TreasureSpot] = []
var _spot_positions: PackedVector2Array = PackedVector2Array()
var _column: VBoxContainer
var _frame: Panel
var _assembled: bool = false


func _init() -> void:
	clip_contents = true
	_column = VBoxContainer.new()
	_column.name = "Slots"
	_column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_column.add_theme_constant_override(&"separation", 0)
	add_child(_column)
	_frame = Panel.new()
	_frame.name = "Frame"
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var edge := StyleBoxFlat.new()
	edge.draw_center = false
	edge.border_color = FRAME_EDGE
	edge.set_border_width_all(FRAME_WIDTH)
	edge.set_corner_radius_all(FRAME_RADIUS)
	_frame.add_theme_stylebox_override(&"panel", edge)
	add_child(_frame)


func setup(expedition: ExpeditionData) -> void:
	_expedition = expedition
	for slot_index in expedition.get_level_count():
		var slot := PuzzleSlot.new()
		slot.name = "Slot%d" % (slot_index + 1)
		slot.slot_index = slot_index
		slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
		slot.pressed.connect(slot_pressed.emit.bind(slot_index))
		_column.add_child(slot)
		_slots.append(slot)


## Muestra cada espacio. `wrong_slot` es el espacio marcado tras «Listo», o EMPTY.
func show_puzzle(puzzle: MapPuzzle, wrong_slot: int, is_assembled: bool) -> void:
	var has_selection := puzzle.get_selected_piece() != MapPuzzle.EMPTY
	for slot in _slots:
		var piece := puzzle.get_slot_piece(slot.slot_index)
		var mark := PuzzleSlot.Mark.NONE
		if slot.slot_index == wrong_slot:
			mark = PuzzleSlot.Mark.WRONG
		elif has_selection and piece == MapPuzzle.EMPTY:
			mark = PuzzleSlot.Mark.HINT
		slot.show_state(_expedition, piece, mark, is_assembled)
	_assembled = is_assembled
	queue_redraw()


## Pone los lugares del tesoro sobre el mapa unido.
func show_spots(treasure: TreasureData) -> void:
	if not _spots.is_empty():
		return
	_spot_positions = treasure.spot_positions
	for spot_index in treasure.get_spot_count():
		var spot := TreasureSpot.new()
		spot.name = "Spot%d" % (spot_index + 1)
		spot.spot_index = spot_index
		spot.accessibility_name = treasure.spot_names[spot_index]
		spot.pressed.connect(spot_pressed.emit.bind(spot_index))
		add_child(spot)
		_spots.append(spot)
	_place_spots()


func get_slots() -> Array[PuzzleSlot]:
	return _slots


func get_spots() -> Array[TreasureSpot]:
	return _spots


## Punto del mapa, en fracciones, en coordenadas globales.
func fraction_to_global(fraction: Vector2) -> Vector2:
	return get_global_transform() * (fraction * size)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_place_spots()


func _draw() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = FRAME_FILL
	box.set_corner_radius_all(FRAME_RADIUS)
	draw_style_box(box, Rect2(Vector2.ZERO, size))
	if _assembled and _expedition != null:
		draw_texture_rect(_expedition.map_background, Rect2(Vector2.ZERO, size), false)


func _place_spots() -> void:
	for spot in _spots:
		spot.position = _spot_positions[spot.spot_index] * size - spot.size / 2.0
