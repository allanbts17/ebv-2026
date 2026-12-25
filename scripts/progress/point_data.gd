class_name PointData
extends Resource
## Una zona desafío del recorrido: la serie ordenada de retos que el niño juega seguidos. Los
## retos pueden ser de formatos distintos y repetirse entre zonas desafío.

@export var exercises: Array[TriviaExerciseData] = []


func get_exercise_count() -> int:
	return exercises.size()


func get_exercise(exercise_index: int) -> TriviaExerciseData:
	return exercises[exercise_index]


func is_valid() -> bool:
	if exercises.is_empty():
		return false
	for exercise in exercises:
		if exercise == null or not exercise.is_valid():
			return false
	return true
