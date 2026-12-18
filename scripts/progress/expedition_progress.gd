class_name ExpeditionProgress
extends RefCounted
## Avance del jugador, sin interfaz ni archivo. Por cada punto guarda cuántos ejercicios
## completó en orden y si el punto quedó completado (GDD, «Reglas comunes»):
## - El avance se registra al completar cada ejercicio, una sola vez y en orden.
## - Un punto se desbloquea al completar el anterior del mismo nivel.
## - Un punto en curso se reanuda desde el siguiente ejercicio pendiente.
## - Un punto completado se puede repetir desde el primero sin perder su estado.
## - Un nivel se completa con todos sus puntos y desbloquea el siguiente de la expedición.
## - Al completar un nivel su pista queda en el cuaderno. Se entrega («¡Nivel completado!») una
##   sola vez: repetir sus puntos no la vuelve a entregar.
## - Con todas las pistas se puede buscar el tesoro. Encontrarlo queda guardado: después el
##   mensaje del cofre se consulta sin repetir la búsqueda.

enum PointState { LOCKED, AVAILABLE, IN_PROGRESS, COMPLETED }
enum LevelState { LOCKED, AVAILABLE, COMPLETED }

const KEY_DONE := "done"
const KEY_COMPLETED := "completed"

## Clave «nivel/punto» → { "done": int, "completed": bool }.
var _points: Dictionary[String, Dictionary] = {}
## Identificadores de los niveles cuya pista ya se entregó.
var _revealed_clues: Dictionary[String, bool] = {}
var _treasure_found: bool = false


static func point_key(level: LevelData, point_index: int) -> String:
	return "%s/%d" % [level.id, point_index]


func get_point_state(level: LevelData, point_index: int) -> PointState:
	if is_point_completed(level, point_index):
		return PointState.COMPLETED
	if point_index > 0 and not is_point_completed(level, point_index - 1):
		return PointState.LOCKED
	if get_completed_exercises(level, point_index) > 0:
		return PointState.IN_PROGRESS
	return PointState.AVAILABLE


func is_point_unlocked(level: LevelData, point_index: int) -> bool:
	return get_point_state(level, point_index) != PointState.LOCKED


func is_point_completed(level: LevelData, point_index: int) -> bool:
	return bool(_entry(level, point_index).get(KEY_COMPLETED, false))


## Ejercicios completados en orden en un punto que aún no se completó.
func get_completed_exercises(level: LevelData, point_index: int) -> int:
	return int(_entry(level, point_index).get(KEY_DONE, 0))


## Ejercicio por el que empieza el punto: el siguiente pendiente, o el primero al repetir.
func get_start_exercise(level: LevelData, point_index: int) -> int:
	if is_point_completed(level, point_index):
		return 0
	var exercise_count := level.get_point(point_index).get_exercise_count()
	return clampi(get_completed_exercises(level, point_index), 0, exercise_count - 1)


func count_completed_points(level: LevelData) -> int:
	var count := 0
	for point_index in level.get_point_count():
		if is_point_completed(level, point_index):
			count += 1
	return count


## Primer punto sin completar, que es el que sigue en el recorrido; -1 si están todos.
func get_next_point(level: LevelData) -> int:
	for point_index in level.get_point_count():
		if not is_point_completed(level, point_index):
			return point_index
	return -1


func is_level_completed(level: LevelData) -> bool:
	return get_next_point(level) == -1


## Un nivel se desbloquea al completar el anterior de la expedición.
func get_level_state(expedition: ExpeditionData, level_index: int) -> LevelState:
	if is_level_completed(expedition.get_level(level_index)):
		return LevelState.COMPLETED
	if level_index > 0 and not is_level_completed(expedition.get_level(level_index - 1)):
		return LevelState.LOCKED
	return LevelState.AVAILABLE


func is_level_unlocked(expedition: ExpeditionData, level_index: int) -> bool:
	return get_level_state(expedition, level_index) != LevelState.LOCKED


func count_completed_levels(expedition: ExpeditionData) -> int:
	var count := 0
	for level in expedition.levels:
		if is_level_completed(level):
			count += 1
	return count


# --- Pistas ----------------------------------------------------------------------

## La pista de un nivel está en el cuaderno desde que se completa el nivel.
func has_clue(level: LevelData) -> bool:
	return is_level_completed(level)


func count_clues(expedition: ExpeditionData) -> int:
	return count_completed_levels(expedition)


func has_all_clues(expedition: ExpeditionData) -> bool:
	return count_clues(expedition) == expedition.get_level_count()


## La pista está ganada y aún no se mostró su entrega.
func is_clue_pending(level: LevelData) -> bool:
	return has_clue(level) and not _revealed_clues.has(String(level.id))


## Marca la pista como entregada. Devuelve falso si no había una entrega pendiente.
func reveal_clue(level: LevelData) -> bool:
	if not is_clue_pending(level):
		return false
	_revealed_clues[String(level.id)] = true
	return true


func get_revealed_clues() -> PackedStringArray:
	return PackedStringArray(_revealed_clues.keys())


# --- Tesoro ---------------------------------------------------------------------

func is_treasure_found() -> bool:
	return _treasure_found


## Marca el tesoro como encontrado. Devuelve falso si faltan pistas o ya estaba encontrado.
func find_treasure(expedition: ExpeditionData) -> bool:
	if _treasure_found or not has_all_clues(expedition):
		return false
	_treasure_found = true
	return true


# --- Ejercicios -------------------------------------------------------------------

## Registra el ejercicio completado. Solo avanza si es el siguiente pendiente de un punto
## desbloqueado y sin completar; devuelve falso si no cambió nada (repetición, doble aviso o
## punto bloqueado). El último ejercicio completa el punto.
func record_exercise(level: LevelData, point_index: int, exercise_index: int) -> bool:
	if not is_point_unlocked(level, point_index) or is_point_completed(level, point_index):
		return false
	var done := get_completed_exercises(level, point_index)
	if exercise_index != done:
		return false
	done += 1
	var is_completed := done >= level.get_point(point_index).get_exercise_count()
	_points[point_key(level, point_index)] = {
		KEY_DONE: 0 if is_completed else done,
		KEY_COMPLETED: is_completed,
	}
	return true


func is_empty() -> bool:
	return _points.is_empty() and _revealed_clues.is_empty() and not _treasure_found


## Avance de los puntos, para guardar; las pistas entregadas y el tesoro van aparte
## (`get_revealed_clues`, `is_treasure_found`).
func to_dict() -> Dictionary:
	return _points.duplicate(true)


## Descarta las entradas mal formadas en lugar de fallar: un archivo dañado no debe impedir jugar.
static func from_dict(source: Dictionary, revealed_clues: Array = [], treasure_found: bool = false) -> ExpeditionProgress:
	var progress := ExpeditionProgress.new()
	progress._treasure_found = treasure_found
	for level_id: Variant in revealed_clues:
		if level_id is String:
			progress._revealed_clues[level_id] = true
	for key: Variant in source:
		var entry: Variant = source[key]
		if not (key is String and entry is Dictionary):
			continue
		var done: Variant = entry.get(KEY_DONE, 0)
		var completed: Variant = entry.get(KEY_COMPLETED, false)
		if not (done is int or done is float) or not completed is bool or int(done) < 0:
			continue
		progress._points[key] = { KEY_DONE: int(done), KEY_COMPLETED: completed }
	return progress


func _entry(level: LevelData, point_index: int) -> Dictionary:
	return _points.get(point_key(level, point_index), {})
