class_name SceneSearchProgress
extends RefCounted
## Registra qué objetivos de «Encuentra en la escena» ya se encontraron. No tiene interfaz.

const NONE := -1

var _found: Array[bool] = []


func _init(target_count: int) -> void:
	_found.resize(target_count)
	_found.fill(false)


func mark_found(target_index: int) -> void:
	_found[target_index] = true


func is_found(target_index: int) -> bool:
	return _found[target_index]


func found_count() -> int:
	return _found.count(true)


func total() -> int:
	return _found.size()


func is_complete() -> bool:
	return found_count() == total()


func first_unfound() -> int:
	return _found.find(false)
