class_name TreasureData
extends Resource
## La búsqueda final y el contenido del cofre (GDD, «Las cinco pistas y el tesoro»;
## recompensas.html). Con las cinco pistas, el niño une los fragmentos del mapa general y toca
## el lugar adonde llega el camino. Ahí está el cofre, que guarda el mensaje final.
## La mecánica exacta de la búsqueda y el mensaje siguen abiertos en el GDD: el contenido de
## prueba se identifica por su `id`.

## Identificador del contenido. El de prueba empieza por «prueba_».
@export var id: StringName = &""

@export_group("Mapa en fragmentos")
## Orden de los fragmentos en la bandeja, por índice de nivel. Debe nombrar cada nivel una vez.
@export var tray_order: PackedInt32Array = PackedInt32Array()

@export_group("Lugar del tesoro")
## Nombre del lugar, en minúscula, tal como sigue a «Busca…» («los relieves de alas»).
@export var place_name: String = ""
## Qué buscar en el mapa, para el aviso «Ver pista».
@export var place_hint: String = ""
## Lo que se dice al tocar otro lugar.
@export var near_miss_text: String = ""
## Lugares que se pueden tocar en el mapa unido, en fracciones del mapa general (de 0 a 1).
@export var spot_positions: PackedVector2Array = PackedVector2Array()
## Nombre accesible de cada lugar, en el mismo orden.
@export var spot_names: PackedStringArray = PackedStringArray()
## Cuál de los lugares guarda el cofre.
@export var treasure_spot: int = 0

@export_group("Cofre")
## Título grande al abrir el cofre.
@export var reveal_title: String = ""
@export var message_title: String = ""
## Mensaje, versículo o enseñanza que guarda el cofre.
@export_multiline var message_text: String = ""


## «Los relieves de alas», para títulos.
func get_place_title() -> String:
	return place_name.left(1).to_upper() + place_name.substr(1)


func get_spot_count() -> int:
	return spot_positions.size()


func is_valid(level_count: int) -> bool:
	if String(id).is_empty() or place_name.is_empty() or message_title.is_empty() or message_text.is_empty():
		return false
	if spot_positions.size() < 2 or spot_names.size() != spot_positions.size():
		return false
	if treasure_spot < 0 or treasure_spot >= spot_positions.size():
		return false
	for position in spot_positions:
		if position.x < 0.0 or position.x > 1.0 or position.y < 0.0 or position.y > 1.0:
			return false
	return _is_tray_order_valid(level_count)


func _is_tray_order_valid(level_count: int) -> bool:
	if tray_order.size() != level_count:
		return false
	var seen := {}
	for level_index in tray_order:
		if level_index < 0 or level_index >= level_count or seen.has(level_index):
			return false
		seen[level_index] = true
	return true
