class_name FooterAction
extends Button
## Botón grande del pie de las pantallas de mapa y zona: ícono opcional con insignia (candado),
## título y una línea de detalle («Mi cuaderno · 0 de 5 sellos»). El fondo es una variación de
## botón del Theme; el color del texto sigue la regla de contraste de DESIGN.md §3.

enum Look { GOLD, BLUE, GREEN, NEUTRAL, CORAL }

const VARIATIONS: Dictionary[Look, StringName] = {
	Look.GOLD: &"GoldButton", Look.BLUE: &"BlueButton", Look.GREEN: &"GreenButton", Look.NEUTRAL: &"NeutralButton",
	Look.CORAL: &"CoralButton",
}
const TEXT_COLORS: Dictionary[Look, Color] = {
	Look.GOLD: UiPalette.INK, Look.BLUE: UiPalette.WHITE, Look.GREEN: UiPalette.WHITE, Look.NEUTRAL: UiPalette.INK,
	Look.CORAL: UiPalette.WHITE,
}
const TITLE_FONT_BOLD: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const TITLE_FONT_DISPLAY: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const DETAIL_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const TITLE_FONT_SIZE := 30
const DETAIL_FONT_SIZE := 28
const MIN_HEIGHT := 96.0
const ICON_SIZE := Vector2(60, 60)
const COMPACT_ICON_SIZE := Vector2(32, 32)
const COMPACT_PADDING := 22.0
const BADGE_SIZE := Vector2(30, 30)
## Relieve inferior del botón (margen inferior de su textura) y hundimiento al pulsar, como en
## los estilos del Theme.
const FACE_BOTTOM := 10.0
const PRESS_OFFSET := 4.0
const CONTENT_PADDING := 28.0

var look: Look = Look.NEUTRAL

var _padding: float = CONTENT_PADDING
var _row: HBoxContainer
var _icon_holder: Control
var _icon_rect: TextureRect
var _badge_rect: TextureRect
var _texts: VBoxContainer
var _title_label: Label
var _detail_label: Label


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size.y = MIN_HEIGHT
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_row = HBoxContainer.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override(&"separation", 10)
	_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_row.offset_bottom = -FACE_BOTTOM  # El relieve inferior del botón no es parte de la cara.
	_row.minimum_size_changed.connect(_fit_to_content)
	add_child(_row)

	_icon_holder = Control.new()
	_icon_holder.custom_minimum_size = ICON_SIZE
	_icon_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icon_rect = _make_texture_rect()
	_icon_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_icon_holder.add_child(_icon_rect)
	_badge_rect = _make_texture_rect()
	_badge_rect.size = BADGE_SIZE
	_badge_rect.position = ICON_SIZE - BADGE_SIZE + Vector2(6, 2)
	_icon_holder.add_child(_badge_rect)
	_row.add_child(_icon_holder)

	_texts = VBoxContainer.new()
	_texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_texts.add_theme_constant_override(&"separation", -12)
	_title_label = Label.new()
	_title_label.add_theme_font_override(&"font", TITLE_FONT_BOLD)
	_title_label.add_theme_font_size_override(&"font_size", TITLE_FONT_SIZE)
	_detail_label = Label.new()
	_detail_label.add_theme_font_override(&"font", DETAIL_FONT)
	_detail_label.add_theme_font_size_override(&"font_size", DETAIL_FONT_SIZE)
	for label: Label in [_title_label, _detail_label]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_texts.add_child(label)
	_row.add_child(_texts)
	button_down.connect(_set_sunk.bind(true))
	button_up.connect(_set_sunk.bind(false))
	JuiceFx.attach_button_feel(self)
	set_icon_texture(null)
	set_look(look)


func set_texts(title: String, detail: String) -> void:
	_title_label.text = title
	_detail_label.text = detail
	_detail_label.visible = not detail.is_empty()
	accessibility_name = title if detail.is_empty() else "%s, %s" % [title, detail]


func set_icon_texture(texture: Texture2D, badge: Texture2D = null) -> void:
	_icon_rect.texture = texture
	_badge_rect.texture = badge
	_badge_rect.visible = badge != null
	_icon_holder.visible = texture != null


func set_look(new_look: Look) -> void:
	look = new_look
	theme_type_variation = VARIATIONS[look]
	for label: Label in [_title_label, _detail_label]:
		label.add_theme_color_override(&"font_color", TEXT_COLORS[look])


## Ícono más pequeño y menos aire, para tres acciones en el mismo pie.
func set_compact() -> void:
	_padding = COMPACT_PADDING
	_icon_holder.custom_minimum_size = COMPACT_ICON_SIZE
	_row.add_theme_constant_override(&"separation", 4)
	_title_label.add_theme_font_size_override(&"font_size", DETAIL_FONT_SIZE)
	_fit_to_content()


func get_title() -> String:
	return _title_label.text


func get_detail() -> String:
	return _detail_label.text


func has_badge() -> bool:
	return _badge_rect.visible


## Button calcula su tamaño mínimo por su texto y no consulta `_get_minimum_size()`, así que
## el tamaño de la fila se copia al mínimo propio.
func _fit_to_content() -> void:
	var content := _row.get_combined_minimum_size() + Vector2(_padding, FACE_BOTTOM)
	custom_minimum_size = Vector2(content.x, maxf(content.y, MIN_HEIGHT))


func _make_texture_rect() -> TextureRect:
	var rect := TextureRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return rect


func _set_sunk(is_sunk: bool) -> void:
	var offset := PRESS_OFFSET if is_sunk else 0.0
	_row.offset_top = offset
	_row.offset_bottom = -FACE_BOTTOM + offset


## Título en Lilita One, más grande y centrado, para las acciones de la pantalla.
func set_display_title(is_display: bool, font_size: int = 34) -> void:
	_title_label.add_theme_font_override(&"font", TITLE_FONT_DISPLAY if is_display else TITLE_FONT_BOLD)
	_title_label.add_theme_font_size_override(&"font_size", font_size if is_display else TITLE_FONT_SIZE)
	var alignment := HORIZONTAL_ALIGNMENT_CENTER if is_display else HORIZONTAL_ALIGNMENT_LEFT
	for label: Label in [_title_label, _detail_label]:
		label.horizontal_alignment = alignment
