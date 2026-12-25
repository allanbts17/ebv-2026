class_name LabExercise
extends LevelData
## Un reto suelto del laboratorio, presentado como un nivel de una sola zona desafío para jugarlo con la
## misma `PointSession` del juego.

var caption: String


## `senior` es la variante de «Normal»; en la mayoría es el mismo reto.
static func create(junior: TriviaExerciseData, senior: TriviaExerciseData, text: String) -> LabExercise:
	var level := LabExercise.new()
	level.id = &"lab_ejercicio"
	level.caption = text
	level.points = [_make_point(junior)]
	level.senior_points = [_make_point(senior)]
	return level


func get_exercise(difficulty: StringName) -> TriviaExerciseData:
	return get_point_for(0, difficulty).get_exercise(0)


func get_point_caption(_point_index: int) -> String:
	return caption


static func _make_point(exercise: TriviaExerciseData) -> PointData:
	var point := PointData.new()
	point.exercises = [exercise]
	return point
