class_name SceneBuildExerciseData
extends TriviaExerciseData
## «Arma la escena» (GDD §2): el niño elige una pieza y toca su lugar sobre una ilustración base.
## Cada lugar se mide en fracciones de la base (de 0 a 1 desde su esquina superior izquierda) y
## puede salir de ella, como una tapa que va encima. Cada pieza y cada lugar tienen una clase:
## una pieza encaja en un lugar de su misma clase, así que dos piezas de la misma clase son
## intercambiables.

const MIN_PIECES := 1
const MAX_PIECES := 4
const UNIT_RECT := Rect2(0.0, 0.0, 1.0, 1.0)

@export var base_image: Texture2D
@export var piece_names: PackedStringArray = []
@export var piece_images: Array[Texture2D] = []
## Clase de cada pieza, en el mismo orden que `piece_names`.
@export var piece_kinds: PackedStringArray = []
## Un lugar por pieza; el orden es libre.
@export var slot_areas: Array[Rect2] = []
## Clase que acepta cada lugar, en el mismo orden que `slot_areas`.
@export var slot_kinds: PackedStringArray = []


func get_format_name() -> String:
	return "Arma la escena"


func get_piece_count() -> int:
	return piece_names.size()


func fits(piece_index: int, slot_index: int) -> bool:
	return piece_kinds[piece_index] == slot_kinds[slot_index]


## Rectángulo que abarca la base y todos los lugares, en fracciones de la base. Es lo que se
## ajusta a la pantalla para que ninguna pieza quede fuera.
func get_scene_bounds() -> Rect2:
	var bounds := UNIT_RECT
	for area in slot_areas:
		bounds = bounds.merge(area)
	return bounds


func is_valid() -> bool:
	var count := get_piece_count()
	var has_valid_count := count >= MIN_PIECES and count <= MAX_PIECES
	var has_matching_sizes := piece_images.size() == count and piece_kinds.size() == count \
			and slot_areas.size() == count and slot_kinds.size() == count
	return super() and base_image != null and has_valid_count and has_matching_sizes \
			and not piece_images.has(null) and _have_same_kinds() and _have_positive_areas()


## Cada lugar debe tener una pieza que encaje, y ninguna pieza puede sobrar.
func _have_same_kinds() -> bool:
	var pieces := Array(piece_kinds)
	var slots := Array(slot_kinds)
	pieces.sort()
	slots.sort()
	return pieces == slots


func _have_positive_areas() -> bool:
	for area in slot_areas:
		if area.size.x <= 0.0 or area.size.y <= 0.0:
			return false
	return true
