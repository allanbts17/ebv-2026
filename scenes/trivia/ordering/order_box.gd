class_name OrderBox
extends Button
## Ficha o casilla de los formatos que colocan fichas, incluida la bandeja de «Arma la escena».
## Muestra un dibujo opcional y un texto (una letra, el pie de una viñeta o el nombre de una pieza). El
## estado se ve en el color y en una marca en la esquina (✓, !). Sigue los prototipos: casilla vacía punteada, casilla ocupada en
## azul, ficha en tarjeta crema y ficha ya usada atenuada en su hueco.

enum State { EMPTY, FILLED, USED, CORRECT, WRONG, HINTED }

const STATE_LOOKS := {
	State.EMPTY: {"colors": {}},
	State.FILLED: {"colors": TriviaPalette.NEUTRAL},
	## Ficha que ya está en una casilla: queda atenuada en su hueco de la bandeja.
	State.USED: {"colors": TriviaPalette.NEUTRAL},
	State.CORRECT: {"colors": TriviaPalette.SUCCESS},
	State.WRONG: {"colors": TriviaPalette.ERROR},
	State.HINTED: {"colors": TriviaPalette.HELP},
}
## Contorno punteado y guía de una casilla vacía (.word-slot, .story-slot).
const EMPTY_EDGE := Color("af8c5c")
const EMPTY_TEXT := Color("79552b")
const USED_ALPHA := 0.31
## Los pies y nombres en letra pequeña llevan los renglones más juntos, para que quepan.
const SMALL_FONT_SIZE := 28
const TIGHT_LINE_SPACING := -12
const BADGE_SIDE := 30.0
## Cuánto sobresale la marca de la esquina, para no tapar la letra.
const BADGE_OVERHANG := 9.0
const TITLE_FONT: Font = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const BODY_FONT: Font = preload("res://assets/ui/fonts/baloo-2-700.ttf")

var state: State = State.EMPTY
var shown_text: String = ""
## Las casillas ocupadas se ven en azul; las fichas, en crema.
var _is_slot: bool = false
var _badge := StateBadge.new()

@onready var _content: BoxContainer = %Content
@onready var _image: TextureRect = %ItemImage
@onready var _text_label: Label = %ItemText


func _ready() -> void:
	_badge.outlined = true
	_badge.size = Vector2.ONE * BADGE_SIDE
	_badge.hide()
	add_child(_badge)
	_badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_KEEP_SIZE)
	_badge.position += Vector2(BADGE_OVERHANG, -BADGE_OVERHANG)


## `use_title_font` dibuja el texto con Lilita One, como las letras de «Ordena la palabra».
func setup(box_size: Vector2, font_size: int, is_slot: bool = false, use_title_font: bool = false) -> void:
	custom_minimum_size = box_size
	_is_slot = is_slot
	_text_label.add_theme_font_override("font", TITLE_FONT if use_title_font else BODY_FONT)
	_text_label.add_theme_font_size_override("font_size", font_size)
	if font_size <= SMALL_FONT_SIZE:
		_text_label.add_theme_constant_override("line_spacing", TIGHT_LINE_SPACING)
	show_state(State.EMPTY)


## Pone el dibujo a la izquierda del texto, para una ficha ancha y baja.
func set_image_beside_text() -> void:
	_content.vertical = false
	_image.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text_label.size_flags_stretch_ratio = 2.0
	_text_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER


## En una casilla vacía, `text` es una guía discreta, como el número de la posición.
func show_state(new_state: State, text: String = "", image: Texture2D = null) -> void:
	state = new_state
	shown_text = text
	var look: Dictionary = STATE_LOOKS[new_state]
	var colors: Dictionary = look.colors
	if new_state == State.FILLED and _is_slot:
		colors = TriviaPalette.SELECTED
	_apply_face(colors)
	modulate.a = USED_ALPHA if new_state == State.USED else 1.0
	_image.texture = image
	_image.visible = image != null
	_text_label.text = text
	var text_color: Color = EMPTY_TEXT if colors.is_empty() else colors.text
	_text_label.add_theme_color_override("font_color", text_color)
	_badge.visible = new_state == State.CORRECT or new_state == State.WRONG
	_badge.kind = StateBadge.Kind.CORRECT if new_state == State.CORRECT else StateBadge.Kind.WRONG
	queue_redraw()


func _draw() -> void:
	if state == State.EMPTY:
		DashedOutline.draw(self, Rect2(Vector2.ZERO, size), EMPTY_EDGE, 3.0, 20.0)


func _apply_face(colors: Dictionary) -> void:
	if not colors.is_empty():
		TriviaPalette.apply_look(self, colors)
		return
	var paper := StyleBoxFlat.new()
	paper.bg_color = UiPalette.PAPER
	paper.set_corner_radius_all(20)
	for style_name: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(style_name, paper)
