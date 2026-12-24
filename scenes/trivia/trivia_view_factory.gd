class_name TriviaViewFactory
extends RefCounted
## Elige la escena registrada por el recurso. No instancia formatos ni datos inválidos.


static func create_view(data: TriviaExerciseData) -> TriviaExerciseView:
	if data == null or not data.is_valid():
		return null
	var scene := load(data.get_view_scene_path()) as PackedScene
	if scene == null:
		push_error("No se pudo cargar la vista de «%s»." % data.get_format_name())
		return null
	var instance := scene.instantiate()
	if not instance is TriviaExerciseView:
		instance.free()
		return null
	return instance as TriviaExerciseView
