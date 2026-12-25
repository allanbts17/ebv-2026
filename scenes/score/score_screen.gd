class_name ScoreScreen
extends RewardScreen
## «Mis puntos»: el puntaje total del modo, el rango y cuánto falta para el siguiente, y los puntos y
## estrellas de cada nivel. Pie: «Mi cuaderno» y «Volver al mapa».

const STAR_IMAGE: Texture2D = preload("res://assets/ui/rewards/star-pickup.png")
const BAR_HEIGHT := 30.0
const TEXT_SIZE := 25

var _rank_panel: RewardPanel
var _level_texts: Array[String] = []


func show_score(expedition: ExpeditionData, progress: ExpeditionProgress) -> void:
	var rules := ScoringRules.load_default()
	var total := progress.get_total_score(expedition)
	_set_heading(Difficulty.get_caption(progress.difficulty), "Mis puntos", "Volver al mapa")
	var star := TextureRect.new()
	star.texture = STAR_IMAGE
	star.custom_minimum_size = Vector2(130, 130)
	star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_add_hero(star, "%d puntos" % total, "Repite una zona desafío para mejorar tu puntaje.")

	_rank_panel = _add_panel(RewardPanel.Look.BLUE, rules.get_rank_name(total), _describe_next_rank(rules, total))
	_rank_panel.add_body(_make_rank_bar(rules, total))

	var levels_panel := _add_panel(RewardPanel.Look.PAPER, "Puntos por nivel", "")
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", 10)
	for level in expedition.levels:
		rows.add_child(_make_level_row(level, progress))
	levels_panel.add_body(rows)
	_set_actions("Mi cuaderno", "Volver al mapa")


func get_rank_panel() -> RewardPanel:
	return _rank_panel


## «12 de 15 estrellas · 980» de cada nivel, en orden.
func get_level_texts() -> Array[String]:
	return _level_texts


static func _describe_next_rank(rules: ScoringRules, total: int) -> String:
	if rules.is_top_rank(total):
		return "¡Alcanzaste el rango más alto!"
	var next := rules.get_rank_index(total) + 1
	return "Te faltan %d puntos para ser %s." % [rules.rank_scores[next] - total, rules.rank_names[next]]


## Avance entre el rango actual y el siguiente; llena en el más alto.
static func _make_rank_bar(rules: ScoringRules, total: int) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size.y = BAR_HEIGHT
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.step = 0.0
	bar.value = 1.0
	if not rules.is_top_rank(total):
		var rank := rules.get_rank_index(total)
		bar.value = inverse_lerp(rules.rank_scores[rank], rules.rank_scores[rank + 1], total)
	for part: Array in [[&"background", UiPalette.WHITE], [&"fill", UiPalette.BUTTONS.gold.bottom]]:
		var style := StyleBoxFlat.new()
		style.bg_color = part[1]
		style.border_color = UiPalette.CARDS.selected.edge
		style.set_border_width_all(2)
		style.set_corner_radius_all(int(BAR_HEIGHT / 2.0))
		bar.add_theme_stylebox_override(part[0], style)
	return bar


func _make_level_row(level: LevelData, progress: ExpeditionProgress) -> VBoxContainer:
	var row := VBoxContainer.new()
	row.add_theme_constant_override(&"separation", -6)
	var stars := "%d de %d estrellas" % [progress.get_level_stars(level), level.get_point_count() * StarRow.TOTAL]
	var score := progress.get_level_score(level)
	_level_texts.append("%s · %d" % [stars, score])
	var line := HBoxContainer.new()
	var title := _make_text("%d. %s" % [level.number, level.title], RewardPanel.TITLE_FONT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(title)
	line.add_child(_make_text(str(score), RewardPanel.TITLE_FONT))
	row.add_child(line)
	row.add_child(_make_text(stars, RewardPanel.TEXT_FONT))
	return row


static func _make_text(text: String, font: Font) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", TEXT_SIZE)
	label.add_theme_color_override(&"font_color", UiPalette.INK)
	return label
