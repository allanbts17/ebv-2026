class_name LevelData
extends Resource
## Una zona de la expedición con sus desafíos en el orden del recorrido y, si se muestra en el
## juego, su escenario: la ilustración ampliada y dónde va el medallón de cada desafío.

## Identifica la zona en el archivo de progreso. No cambiarlo después de publicar el juego.
@export var id: StringName = &""
## Número visible («Zona 1»).
@export var number: int = 1
@export var title: String = ""
## Tema de la lección («Reverencia»), en la cabecera de la vista de la zona.
@export var theme: String = ""
## Pista o sección musical propia de esta zona (`AudioManager`). Vacío = usa la música general de exploración.
@export var music_id: StringName = &""
## Los desafíos del recorrido.
@export var points: Array[PointData] = []
## Los mismos desafíos para «Normal», que comparten los retos salvo los que cambian un parámetro
## (piezas del rompecabezas, número de diferencias). Vacío = usa `points`.
@export var senior_points: Array[PointData] = []

@export_group("Escenario")
## Archivo de la ilustración ampliada de la zona, que se carga al mostrarla (`get_background`). Se ve
## completa, sin deformarla.
@export_file("*.webp", "*.png") var background_path: String = ""
## Ilustración incluida directamente (pruebas), si no hay `background_path`.
@export var background: Texture2D
## Centro del medallón de cada desafío, en fracciones de la ilustración visible (de 0 a 1), en el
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


## «Zona 1 · Desafío 2», con `point_index` desde 0.
func get_point_caption(point_index: int) -> String:
	return "Zona %d · Desafío %d" % [number, point_index + 1]


## «ZONA 1 · REVERENCIA», o solo «ZONA 1» sin tema.
func get_caption() -> String:
	var caption := "Zona %d" % number
	if not theme.is_empty():
		caption += " · " + theme
	return caption.to_upper()


func has_seal() -> bool:
	return not seal_name.is_empty() and seal_icon != null


func has_scenery() -> bool:
	return background != null if background_path.is_empty() else ResourceLoader.exists(background_path)


func get_background() -> Texture2D:
	return background if background_path.is_empty() else load(background_path) as Texture2D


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
