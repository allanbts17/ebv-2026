class_name PointResult
extends RefCounted
## El puntaje de una zona desafío recién terminado, para «¡Zona desafío completada!».

var score: int = 0
var previous_best: int = 0
var stars: int = 0
var scores: Array[ExerciseScore] = []


func _init(rules: ScoringRules, run: PointRun, best: int) -> void:
	scores = run.scores.duplicate()
	score = run.get_score()
	previous_best = best
	stars = rules.get_stars(score, scores.size())


## Mejora un puntaje anterior; el primero no cuenta como récord.
func is_record() -> bool:
	return previous_best > 0 and score > previous_best
