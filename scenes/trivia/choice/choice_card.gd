class_name ChoiceCard
extends Button
## Tarjeta táctil de los formatos de selección («Escoge la mejor opción», «¿Quién o qué es?»,
## «Completa la frase» y «Elige todas las que encajan»). Usa la tarjeta SVG aprobada de cada
## estado y una marca en la esquina (✓, !): el color nunca es la única señal. No lleva texto de estado,
## que movería el de la opción; el panel de respuesta explica qué pasó.

enum State { NORMAL, WRONG, CORRECT, HINTED, SELECTED }

const STATE_LOOKS := {
	State.NORMAL: {"colors": TriviaPalette.NEUTRAL, "badge": -1},
	State.WRONG: {"colors": TriviaPalette.ERROR, "badge": StateBadge.Kind.WRONG},
	State.CORRECT: {"colors": TriviaPalette.SUCCESS, "badge": StateBadge.Kind.CORRECT},
	State.HINTED: {"colors": TriviaPalette.HELP, "badge": StateBadge.Kind.HELP},
	## Marcada en una selección múltiple, a la espera de «Listo».
	State.SELECTED: {"colors": TriviaPalette.SELECTED, "badge": StateBadge.Kind.SELECTED},
}
## Recuadro de la letra (A, B, C) de los prototipos (.choice-letter).
const LETTER_LOOKS := {
	State.NORMAL: {"fill": Color("f4d9a2"), "border": Color("c49c60"), "text": UiPalette.INK},
	State.CORRECT: {"fill": Color("397d32"), "border": Color("22551f"), "text": Color.WHITE},
	State.WRONG: {"fill": Color("b3452b"), "border": Color("80301d"), "text": Color.WHITE},
}

## Altura de una tarjeta con retrato: imagen y nombre.
const PORTRAIT_CARD_HEIGHT := 300.0
const BADGE_GAP := 4.0
const PICTURE_MARGIN := 10.0

## Rebote al cambiar de estado: poco, porque la tarjeta ocupa todo el ancho.
const BOUNCE := 0.04
const SHAKE := 0.02

var state: State = State.NORMAL

@onready var _content: Control = %Content
@onready var _letter_box: PanelContainer = %LetterBox
@onready var _letter_label: Label = %LetterText
@onready var _portrait: TextureRect = %PortraitImage
@onready var _option_label: Label = %OptionText
@onready var _badge: StateBadge = %Badge


func _ready() -> void:
	JuiceFx.attach_button_feel(self)


## `image` es opcional; con imagen, el texto funciona como nombre o pie del dibujo.
## `letter` (A, B, C) se muestra a la izquierda y alinea el texto a la izquierda.
func setup(option_text: String, image: Texture2D = null, letter: String = "") -> void:
	_option_label.text = option_text
	_portrait.texture = image
	_portrait.visible = image != null
	if image != null:
		custom_minimum_size.y = PORTRAIT_CARD_HEIGHT
	_letter_label.text = letter
	_letter_box.visible = not letter.is_empty()
	var alignment := HORIZONTAL_ALIGNMENT_LEFT if not letter.is_empty() else HORIZONTAL_ALIGNMENT_CENTER
	_option_label.horizontal_alignment = alignment
	set_state(State.NORMAL)


func set_text_size(font_size: int) -> void:
	_option_label.add_theme_font_size_override("font_size", font_size)


## Tarjeta de tamaño libre en la que manda el dibujo: ocupa todo lo que deja el nombre.
func make_picture_card() -> void:
	custom_minimum_size = Vector2.ZERO
	_portrait.custom_minimum_size = Vector2.ZERO
	_content.offset_left = PICTURE_MARGIN
	_content.offset_top = PICTURE_MARGIN
	_content.offset_right = -PICTURE_MARGIN


## Para textos largos: la tarjeta crece hasta que quepa el texto, sin bajar de su
## altura actual. Con letra, el texto deja libre la esquina de la marca.
func fit_height_to_content() -> void:
	if _letter_box.visible:
		_content.offset_right = _badge.offset_left - BADGE_GAP
	var base_height := custom_minimum_size.y
	var margins := _content.offset_top - _content.offset_bottom
	var fit := func() -> void:
		custom_minimum_size.y = maxf(base_height, _content.get_combined_minimum_size().y + margins)
	_content.minimum_size_changed.connect(fit)
	fit.call()


func set_state(new_state: State) -> void:
	if new_state != state:
		_play_change(new_state)
	state = new_state
	var look: Dictionary = STATE_LOOKS[new_state]
	var colors: Dictionary = look.colors
	TriviaPalette.apply_look(self, colors)
	_option_label.add_theme_color_override("font_color", colors.text)
	_badge.visible = look.badge != -1
	if _badge.visible:
		_badge.kind = look.badge
	_show_letter(new_state)


func _play_change(new_state: State) -> void:
	match new_state:
		State.CORRECT:
			JuiceFx.bounce(self, BOUNCE)
			JuiceFx.burst_over(self)
		State.WRONG:
			JuiceFx.shake(self, SHAKE)
		State.SELECTED, State.HINTED:
			JuiceFx.bounce(self, BOUNCE)


func _show_letter(new_state: State) -> void:
	var letter_look: Dictionary = LETTER_LOOKS.get(new_state, LETTER_LOOKS[State.NORMAL])
	var box := StyleBoxFlat.new()
	box.bg_color = letter_look.fill
	box.border_color = letter_look.border
	box.set_border_width_all(2)
	box.set_corner_radius_all(18)
	_letter_box.add_theme_stylebox_override("panel", box)
	_letter_label.add_theme_color_override("font_color", letter_look.text)
