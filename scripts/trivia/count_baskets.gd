class_name CountBaskets
extends RefCounted
## Estado de «Cuenta y reparte», sin interfaz: cuántas fichas hay en cada canasta y qué huecos
## de la bandeja siguen con ficha. Las fichas son iguales; una ficha devuelta ocupa el primer
## hueco libre de la bandeja, así las demás no se mueven.

const NONE := -1

var _counts: Array[int] = []
var _tray_full: Array[bool] = []


func _init(basket_count: int, token_count: int) -> void:
	for basket_index in basket_count:
		_counts.append(0)
	for slot in token_count:
		_tray_full.append(true)


func get_counts() -> Array[int]:
	return _counts.duplicate()


func count_in(basket_index: int) -> int:
	return _counts[basket_index]


func get_tray_size() -> int:
	return _tray_full.size()


func has_token_at(slot: int) -> bool:
	return _tray_full[slot]


func first_token_slot() -> int:
	return _tray_full.find(true)


func placed_count() -> int:
	return _tray_full.count(false)


## Mueve la ficha del hueco `slot` a la canasta. Falso si el hueco está vacío.
func take(slot: int, basket_index: int) -> bool:
	if not _tray_full[slot]:
		return false
	_tray_full[slot] = false
	_counts[basket_index] += 1
	return true


## Devuelve una ficha de la canasta al primer hueco libre. Falso si la canasta está vacía.
func give_back(basket_index: int) -> bool:
	if _counts[basket_index] == 0:
		return false
	_counts[basket_index] -= 1
	_tray_full[_tray_full.find(false)] = true
	return true
