class_name StoryOrderExerciseData
extends TriviaExerciseData
## «Ordena la historia» (GDD §6): tres o cuatro viñetas, guardadas aquí en el orden correcto.
## La vista las mezcla. Cada viñeta tiene un pie breve y, opcionalmente, un dibujo.

const MIN_PANELS := 3
const MAX_PANELS := 4

@export var captions: PackedStringArray = PackedStringArray()
## Opcional: un dibujo por viñeta, en el mismo orden. Vacío = solo texto.
@export var images: Array[Texture2D] = []


func get_format_name() -> String:
	return "Ordena la historia"


func get_panel_count() -> int:
	return captions.size()


func get_image(panel_index: int) -> Texture2D:
	return images[panel_index] if not images.is_empty() else null


func is_valid() -> bool:
	var has_valid_count := get_panel_count() >= MIN_PANELS and get_panel_count() <= MAX_PANELS
	var has_valid_images := images.is_empty() or (images.size() == get_panel_count() and not images.has(null))
	return super() and has_valid_count and has_valid_images and _has_no_blank_captions()


func _has_no_blank_captions() -> bool:
	for caption: String in captions:
		if caption.strip_edges().is_empty():
			return false
	return true
