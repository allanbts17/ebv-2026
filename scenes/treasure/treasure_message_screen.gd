class_name TreasureMessageScreen
extends RewardScreen
## «¡Tesoro descubierto!» (recompensas.html, mensaje del tesoro): el cofre abierto con los
## exploradores y el mensaje final, que se puede escuchar (`listen_requested`). Se abre al
## encontrar el tesoro y después desde el cuaderno o el tesoro final del mapa.
## Pie: «Mi cuaderno» y «¡Terminar!».

signal listen_requested

const LOGO_IMAGE: Texture2D = preload("res://assets/branding/logo-exploradores.webp")
const AUDIO_ICON: Texture2D = preload("res://assets/ui/icons/audio.svg")
const MESSAGE_TITLE_FONT: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const MESSAGE_TEXT_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const SCENE_HEIGHT := 330.0

var _chest: ChestScene
var _message_title: Label
var _message_text: Label
var _listen_button: FooterAction


func show_message(treasure: TreasureData) -> void:
	_set_heading("Expedición final", "¡Tesoro descubierto!", "Volver al mapa")
	_content.add_theme_constant_override(&"separation", 16)
	_add_hero(null, treasure.reveal_title, "Completaste la expedición.")
	_chest = ChestScene.new()
	_chest.name = "Chest"
	_chest.open = true
	_chest.art = LOGO_IMAGE
	_chest.art_scale = 0.92
	_chest.custom_minimum_size.y = SCENE_HEIGHT
	_content.add_child(_chest)
	_content.add_child(_make_message_card(treasure))
	_set_actions("Mi cuaderno", "¡Terminar!")


func get_chest() -> ChestScene:
	return _chest


func get_message_title() -> String:
	return _message_title.text


func get_message_text() -> String:
	return _message_text.text


func get_listen_button() -> FooterAction:
	return _listen_button


func _make_message_card(treasure: TreasureData) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "MessageCard"
	var style := StyleBoxFlat.new()
	style.bg_color = UiPalette.PAPER
	style.border_color = UiPalette.PAPER_EDGE
	style.set_border_width_all(3)
	style.set_corner_radius_all(27)
	style.set_content_margin_all(22)
	style.content_margin_top = 24
	style.shadow_color = Color(0.72, 0.58, 0.38, 0.31)
	style.shadow_size = 1
	style.shadow_offset = Vector2(0, 6)
	card.add_theme_stylebox_override(&"panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 14)
	card.add_child(column)
	_message_title = _make_label(MESSAGE_TITLE_FONT, 46, treasure.message_title)
	_message_text = _make_label(MESSAGE_TEXT_FONT, 32, treasure.message_text)
	column.add_child(_message_title)
	column.add_child(_message_text)
	_listen_button = FooterAction.new()
	_listen_button.name = "ListenButton"
	_listen_button.set_look(FooterAction.Look.BLUE)
	_listen_button.set_icon_texture(AUDIO_ICON)
	_listen_button.set_texts("Escuchar mensaje", "")
	_listen_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_listen_button.pressed.connect(listen_requested.emit)
	column.add_child(_listen_button)
	return card


static func _make_label(font: Font, font_size: int, text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", UiPalette.INK)
	return label
