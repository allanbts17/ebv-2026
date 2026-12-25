class_name ExcavationExerciseData
extends TriviaExerciseData
## «Excavación de arena»: varios objetos enterrados; el niño aparta la arena y elige el que pide
## la consigna.

const MIN_ITEMS := 2
const MAX_ITEMS := 4

@export var item_names: PackedStringArray = PackedStringArray()
@export var item_images: Array[Texture2D] = []
@export var correct_index: int = 0
## Las imágenes son paisajes con fondo propio: se recortan en círculo para que no parezcan tarjetas.
@export var has_round_images: bool = false


func get_format_name() -> String:
	return "Excavación de arena"


func is_valid() -> bool:
	return super() and item_names.size() >= MIN_ITEMS and item_names.size() <= MAX_ITEMS \
			and has_nonblank_texts(item_names) and item_images.size() == item_names.size() \
			and not item_images.has(null) and correct_index >= 0 and correct_index < item_names.size()
