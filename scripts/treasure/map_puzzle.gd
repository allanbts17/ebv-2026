class_name MapPuzzle
extends RefCounted
## El mapa en fragmentos, sin interfaz (GDD, «Búsqueda final»): el niño toca una pieza y luego
## el espacio donde cree que encaja, y puede recolocarla. Cada espacio es una franja del mapa
## general; cada pieza, el fragmento de un nivel.
## - Con una pieza elegida, tocar un espacio la pone ahí (y la quita de donde estaba). Si el
##   espacio tenía otra pieza, esa vuelve a la bandeja.
## - Sin pieza elegida, tocar un espacio lleno levanta su pieza y la deja elegida.
## - Tocar la pieza elegida la suelta.

const EMPTY := -1

## Espacio → pieza que lo completa.
var _solution: PackedInt32Array
## Espacio → pieza puesta, o EMPTY.
var _slots: PackedInt32Array
var _selected: int = EMPTY


func _init(solution: PackedInt32Array) -> void:
	_solution = solution.duplicate()
	_slots = PackedInt32Array()
	_slots.resize(solution.size())
	_slots.fill(EMPTY)


## Espacio → nivel cuyo fragmento lo completa: el mapa va de la última zona (arriba) al
## campamento (abajo), igual que `ExpeditionData.get_clue_region`.
static func for_expedition(expedition: ExpeditionData) -> MapPuzzle:
	var solution := PackedInt32Array()
	for slot_index in expedition.get_level_count():
		solution.append(expedition.get_level_count() - 1 - slot_index)
	return MapPuzzle.new(solution)


func get_slot_count() -> int:
	return _slots.size()


func get_selected_piece() -> int:
	return _selected


## Pieza puesta en el espacio, o EMPTY.
func get_slot_piece(slot_index: int) -> int:
	return _slots[slot_index]


## Espacio donde está la pieza, o EMPTY si sigue en la bandeja.
func get_piece_slot(piece: int) -> int:
	return _slots.find(piece)


func is_piece_placed(piece: int) -> bool:
	return get_piece_slot(piece) != EMPTY


func count_placed() -> int:
	return _slots.size() - _slots.count(EMPTY)


func is_full() -> bool:
	return count_placed() == _slots.size()


## Elige la pieza, o la suelta si ya estaba elegida.
func select_piece(piece: int) -> void:
	_selected = EMPTY if _selected == piece else piece


## Devuelve falso si el toque no cambió nada (espacio vacío sin pieza elegida).
func touch_slot(slot_index: int) -> bool:
	if _selected != EMPTY:
		var previous := get_piece_slot(_selected)
		if previous != EMPTY:
			_slots[previous] = EMPTY
		_slots[slot_index] = _selected
		_selected = EMPTY
		return true
	if _slots[slot_index] != EMPTY:
		_selected = _slots[slot_index]
		_slots[slot_index] = EMPTY
		return true
	return false


## Primer espacio con una pieza que no le corresponde, o EMPTY.
func find_wrong_slot() -> int:
	for slot_index in _slots.size():
		if _slots[slot_index] != _solution[slot_index]:
			return slot_index
	return EMPTY


func is_solved() -> bool:
	return find_wrong_slot() == EMPTY


## La pieza que completa el espacio.
func get_solution_piece(slot_index: int) -> int:
	return _solution[slot_index]
