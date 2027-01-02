class_name StoryOrderExerciseView
extends OrderingExerciseView
## «Ordena la historia» (GDD §6): cada ficha es una viñeta. Tras un error se señala solo la
## primera posición que conviene revisar; las viñetas anteriores quedan fijas y las demás se
## devuelven tocándolas. Sin dibujos, el orden va a la izquierda y las viñetas a la derecha, una por
## renglón, para leer pies largos con letra grande.

const SLOT_SIZE := Vector2(150, 178)
const PANEL_SIZE := Vector2(150, 156)
const TEXT_PANEL_SIZE := Vector2(332, 150)
## Con cuatro viñetas caben tres renglones de texto en cada una.
const LOW_TEXT_PANEL_SIZE := Vector2(332, 120)
const CAPTION_FONT_SIZE := 28

var _data: StoryOrderExerciseData

@onready var _groups: BoxContainer = %Groups


func get_help_message() -> String:
	return "Toca la viñeta amarilla para ponerla en la casilla amarilla. Luego completa la historia y pulsa «Listo»."


func get_intro_message() -> String:
	return "Toca las viñetas en orden. Puedes quitar y volver a colocar."


func _load_data(data: TriviaExerciseData) -> int:
	_data = data as StoryOrderExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «Ordena la historia» no válidos.")
	_groups.vertical = _has_images()
	return _data.get_panel_count()


func _is_item_correct_at(slot_index: int, item: int) -> bool:
	return item == slot_index


func _get_item_text(item: int) -> String:
	return _data.captions[item]


func _get_item_image(item: int) -> Texture2D:
	return _data.get_image(item)


func _get_empty_slot_text(slot_index: int) -> String:
	return str(slot_index + 1)


func _get_slot_size() -> Vector2:
	return SLOT_SIZE if _has_images() else _text_panel_size()


func _get_tile_size() -> Vector2:
	return PANEL_SIZE if _has_images() else _text_panel_size()


func _get_font_size() -> int:
	return CAPTION_FONT_SIZE


func _has_images() -> bool:
	return not _data.images.is_empty()


func _text_panel_size() -> Vector2:
	return LOW_TEXT_PANEL_SIZE if _data.get_panel_count() > 3 else TEXT_PANEL_SIZE


func _select_wrong_slots(correct_by_slot: Array[bool]) -> Array[int]:
	var wrong: Array[int] = []
	var first_wrong := correct_by_slot.find(false)
	if first_wrong != -1:
		wrong.append(first_wrong)
	return wrong


func _select_locked_slots(correct_by_slot: Array[bool]) -> Array[int]:
	var first_wrong := correct_by_slot.find(false)
	var locked_count := correct_by_slot.size() if first_wrong == -1 else first_wrong
	var locked: Array[int] = []
	for slot_index in locked_count:
		locked.append(slot_index)
	return locked
