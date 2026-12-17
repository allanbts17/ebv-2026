class_name LevelData
extends Resource
## Un nivel de la expedición con sus puntos en el orden del recorrido.

## Identifica el nivel en el archivo de progreso. No cambiarlo después de publicar el juego.
@export var id: StringName = &""
## Número visible («Nivel 1»).
@export var number: int = 1
@export var title: String = ""
@export var points: Array[PointData] = []


func get_point_count() -> int:
	return points.size()


func get_point(point_index: int) -> PointData:
	return points[point_index]


## «Nivel 1 · Punto 2», con `point_index` desde 0.
func get_point_caption(point_index: int) -> String:
	return "Nivel %d · Punto %d" % [number, point_index + 1]


func is_valid() -> bool:
	if String(id).is_empty() or points.is_empty():
		return false
	for point in points:
		if point == null or not point.is_valid():
			return false
	return true
