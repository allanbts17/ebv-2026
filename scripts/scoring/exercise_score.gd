class_name ExerciseScore
extends RefCounted
## Lo que valió un ejercicio resuelto: cómo se resolvió, sus puntos y su premio por tiempo.

var points: int = 0
var bonus: int = 0
var mistakes: int = 0
var used_help: bool = false


func get_total() -> int:
	return points + bonus


func describe() -> String:
	if used_help:
		return "Con ayuda"
	match mistakes:
		0:
			return "Sin errores"
		1:
			return "1 error"
	return "%d errores" % mistakes


func to_dict() -> Dictionary:
	return {"points": points, "bonus": bonus, "mistakes": mistakes, "help": used_help}


## Nulo si los datos no son válidos.
static func from_dict(source: Variant) -> ExerciseScore:
	if not source is Dictionary or not source.get("help") is bool:
		return null
	for key: String in ["points", "bonus", "mistakes"]:
		if not ScoreBook.is_count(source.get(key)):
			return null
	var score := ExerciseScore.new()
	score.points = int(source["points"])
	score.bonus = int(source["bonus"])
	score.mistakes = int(source["mistakes"])
	score.used_help = source["help"]
	return score
