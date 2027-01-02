class_name LetterMessageScreen
extends RewardScreen
## «¡Carta abierta!»: la Carta Sellada desplegada con los cinco sellos y el mensaje final, que se
## lee solo la primera vez (`GameFlow`) y se puede volver a escuchar (`listen_requested`). Se abre al colocar el último sello y después desde el
## cuaderno o el mapa. Pie: «Mi cuaderno» y «¡Terminar!».

signal listen_requested

const AUDIO_ICON: Texture2D = preload("res://assets/ui/icons/audio_message.svg")
const MESSAGE_TITLE_FONT: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const MESSAGE_TEXT_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const SEAL_SIZE := Vector2(92, 92)
const UNFOLD_SECONDS := 0.6

var _card: PanelContainer
var _seals: HBoxContainer
var _message_title: Label
var _message_text: Label
var _listen_button: FooterAction


func show_message(expedition: ExpeditionData) -> void:
	_set_heading("Expedición final", "¡Carta abierta!", "Volver al mapa")
	_content.add_theme_constant_override(&"separation", 18)
	_seals = HBoxContainer.new()
	_seals.name = "Seals"
	_seals.alignment = BoxContainer.ALIGNMENT_CENTER
	_seals.add_theme_constant_override(&"separation", 14)
	for level in expedition.levels:
		var badge := SealBadge.new()
		badge.custom_minimum_size = SEAL_SIZE
		badge.show_seal(level)
		_seals.add_child(badge)
	_content.add_child(_seals)
	_card = _make_message_card(expedition.letter.message_title, expedition.letter.message)
	_content.add_child(_card)
	_set_actions("Mi cuaderno", "¡Terminar!")


## Despliega la carta desde el doblez superior, al abrirla por primera vez.
func play_unfold() -> void:
	AudioManager.play_sfx(&"letter_unfold")
	JuiceFx.stagger_in(_seals.get_children(), 0.1, 0.15)
	JuiceFx.confetti_rain(self)
	JuiceFx.add_sheen(_primary_button)
	if JuiceFx.reduce_motion:
		JuiceFx.fade_in(_card)
		return
	_card.scale.y = 0.05
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(_card, ^"scale:y", 1.0, UNFOLD_SECONDS).from(0.05)


func get_seal_count() -> int:
	return _seals.get_child_count()


func get_message_title() -> String:
	return _message_title.text


func get_message_text() -> String:
	return _message_text.text


func get_listen_button() -> FooterAction:
	return _listen_button


func _make_message_card(title: String, text: String) -> PanelContainer:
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
	_message_title = _make_label(MESSAGE_TITLE_FONT, 42, title)
	_message_text = _make_label(MESSAGE_TEXT_FONT, 32, text)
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
