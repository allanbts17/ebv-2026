class_name WordOrderExerciseView
extends OrderingExerciseView
## «Ordena la palabra» (GDD §7): cada ficha es una letra. Las letras repetidas son
## intercambiables. Tras un error, las casillas se ven en verde o en rojo; las bien colocadas quedan
## fijas y las demás se devuelven tocándolas. Las casillas se achican con palabras largas para
## que la fila quepa en vertical.

## Ancho útil de la fila de casillas en el área de juego de 720.
const ROW_WIDTH := 660.0
const SLOT_GAP := 8.0
## Las casillas estrechas de una palabra larga no pierden altura: la letra se lee igual.
const MIN_SLOT_HEIGHT := 98.0
const MAX_SLOT_SIDE := 98.0
const LETTER_FONT_SIZE := 50

var _data: WordOrderExerciseData
var _letters := PackedStringArray()


func get_help_message() -> String:
	return "Toca la ficha amarilla para ponerla en la casilla amarilla. Luego completa la palabra y pulsa «Listo»."


func get_intro_message() -> String:
	return "Toca las letras en orden. Toca una casilla para devolver su letra."


func _load_data(data: TriviaExerciseData) -> int:
	_data = data as WordOrderExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «Ordena la palabra» no válidos.")
	_letters = _data.get_letters()
	return _letters.size()


func _is_item_correct_at(slot_index: int, item: int) -> bool:
	return _data.is_letter_correct(slot_index, _letters[item])


func _get_item_text(item: int) -> String:
	return _letters[item]


func _uses_title_font() -> bool:
	return true


func _get_font_size() -> int:
	return LETTER_FONT_SIZE


func _get_slot_size() -> Vector2:
	var count := _letters.size()
	var side := minf(MAX_SLOT_SIDE, floorf((ROW_WIDTH - SLOT_GAP * (count - 1)) / count))
	return Vector2(side, maxf(side, MIN_SLOT_HEIGHT))


func _get_tile_size() -> Vector2:
	var slot := _get_slot_size()
	return Vector2(slot.x, slot.y + 6.0)
