class_name WhatWouldYouDoExerciseView
extends ChoiceExerciseView
## «¿Qué harías tú?»: la viñeta de la situación va sobre las acciones, que se comprueban al
## tocarlas como en «Escoge». Las acciones son frases largas: cada tarjeta crece con su texto.
## Sus marcas invitan a pensar en la decisión en lugar de señalar un fallo.

const WRONG_STATUS := "Piénsalo mejor"
const CORRECT_STATUS := "¡Buena decisión!"
const ACTION_TEXT_SIZE := 26
## Con dibujo hay la mitad del ancho: el texto más pequeño evita una línea más.
const ACTION_CAPTION_SIZE := 24

@onready var _situation_card: Control = %SituationCard
@onready var _situation_image: TextureRect = %SituationImage


func show_exercise(data: TriviaExerciseData) -> void:
	super(data)
	var situation := data as WhatWouldYouDoExerciseData
	_situation_image.texture = situation.situation_image
	_situation_card.visible = situation.has_situation_image()
	for card in _cards:
		card.set_text_size(ACTION_CAPTION_SIZE if _data.has_images() else ACTION_TEXT_SIZE)
		card.fit_height_to_content()


func get_intro_message() -> String:
	return "Piensa y toca lo que harías."


func _show_answer(option_index: int, is_correct: bool) -> void:
	if is_correct:
		_cards[option_index].set_state(ChoiceCard.State.CORRECT, CORRECT_STATUS)
	else:
		_cards[option_index].set_state(ChoiceCard.State.WRONG, WRONG_STATUS)
