class_name RewardScreen
extends VBoxContainer
## Base de las pantallas de recompensa y progreso (recompensas.html): cabecera con volver y
## sonido, contenido sobre papel cálido y un pie con una acción azul y la acción dorada. Cada
## pantalla llena el contenido con su estado y solo avisa lo que se tocó; `GameFlow` decide
## adónde ir.

signal back_requested
signal audio_settings_requested
signal secondary_pressed
signal primary_pressed

const BACK_ICON: Texture2D = preload("res://assets/ui/icons/back.svg")
const HERO_TITLE_FONT: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const HERO_TEXT_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-600.ttf")

var _sound_enabled: bool = true
var _hero_title: Label
var _hero_text: Label
var _base_separation := -1
var _layout_pending := false

@onready var _header: ScreenHeader = %Header
@onready var _content: VBoxContainer = %Content
@onready var _secondary_button: FooterAction = %SecondaryButton
@onready var _primary_button: FooterAction = %PrimaryButton


func _ready() -> void:
	_header.set_left_action(BACK_ICON, "Volver")
	_header.left_pressed.connect(back_requested.emit)
	_header.right_pressed.connect(audio_settings_requested.emit)
	ScreenSound.style_progress(_header)
	_header.set_progress("")
	_secondary_button.set_look(FooterAction.Look.BLUE)
	_secondary_button.set_display_title(true, 28)
	_secondary_button.pressed.connect(secondary_pressed.emit)
	_primary_button.set_look(FooterAction.Look.GOLD)
	_primary_button.set_display_title(true)
	_primary_button.pressed.connect(primary_pressed.emit)
	set_sound_enabled(_sound_enabled)
	_content.resized.connect(_schedule_balance)
	_content.minimum_size_changed.connect(_schedule_balance)
	_schedule_balance()


## Distribuye el espacio disponible entre los bloques sin forzar scroll ni
## reducir zonas táctiles. En pantallas compactas conserva el espaciado original.
func _schedule_balance() -> void:
	if _layout_pending:
		return
	_layout_pending = true
	_balance_content.call_deferred()


func _balance_content() -> void:
	_layout_pending = false
	if not is_inside_tree():
		return
	if _base_separation < 0:
		_base_separation = _content.get_theme_constant(&"separation")
	var visible_count := 0
	var content_height := 0.0
	for child in _content.get_children():
		if child is Control and child.visible:
			visible_count += 1
			content_height += child.get_combined_minimum_size().y
	if visible_count < 2:
		return
	var room := maxf(0.0, _content.size.y - content_height)
	var separation := clampi(floori(room / (visible_count + 1)), _base_separation, maxi(_base_separation, 38))
	if _content.get_theme_constant(&"separation") != separation:
		_content.add_theme_constant_override(&"separation", separation)


func set_sound_enabled(is_enabled: bool) -> void:
	_sound_enabled = is_enabled
	if is_node_ready():
		ScreenSound.show_on_header(_header, is_enabled)


## Animaciones de la recompensa. `GameFlow` la llama cuando la pantalla queda a la vista, tras el
## diálogo si lo hay.
func play_celebration() -> void:
	pass


func get_header() -> ScreenHeader:
	return _header


func get_content() -> VBoxContainer:
	return _content


func get_secondary_button() -> FooterAction:
	return _secondary_button


func get_primary_button() -> FooterAction:
	return _primary_button


func get_hero_title() -> String:
	return _hero_title.text if _hero_title != null else ""


func get_hero_text() -> String:
	return _hero_text.text if _hero_text != null else ""


## Los recuadros del contenido, en orden.
func get_panels() -> Array[RewardPanel]:
	var panels: Array[RewardPanel] = []
	for child in _content.get_children():
		if child is RewardPanel:
			panels.append(child)
	return panels


## «cinco» para la expedición de cinco zonas, como en los prototipos; si no, la cifra.
static func _count_word(count: int) -> String:
	return "cinco" if count == 5 else str(count)


func _set_heading(caption: String, title: String, back_description: String) -> void:
	_header.set_texts(caption.to_upper(), title)
	_header.set_left_action(BACK_ICON, back_description)


func _set_actions(secondary: String, primary: String, is_primary_enabled: bool = true) -> void:
	_secondary_button.set_texts(secondary, "")
	_primary_button.set_texts(primary, "")
	_primary_button.disabled = not is_primary_enabled
	_primary_button.set_look(FooterAction.Look.GOLD if is_primary_enabled else FooterAction.Look.NEUTRAL)


## Imagen opcional, título grande y una línea de texto, centrados.
func _add_hero(art: Control, title: String, text: String) -> void:
	var hero := VBoxContainer.new()
	hero.name = "Hero"
	hero.add_theme_constant_override(&"separation", 6)
	if art != null:
		art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		hero.add_child(art)
	_hero_title = Label.new()
	_hero_title.text = title
	_hero_title.add_theme_font_override(&"font", HERO_TITLE_FONT)
	_hero_title.add_theme_font_size_override(&"font_size", 50)
	_hero_text = Label.new()
	_hero_text.text = text
	_hero_text.add_theme_font_override(&"font", HERO_TEXT_FONT)
	_hero_text.add_theme_font_size_override(&"font_size", 29)
	for label: Label in [_hero_title, _hero_text]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hero.add_child(label)
	_content.add_child(hero)


func _add_panel(look: RewardPanel.Look, title: String, text: String, image: Texture2D = null,
		has_mark: bool = false) -> RewardPanel:
	var panel := RewardPanel.new(look)
	panel.set_texts(title, text)
	panel.set_image(image)
	panel.set_mark_visible(has_mark)
	_content.add_child(panel)
	return panel


## Recuadro grande con una ilustración (recompensas.html, `.flow-card`).
func _add_card(child: Control, height: float) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "Card"
	card.custom_minimum_size.y = height
	var style := StyleBoxFlat.new()
	style.bg_color = Color("f8e2ad")
	style.border_color = Color("b79560")
	style.set_border_width_all(3)
	style.set_corner_radius_all(34)
	card.add_theme_stylebox_override(&"panel", style)
	card.add_child(child)
	_content.add_child(card)
	return card
