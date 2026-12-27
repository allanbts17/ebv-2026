extends FlowTestBase
## Base visual compartida: la paleta coincide con palette.json, el Theme carga las fuentes y
## los SVG aprobados con su escala, y la cabecera común se configura como en los prototipos.
## Deja una muestra de componentes en `ui_base_*.png` para revisarla a ojo.

const HEADER_SCENE: PackedScene = preload("res://scenes/ui/screen_header.tscn")
const THEME_PATH := "res://assets/theme/ebv_theme.tres"
const BUTTON_VARIANTS: Array[StringName] = [&"GoldButton", &"BlueButton", &"GreenButton", &"CoralButton", &"NeutralButton"]
## SVG de 280 × 64 y 280 × 72 importados a escala 1,5.
const BUTTON_TEXTURE_SIZE := Vector2(420, 96)
const CARD_TEXTURE_SIZE := Vector2(420, 108)

var _showcase: Control
var _header: ScreenHeader


func _setup() -> void:
	_showcase = _build_showcase()
	add_child(_showcase)
	await get_tree().create_timer(0.3).timeout


func _run() -> void:
	_check_palette()
	_check_theme()
	_check_card_boxes()
	await _check_header()
	await _screenshot("ui_base_vertical")
	await _resize_window(WIDE_SIZE)
	_check(_column().get_global_rect().get_center().x == get_viewport().get_visible_rect().get_center().x,
			"la columna de juego queda centrada en ventana ancha")
	_check(_column().size.x <= 720.0 + 0.5, "la columna no pasa de 720 unidades")
	await _screenshot("ui_base_ancha")
	_run_finished = true


func _check_palette() -> void:
	var json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(UiPalette.PALETTE_JSON_PATH))
	_check(Color(json.primary_text) == UiPalette.INK, "el texto principal coincide con palette.json")
	var buttons_match := true
	for button_name: String in json.buttons:
		for key: String in json.buttons[button_name]:
			buttons_match = buttons_match and Color(json.buttons[button_name][key]) == UiPalette.BUTTONS[button_name][key]
	_check(buttons_match and json.buttons.size() == UiPalette.BUTTONS.size(), "los colores de botones coinciden con palette.json")
	var cards_match := true
	for card_name: String in json.cards:
		for key: String in json.cards[card_name]:
			cards_match = cards_match and Color(json.cards[card_name][key]) == UiPalette.CARDS[card_name][key]
	_check(cards_match and json.cards.size() == UiPalette.CARDS.size(), "los colores de tarjetas coinciden con palette.json")


func _check_theme() -> void:
	var theme := load(THEME_PATH) as Theme
	_check(ProjectSettings.get_setting("gui/theme/custom") == THEME_PATH, "el proyecto usa el Theme de EBV")
	_check(theme.default_font is FontFile and theme.default_font.resource_path.begins_with("res://assets/ui/fonts/"),
			"la fuente por defecto es local (Baloo 2)")
	var title_font := theme.get_font(&"font", &"ScreenTitle")
	_check(title_font != null and title_font.resource_path.ends_with("lilita-one-400.ttf"), "los títulos usan Lilita One")
	var celebration_font := theme.get_font(&"font", &"CelebrationLabel")
	_check(celebration_font != null and celebration_font.resource_path.ends_with("luckiest-guy-400.ttf"),
			"las celebraciones usan Luckiest Guy")
	var all_variants := true
	for variant in BUTTON_VARIANTS:
		all_variants = all_variants and theme.get_type_variation_base(variant) == &"Button"
	_check(all_variants, "existen las cinco variantes de botón")
	var gold := theme.get_stylebox(&"normal", &"GoldButton") as StyleBoxTexture
	_check(gold != null and gold.texture.get_size() == BUTTON_TEXTURE_SIZE, "el botón dorado usa su SVG a escala 1,5")
	var disabled := theme.get_stylebox(&"disabled", &"Button") as StyleBoxTexture
	_check(disabled != null and disabled.texture.resource_path.ends_with("neutral.svg"), "deshabilitado usa el fondo neutro")
	var blue_text := theme.get_color(&"font_color", &"BlueButton")
	_check(_same_color(blue_text, Color.WHITE) and _same_color(theme.get_color(&"font_color", &"Button"), UiPalette.INK),
			"blanco sobre azul y chocolate sobre neutro")


func _check_card_boxes() -> void:
	var box := TriviaPalette.make_card_box(TriviaPalette.SUCCESS)
	_check(box.texture.get_size() == CARD_TEXTURE_SIZE and box.texture.resource_path.ends_with("correct.svg"),
			"la tarjeta correcta usa su SVG a escala 1,5")
	_check(TriviaPalette.make_card_box(TriviaPalette.SUCCESS) == box, "las cajas de tarjeta se reutilizan")
	var pressed := TriviaPalette.make_card_box(TriviaPalette.SUCCESS, true)
	_check(pressed.expand_margin_top < 0.0, "la tarjeta pulsada baja su cara")


func _check_header() -> void:
	_header.set_texts("Zona 1 · Desafío 1", "Encuentra en la escena")
	_header.set_progress("Reto 1 de 3", 1, 3)
	_header.set_right_action(preload("res://assets/theme/icons/reset.svg"), "Reiniciar reto")
	await _frames()
	_check(_header.get_title() == "Encuentra en la escena" and _header.get_caption() == "Zona 1 · Desafío 1",
			"la cabecera muestra subtítulo y título")
	_check(_header.get_steps().total == 3 and _header.get_steps().filled == 1, "la cabecera muestra los segmentos")
	var left := _header.find_child("LeftButton") as Button
	var touch := (left as IconTouchButton).get_touch_rect().size
	_check(left.size.x >= 84.0 and touch.x >= 96.0 and touch.y >= 96.0, "los botones de ícono se tocan en al menos 96 unidades")
	var edge_presses := [0]
	left.pressed.connect(func() -> void: edge_presses[0] += 1)
	await _click_at(left.global_position - Vector2(4.0, 4.0))
	_check(edge_presses[0] == 1, "un toque junto al borde del botón de ícono también cuenta")
	var pressed_count := [0]
	_header.left_pressed.connect(func() -> void: pressed_count[0] += 1)
	await _click(left)
	_check(pressed_count[0] == 1, "el botón izquierdo avisa al pulsarlo")
	_header.set_progress("")
	await _frames()
	_check(not (_header.find_child("ProgressRow") as Control).visible, "sin texto de avance se oculta la línea")
	_header.set_progress("Reto 2 de 3", 2, 3)
	_header.set_left_action(null, "")
	await _frames()
	_check(left.disabled and left.mouse_filter == Control.MOUSE_FILTER_IGNORE, "sin ícono el botón no responde")
	_header.set_left_action(preload("res://assets/ui/icons/back.svg"), "Volver")


# --- Muestra -------------------------------------------------------------------

func _build_showcase() -> Control:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	var letterbox := ColorRect.new()
	letterbox.color = UiPalette.LETTERBOX
	letterbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(letterbox)
	var column := PanelContainer.new()
	column.name = "Column"
	var sand := StyleBoxFlat.new()
	sand.bg_color = UiPalette.SAND
	column.add_theme_stylebox_override("panel", sand)
	column.anchor_left = 0.5
	column.anchor_right = 0.5
	column.anchor_bottom = 1.0
	column.offset_left = -360.0
	column.offset_right = 360.0
	root.add_child(column)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	column.add_child(layout)
	_header = HEADER_SCENE.instantiate() as ScreenHeader
	layout.add_child(_header)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 16)
	var margin := MarginContainer.new()
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	margin.add_child(body)
	layout.add_child(margin)
	var prompt_panel := PanelContainer.new()
	var prompt := Label.new()
	prompt.theme_type_variation = &"PromptLabel"
	prompt.text = "¿Cómo puedes mostrar reverencia al orar?"
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_panel.add_child(prompt)
	body.add_child(prompt_panel)
	for look: Dictionary in [TriviaPalette.NEUTRAL, TriviaPalette.SELECTED, TriviaPalette.SUCCESS,
			TriviaPalette.ERROR, TriviaPalette.HELP]:
		var card := Button.new()
		card.text = "Tarjeta de muestra"
		card.custom_minimum_size.y = 84
		TriviaPalette.apply_look(card, look)
		body.add_child(card)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	body.add_child(grid)
	for variant in BUTTON_VARIANTS:
		grid.add_child(_showcase_button(String(variant).trim_suffix("Button"), variant, false))
	grid.add_child(_showcase_button("Deshabilitado", &"GoldButton", true))
	return root


func _showcase_button(text: String, variant: StringName, is_disabled: bool) -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = variant
	button.disabled = is_disabled
	button.custom_minimum_size.y = 100
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return button


## Los colores del .tres se guardan con cuatro decimales.
static func _same_color(a: Color, b: Color) -> bool:
	return Vector4(a.r, a.g, a.b, a.a).distance_to(Vector4(b.r, b.g, b.b, b.a)) < 0.002


func _column() -> Control:
	return _showcase.find_child("Column", true, false) as Control
