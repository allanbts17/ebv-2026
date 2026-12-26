class_name PointCompleteScreen
extends RewardScreen
## «¡Desafío completado!» (recompensas.html): el medallón verde, las estrellas y los puntos de cada
## reto. «¡Continuar!» vuelve al mapa de la zona, que muestra el siguiente desafío ya desbloqueado; si
## se completó la zona, «¡Ver sello!» lleva antes al sello recién ganado.

enum NextStep {
	## Este desafío completó la zona y su sello aún no se entregó.
	SEAL,
	## Queda por jugar en la zona, o su sello ya se entregó (repetición).
	LEVEL,
}

const MEDAL_IMAGE: Texture2D = preload("res://assets/ui/markers/medal-done.svg")

var _next_step: NextStep = NextStep.LEVEL
var _stars: StarRow
var _score_panel: RewardPanel
var _result: PointResult


func show_result(level: LevelData, point_index: int, progress: ExpeditionProgress, next_step: NextStep,
		result: PointResult = null) -> void:
	_next_step = next_step
	_result = result
	_set_heading("Zona %d · Desafío %d" % [level.number, point_index + 1], "¡Desafío completado!", "Volver a la zona")
	var art := CelebrationArt.new()
	art.texture = MEDAL_IMAGE
	art.image_scale = 0.8
	art.custom_minimum_size = Vector2(300, 250 if result == null else 170)
	if result != null:
		_content.add_theme_constant_override(&"separation", 14)
		_stars = StarRow.new(result.stars, 72.0)
		_stars.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_content.add_child(_stars)
	_add_hero(art, "¡Gran trabajo!", "Resolviste los retos del desafío %d." % (point_index + 1))

	var exercise_count := level.get_point_for(point_index, progress.difficulty).get_exercise_count()
	if result == null:
		_add_panel(RewardPanel.Look.GREEN, "Retos completados",
				"%d de %d · ¡Lo lograste!" % [exercise_count, exercise_count], null, true)
	else:
		_add_score(result)

	if next_step == NextStep.SEAL:
		_add_panel(RewardPanel.Look.BLUE, "¡Tu sello está listo!", "Descubre el Sello de Valor de esta zona.", level.seal_icon)
		_set_actions("Volver a la zona", "¡Ver sello!")
	else:
		_set_actions("", "¡Continuar!")
		_secondary_button.hide()


## Las estrellas salen una por una, el puntaje cuenta y cae confeti.
func play_celebration() -> void:
	AudioManager.play_sfx(&"point_complete")
	JuiceFx.confetti_rain(self)
	JuiceFx.add_sheen(_primary_button)
	if _result == null:
		return
	_stars.play_reveal()
	_score_panel.play_count(_result.score, "%d puntos", 0.3)
	if _result.is_record():
		var tween := _score_panel.create_tween()
		tween.tween_interval(1.1)
		tween.tween_callback(func() -> void:
			AudioManager.play_sfx(&"new_record")
			JuiceFx.bounce(_score_panel, 0.04)
			JuiceFx.burst_over(_score_panel, JuiceFx.GOLD, 20))


## Nulo sin puntaje.
func get_stars() -> StarRow:
	return _stars


func _add_score(result: PointResult) -> void:
	var text := "¡Lo lograste!"
	if result.is_record():
		text = "¡Nuevo récord! Antes tenías %d." % result.previous_best
	elif result.previous_best > 0:
		text = "Tu mejor puntaje: %d" % result.previous_best
	var panel := _add_panel(RewardPanel.Look.GREEN, "%d puntos" % result.score, text, null, true)
	var rows := VBoxContainer.new()
	rows.name = "ScoreRows"
	rows.add_theme_constant_override(&"separation", -4)
	for index in result.scores.size():
		var score := result.scores[index]
		var points := "+%d" % score.points
		if score.bonus > 0:
			points += "  y  +%d por rapidez" % score.bonus
		rows.add_child(_make_score_row("Reto %d · %s" % [index + 1, score.describe()], points))
	panel.add_body(rows)
	_score_panel = panel


static func _make_score_row(title: String, points: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	for text: String in [title, points]:
		var label := Label.new()
		label.text = text
		label.add_theme_font_override(&"font", RewardPanel.TEXT_FONT)
		label.add_theme_font_size_override(&"font_size", 23)
		label.add_theme_color_override(&"font_color", RewardPanel.LOOKS[RewardPanel.Look.GREEN].ink)
		row.add_child(label)
	(row.get_child(0) as Label).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return row


func get_next_step() -> NextStep:
	return _next_step
