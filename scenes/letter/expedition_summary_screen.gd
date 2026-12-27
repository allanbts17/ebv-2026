class_name ExpeditionSummaryScreen
extends RewardScreen
## «¡Expedición completada!» (recompensas.html, resumen final): el logo, las zonas y los sellos
## reunidos, el puntaje con su rango y el tema que se aprendió en cada zona. Pie: «Mi cuaderno» y «Volver al inicio».

## Se carga al abrir la pantalla: con `preload` retrasaría el arranque del juego.
const LOGO_PATH := "res://assets/branding/logo-exploradores.webp"
const CHECK_ICON: Texture2D = preload("res://assets/ui/icons/check.svg")
const STAT_FONT: FontFile = preload("res://assets/ui/fonts/lilita-one-400.ttf")
const LABEL_FONT: FontFile = preload("res://assets/ui/fonts/baloo-2-700.ttf")
const STAT_COLOR := Color("22551f")
const ROW_FILL := Color("fff6de")
const LOGO_SIZE := Vector2(300, 200)

var _stats: Array[Label] = []
var _themes: Array[String] = []
var _theme_rows: VBoxContainer


func show_summary(expedition: ExpeditionData, progress: ExpeditionProgress) -> void:
	_set_heading("El cofre de los tesoros", "¡Expedición completada!", "Volver al inicio")
	_content.alignment = BoxContainer.ALIGNMENT_BEGIN
	_content.add_theme_constant_override(&"separation", 16)
	var logo := TextureRect.new()
	logo.name = "Logo"
	logo.texture = load(LOGO_PATH) as Texture2D
	logo.custom_minimum_size = LOGO_SIZE
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var multiply := CanvasItemMaterial.new()
	multiply.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	logo.material = multiply
	_add_hero(logo, "¡Lo lograste!", "Recuerda lo que aprendiste durante tu aventura.")

	var level_count := expedition.get_level_count()
	var stats := HBoxContainer.new()
	stats.name = "Stats"
	stats.add_theme_constant_override(&"separation", 16)
	stats.add_child(_make_stat("%d / %d" % [progress.count_completed_levels(expedition), level_count], "Zonas"))
	stats.add_child(_make_stat("%d / %d" % [progress.count_seals(expedition), level_count], "Sellos"))
	var total := progress.get_total_score(expedition)
	var rank_name := ScoringRules.load_default().get_rank_name(total, progress.count_missing_stars(expedition))
	var score_stat := _make_stat("%d puntos" % total, rank_name)
	score_stat.size_flags_stretch_ratio = 1.6
	stats.add_child(score_stat)
	_content.add_child(stats)

	var themes_panel := _add_panel(RewardPanel.Look.PAPER, "Mis descubrimientos", "")
	themes_panel.name = "Discoveries"
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", 8)
	for level in expedition.levels:
		rows.add_child(_make_theme_row(level, progress.is_level_completed(level)))
		_themes.append(level.theme)
	themes_panel.add_body(rows)
	_theme_rows = rows
	_set_actions("Mi cuaderno", "Volver al inicio")


func play_celebration() -> void:
	AudioManager.play_sfx(&"expedition_complete")
	JuiceFx.confetti_rain(self, 60)
	JuiceFx.stagger_in(_theme_rows.get_children(), 0.1, 0.2)


## Textos de las cifras («5 / 5», «4200 puntos»).
func get_stat_texts() -> Array[String]:
	var texts: Array[String] = []
	for label in _stats:
		texts.append(label.text)
	return texts


func get_themes() -> Array[String]:
	return _themes


func _make_stat(value: String, caption: String) -> PanelContainer:
	var tile := PanelContainer.new()
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color("fff9e9")
	style.border_color = UiPalette.PAPER_EDGE
	style.set_border_width_all(3)
	style.set_corner_radius_all(26)
	style.set_content_margin_all(12)
	tile.add_theme_stylebox_override(&"panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", -4)
	tile.add_child(column)
	var number := _make_label(STAT_FONT, 40, value, STAT_COLOR)
	column.add_child(number)
	column.add_child(_make_label(LABEL_FONT, 28, caption, UiPalette.INK))
	_stats.append(number)
	return tile


static func _make_theme_row(level: LevelData, is_done: bool) -> PanelContainer:
	var row := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = ROW_FILL
	style.border_color = UiPalette.PAPER_EDGE
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(8)
	style.content_margin_left = 12
	style.content_margin_right = 12
	row.add_theme_stylebox_override(&"panel", style)
	var line := HBoxContainer.new()
	line.add_theme_constant_override(&"separation", 14)
	row.add_child(line)
	var badge := SealBadge.new()
	badge.custom_minimum_size = Vector2(50, 50)
	badge.show_seal(level, is_done)
	line.add_child(badge)
	var theme_label := _make_label(LABEL_FONT, 28, level.theme, UiPalette.INK)
	theme_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	theme_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(theme_label)
	var check := _make_icon(CHECK_ICON, Vector2(36, 36))
	check.visible = is_done
	line.add_child(check)
	return row


static func _make_icon(texture: Texture2D, icon_size: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = icon_size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return icon


static func _make_label(font: Font, font_size: int, text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_color", color)
	return label
