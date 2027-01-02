class_name ScoringRules
extends Resource
## Reglas del tiempo, los puntos, las estrellas y los rangos (GDD, «Tiempo y puntuación»). Los valores
## se ajustan en `data/puntuacion/reglas.tres` sin tocar el código.

const DEFAULT_PATH := "res://data/puntuacion/reglas.tres"
const MAX_STARS := 3
## Promedio de puntos por reto con que se ganaban 2 y 3 estrellas hasta la versión 6 del avance.
const LEGACY_TWO_STARS_AVERAGE := 70
const LEGACY_THREE_STARS_AVERAGE := 100

@export_group("Puntos por reto")
@export var points_no_mistakes: int = 100
@export var points_one_mistake: int = 70
@export var points_more_mistakes: int = 50
@export var points_with_help: int = 30
## Premio máximo por rapidez, solo jugando con tiempo, sin errores y sin ayuda.
@export var max_time_bonus: int = 50
## Usando como mucho esta parte del tiempo del reto se gana el premio completo; desde ahí baja
## hasta 0 al agotarlo.
@export_range(0.0, 0.9) var full_bonus_ratio: float = 0.3

@export_group("Estrellas")
## Errores permitidos entre todos los retos del desafío. La rapidez no cuenta. Las 3 estrellas exigen
## además no usar «Ver ayuda»; completar el desafío da siempre 1.
@export var three_stars_max_mistakes: int = 1
@export var two_stars_max_mistakes: int = 3
## Retos resueltos con «Ver ayuda» permitidos para 2 estrellas.
@export var two_stars_max_helps: int = 1

@export_group("Rangos")
## De menor a mayor; el primero empieza en 0. El último exige además todas las estrellas.
@export var rank_names: PackedStringArray = PackedStringArray()
@export var rank_scores: PackedInt32Array = PackedInt32Array()

@export_group("Tiempo")
## Segundos de cada formato, por el archivo de sus datos (`TriviaExerciseData.VIEW_SCENES`).
## x = Fácil, y = Normal.
@export var format_seconds: Dictionary[String, Vector2i] = {}
## Para un formato que no esté en la lista.
@export var default_seconds: Vector2i = Vector2i(90, 50)
## Tiempo extra que se suma cada vez que se acaba la arena.
@export var extra_time_per_retry: float = 0.25
## Desde cuántos segundos avisa el reloj.
@export var warning_seconds: float = 15.0


static func load_default() -> ScoringRules:
	return load(DEFAULT_PATH) as ScoringRules


func is_valid() -> bool:
	if rank_names.is_empty() or rank_names.size() != rank_scores.size() or rank_scores[0] != 0:
		return false
	for index in range(1, rank_scores.size()):
		if rank_scores[index] <= rank_scores[index - 1]:
			return false
	for seconds: Vector2i in format_seconds.values():
		if seconds.x <= 0 or seconds.y <= 0:
			return false
	return default_seconds.x > 0 and default_seconds.y > 0


# --- Puntos -----------------------------------------------------------------------

func get_base_points(mistakes: int, used_help: bool) -> int:
	if used_help:
		return points_with_help
	match mistakes:
		0:
			return points_no_mistakes
		1:
			return points_one_mistake
	return points_more_mistakes


## Premio por resolverlo en `elapsed` segundos, de 5 en 5.
func get_time_bonus(elapsed: float, seconds: float) -> int:
	if seconds <= 0.0:
		return 0
	var saved := clampf((1.0 - elapsed / seconds) / (1.0 - full_bonus_ratio), 0.0, 1.0)
	return mini(roundi(saved * max_time_bonus / 5.0) * 5, max_time_bonus)


func get_max_points(exercise_count: int) -> int:
	return (points_no_mistakes + max_time_bonus) * exercise_count


## De 1 a 3 según los errores y ayudas de todo el desafío; 0 sin retos resueltos.
func get_stars(scores: Array[ExerciseScore]) -> int:
	if scores.is_empty():
		return 0
	var mistakes := 0
	var helps := 0
	for score in scores:
		mistakes += score.mistakes
		helps += int(score.used_help)
	if mistakes <= three_stars_max_mistakes and helps == 0:
		return 3
	return 2 if mistakes <= two_stars_max_mistakes and helps <= two_stars_max_helps else 1


## Las estrellas que tenía un puntaje guardado antes de que se contaran los errores.
static func get_legacy_stars(score: int, exercise_count: int) -> int:
	if score <= 0 or exercise_count <= 0:
		return 0
	if score >= LEGACY_THREE_STARS_AVERAGE * exercise_count:
		return 3
	return 2 if score >= LEGACY_TWO_STARS_AVERAGE * exercise_count else 1


# --- Rangos -----------------------------------------------------------------------

## `missing_stars`: las que faltan en toda la expedición. Con una sola no se llega al rango más alto.
func get_rank_index(total: int, missing_stars: int) -> int:
	var rank := 0
	for index in rank_scores.size():
		if total >= rank_scores[index]:
			rank = index
	if missing_stars > 0:
		rank = mini(rank, maxi(rank_scores.size() - 2, 0))
	return rank


func get_rank_name(total: int, missing_stars: int) -> String:
	return rank_names[get_rank_index(total, missing_stars)]


func is_top_rank(total: int, missing_stars: int) -> bool:
	return get_rank_index(total, missing_stars) == rank_names.size() - 1


# --- Tiempo -----------------------------------------------------------------------

func get_exercise_seconds(data: TriviaExerciseData, difficulty: StringName) -> int:
	var file_name := (data.get_script() as Script).resource_path.get_file()
	var seconds: Vector2i = format_seconds.get(file_name, default_seconds)
	return seconds.x if Difficulty.shows_guides(difficulty) else seconds.y


## Tiempo del desafío desde un reto, con el extra de las veces que ya se acabó la arena.
func get_point_seconds(point: PointData, difficulty: StringName, first_exercise: int = 0, retries: int = 0) -> float:
	var seconds := 0
	for index in range(first_exercise, point.get_exercise_count()):
		seconds += get_exercise_seconds(point.get_exercise(index), difficulty)
	return seconds * (1.0 + extra_time_per_retry * retries)
