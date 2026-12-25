class_name MarkerButton
extends Button
## Base de los botones que se superponen a una ilustración (zonas del mapa y desafíos de un
## zona): sin fondo propio, con el contenido como hijos y un hundimiento breve al pulsar. Las
## subclases arman el contenido en `_content` con un medallón y un rótulo.

## Rótulo de cada estado, de los prototipos mapa.html y nivel-1.html (.sign y .point-label).
const SIGN_LOOKS: Dictionary[MedalBadge.Look, Dictionary] = {
	MedalBadge.Look.AVAILABLE: {"fill": Color("176c91"), "edge": Color("104b68"), "shadow": Color("104b68"),
		"title": Color.WHITE, "status": Color("ffdf91")},
	MedalBadge.Look.CURRENT: {"fill": Color("176c91"), "edge": Color("104b68"), "shadow": Color("104b68"),
		"title": Color.WHITE, "status": Color("ffdf91")},
	MedalBadge.Look.COMPLETED: {"fill": Color("e1f3d4"), "edge": Color("65b957"), "shadow": Color("397d3266"),
		"title": Color("173b19"), "status": Color("22551f")},
	MedalBadge.Look.LOCKED: {"fill": Color("fff6de"), "edge": Color("b79463"), "shadow": Color("9973446b"),
		"title": UiPalette.INK, "status": Color("715b40")},
}
const TITLE_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const PRESS_OFFSET := 3.0

var _content: MarginContainer
var _medal: MedalBadge
var _title_label: Label
var _status_label: Label


func _init() -> void:
	focus_mode = Control.FOCUS_NONE
	for style_name: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled", &"focus"]:
		add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	_content = MarginContainer.new()
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content.minimum_size_changed.connect(_fit_to_content)
	add_child(_content)
	_medal = MedalBadge.new()
	_title_label = _make_label(0)
	_status_label = _make_label(0)
	button_down.connect(_set_sunk.bind(true))
	button_up.connect(_set_sunk.bind(false))
	pressed.connect(_on_pressed)
	JuiceFx.attach_button_feel(self)


func get_medal() -> MedalBadge:
	return _medal


## Celebra que esta zona o desafío se acaba de desbloquear.
func play_unlock() -> void:
	AudioManager.play_sfx(&"zone_unlock")
	JuiceFx.bounce(_medal, 0.3)
	JuiceFx.ripple(_medal, _medal.size / 2.0, JuiceFx.GOLD, 90.0, 0.6)
	JuiceFx.burst(_medal, _medal.size / 2.0, JuiceFx.GOLD, 22)


func _on_pressed() -> void:
	if _medal.look == MedalBadge.Look.LOCKED:
		AudioManager.play_sfx(&"ui_locked")
		JuiceFx.shake(_medal)


func get_title_text() -> String:
	return _title_label.text


func get_status_text() -> String:
	return _status_label.text


func get_look() -> MedalBadge.Look:
	return _medal.look


## Button calcula su tamaño mínimo por su texto y no consulta `_get_minimum_size()`, así que
## el tamaño del contenido se copia al mínimo propio.
func _fit_to_content() -> void:
	custom_minimum_size = _content.get_combined_minimum_size()


func _notification(what: int) -> void:
	if what == NOTIFICATION_READY:
		_fit_to_content()


## Pinta el medallón, los textos y el rótulo del estado, y nombra el botón para lectores de pantalla.
func _show(look: MedalBadge.Look, number: int, title: String, status: String, sign_panel: PanelContainer) -> void:
	_medal.show_state(look, number)
	_title_label.text = title
	_status_label.text = status
	var colors: Dictionary = SIGN_LOOKS[look]
	_title_label.add_theme_color_override(&"font_color", colors.title)
	_status_label.add_theme_color_override(&"font_color", colors.status)
	sign_panel.add_theme_stylebox_override(&"panel", _make_sign_style(colors))
	accessibility_name = "%s, %s" % [title, status]


func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override(&"font", TITLE_FONT)
	if font_size > 0:
		label.add_theme_font_size_override(&"font_size", font_size)
	return label


func _make_sign_style(colors: Dictionary) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = colors.fill
	style.border_color = colors.edge
	style.set_border_width_all(3)
	style.set_corner_radius_all(18)
	style.shadow_color = colors.shadow
	style.shadow_size = 1
	style.shadow_offset = Vector2(0, 3)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


func _set_sunk(is_sunk: bool) -> void:
	var offset := PRESS_OFFSET if is_sunk else 0.0
	_content.offset_top = offset
	_content.offset_bottom = offset

