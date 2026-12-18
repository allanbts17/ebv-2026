class_name PuzzlePiece
extends Button
## Un fragmento en la bandeja de la búsqueda (recompensas.html, `.piece-select`): su tramo del
## mapa con el símbolo del nivel. Elegido lleva contorno azul; puesto en el mapa se ve tenue,
## pero se puede volver a elegir para recolocarlo.

const FILL := Color("fff7e5")
const EDGE := Color("b79560")
const SELECTED_EDGE := Color("176c91")
const PIECE_HEIGHT := 96.0
const USED_ALPHA := 0.35

var piece: int = -1
var selected: bool = false
var placed: bool = false

var _fragment: ClueFragment
var _outline: Control


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size.y = PIECE_HEIGHT
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := StyleBoxFlat.new()
	box.bg_color = FILL
	box.border_color = EDGE
	box.set_border_width_all(3)
	box.set_corner_radius_all(14)
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, box)

	_fragment = ClueFragment.new()
	_fragment.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in [SIDE_LEFT, SIDE_TOP]:
		_fragment.set_offset(side, 5.0)
	for side in [SIDE_RIGHT, SIDE_BOTTOM]:
		_fragment.set_offset(side, -5.0)
	_fragment.corner_radius = 9.0
	_fragment.border_width = 0.0
	_fragment.symbol_size = 32.0
	add_child(_fragment)

	_outline = Control.new()
	_outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_outline.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_outline.draw.connect(_draw_outline)
	add_child(_outline)


func show_piece(expedition: ExpeditionData, new_piece: int, is_selected: bool, is_placed: bool) -> void:
	piece = new_piece
	selected = is_selected
	placed = is_placed
	_fragment.show_clue(expedition, piece)
	modulate.a = USED_ALPHA if placed and not selected else 1.0
	var state := "elegido" if selected else ("en el mapa" if placed else "en la bandeja")
	accessibility_name = "Fragmento de %s, %s" % [expedition.get_level(piece).clue_name, state]
	_outline.queue_redraw()


func get_fragment() -> ClueFragment:
	return _fragment


func _draw_outline() -> void:
	if selected:
		_outline.draw_style_box(_selected_box(), Rect2(Vector2.ZERO, size).grow(-1.0))


static func _selected_box() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.draw_center = false
	box.border_color = SELECTED_EDGE
	box.set_border_width_all(5)
	box.set_corner_radius_all(14)
	return box
