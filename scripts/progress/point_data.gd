class_name PointData
extends Resource
## Un desafío del recorrido: la serie ordenada de retos que el niño juega seguidos. Los
## retos pueden ser de formatos distintos y repetirse entre desafíos.
## La expedición real los nombra por su ruta (`exercise_paths`) y se cargan al abrir el desafío: así
## el juego arranca sin leer las imágenes de los 75 retos.

## Archivos de los retos, en orden. Tiene prioridad sobre `exercises`.
@export var exercise_paths: PackedStringArray = PackedStringArray()
## Retos incluidos directamente (pruebas y laboratorio).
@export var exercises: Array[TriviaExerciseData] = []

## Los de `exercise_paths` ya cargados, por su ruta.
var _loaded: Dictionary[String, TriviaExerciseData] = {}


func get_exercise_count() -> int:
	return exercises.size() if exercise_paths.is_empty() else exercise_paths.size()


## Nulo si su archivo falta o no es un reto.
func get_exercise(exercise_index: int) -> TriviaExerciseData:
	if exercise_paths.is_empty():
		return exercises[exercise_index]
	var path := exercise_paths[exercise_index]
	if not _loaded.has(path):
		var exercise := load(path) as TriviaExerciseData
		if exercise == null:
			return null
		_loaded[path] = exercise
	return _loaded[path]


## Todos los retos, cargando los que falten.
func get_exercises() -> Array[TriviaExerciseData]:
	var list: Array[TriviaExerciseData] = []
	for index in get_exercise_count():
		list.append(get_exercise(index))
	return list


## Carga los retos y los comprueba a fondo. Se llama antes de jugar el desafío.
func prepare() -> bool:
	return get_exercise_count() > 0 and get_exercises().all(
			func(exercise: TriviaExerciseData) -> bool: return exercise != null and exercise.is_valid())


## Libera la memoria de los retos cargados por su ruta; se vuelven a cargar al pedirlos.
func release() -> void:
	_loaded.clear()


## No carga nada: de los retos nombrados por su ruta solo comprueba que existan (ver `prepare`).
func is_valid() -> bool:
	if exercise_paths.is_empty():
		return prepare()
	for path in exercise_paths:
		if not ResourceLoader.exists(path):
			return false
	return true
