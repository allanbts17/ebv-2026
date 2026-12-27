class_name ScoreScreen
extends RewardScreen
## «Mis puntos»: el puntaje total del modo, el rango y cuánto falta para el siguiente, y los puntos y
## estrellas de cada zona. Pie: «Mi cuaderno» y «Volver al mapa».

const STAR_IMAGE: Texture2D = preload("res://assets/ui/rewards/star-pickup.png")
const TEXT_SIZE := 28

var _rank_panel: RewardPanel
var _level_texts: Array[String] = []


func show_score(expedition: ExpeditionData, progress: ExpeditionProgress) -> void:
	var rules := ScoringRules.load_default()
	var total := progress.get_total_score(expedition)
	var max_stars := progress.get_max_stars(expedition)
	var missing_stars := progress.count_missing_stars(expedition)
	_set_heading(Difficulty.get_caption(progress.difficulty), "Mis puntos", "Volver al mapa")
	var star := TextureRect.new()
	star.texture = STAR_IMAGE
	star.custom_minimum_size = Vector2(130, 130)
	star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_add_hero(star, "%d puntos" % total, "Repite un desafío para mejorar tu puntaje.")

	_rank_panel = _add_panel(RewardPanel.Look.BLUE, rules.get_rank_name(total, missing_stars),
			_describe_next_rank(rules, total, missing_stars))
	_rank_panel.add_body(_make_rank_bar(rules, total, missing_stars, max_stars))

	var levels_panel := _add_panel(RewardPanel.Look.PAPER, "Puntos por zona", "")
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", 10)
	for level in expedition.levels:
		rows.add_child(_make_level_row(level, progress))
	levels_panel.add_body(rows)
	_set_actions("Mi cuaderno", "Volver al mapa")


func get_rank_panel() -> RewardPanel:
	return _rank_panel


## «12 de 15 estrellas · 980» de cada zona, en orden.
func get_level_texts() -> Array[String]:
	return _level_texts


static func _describe_next_rank(rules: ScoringRules, total: int, missing_stars: int) -> String:
	if rules.is_top_rank(total, missing_stars):
		return "¡Alcanzaste el rango más alto!"
	var next := rules.get_rank_index(total, missing_stars) + 1
	if _is_star_goal(rules, next, missing_stars):
		var amount := "Te falta 1 estrella" if missing_stars == 1 else "Te faltan %d estrellas" % missing_stars
		return "%s para ser %s." % [amount, rules.rank_names[next]]
	return "Te faltan %d puntos para ser %s." % [rules.rank_scores[next] - total, rules.rank_names[next]]


## Al rango más alto se llega reuniendo todas las estrellas; a los demás, con puntos.
static func _is_star_goal(rules: ScoringRules, next_rank: int, missing_stars: int) -> bool:
	return missing_stars > 0 and next_rank == rules.rank_names.size() - 1


## Avance hacia el siguiente rango, en puntos o, para el más alto, en estrellas; llena al alcanzarlo.
static func _make_rank_bar(rules: ScoringRules, total: int, missing_stars: int, max_stars: int) -> RankProgressBar:
	var ratio := 1.0
	if not rules.is_top_rank(total, missing_stars):
		var rank := rules.get_rank_index(total, missing_stars)
		if _is_star_goal(rules, rank + 1, missing_stars):
			ratio = 1.0 - float(missing_stars) / max_stars
		else:
			ratio = inverse_lerp(rules.rank_scores[rank], rules.rank_scores[rank + 1], total)
	return RankProgressBar.new(ratio)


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
