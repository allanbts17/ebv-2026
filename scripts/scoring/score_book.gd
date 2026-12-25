class_name ScoreBook
extends RefCounted
## Los puntajes de un modo: el mejor de cada zona desafío y los intentos a medias. Las claves son las de
## `ExpeditionProgress.point_key`. Forma parte del avance y se guarda con él.

const MAX_COUNT := 1_000_000

var _best: Dictionary[String, int] = {}
var _runs: Dictionary[String, Dictionary] = {}


## 0 si la zona desafío no tiene puntaje.
func get_best(key: String) -> int:
	return _best.get(key, 0)


## Guarda el puntaje solo si mejora el anterior. Devuelve si lo mejoró.
func submit(key: String, score: int) -> bool:
	if score <= get_best(key):
		return false
	_best[key] = score
	return true


## Nulo si no hay un intento a medias válido.
func get_run(key: String) -> PointRun:
	return PointRun.from_dict(_runs.get(key))


func set_run(key: String, run: PointRun) -> void:
	_runs[key] = run.to_dict()


func clear_run(key: String) -> void:
	_runs.erase(key)


func copy() -> ScoreBook:
	var other := ScoreBook.new()
	other._best = _best.duplicate()
	other._runs = _runs.duplicate(true)
	return other


## Conserva los puntajes de las zonas desafío completadas y los intentos de las que siguen sin completar.
func keep_only(completed: Array[String], pending: Array[String]) -> void:
	for key: String in _best.keys():
		if not completed.has(key):
			_best.erase(key)
	for key: String in _runs.keys():
		if not pending.has(key):
			_runs.erase(key)


func to_dict() -> Dictionary:
	return {"best": _best.duplicate(), "runs": _runs.duplicate(true)}


## Descarta lo mal formado, como el resto del avance.
static func from_dict(source: Variant) -> ScoreBook:
	var book := ScoreBook.new()
	if not source is Dictionary:
		return book
	var best: Variant = source.get("best")
	if best is Dictionary:
		for key: Variant in best:
			if key is String and is_count(best[key]):
				book._best[key] = int(best[key])
	var runs: Variant = source.get("runs")
	if runs is Dictionary:
		for key: Variant in runs:
			if key is String and PointRun.from_dict(runs[key]) != null:
				book._runs[key] = runs[key]
	return book


## Un entero no negativo razonable; JSON lee los enteros como float.
static func is_count(value: Variant) -> bool:
	if not (value is int or value is float) or not is_finite(value):
		return false
	return value >= 0 and value <= MAX_COUNT and float(value) == floorf(float(value))
