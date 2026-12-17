class_name TriviaViewFactory
extends RefCounted
## Elige la escena que representa cada tipo de datos de trivia.

const CHOICE_VIEW: PackedScene = preload("res://scenes/trivia/choice/choice_exercise.tscn")
const PAIRING_VIEW: PackedScene = preload("res://scenes/trivia/pairing/pairing_exercise.tscn")
const WORD_ORDER_VIEW: PackedScene = preload("res://scenes/trivia/word_order/word_order_exercise.tscn")
const STORY_ORDER_VIEW: PackedScene = preload("res://scenes/trivia/story_order/story_order_exercise.tscn")
const SCENE_SEARCH_VIEW: PackedScene = preload("res://scenes/trivia/scene_search/scene_search_exercise.tscn")
const SCENE_BUILD_VIEW: PackedScene = preload("res://scenes/trivia/scene_build/scene_build_exercise.tscn")
const FILL_BLANK_VIEW: PackedScene = preload("res://scenes/trivia/fill_blank/fill_blank_exercise.tscn")
const COUNT_SHARE_VIEW: PackedScene = preload("res://scenes/trivia/count_share/count_share_exercise.tscn")
const SELECT_ALL_VIEW: PackedScene = preload("res://scenes/trivia/select_all/select_all_exercise.tscn")


static func create_view(data: TriviaExerciseData) -> TriviaExerciseView:
	# Antes que ChoiceExerciseData, porque la extiende.
	if data is FillBlankExerciseData:
		return FILL_BLANK_VIEW.instantiate() as TriviaExerciseView
	# Incluye «¿Quién es?» (WhoIsExerciseData), que reutiliza la escena de selección.
	if data is ChoiceExerciseData:
		return CHOICE_VIEW.instantiate() as TriviaExerciseView
	if data is PairingExerciseData:
		return PAIRING_VIEW.instantiate() as TriviaExerciseView
	if data is WordOrderExerciseData:
		return WORD_ORDER_VIEW.instantiate() as TriviaExerciseView
	if data is StoryOrderExerciseData:
		return STORY_ORDER_VIEW.instantiate() as TriviaExerciseView
	if data is SceneSearchExerciseData:
		return SCENE_SEARCH_VIEW.instantiate() as TriviaExerciseView
	if data is SceneBuildExerciseData:
		return SCENE_BUILD_VIEW.instantiate() as TriviaExerciseView
	if data is SelectAllExerciseData:
		return SELECT_ALL_VIEW.instantiate() as TriviaExerciseView
	if data is CountShareExerciseData:
		return COUNT_SHARE_VIEW.instantiate() as TriviaExerciseView
	push_error("No hay escena para el formato «%s»." % data.get_format_name())
	return null
