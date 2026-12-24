class_name MemoryBoard
extends RefCounted
## Reglas del memorama, sin interfaz: orden de las cartas, volteos y parejas encontradas.
## Fallar es parte del juego: solo cuenta como error si ya se había visto la pareja de la primera
## carta y aun así se eligió otra.

enum Flip { IGNORED, FIRST, MATCH, MISS, MISTAKE }

const NONE := -1

## Carta que hay en cada lugar del tablero.
var layout: Array[int] = []
var pair_count: int
## Lugares boca arriba sin resolver.
var open_slots: Array[int] = []

var _matched: Array[bool] = []
var _seen: Array[bool] = []


func _init(pairs: int) -> void:
	pair_count = pairs
	for card in pairs * 2:
		layout.append(card)
	layout.shuffle()
	_matched.resize(pairs * 2)
	_matched.fill(false)
	_seen.resize(pairs * 2)
	_seen.fill(false)


func get_pair(slot: int) -> int:
	return layout[slot] % pair_count


func get_partner(slot: int) -> int:
	for other in layout.size():
		if other != slot and get_pair(other) == get_pair(slot):
			return other
	return NONE


func is_matched(slot: int) -> bool:
	return _matched[slot]


func matched_pairs() -> int:
	return _matched.count(true) / 2


func is_complete() -> bool:
	return not _matched.has(false)


func flip(slot: int) -> Flip:
	if open_slots.size() >= 2 or open_slots.has(slot) or _matched[slot]:
		return Flip.IGNORED
	open_slots.append(slot)
	if open_slots.size() == 1:
		return Flip.FIRST
	var first := open_slots[0]
	if get_pair(first) == get_pair(slot):
		_matched[first] = true
		_matched[slot] = true
		open_slots.clear()
		return Flip.MATCH
	var knew_partner := _seen[get_partner(first)]
	_seen[first] = true
	_seen[slot] = true
	return Flip.MISTAKE if knew_partner else Flip.MISS


## Vuelve a tapar las dos cartas que no coinciden.
func close_open() -> void:
	open_slots.clear()


## Una pareja pendiente: la de la carta ya volteada o la primera que falte.
func next_pair() -> Array[int]:
	var slot := open_slots[0] if open_slots.size() == 1 else _matched.find(false)
	var pair: Array[int] = []
	if slot != NONE:
		pair.assign([slot, get_partner(slot)])
	return pair
