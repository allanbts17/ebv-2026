class_name OrderSlots
extends RefCounted
## Casillas de los formatos que colocan fichas (ordenar palabra e historia, armar la escena):
## qué ficha ocupa cada casilla. Los formatos de ordenar usan `place()` (primera casilla libre);
## «Arma la escena» elige la casilla con `place_at()`. Las casillas bloqueadas (ya confirmadas
## como correctas) no se vacían ni se reemplazan.

const EMPTY := -1

var _tile_for_slot: PackedInt32Array = []
var _locked: Array[bool] = []


func _init(slot_count: int) -> void:
	_tile_for_slot.resize(slot_count)
	_tile_for_slot.fill(EMPTY)
	_locked.resize(slot_count)
	_locked.fill(false)


func get_slot_count() -> int:
	return _tile_for_slot.size()


func tile_at(slot_index: int) -> int:
	return _tile_for_slot[slot_index]


func is_tile_placed(tile_index: int) -> bool:
	return _tile_for_slot.has(tile_index)


func first_empty_slot() -> int:
	return _tile_for_slot.find(EMPTY)


func is_full() -> bool:
	return first_empty_slot() == EMPTY


## Devuelve la casilla ocupada, o EMPTY si no había sitio o la ficha ya estaba colocada.
func place(tile_index: int) -> int:
	var slot_index := first_empty_slot()
	if slot_index == EMPTY or is_tile_placed(tile_index):
		return EMPTY
	_tile_for_slot[slot_index] = tile_index
	return slot_index


## Pone la ficha en una casilla concreta. Si estaba ocupada, devuelve la ficha desplazada (que
## vuelve a quedar libre); si no, EMPTY. No hace nada con una casilla bloqueada o una ficha ya
## colocada.
func place_at(tile_index: int, slot_index: int) -> int:
	if is_locked(slot_index) or is_tile_placed(tile_index):
		return EMPTY
	var displaced := tile_at(slot_index)
	_tile_for_slot[slot_index] = tile_index
	return displaced


func slot_of(tile_index: int) -> int:
	return _tile_for_slot.find(tile_index)


func remove(slot_index: int) -> void:
	if not is_locked(slot_index):
		_tile_for_slot[slot_index] = EMPTY


func clear_unlocked() -> void:
	for slot_index in get_slot_count():
		remove(slot_index)


func lock(slot_index: int) -> void:
	assert(tile_at(slot_index) != EMPTY, "Solo se bloquea una casilla ocupada.")
	_locked[slot_index] = true


func is_locked(slot_index: int) -> bool:
	return _locked[slot_index]
