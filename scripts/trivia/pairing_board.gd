class_name PairingBoard
extends RefCounted
## Parejas formadas por el niño en un Pareo. Cada elemento pertenece a una sola pareja.
## Las parejas bloqueadas (ya confirmadas como correctas) no se pueden deshacer.

const NONE := -1

var _right_for_left: PackedInt32Array = []
var _locked_left: Array[bool] = []


func _init(pair_count: int) -> void:
	_right_for_left.resize(pair_count)
	_right_for_left.fill(NONE)
	_locked_left.resize(pair_count)
	_locked_left.fill(false)


func get_pair_count() -> int:
	return _right_for_left.size()


## Une dos elementos y deshace las parejas que cada uno tuviera antes.
func link(left_index: int, right_index: int) -> void:
	if is_left_locked(left_index) or is_right_locked(right_index):
		return
	unlink_left(left_index)
	unlink_right(right_index)
	_right_for_left[left_index] = right_index


func unlink_left(left_index: int) -> void:
	if not is_left_locked(left_index):
		_right_for_left[left_index] = NONE


func unlink_right(right_index: int) -> void:
	var left_index := left_for(right_index)
	if left_index != NONE:
		unlink_left(left_index)


func right_for(left_index: int) -> int:
	return _right_for_left[left_index]


func left_for(right_index: int) -> int:
	var left_index := _right_for_left.find(right_index)
	return left_index if left_index >= 0 else NONE


func is_complete() -> bool:
	return not _right_for_left.has(NONE)


func lock_left(left_index: int) -> void:
	assert(right_for(left_index) != NONE, "Solo se bloquea una pareja formada.")
	_locked_left[left_index] = true


func is_left_locked(left_index: int) -> bool:
	return _locked_left[left_index]


func is_right_locked(right_index: int) -> bool:
	var left_index := left_for(right_index)
	return left_index != NONE and is_left_locked(left_index)
