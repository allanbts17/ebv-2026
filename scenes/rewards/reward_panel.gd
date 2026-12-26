class_name RewardPanel
extends PanelContainer
## Recuadro de las pantallas de recompensa (recompensas.html, `.panel`): papel, verde (logrado)
## o azul (lo que sigue). Una fila con imagen opcional a la izquierda, título y texto, y una
## marca ✓ opcional a la derecha; debajo puede llevar otros controles (`add_body`).

enum Look { PAPER, GREEN, BLUE }

const LOOKS: Dictionary[Look, Dictionary] = {
	Look.PAPER: {"fill": Color("fff9e9"), "edge": Color("d8bb8a"), "ink": UiPalette.INK},
	Look.GREEN: {"fill": Color("e1f3d4"), "edge": Color("65b957"), "ink": Color("173b19")},
	Look.BLUE: {"fill": Color("d9f3ff"), "edge": Color("36a5ce"), "ink": Color("123347")},
}
const TITLE_FONT: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const TEXT_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-600.ttf")
const IMAGE_SIZE := Vector2(80, 80)
const MARK_SIZE := Vector2(48, 48)

var _layout: VBoxContainer
var _row: HBoxContainer
var _image: TextureRect
var _texts: VBoxContainer
var _title_label: Label
## El título completo, aunque la cuenta de `play_count()` aún no llegue.
var _title: String = ""
var _text_label: Label
var _mark: StateBadge


func _init(look: Look = Look.PAPER) -> void:
	_layout = VBoxContainer.new()
	_layout.add_theme_constant_override(&"separation", 14)
	add_child(_layout)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override(&"separation", 16)
	_layout.add_child(_row)

	_image = TextureRect.new()
	_image.custom_minimum_size = IMAGE_SIZE
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_image.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_image.visible = false
	_row.add_child(_image)

	_texts = VBoxContainer.new()
	_texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_texts.add_theme_constant_override(&"separation", 2)
	_row.add_child(_texts)
	_title_label = _make_label(TITLE_FONT, 32)
	_text_label = _make_label(TEXT_FONT, 25)
	_texts.add_child(_title_label)
	_texts.add_child(_text_label)

	_mark = StateBadge.new()
	_mark.kind = StateBadge.Kind.CORRECT
	_mark.custom_minimum_size = MARK_SIZE
	_mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_mark.visible = false
	_row.add_child(_mark)
	set_look(look)


func set_texts(title: String, text: String) -> void:
	_title = title
	_title_label.text = title
	_title_label.visible = not title.is_empty()
	_text_label.text = text
	_text_label.visible = not text.is_empty()


## Cuenta hasta el número del título. `format` lleva un «%d».
func play_count(to: int, format: String, delay: float = 0.0) -> void:
	JuiceFx.count_up(_title_label, 0, to, format, 0.7, delay)


func set_image(texture: Texture2D) -> void:
	_image.texture = texture
	_image.visible = texture != null


func set_mark_visible(is_visible: bool) -> void:
	_mark.visible = is_visible


## Centra los textos, para un recuadro sin imagen ni marca.
func set_centered(is_centered: bool) -> void:
	var alignment := HORIZONTAL_ALIGNMENT_CENTER if is_centered else HORIZONTAL_ALIGNMENT_LEFT
	_title_label.horizontal_alignment = alignment
	_text_label.horizontal_alignment = alignment


## Añade un control debajo de la fila (avance de desafíos, colección).
func add_body(control: Control, after_texts: bool = true) -> void:
	_layout.add_child(control)
	if not after_texts:
		_layout.move_child(control, 0)


## Añade un control a la derecha de la fila (el interruptor de un ajuste).
func add_action(control: Control) -> void:
	_row.add_child(control)


## Añade un control entre el título y el texto.
func add_between(control: Control) -> void:
	_texts.add_child(control)
	_texts.move_child(control, 1)


func set_look(look: Look) -> void:
	var colors: Dictionary = LOOKS[look]
	var box := StyleBoxFlat.new()
	box.bg_color = colors.fill
	box.border_color = colors.edge
	box.set_border_width_all(3)
	box.set_corner_radius_all(27)
	box.set_content_margin_all(20)
	box.content_margin_top = 16
	box.content_margin_bottom = 18
	box.shadow_color = Color(colors.edge, 0.45)
	box.shadow_size = 1
	box.shadow_offset = Vector2(0, 5)
	add_theme_stylebox_override(&"panel", box)
	for label: Label in [_title_label, _text_label]:
		label.add_theme_color_override(&"font_color", colors.ink)


func get_title() -> String:
	return _title


func get_text() -> String:
	return _text_label.text


func has_mark() -> bool:
	return _mark.visible


func get_image() -> Texture2D:
	return _image.texture if _image.visible else null


static func _make_label(font: Font, font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

