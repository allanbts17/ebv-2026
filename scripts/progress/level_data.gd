class_name LevelData
extends Resource
## Un nivel de la expedición con sus puntos en el orden del recorrido y, si se muestra en el
## juego, su escenario: la ilustración ampliada y dónde va el medallón de cada punto.

## Identifica el nivel en el archivo de progreso. No cambiarlo después de publicar el juego.
@export var id: StringName = &""
## Número visible («Nivel 1»).
@export var number: int = 1
@export var title: String = ""
## Tema de la lección («Reverencia»), en la cabecera de la vista del nivel.
@export var theme: String = ""
@export var points: Array[PointData] = []

@export_group("Escenario")
## Ilustración ampliada del nivel. Se muestra completa, sin deformarla.
@export var background: Texture2D
## Centro del medallón de cada punto, en fracciones de la ilustración visible (de 0 a 1), en el
## orden de `points`.
@export var point_positions: PackedVector2Array = PackedVector2Array()

@export_group("Pista")
## Elemento estudiado que da nombre a la pista («Querubines»). La pista es un fragmento del mapa
## general con este símbolo (GDD, «Las cinco pistas y el tesoro»).
@export var clue_name: String = ""
@export var clue_icon: Texture2D


func get_point_count() -> int:
	return points.size()


func get_point(point_index: int) -> PointData:
	return points[point_index]


## «Nivel 1 · Punto 2», con `point_index` desde 0.
func get_point_caption(point_index: int) -> String:
	return "Nivel %d · Punto %d" % [number, point_index + 1]


## «NIVEL 1 · REVERENCIA», o solo «NIVEL 1» sin tema.
func get_caption() -> String:
	var caption := "Nivel %d" % number
	if not theme.is_empty():
		caption += " · " + theme
	return caption.to_upper()


func has_clue() -> bool:
	return not clue_name.is_empty() and clue_icon != null


func has_scenery() -> bool:
	return background != null


func is_valid() -> bool:
	if String(id).is_empty() or points.is_empty():
		return false
	for point in points:
		if point == null or not point.is_valid():
			return false
	return not has_scenery() or _are_positions_valid()


func _are_positions_valid() -> bool:
	if point_positions.size() != points.size():
		return false
	for position in point_positions:
		if position.x < 0.0 or position.x > 1.0 or position.y < 0.0 or position.y > 1.0:
			return false
	return true
