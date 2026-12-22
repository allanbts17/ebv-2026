class_name SealedLetterData
extends Resource
## La Carta Sellada (GDD, «Los 5 Sellos de Valor y el Desenlace»): una frase sobre Jesús por
## nivel, que se completa con el Sello de Valor de ese nivel, y el mensaje final que se revela.
## Cada dificultad tiene sus frases y su mensaje.

## Marca el espacio del sello dentro de una frase.
const BLANK := "___"

@export var id: StringName = &""
## Orden de los sellos en la bandeja, por índice de nivel. Debe nombrar cada nivel una vez.
@export var tray_order: PackedInt32Array = PackedInt32Array()

@export_group("Frases")
## Una por nivel, en el orden de la expedición, con un solo espacio `___`.
@export var junior_phrases: PackedStringArray = PackedStringArray()
@export var senior_phrases: PackedStringArray = PackedStringArray()

@export_group("Mensaje final")
@export var message_title: String = ""
@export_multiline var junior_message: String = ""
@export_multiline var senior_message: String = ""


func get_phrases_for(difficulty: StringName) -> PackedStringArray:
	return senior_phrases if difficulty == Difficulty.SENIOR else junior_phrases


func get_message_for(difficulty: StringName) -> String:
	return senior_message if difficulty == Difficulty.SENIOR else junior_message


## En Fácil cada espacio muestra el contorno del símbolo de su sello; en Difícil se deduce leyendo.
func shows_symbol_guide(difficulty: StringName) -> bool:
	return difficulty == Difficulty.JUNIOR


func is_valid(level_count: int) -> bool:
	if String(id).is_empty() or message_title.is_empty() or junior_message.is_empty() or senior_message.is_empty():
		return false
	for phrases: PackedStringArray in [junior_phrases, senior_phrases]:
		if phrases.size() != level_count:
			return false
		for phrase in phrases:
			if phrase.count(BLANK) != 1:
				return false
	return _is_tray_order_valid(level_count)


func _is_tray_order_valid(level_count: int) -> bool:
	var sorted_order := Array(tray_order)
	sorted_order.sort()
	return sorted_order == range(level_count)
