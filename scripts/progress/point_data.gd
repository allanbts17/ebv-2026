class_name PointData
extends Resource
## Un punto del recorrido: la serie ordenada de ejercicios que el niño juega seguidos. Los
## ejercicios pueden ser de formatos distintos y repetirse entre puntos.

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
