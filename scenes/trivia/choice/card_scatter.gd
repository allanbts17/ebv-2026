class_name CardScatter
extends Control
## Reparte las tarjetas de «¿Quién o qué es?» en cierto desorden, como fotos sobre una mesa: una
## arriba, otra en medio y otra más abajo, un poco giradas. Las tarjetas ocupan más que en una fila
## porque se montan levemente. Las de más arriba van delante, así que solo tapan el borde superior de
## otra tarjeta, nunca su nombre.

## Tamaño de cada tarjeta en fracciones del área.
const CARD_SIZE := Vector2(0.53, 0.525)
## Esquina de cada tarjeta, de 0 (izquierda o arriba) a 1 (derecha o abajo), y giro en grados. Van de
## abajo arriba porque la última se dibuja delante.
const PLACES: Dictionary[int, Array] = {
	1: [Vector3(0.5, 0.5, 0.0)],
	2: [Vector3(0.96, 0.92, 1.8), Vector3(0.04, 0.08, -1.8)],
	3: [Vector3(0.1, 0.98, -1.4), Vector3(0.98, 0.52, 2.2), Vector3(0.03, 0.02, -1.6)],
}

## Refleja la composición de izquierda a derecha, para que no todos los retos se vean iguales.
var is_mirrored: bool = false


func _ready() -> void:
	resized.connect(arrange)


func arrange() -> void:
	var cards := get_children().filter(func(node: Node) -> bool: return node is Control and not node.is_queued_for_deletion())
	if not PLACES.has(cards.size()):
		return
	var card_size := (size * CARD_SIZE).floor()
	for index in cards.size():
		var place: Vector3 = PLACES[cards.size()][index]
		var card := cards[index] as Control
		card.size = card_size
		card.pivot_offset = card_size / 2.0
		var corner := Vector2(1.0 - place.x if is_mirrored else place.x, place.y)
		card.position = (size - card_size) * corner
		card.rotation_degrees = -place.z if is_mirrored else place.z
