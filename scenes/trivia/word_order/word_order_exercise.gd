class_name WordOrderExerciseView
extends OrderingExerciseView
## «Ordena la palabra» (GDD §7): cada ficha es una letra. Las letras repetidas son
## intercambiables. Tras un error, cada letra dice «bien» o «revisa»; las bien colocadas quedan
## fijas y las demás vuelven a la bandeja.

var _data: WordOrderExerciseData
var _letters := PackedStringArray()


func get_help_message() -> String:
	return "Toca la ficha marcada para ponerla en la casilla «aquí». Luego completa la palabra y pulsa «Listo»."


func _load_data(data: TriviaExerciseData) -> int:
	_data = data as WordOrderExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «Ordena la palabra» no válidos.")
	_letters = _data.get_letters()
	return _letters.size()


func _is_item_correct_at(slot_index: int, item: int) -> bool:
	return _data.is_letter_correct(slot_index, _letters[item])


func _get_item_text(item: int) -> String:
	return _letters[item]
