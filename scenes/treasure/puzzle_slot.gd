class_name PuzzleSlot
extends Button
## Un espacio del mapa en fragmentos (recompensas.html, `.puzzle .slot`): vacío muestra su número
## con borde punteado; lleno muestra el tramo del mapa de la pieza puesta. Con una pieza elegida
## los espacios vacíos se marcan en azul; tras «Listo» el espacio equivocado lleva borde coral y
## «!». Con el mapa unido el espacio queda transparente (el tablero dibuja el mapa entero) y deja
## de tocarse.

enum Mark { NONE, HINT, WRONG }

const NUMBER_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const EMPTY_FILL := Color("fff4db")
const EMPTY_EDGE := Color("c49c60")
const FILLED_EDGE := Color("fff6db")
const HINT_EDGE := Color("176c91")
const WRONG_EDGE := Color("ef7957")
const NUMBER_COLOR := Color("79552b")
const WRONG_BADGE_SIZE := Vector2(44, 44)

var slot_index: int = -1
var piece: int = MapPuzzle.EMPTY
var mark: Mark = Mark.NONE
var assembled: bool = false

var _fragment: ClueFragment
var _overlay: Control
var _wrong_badge: StateBadge


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	clip_contents = true
	var empty := StyleBoxEmpty.new()
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(state, empty)

	_fragment = ClueFragment.new()
	_fragment.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fragment.corner_radius = 0.0
	_fragment.border_width = 0.0
	_fragment.symbol_size = 0.0
	_fragment.visible = false
	add_child(_fragment)

	_overlay = Control.new()
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)

	_wrong_badge = StateBadge.new()
	_wrong_badge.kind = StateBadge.Kind.WRONG
	_wrong_badge.outlined = true
	_wrong_badge.custom_minimum_size = WRONG_BADGE_SIZE
	_wrong_badge.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_wrong_badge.offset_left = -WRONG_BADGE_SIZE.x - 14
	_wrong_badge.offset_right = -14
	_wrong_badge.offset_top = -WRONG_BADGE_SIZE.y / 2.0
	_wrong_badge.offset_bottom = WRONG_BADGE_SIZE.y / 2.0
	_wrong_badge.visible = false
	add_child(_wrong_badge)


func show_state(expedition: ExpeditionData, new_piece: int, new_mark: Mark, is_assembled: bool) -> void:
	piece = new_piece
	mark = new_mark
	assembled = is_assembled
	_fragment.visible = piece != MapPuzzle.EMPTY and not assembled
	if _fragment.visible:
		_fragment.show_clue(expedition, piece)
	_wrong_badge.visible = mark == Mark.WRONG
	disabled = assembled
	mouse_filter = Control.MOUSE_FILTER_IGNORE if assembled else Control.MOUSE_FILTER_STOP
	var state := "vacío" if piece == MapPuzzle.EMPTY else "fragmento de %s" % expedition.get_level(piece).clue_name
	accessibility_name = "Espacio %d, %s" % [slot_index + 1, state]
	queue_redraw()
	_overlay.queue_redraw()


func get_fragment() -> ClueFragment:
	return _fragment


func _draw() -> void:
	if piece == MapPuzzle.EMPTY and not assembled:
		draw_rect(Rect2(Vector2.ZERO, size), EMPTY_FILL)
		var number := str(slot_index + 1)
		var font_size := 30
		var text_size := NUMBER_FONT.get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var baseline := size.y / 2.0 + (NUMBER_FONT.get_ascent(font_size) - NUMBER_FONT.get_descent(font_size)) / 2.0
		draw_string(NUMBER_FONT, Vector2((size.x - text_size.x) / 2.0, baseline), number,
				HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, NUMBER_COLOR)


## Los bordes van encima del fragmento.
func _draw_overlay() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	if assembled:
		return
	match mark:
		Mark.WRONG:
			_overlay.draw_rect(rect.grow(-2.5), WRONG_EDGE, false, 5.0)
		Mark.HINT:
			DashedOutline.draw(_overlay, rect.grow(-1.0), HINT_EDGE, 4.0, 0.0)
		_:
			if piece == MapPuzzle.EMPTY:
				DashedOutline.draw(_overlay, rect, EMPTY_EDGE, 2.5, 0.0)
			else:
				_overlay.draw_rect(rect.grow(-1.0), FILLED_EDGE, false, 2.0)
