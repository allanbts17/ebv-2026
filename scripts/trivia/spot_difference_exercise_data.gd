class_name SpotDifferenceExerciseData
extends SceneSearchExerciseData
## «Encuentra las diferencias» (GDD §12): dos versiones de una ilustración. `scene_image` es la
## modificada, donde se toca, y cada objetivo es una diferencia medida sobre ella. `target_names`
## describe cada diferencia para quien prepara el contenido; no se muestra en el juego.

## Tres diferencias grandes en Fácil o cinco sutiles en Difícil.
const DIFFERENCE_COUNTS: Array[int] = [3, 5]

## La ilustración sin cambios, del mismo tamaño que `scene_image`.
@export var original_image: Texture2D


func get_format_name() -> String:
	return "Encuentra las diferencias"


func is_valid() -> bool:
	return super() and DIFFERENCE_COUNTS.has(get_target_count()) and original_image != null \
			and original_image.get_size() == scene_image.get_size()
