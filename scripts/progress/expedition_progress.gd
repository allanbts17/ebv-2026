class_name ExpeditionProgress
extends RefCounted
## Avance del jugador, sin interfaz ni archivo. Por cada desafío guarda cuántos retos
## completó en orden y si el desafío quedó completado (GDD, «Reglas comunes»):
## - El avance se registra al completar cada reto, una sola vez y en orden.
## - Un desafío se desbloquea al completar el anterior de la misma zona.
## - Un desafío en curso se reanuda desde el siguiente reto pendiente.
## - Un desafío completado se puede repetir desde el primer reto sin perder su estado.
## - Una zona se completa con todos sus desafíos y desbloquea la siguiente de la expedición.
## - Al completar una zona su Sello de Valor queda en el cuaderno. Se entrega («¡Zona
##   completado!») una sola vez: repetir sus desafíos no lo vuelve a entregar.
## - Con todos los sellos se puede abrir la Carta Sellada. Abrirla queda guardado: después su
##   mensaje se consulta sin volver a colocar los sellos.
## - Cada escena de diálogo aparece sola una vez.
## - El mejor puntaje de cada desafío y el intento a medias van en `scores`; no desbloquean nada.
## Cada dificultad tiene su propio avance: `difficulty` dice qué retos cuenta.

enum PointState { LOCKED, AVAILABLE, IN_PROGRESS, COMPLETED }
enum LevelState { LOCKED, AVAILABLE, COMPLETED }

const KEY_DONE := "done"
const KEY_COMPLETED := "completed"

## Modo debug (`GameSettings.apply`): ninguna zona ni desafío se bloquea.
static var unlock_all: bool = false

var difficulty: StringName = Difficulty.JUNIOR
var scores := ScoreBook.new()

## Clave «zona/desafío» → { "done": int, "completed": bool }.
var _points: Dictionary[String, Dictionary] = {}
## Identificadores de las zonas cuyo sello ya se entregó.
var _delivered_seals: Dictionary[String, bool] = {}
var _letter_opened: bool = false
## Identificadores de las escenas de diálogo ya vistas.
var _seen_dialogues: Dictionary[String, bool] = {}


static func point_key(level: LevelData, point_index: int) -> String:
	return "%s/%d" % [level.id, point_index]


func get_point_state(level: LevelData, point_index: int) -> PointState:
	if is_point_completed(level, point_index):
		return PointState.COMPLETED
	if not unlock_all and point_index > 0 and not is_point_completed(level, point_index - 1):
		return PointState.LOCKED
	if get_completed_exercises(level, point_index) > 0:
		return PointState.IN_PROGRESS
	return PointState.AVAILABLE


func is_point_unlocked(level: LevelData, point_index: int) -> bool:
	return get_point_state(level, point_index) != PointState.LOCKED


func is_point_completed(level: LevelData, point_index: int) -> bool:
	return bool(_entry(level, point_index).get(KEY_COMPLETED, false))


## Retos completados en orden en un desafío que aún no se completó.
func get_completed_exercises(level: LevelData, point_index: int) -> int:
	return int(_entry(level, point_index).get(KEY_DONE, 0))


## Reto por el que empieza el desafío: el siguiente pendiente, o el primero al repetir.
func get_start_exercise(level: LevelData, point_index: int) -> int:
	if is_point_completed(level, point_index):
		return 0
	var exercise_count := level.get_point_for(point_index, difficulty).get_exercise_count()
	return clampi(get_completed_exercises(level, point_index), 0, exercise_count - 1)


func count_completed_points(level: LevelData) -> int:
	var count := 0
	for point_index in level.get_point_count():
		if is_point_completed(level, point_index):
			count += 1
	return count


## Primer desafío sin completar, que es el que sigue en el recorrido; -1 si están todos.
func get_next_point(level: LevelData) -> int:
	for point_index in level.get_point_count():
		if not is_point_completed(level, point_index):
			return point_index
	return -1


func is_level_completed(level: LevelData) -> bool:
	return get_next_point(level) == -1


## Una zona se desbloquea al completar la anterior de la expedición.
func get_level_state(expedition: ExpeditionData, level_index: int) -> LevelState:
	if is_level_completed(expedition.get_level(level_index)):
		return LevelState.COMPLETED
	if not unlock_all and level_index > 0 and not is_level_completed(expedition.get_level(level_index - 1)):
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


# --- Sellos ----------------------------------------------------------------------

## El sello de una zona está en el cuaderno desde que se completa la zona.
func has_seal(level: LevelData) -> bool:
	return is_level_completed(level)


func count_seals(expedition: ExpeditionData) -> int:
	return count_completed_levels(expedition)


func has_all_seals(expedition: ExpeditionData) -> bool:
	return count_seals(expedition) == expedition.get_level_count()


## El sello está ganado y aún no se mostró su entrega.
func is_seal_pending(level: LevelData) -> bool:
	return has_seal(level) and not _delivered_seals.has(String(level.id))


## Marca el sello como entregado. Devuelve falso si no había una entrega pendiente.
func deliver_seal(level: LevelData) -> bool:
	if not is_seal_pending(level):
		return false
	_delivered_seals[String(level.id)] = true
	return true


func get_delivered_seals() -> PackedStringArray:
	return PackedStringArray(_delivered_seals.keys())


# --- Carta ----------------------------------------------------------------------

func is_letter_opened() -> bool:
	return _letter_opened


## Marca la Carta Sellada como abierta. Devuelve falso si faltan sellos o ya estaba abierta.
func open_letter(expedition: ExpeditionData) -> bool:
	if _letter_opened or not has_all_seals(expedition):
		return false
	_letter_opened = true
	return true


# --- Diálogos -------------------------------------------------------------------

func has_seen_dialogue(id: StringName) -> bool:
	return _seen_dialogues.has(String(id))


## Devuelve falso si ya estaba vista.
func mark_dialogue_seen(id: StringName) -> bool:
	if has_seen_dialogue(id):
		return false
	_seen_dialogues[String(id)] = true
	return true


func get_seen_dialogues() -> PackedStringArray:
	return PackedStringArray(_seen_dialogues.keys())


## Para volver a verlas (modo debug).
func clear_seen_dialogues() -> void:
	_seen_dialogues.clear()


# --- Retos -------------------------------------------------------------------

## Registra el reto completado. Solo avanza si es el siguiente pendiente de un desafío
## desbloqueado y sin completar; devuelve falso si no cambió nada (repetición, doble aviso o
## desafío bloqueado). El último reto completa el desafío.
func record_exercise(level: LevelData, point_index: int, exercise_index: int) -> bool:
	if point_index < 0 or point_index >= level.get_point_count():
		return false
	if exercise_index < 0 or exercise_index >= level.get_point_for(point_index, difficulty).get_exercise_count():
		return false
	if not is_point_unlocked(level, point_index) or is_point_completed(level, point_index):
		return false
	var done := get_completed_exercises(level, point_index)
	if exercise_index != done:
		return false
	done += 1
	var is_completed := done >= level.get_point_for(point_index, difficulty).get_exercise_count()
	_points[point_key(level, point_index)] = {
		KEY_DONE: 0 if is_completed else done,
		KEY_COMPLETED: is_completed,
	}
	return true


## Se acabó el tiempo: el desafío vuelve a empezar desde su primer reto. Un desafío ya completado
## no se pierde.
func restart_point(level: LevelData, point_index: int, run: PointRun) -> void:
	if is_point_completed(level, point_index):
		return
	var key := point_key(level, point_index)
	_points.erase(key)
	scores.set_run(key, run)


# --- Puntaje ----------------------------------------------------------------------

## El mejor puntaje del desafío; 0 si no tiene, como los completados antes de que hubiera puntaje.
func get_point_score(level: LevelData, point_index: int) -> int:
	return scores.get_best(point_key(level, point_index)) if is_point_completed(level, point_index) else 0


## Las mejores estrellas del desafío, de 0 a 3.
func get_point_stars(level: LevelData, point_index: int) -> int:
	return scores.get_stars(point_key(level, point_index)) if is_point_completed(level, point_index) else 0


func get_level_score(level: LevelData) -> int:
	var total := 0
	for point_index in level.get_point_count():
		total += get_point_score(level, point_index)
	return total


func get_level_stars(level: LevelData) -> int:
	var total := 0
	for point_index in level.get_point_count():
		total += get_point_stars(level, point_index)
	return total


func get_total_score(expedition: ExpeditionData) -> int:
	var total := 0
	for level in expedition.levels:
		total += get_level_score(level)
	return total


func get_max_stars(expedition: ExpeditionData) -> int:
	var total := 0
	for level in expedition.levels:
		total += level.get_point_count() * ScoringRules.MAX_STARS
	return total


## Las estrellas que faltan en toda la expedición; el rango más alto exige que no falte ninguna.
func count_missing_stars(expedition: ExpeditionData) -> int:
	var missing := get_max_stars(expedition)
	for level in expedition.levels:
		missing -= get_level_stars(level)
	return missing


## Los diálogos vistos y los puntajes no cuentan como avance.
func is_empty() -> bool:
	return _points.is_empty() and _delivered_seals.is_empty() and not _letter_opened


## Avance de los desafíos, para guardar; los sellos entregados, la carta
## y los diálogos vistos van aparte (`get_delivered_seals`, `is_letter_opened`, `get_seen_dialogues`).
func to_dict() -> Dictionary:
	return _points.duplicate(true)


## Descarta las entradas mal formadas en lugar de fallar: un archivo dañado no debe impedir jugar.
static func from_dict(source: Dictionary, delivered_seals: Array = [], letter_opened: bool = false,
		seen_dialogues: Array = [], saved_scores: Variant = null) -> ExpeditionProgress:
	var progress := ExpeditionProgress.new()
	progress.scores = ScoreBook.from_dict(saved_scores)
	progress._letter_opened = letter_opened
	for level_id: Variant in delivered_seals:
		if level_id is String:
			progress._delivered_seals[level_id] = true
	for dialogue_id: Variant in seen_dialogues:
		if dialogue_id is String:
			progress._seen_dialogues[dialogue_id] = true
	for key: Variant in source:
		var entry: Variant = source[key]
		if not (key is String and entry is Dictionary):
			continue
		var done: Variant = entry.get(KEY_DONE)
		var completed: Variant = entry.get(KEY_COMPLETED)
		if not (done is int or done is float) or not completed is bool:
			continue
		# JSON lee los enteros como float. No conviertas fracciones, infinitos ni desbordamientos.
		if not is_finite(float(done)) or done < 0 or done > 2147483647 or float(done) != floorf(float(done)):
			continue
		if completed and int(done) != 0:
			continue
		progress._points[key] = { KEY_DONE: int(done), KEY_COMPLETED: completed }
	return progress


## Copia aislada para intentar una operación antes de confirmar su persistencia.
func snapshot() -> ExpeditionProgress:
	var copy := ExpeditionProgress.new()
	copy.replace_with(self)
	return copy


## Conserva la identidad del modelo compartido por las pantallas.
func replace_with(other: ExpeditionProgress) -> void:
	difficulty = other.difficulty
	_points = other._points.duplicate(true)
	_delivered_seals = other._delivered_seals.duplicate()
	_letter_opened = other._letter_opened
	_seen_dialogues = other._seen_dialogues.duplicate()
	scores = other.scores.copy()


## Solo conserva la cadena válida de desafíos desbloqueados. Una entrada incoherente se vuelve
## a jugar; no se inventan aciertos ni se destruye el avance válido que la precede.
func sanitize_for_levels(levels: Array[LevelData]) -> void:
	var valid_points: Dictionary[String, Dictionary] = {}
	var valid_seals: Dictionary[String, bool] = {}
	var completed: Array[String] = []
	var pending: Array[String] = []
	var unlocked := true
	for level in levels:
		if level == null or not unlocked:
			unlocked = false
			break
		for index in level.get_point_count():
			var entry := _entry(level, index)
			if entry.is_empty():
				pending.append(point_key(level, index))
				unlocked = false
				break
			valid_points[point_key(level, index)] = entry
			if not bool(entry[KEY_COMPLETED]):
				pending.append(point_key(level, index))
				unlocked = false
				break
			completed.append(point_key(level, index))
			_keep_legacy_stars(level, index)
		if unlocked and _delivered_seals.has(String(level.id)):
			valid_seals[String(level.id)] = true
	_points = valid_points
	scores.keep_only(completed, pending)
	_delivered_seals = valid_seals
	_letter_opened = _letter_opened and unlocked and not levels.is_empty()


## Un avance anterior a la versión 7 no guardaba las estrellas: conserva las que ya mostraba.
func _keep_legacy_stars(level: LevelData, point_index: int) -> void:
	var key := point_key(level, point_index)
	if scores.get_stars(key) == 0:
		scores.submit_stars(key, ScoringRules.get_legacy_stars(scores.get_best(key),
				level.get_point_for(point_index, difficulty).get_exercise_count()))


## También protege a quien usa from_dict sin disponer todavía de la expedición.
func _entry(level: LevelData, point_index: int) -> Dictionary:
	if point_index < 0 or point_index >= level.get_point_count():
		return {}
	var entry: Dictionary = _points.get(point_key(level, point_index), {})
	if entry.is_empty():
		return {}
	var total := level.get_point_for(point_index, difficulty).get_exercise_count()
	var done := int(entry[KEY_DONE])
	if total <= 0 or done < 0 or done >= total:
		return {}
	return entry
