class_name PointRun
extends RefCounted
## Un intento de completar una zona desafío: el tiempo que queda, las veces que se acabó, los puntos de los
## retos resueltos y los errores del actual. No conoce pantallas. Se guarda al salir a mitad
## de la zona desafío, así que ni salir ni «Reiniciar» devuelven tiempo ni borran errores.

## Falso con «Jugar sin tiempo»: el reloj no corre y no hay premio por rapidez.
var is_timed: bool = true
var time_limit: float = 0.0
var time_left: float = 0.0
## Veces que se acabó la arena en esta zona desafío.
var retries: int = 0
var scores: Array[ExerciseScore] = []
## Del reto actual.
var mistakes: int = 0
var used_help: bool = false
var elapsed: float = 0.0


## Empieza la zona desafío. `first_exercise` es mayor que 0 en una zona desafío a medias de antes de que hubiera
## puntaje: sus retos hechos valen el mínimo sin ayuda.
static func begin(rules: ScoringRules, point: PointData, difficulty: StringName, first_exercise: int = 0,
		retry_count: int = 0) -> PointRun:
	var run := PointRun.new()
	run.retries = retry_count
	run.time_limit = rules.get_point_seconds(point, difficulty, first_exercise, retry_count)
	run.time_left = run.time_limit
	for index in first_exercise:
		var score := ExerciseScore.new()
		score.mistakes = 2
		score.points = rules.get_base_points(score.mistakes, false)
		run.scores.append(score)
	return run


## Corre el reloj. Devuelve verdadero solo cuando se acaba el tiempo.
func tick(delta: float) -> bool:
	# También sin tiempo: activarlo después no debe regalar el premio.
	elapsed += delta
	if not is_timed or time_left <= 0.0:
		return false
	time_left = maxf(time_left - delta, 0.0)
	return time_left <= 0.0


## Puntúa el reto actual y pasa al siguiente.
func finish_exercise(rules: ScoringRules, exercise_seconds: float) -> void:
	var score := ExerciseScore.new()
	score.mistakes = mistakes
	score.used_help = used_help
	score.points = rules.get_base_points(mistakes, used_help)
	if is_timed and mistakes == 0 and not used_help:
		score.bonus = rules.get_time_bonus(elapsed, exercise_seconds)
	scores.append(score)
	mistakes = 0
	used_help = false
	elapsed = 0.0


func get_score() -> int:
	var total := 0
	for score in scores:
		total += score.get_total()
	return total


func copy() -> PointRun:
	var other := PointRun.new()
	other.is_timed = is_timed
	other.time_limit = time_limit
	other.time_left = time_left
	other.retries = retries
	other.scores = scores.duplicate()
	other.mistakes = mistakes
	other.used_help = used_help
	other.elapsed = elapsed
	return other


func to_dict() -> Dictionary:
	return {
		"time_limit": time_limit, "time_left": time_left, "retries": retries,
		"scores": scores.map(func(score: ExerciseScore) -> Dictionary: return score.to_dict()),
		"mistakes": mistakes, "help": used_help, "elapsed": elapsed,
	}


## Nulo si los datos no son válidos: entonces el intento empieza de nuevo.
static func from_dict(source: Variant) -> PointRun:
	if not source is Dictionary or not source.get("scores") is Array or not source.get("help") is bool:
		return null
	for key: String in ["time_limit", "time_left", "elapsed"]:
		var value: Variant = source.get(key)
		if not (value is float or value is int) or not is_finite(value) or value < 0:
			return null
	if not ScoreBook.is_count(source.get("retries")) or not ScoreBook.is_count(source.get("mistakes")):
		return null
	var run := PointRun.new()
	run.time_limit = float(source["time_limit"])
	run.time_left = minf(float(source["time_left"]), run.time_limit)
	run.elapsed = float(source["elapsed"])
	run.retries = int(source["retries"])
	run.mistakes = int(source["mistakes"])
	run.used_help = source["help"]
	if run.time_left <= 0.0:
		return null
	for entry: Variant in source["scores"]:
		var score := ExerciseScore.from_dict(entry)
		if score == null:
			return null
		run.scores.append(score)
	return run
