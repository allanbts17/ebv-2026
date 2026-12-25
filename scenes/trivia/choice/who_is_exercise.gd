class_name WhoIsExerciseView
extends ChoiceExerciseView
## «¿Quién o qué es?»: las reglas son las de «Escoge», con las imágenes grandes y en cierto desorden
## (`CardScatter`) en lugar de en fila.

@onready var _scatter: CardScatter = %Cards


func show_exercise(data: TriviaExerciseData) -> void:
	super(data)
	_scatter.is_mirrored = data.prompt.hash() % 2 == 1
	_scatter.arrange()


func get_intro_message() -> String:
	return "Toca la imagen que corresponde a la descripción."


func _prepare_card(card: ChoiceCard) -> void:
	card.make_picture_card()
