class_name TriviaExerciseData
extends Resource
## Datos comunes de cualquier ejercicio de trivia: consigna, pista y explicación del acierto.
## Cada formato añade su solución en una subclase.

## Registro único de formatos: solo los recursos con una vista registrada son jugables.
## Las escenas se cargan al pedirlas; las exportaciones incluyen todos los recursos del juego.
const VIEW_SCENES := {
	"choice_exercise_data.gd": "choice/choice_exercise.tscn",
	"who_is_exercise_data.gd": "choice/choice_exercise.tscn",
	"fill_blank_exercise_data.gd": "fill_blank/fill_blank_exercise.tscn",
	"what_would_you_do_exercise_data.gd": "what_would_you_do/what_would_you_do_exercise.tscn",
	"pairing_exercise_data.gd": "pairing/pairing_exercise.tscn",
	"word_order_exercise_data.gd": "word_order/word_order_exercise.tscn",
	"story_order_exercise_data.gd": "story_order/story_order_exercise.tscn",
	"scene_search_exercise_data.gd": "scene_search/scene_search_exercise.tscn",
	"spot_difference_exercise_data.gd": "spot_difference/spot_difference_exercise.tscn",
	"scene_build_exercise_data.gd": "scene_build/scene_build_exercise.tscn",
	"select_all_exercise_data.gd": "select_all/select_all_exercise.tscn",
	"count_share_exercise_data.gd": "count_share/count_share_exercise.tscn",
	"catch_exercise_data.gd": "catch/catch_exercise.tscn",
	"bubble_exercise_data.gd": "bubbles/bubble_exercise.tscn",
	"stamp_sort_exercise_data.gd": "stamp_sort/stamp_sort_exercise.tscn",
	"lantern_search_exercise_data.gd": "lantern_search/lantern_search_exercise.tscn",
	"excavation_exercise_data.gd": "excavation/excavation_exercise.tscn",
	"memory_exercise_data.gd": "memory/memory_exercise.tscn",
	"combination_lock_exercise_data.gd": "combination_lock/combination_lock_exercise.tscn",
	"water_path_exercise_data.gd": "water_path/water_path_exercise.tscn",
	"jigsaw_exercise_data.gd": "jigsaw/jigsaw_exercise.tscn",
}

@export_multiline var prompt: String = ""
## Opcional: se muestra después de un error. Vacía = solo un mensaje breve de ánimo.
@export_multiline var hint: String = ""
## Se muestra al acertar.
@export_multiline var explanation: String = ""


func get_format_name() -> String:
	return "Ejercicio"


func is_valid() -> bool:
	return not prompt.strip_edges().is_empty() and not get_view_scene_path().is_empty()


func get_view_scene_path() -> String:
	var script := get_script() as Script
	if script == null or script.resource_path.get_base_dir() != "res://scripts/trivia":
		return ""
	var scene: String = VIEW_SCENES.get(script.resource_path.get_file(), "")
	return "res://scenes/trivia/" + scene if not scene.is_empty() else ""


static func has_nonblank_texts(texts: PackedStringArray) -> bool:
	for item in texts:
		if item.strip_edges().is_empty():
			return false
	return true
