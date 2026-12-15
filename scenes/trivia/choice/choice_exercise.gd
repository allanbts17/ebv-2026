class_name ChoiceExerciseView
extends TriviaExerciseView
## «Escoge la mejor opción» y «¿Quién es?»: muestra las tarjetas y comprueba la elección al tocar.
## Con texto, las tarjetas van en columna; con dibujos o retratos, en una fila.

const CARD_SCENE: PackedScene = preload("res://scenes/trivia/choice/choice_card.tscn")

var _data: ChoiceExerciseData
var _cards: Array[ChoiceCard] = []

@onready var _card_box: BoxContainer = %Cards


func show_exercise(data: TriviaExerciseData) -> void:
	_data = data as ChoiceExerciseData
	assert(_data != null and _data.is_valid(), "Datos de «%s» no válidos." % data.get_format_name())
	_remove_cards()
	_card_box.vertical = not _data.has_images()
	for option_index in _data.options.size():
		_add_card(option_index)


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


func _add_card(option_index: int) -> void:
	var card := CARD_SCENE.instantiate() as ChoiceCard
	_card_box.add_child(card)
	card.setup(_data.options[option_index], _data.get_option_image(option_index))
	card.pressed.connect(_on_card_pressed.bind(option_index))
	_cards.append(card)


func _remove_cards() -> void:
	for card in _cards:
		_card_box.remove_child(card)
		card.queue_free()
	_cards.clear()


func _on_card_pressed(option_index: int) -> void:
	set_interactive(false)
	var is_correct := _data.is_correct(option_index)
	_cards[option_index].set_state(ChoiceCard.State.CORRECT if is_correct else ChoiceCard.State.WRONG)
	answered.emit(is_correct)
