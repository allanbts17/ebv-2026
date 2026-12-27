class_name SceneBuildExerciseData
extends TriviaExerciseData
## «Arma la escena» (GDD §2): el niño elige una pieza y toca su lugar sobre una ilustración base.
## Cada lugar se mide en fracciones de la base (de 0 a 1 desde su esquina superior izquierda) y
## puede salir de ella, como una tapa que va encima. Cada pieza y cada lugar tienen una clase:
## una pieza encaja en un lugar de su misma clase, así que dos piezas de la misma clase son
## intercambiables. Puede haber piezas de más (distractores): su clase no aparece en ningún lugar,
## y se quedan en la bandeja. Con `any_place` solo importa qué piezas se ponen, no dónde.

const MIN_PIECES := 1
const MAX_PIECES := 5
const UNIT_RECT := Rect2(0.0, 0.0, 1.0, 1.0)

@export var base_image: Texture2D
@export var piece_names: PackedStringArray = PackedStringArray()
@export var piece_images: Array[Texture2D] = []
## Clase de cada pieza, en el mismo orden que `piece_names`.
@export var piece_kinds: PackedStringArray = PackedStringArray()
## Un lugar por cada pieza que va en la escena; el orden es libre.
@export var slot_areas: Array[Rect2] = []
## Clase que acepta cada lugar, en el mismo orden que `slot_areas`.
@export var slot_kinds: PackedStringArray = PackedStringArray()
## Cada pieza de la escena vale en cualquier lugar; los distractores siguen sin valer en ninguno.
@export var any_place: bool = false


func get_format_name() -> String:
	return "Arma la escena"


func get_piece_count() -> int:
	return piece_names.size()


func get_slot_count() -> int:
	return slot_areas.size()


func fits(piece_index: int, slot_index: int) -> bool:
	if any_place:
		return slot_kinds.has(piece_kinds[piece_index])
	return piece_kinds[piece_index] == slot_kinds[slot_index]


## Zona que ocupa una pieza puesta en un lugar. Con `any_place` conserva el tamaño del lugar de su
## clase, centrada en el que le tocó; si no, llena el lugar.
func get_piece_area(piece_index: int, slot_index: int) -> Rect2:
	var area := slot_areas[slot_index]
	var own_slot := slot_kinds.find(piece_kinds[piece_index])
	if not any_place or own_slot == -1:
		return area
	var own_size := slot_areas[own_slot].size
	return Rect2(area.get_center() - own_size / 2.0, own_size)


## Rectángulo que abarca la base y todos los lugares, en fracciones de la base. Es lo que se
## ajusta a la pantalla para que ninguna pieza quede fuera.
func get_scene_bounds() -> Rect2:
	var bounds := UNIT_RECT
	for slot_index in get_slot_count():
		bounds = bounds.merge(slot_areas[slot_index])
		if any_place:
			for piece_index in get_piece_count():
				bounds = bounds.merge(get_piece_area(piece_index, slot_index))
	return bounds


func is_valid() -> bool:
	var count := get_piece_count()
	var has_valid_count := count >= MIN_PIECES and count <= MAX_PIECES
	var has_matching_sizes := piece_images.size() == count and piece_kinds.size() == count \
			and get_slot_count() >= 1 and slot_kinds.size() == get_slot_count()
	return super() and base_image != null and has_valid_count and has_matching_sizes \
			and not piece_images.has(null) and _can_fill_slots() and _have_positive_areas()


## Cada lugar debe tener su propia pieza que encaje. Una pieza que sobra debe ser un distractor
## claro: su clase no puede aparecer en ningún lugar, o no se sabría cuál dejar fuera.
func _can_fill_slots() -> bool:
	for kind in slot_kinds:
		if piece_kinds.count(kind) != slot_kinds.count(kind):
			return false
	return true


func _have_positive_areas() -> bool:
	for area in slot_areas:
		if area.size.x <= 0.0 or area.size.y <= 0.0:
			return false
	return true
