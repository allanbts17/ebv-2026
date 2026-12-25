class_name WaterPathBoard
extends RefCounted
## Tablero de «Flujo de agua», sin interfaz: giros, hasta dónde llega el agua y una solución para
## la ayuda. Los lados abiertos de una loseta son bits: arriba 1, derecha 2, abajo 4, izquierda 8.

enum Tile { ROCK, STRAIGHT, CURVE, TEE }

const TOP := 1
const RIGHT := 2
const BOTTOM := 4
const LEFT := 8
const SIDES: Array[int] = [TOP, RIGHT, BOTTOM, LEFT]
## Lados abiertos de cada tipo sin girar.
const OPENINGS: Array[int] = [0, TOP | BOTTOM, TOP | RIGHT, TOP | RIGHT | BOTTOM]

var columns: int
var rows: int
var tiles: PackedInt32Array
var rotations: PackedInt32Array
var start_cell: int
var goal_cell: int


func _init(data: WaterPathExerciseData) -> void:
	columns = data.columns
	rows = data.rows
	tiles = data.tiles.duplicate()
	rotations = data.rotations.duplicate()
	start_cell = data.start_column
	goal_cell = (rows - 1) * columns + data.goal_column


func rotate_tile(cell: int) -> bool:
	if tiles[cell] == Tile.ROCK:
		return false
	rotations[cell] = (rotations[cell] + 1) % 4
	return true


func get_openings(cell: int) -> int:
	return turn_openings(OPENINGS[tiles[cell]], rotations[cell])


static func turn_openings(openings: int, turns: int) -> int:
	return ((openings << turns) | (openings >> (4 - turns))) & 15


static func opposite(side: int) -> int:
	return turn_openings(side, 2)


## Celda vecina por ese lado, o -1 si se sale del tablero.
func get_neighbor(cell: int, side: int) -> int:
	var column := cell % columns
	match side:
		TOP:
			return cell - columns if cell >= columns else -1
		BOTTOM:
			return cell + columns if cell + columns < tiles.size() else -1
		RIGHT:
			return cell + 1 if column < columns - 1 else -1
	return cell - 1 if column > 0 else -1


## Losetas con agua, en el orden en que les llega.
func get_wet_cells() -> Array[int]:
	var wet: Array[int] = []
	wet.assign(get_flow().keys())
	return wet


## Recorrido del agua: loseta → lado por el que le entra, en el orden en que les llega.
func get_flow() -> Dictionary[int, int]:
	var flow: Dictionary[int, int] = {}
	if get_openings(start_cell) & TOP == 0:
		return flow
	flow[start_cell] = TOP
	var wet: Array[int] = [start_cell]
	var next := 0
	while next < wet.size():
		var cell := wet[next]
		next += 1
		for side in SIDES:
			var neighbor := get_neighbor(cell, side)
			if get_openings(cell) & side != 0 and neighbor != -1 and not flow.has(neighbor) \
					and get_openings(neighbor) & opposite(side) != 0:
				flow[neighbor] = opposite(side)
				wet.append(neighbor)
	return flow


func is_solved() -> bool:
	return get_openings(goal_cell) & BOTTOM != 0 and get_wet_cells().has(goal_cell)


## Camino posible: celda → lados que debe tener abiertos, en orden. Vacío si no existe.
func find_solution() -> Dictionary[int, int]:
	var path: Dictionary[int, int] = {}
	_search(start_cell, TOP, path)
	return path


## Primera loseta del camino que aún no está bien girada; -1 si no falta ninguna.
func next_wrong_cell() -> int:
	var path := find_solution()
	for cell in path:
		if get_openings(cell) & path[cell] != path[cell]:
			return cell
	return -1


func _search(cell: int, entry: int, path: Dictionary[int, int]) -> bool:
	# Prueba primero los giros que ya están hechos, para no contradecir lo que lleva el niño.
	var exits := SIDES.duplicate()
	exits.sort_custom(func(a: int, b: int) -> bool:
		return get_openings(cell) & a != 0 and get_openings(cell) & b == 0)
	for side: int in exits:
		if side == entry or not _can_open(tiles[cell], entry | side):
			continue
		path[cell] = entry | side
		if cell == goal_cell and side == BOTTOM:
			return true
		var neighbor := get_neighbor(cell, side)
		if neighbor != -1 and not path.has(neighbor) and _search(neighbor, opposite(side), path):
			return true
		path.erase(cell)
	return false


func _can_open(tile: int, sides: int) -> bool:
	for turns in 4:
		if turn_openings(OPENINGS[tile], turns) & sides == sides:
			return true
	return false
