class_name WaterPathExerciseData
extends TriviaExerciseData
## «Flujo de agua»: losetas con canales que se giran hasta llevar el agua desde el manantial, que
## entra por arriba, hasta la meta, que sale por abajo.

const MIN_SIDE := 3
const MAX_SIDE := 5

@export var columns: int = 4
@export var rows: int = 4
## Tipo de cada loseta, por filas: 0 roca, 1 recta, 2 curva, 3 cruce en T.
@export var tiles: PackedInt32Array = PackedInt32Array()
## Cuartos de vuelta iniciales de cada loseta (0 a 3).
@export var rotations: PackedInt32Array = PackedInt32Array()
## Columna por la que entra el agua (arriba) y por la que debe salir (abajo).
@export var start_column: int = 0
@export var goal_column: int = 3
## Adónde llega el agua, para la instrucción («guía el agua hasta el árbol»).
@export var goal_name: String = "el árbol"
## Opcional: dibujo de la meta. Vacío = un árbol seco que reverdece.
@export var goal_image: Texture2D


func get_format_name() -> String:
	return "Flujo de agua"


## Válido si existe un camino y no viene ya resuelto.
func is_valid() -> bool:
	if not super() or goal_name.strip_edges().is_empty() or columns < MIN_SIDE or columns > MAX_SIDE or rows < MIN_SIDE or rows > MAX_SIDE:
		return false
	if tiles.size() != columns * rows or rotations.size() != tiles.size():
		return false
	if start_column < 0 or start_column >= columns or goal_column < 0 or goal_column >= columns:
		return false
	for index in tiles.size():
		if tiles[index] < 0 or tiles[index] > 3 or rotations[index] < 0 or rotations[index] > 3:
			return false
	var board := WaterPathBoard.new(self)
	return not board.is_solved() and not board.find_solution().is_empty()
