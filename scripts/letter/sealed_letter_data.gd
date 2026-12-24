class_name SealedLetterData
extends Resource
## La Carta Sellada (GDD, «Los 5 Sellos de Valor y el Desenlace»): una frase sobre Jesús por
## nivel, que se completa con el Sello de Valor de ese nivel, y el mensaje final que se revela.
## Los dos modos comparten las frases y el mensaje.

## Marca el espacio del sello dentro de una frase.
const BLANK := "___"

@export var id: StringName = &""
## Orden de los sellos en la bandeja, por índice de nivel. Debe nombrar cada nivel una vez.
@export var tray_order: PackedInt32Array = PackedInt32Array()

@export_group("Frases")
## Una por nivel, en el orden de la expedición, con un solo espacio `___`.
@export var phrases: PackedStringArray = PackedStringArray()

@export_group("Mensaje final")
@export var message_title: String = ""
@export_multiline var message: String = ""


func is_valid(level_count: int) -> bool:
	if String(id).is_empty() or message_title.is_empty() or message.is_empty() or phrases.size() != level_count:
		return false
	for phrase in phrases:
		if phrase.count(BLANK) != 1:
			return false
	return _is_tray_order_valid(level_count)


func _is_tray_order_valid(level_count: int) -> bool:
	var sorted_order := Array(tray_order)
	sorted_order.sort()
	return sorted_order == range(level_count)
