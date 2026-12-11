class_name TriviaViewFactory
extends RefCounted
## Elige la escena que representa cada tipo de datos de trivia.

const CHOICE_VIEW: PackedScene = preload("res://scenes/trivia/choice/choice_exercise.tscn")


static func create_view(data: TriviaExerciseData) -> TriviaExerciseView:
	if data is ChoiceExerciseData:
		return CHOICE_VIEW.instantiate() as TriviaExerciseView
	push_error("No hay escena para el formato «%s»." % data.get_format_name())
	return null
