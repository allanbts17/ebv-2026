class_name PairingBoard
extends RefCounted
## Parejas ya unidas en un Pareo. Solo se registran parejas correctas; una vez unidas no se separan.

const NONE := -1

var _right_for_left: PackedInt32Array = []


func _init(pair_count: int) -> void:
	_right_for_left.resize(pair_count)
	_right_for_left.fill(NONE)


func get_pair_count() -> int:
	return _right_for_left.size()


func join(left_index: int, right_index: int) -> void:
	assert(not is_left_joined(left_index) and not is_right_joined(right_index), "Elemento ya unido.")
	_right_for_left[left_index] = right_index


func is_left_joined(left_index: int) -> bool:
	return _right_for_left[left_index] != NONE


func is_right_joined(right_index: int) -> bool:
	return _right_for_left.has(right_index)


func left_for(right_index: int) -> int:
	var left_index := _right_for_left.find(right_index)
	return left_index if left_index >= 0 else NONE


func get_joined_count() -> int:
	return _right_for_left.size() - _right_for_left.count(NONE)


func is_complete() -> bool:
	return not _right_for_left.has(NONE)


## Primer elemento de la izquierda sin pareja, o NONE si ya están todos.
func first_free_left() -> int:
	return _right_for_left.find(NONE)
