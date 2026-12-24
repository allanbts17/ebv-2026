class_name MemoryExerciseData
extends TriviaExerciseData
## «Memorama»: parejas de cartas boca abajo. Los dos lados de una pareja pueden ser iguales o
## relacionarse por su significado; cada lado lleva texto, dibujo o ambos.

const PAIR_COUNTS: Array[int] = [3, 4]

## Texto de cada carta; vacío si solo lleva dibujo. La posición indica la pareja.
@export var first_texts: PackedStringArray = PackedStringArray()
@export var second_texts: PackedStringArray = PackedStringArray()
## Dibujos en el mismo orden; la lista o una posición pueden quedar vacías.
@export var first_images: Array[Texture2D] = []
@export var second_images: Array[Texture2D] = []


func get_format_name() -> String:
	return "Memorama"


func get_pair_count() -> int:
	return first_texts.size()


## Las cartas van numeradas: primero los lados «first» y después los «second».
func get_card_text(card: int) -> String:
	var texts := first_texts if card < get_pair_count() else second_texts
	return texts[card % get_pair_count()]


func get_card_image(card: int) -> Texture2D:
	var images := first_images if card < get_pair_count() else second_images
	var pair := card % get_pair_count()
	return images[pair] if pair < images.size() else null


func is_valid() -> bool:
	if not super() or not PAIR_COUNTS.has(get_pair_count()) or second_texts.size() != get_pair_count():
		return false
	for images: Array[Texture2D] in [first_images, second_images]:
		if not images.is_empty() and images.size() != get_pair_count():
			return false
	for card in get_pair_count() * 2:
		if get_card_text(card).strip_edges().is_empty() and get_card_image(card) == null:
			return false
		# Dos cartas iguales de parejas distintas harían la solución ambigua.
		for other in card:
			if other % get_pair_count() != card % get_pair_count() \
					and get_card_text(other) == get_card_text(card) and get_card_image(other) == get_card_image(card):
				return false
	return true
