class_name WordOrderExerciseData
extends TriviaExerciseData
## «Ordena la palabra»: las letras de `word` se muestran mezcladas en fichas y el niño las coloca
## en las casillas. Las letras repetidas son intercambiables y las tildes van en las fichas.
## Escribe `word` con letras precompuestas (Á, Ñ), una ficha por carácter.

const MIN_LETTERS := 2
## Ocho casillas caben en una fila en formato vertical.
const MAX_LETTERS := 8

@export var word: String = ""


func get_format_name() -> String:
	return "Ordena la palabra"


func get_letters() -> PackedStringArray:
	var letters := PackedStringArray()
	for letter in word:
		letters.append(letter)
	return letters


func is_letter_correct(slot_index: int, letter: String) -> bool:
	return word[slot_index] == letter


func is_valid() -> bool:
	var has_valid_length := word.length() >= MIN_LETTERS and word.length() <= MAX_LETTERS
	# Alfabeto español precompuesto: una letra por ficha, sin cifras ni signos.
	for letter in word:
		if not "ABCDEFGHIJKLMNÑOPQRSTUVWXYZÁÉÍÓÚÜabcdefghijklmnñopqrstuvwxyzáéíóúü".contains(letter):
			return false
	return super() and has_valid_length
