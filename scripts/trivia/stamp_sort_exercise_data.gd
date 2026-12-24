class_name StampSortExerciseData
extends TriviaExerciseData
## «Inspector con sello»: una pila de tarjetas que se clasifican una a una en dos grupos.

enum Group { LEFT, RIGHT }

const MIN_CARDS := 3
const MAX_CARDS := 8

@export var left_label: String = ""
@export var right_label: String = ""
@export var cards: PackedStringArray = PackedStringArray()
## Opcional: un dibujo por tarjeta, en el mismo orden; una posición puede quedar vacía.
@export var card_images: Array[Texture2D] = []
## Grupo de cada tarjeta: 0 = izquierda, 1 = derecha.
@export var card_sides: PackedInt32Array = PackedInt32Array()


func get_format_name() -> String:
	return "Inspector con sello"


func get_side_label(side: Group) -> String:
	return left_label if side == Group.LEFT else right_label


func get_card_image(card_index: int) -> Texture2D:
	return card_images[card_index] if card_index < card_images.size() else null


func is_valid() -> bool:
	if not super() or left_label.strip_edges().is_empty() or right_label.strip_edges().is_empty():
		return false
	if cards.size() < MIN_CARDS or cards.size() > MAX_CARDS or not has_nonblank_texts(cards):
		return false
	if card_sides.size() != cards.size() or (not card_images.is_empty() and card_images.size() != cards.size()):
		return false
	for side in card_sides:
		if side != Group.LEFT and side != Group.RIGHT:
			return false
	return card_sides.has(Group.LEFT) and card_sides.has(Group.RIGHT)
