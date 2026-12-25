class_name LevelData
extends Resource
## Un nivel de la expedición con sus zonas desafío en el orden del recorrido y, si se muestra en el
## juego, su escenario: la ilustración ampliada y dónde va el medallón de cada zona desafío.

## Identifica el nivel en el archivo de progreso. No cambiarlo después de publicar el juego.
@export var id: StringName = &""
## Número visible («Nivel 1»).
@export var number: int = 1
@export var title: String = ""
## Tema de la lección («Reverencia»), en la cabecera de la vista del nivel.
@export var theme: String = ""
## Las zonas desafío del recorrido.
@export var points: Array[PointData] = []
## Las mismas zonas desafío para «Normal», que comparten los retos salvo los que cambian un parámetro
## (piezas del rompecabezas, número de diferencias). Vacío = usa `points`.
@export var senior_points: Array[PointData] = []

@export_group("Escenario")
## Ilustración ampliada del nivel. Se muestra completa, sin deformarla.
@export var background: Texture2D
## Centro del medallón de cada zona desafío, en fracciones de la ilustración visible (de 0 a 1), en el
## orden de `points`.
@export var point_positions: PackedVector2Array = PackedVector2Array()

@export_group("Sello de Valor")
## Valor que da nombre al sello («Reverencia»). También completa su frase en la Carta Sellada.
@export var seal_name: String = ""
@export var seal_icon: Texture2D


## Igual en las dos dificultades: comparten el mapa y sus medallones.
func get_point_count() -> int:
	return points.size()


func get_points_for(difficulty: StringName) -> Array[PointData]:
	return senior_points if difficulty == Difficulty.SENIOR and not senior_points.is_empty() else points


func get_point_for(point_index: int, difficulty: StringName) -> PointData:
	return get_points_for(difficulty)[point_index]


## «Nivel 1 · Zona Desafío 2», con `point_index` desde 0.
func get_point_caption(point_index: int) -> String:
	return "Nivel %d · Zona Desafío %d" % [number, point_index + 1]


## «NIVEL 1 · REVERENCIA», o solo «NIVEL 1» sin tema.
func get_caption() -> String:
	var caption := "Nivel %d" % number
	if not theme.is_empty():
		caption += " · " + theme
	return caption.to_upper()


func has_seal() -> bool:
	return not seal_name.is_empty() and seal_icon != null


func has_scenery() -> bool:
	return background != null


func is_valid() -> bool:
	if String(id).is_empty() or points.is_empty():
		return false
	if not senior_points.is_empty() and senior_points.size() != points.size():
		return false
	for point: PointData in points + senior_points:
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
