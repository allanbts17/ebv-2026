class_name CountShareExerciseData
extends TriviaExerciseData
## «Cuenta y reparte» (GDD §10): el niño pone fichas en una o varias canastas y pulsa «Listo».
## Cada canasta debe quedar con la cantidad que pide el reto. La bandeja trae las fichas
## necesarias y algunas de sobra, para que haya que contar.

const MAX_BASKETS := 3
## Doce fichas caben dibujadas en una canasta (BasketTokens).
const MAX_TARGET := 12
const MAX_EXTRA_TOKENS := 4

## Nombre visible de cada canasta, como «Mochila» o «Ana».
@export var basket_names: PackedStringArray = PackedStringArray()
## Fichas que pide cada canasta, en el mismo orden.
@export var basket_targets: PackedInt32Array = PackedInt32Array()
## Fichas de más en la bandeja.
@export var extra_tokens: int = 2


func get_format_name() -> String:
	return "Cuenta y reparte"


func get_basket_count() -> int:
	return basket_names.size()


func get_token_count() -> int:
	var total := extra_tokens
	for target in basket_targets:
		total += target
	return total


## Negativo si faltan fichas, positivo si sobran, cero si la cantidad es justa.
func get_difference(basket_index: int, count: int) -> int:
	return count - basket_targets[basket_index]


func is_distribution_correct(counts: Array[int]) -> bool:
	if counts.size() != get_basket_count():
		return false
	for basket_index in counts.size():
		if get_difference(basket_index, counts[basket_index]) != 0:
			return false
	return true


func is_valid() -> bool:
	var has_valid_baskets := get_basket_count() >= 1 and get_basket_count() <= MAX_BASKETS
	var has_matching_targets := basket_targets.size() == get_basket_count()
	var has_valid_extra := extra_tokens >= 0 and extra_tokens <= MAX_EXTRA_TOKENS
	return super() and has_valid_baskets and has_matching_targets and has_valid_extra and _has_valid_targets()


func _has_valid_targets() -> bool:
	for target in basket_targets:
		if target < 1 or target > MAX_TARGET:
			return false
	return true
