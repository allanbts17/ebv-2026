class_name FillBlankExerciseView
extends ChoiceExerciseView
## «Completa la frase»: la frase con su espacio va sobre una fila de palabras. Tocar una palabra
## la comprueba, como en «Escoge»; al acertar, la palabra llena el espacio y se lee la frase entera.

## El espacio por llenar, tal como se lee en pantalla.
const BLANK_TEXT := "_______"
const BLANK_LOOK := "[color=#7a4a22]" + BLANK_TEXT + "[/color]"
const WORD_LOOK := "[color=#2e7d32][u]%s[/u][/color]"
const WORD_CARD_HEIGHT := 120.0
const SENTENCE_COLORS := {"fill": Color("fffdf6"), "border": Color("c9b18f")}
const SENTENCE_MARGIN := 24.0

@onready var _sentence: RichTextLabel = %SentenceText
@onready var _sentence_panel: PanelContainer = %SentencePanel


func _ready() -> void:
	var box := TriviaPalette.make_box(SENTENCE_COLORS.fill, SENTENCE_COLORS.border, SENTENCE_MARGIN)
	_sentence_panel.add_theme_stylebox_override("panel", box)


func show_exercise(data: TriviaExerciseData) -> void:
	super(data)
	for card in _cards:
		card.custom_minimum_size.y = WORD_CARD_HEIGHT
	_show_sentence("")


## Texto visible de la frase, sin formato.
func get_sentence_text() -> String:
	return _sentence.get_parsed_text()


func _uses_row() -> bool:
	return true


func _show_answer(option_index: int, is_correct: bool) -> void:
	super(option_index, is_correct)
	if is_correct:
		_show_sentence(_data.options[option_index])


## Con `word` vacío, muestra el espacio por llenar.
func _show_sentence(word: String) -> void:
	var parts := (_data as FillBlankExerciseData).get_sentence_parts()
	var gap := BLANK_LOOK if word.is_empty() else WORD_LOOK % _escape(word)
	_sentence.text = _escape(parts[0]) + gap + _escape(parts[1])


static func _escape(text: String) -> String:
	return text.replace("[", "[lb]")
