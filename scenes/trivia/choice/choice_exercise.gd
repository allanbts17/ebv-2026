class_name ChoiceExerciseView
extends TriviaExerciseView
## «Escoge la mejor opción»: muestra las tarjetas y comprueba la elección al tocar.
## Con texto, las tarjetas van en columna con su letra (A, B, C); con dibujos, en una
## fila. Tras un error, la marca se quita al tocar otra tarjeta.
## La extienden «¿Quién o qué es?» (WhoIsExerciseView), «Completa la frase» (FillBlankExerciseView) y
## «¿Qué harías tú?» (WhatWouldYouDoExerciseView). La escena debe tener el nodo único %Cards.

const CARD_SCENE: PackedScene = preload("res://scenes/trivia/choice/choice_card.tscn")
const LETTERS := "ABCDEF"
const TEXT_SIZE := 32
const LONG_TEXT_SIZE := 26
const LONG_TEXT_CHARS := 45
const CAPTION_SIZE := 27

var _data: ChoiceExerciseData
var _cards: Array[ChoiceCard] = []

@onready var _card_box: Control = %Cards


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as ChoiceExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	_remove_cards()
	if _card_box is BoxContainer:
		(_card_box as BoxContainer).vertical = not _uses_row()
	for option_index in _data.options.size():
		_add_card(option_index)
	JuiceFx.stagger_in(_cards, 0.07)


func set_interactive(enabled: bool) -> void:
	for card in _cards:
		card.disabled = not enabled


func clear_marks() -> void:
	for card in _cards:
		card.set_state(ChoiceCard.State.NORMAL)


func reveal_help() -> void:
	clear_marks()
	_cards[_data.correct_index].set_state(ChoiceCard.State.HINTED)
	set_interactive(true)


func get_intro_message() -> String:
	if _data.has_images():
		return "Toca el dibujo con la mejor respuesta."
	return "Elige la mejor respuesta."


## Las tarjetas van en fila en lugar de en columna.
func _uses_row() -> bool:
	return _data.has_images()


## Letra que acompaña a la opción; vacía si no se usa.
func _letter_for(option_index: int) -> String:
	return "" if _uses_row() else LETTERS[option_index]


## Tamaño de letra para las opciones.
func _text_size() -> int:
	return CAPTION_SIZE if _data.has_images() else (LONG_TEXT_SIZE if _has_long_text() else TEXT_SIZE)


func _has_long_text() -> bool:
	for option in _data.options:
		if option.length() > LONG_TEXT_CHARS:
			return true
	return false


## Altura mínima propia de cada tarjeta; 0 conserva la de la escena.
func _card_min_height() -> float:
	return 0.0


## Marca la tarjeta elegida. Las subclases pueden mostrar algo más, como la frase completa.
func _show_answer(option_index: int, is_correct: bool) -> void:
	_cards[option_index].set_state(ChoiceCard.State.CORRECT if is_correct else ChoiceCard.State.WRONG)


func _add_card(option_index: int) -> void:
	var card := CARD_SCENE.instantiate() as ChoiceCard
	_card_box.add_child(card)
	card.setup(_data.options[option_index], _data.get_option_image(option_index), _letter_for(option_index))
	card.set_text_size(_text_size())
	_prepare_card(card)
	card.pressed.connect(_on_card_pressed.bind(option_index))
	_cards.append(card)


## Tamaño de la tarjeta recién creada.
func _prepare_card(card: ChoiceCard) -> void:
	if _card_min_height() > 0.0:
		card.custom_minimum_size.y = _card_min_height()
	card.fit_height_to_content()


func _remove_cards() -> void:
	for card in _cards:
		_card_box.remove_child(card)
		card.queue_free()
	_cards.clear()


func _on_card_pressed(option_index: int) -> void:
	set_interactive(false)
	clear_marks()
	var is_correct := _data.is_correct(option_index)
	_show_answer(option_index, is_correct)
	answered.emit(is_correct)
