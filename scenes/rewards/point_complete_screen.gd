class_name PointCompleteScreen
extends RewardScreen
## «¡Zona desafío completada!» (recompensas.html, zona desafío normal y última zona desafío): el medallón verde, las
## estrellas y los puntos de cada reto, el avance del nivel y qué sigue. Pie: «Volver al nivel» y la acción
## dorada, que según `NextStep` lleva al sello recién ganado, a la siguiente zona desafío o al nivel.

enum NextStep {
	## Esta zona desafío completó el nivel y su sello aún no se entregó.
	SEAL,
	## Queda una zona desafío por completar en el nivel.
	NEXT_POINT,
	## El nivel ya estaba completo y su sello entregado (repetición).
	LEVEL,
}

const MEDAL_IMAGE: Texture2D = preload("res://assets/ui/markers/medal-done.svg")
const COMPASS_IMAGE: Texture2D = preload("res://assets/ui/rewards/compass.png")
const BOOK_IMAGE: Texture2D = preload("res://assets/ui/rewards/book.png")

var _next_step: NextStep = NextStep.LEVEL
var _point_track: PointTrack
var _stars: StarRow


func show_result(level: LevelData, point_index: int, progress: ExpeditionProgress, next_step: NextStep,
		result: PointResult = null) -> void:
	_next_step = next_step
	_set_heading("Nivel %d · Zona Desafío %d" % [level.number, point_index + 1], "¡Zona desafío completada!", "Volver al nivel")
	var art := CelebrationArt.new()
	art.texture = MEDAL_IMAGE
	art.image_scale = 0.8
	art.custom_minimum_size = Vector2(300, 250 if result == null else 170)
	if result != null:
		_content.add_theme_constant_override(&"separation", 14)
		_stars = StarRow.new(result.stars, 72.0)
		_stars.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_content.add_child(_stars)
	_add_hero(art, "¡Gran trabajo!", "Resolviste los retos de la zona desafío %d." % (point_index + 1))

	var exercise_count := level.get_point_for(point_index, progress.difficulty).get_exercise_count()
	if result == null:
		_add_panel(RewardPanel.Look.GREEN, "Retos completados",
				"%d de %d · ¡Lo lograste!" % [exercise_count, exercise_count], null, true)
	else:
		_add_score(result)

	var completed := progress.count_completed_points(level)
	var level_panel := _add_panel(RewardPanel.Look.PAPER, level.title,
			"%d de %d zonas desafío completadas" % [completed, level.get_point_count()])
	_point_track = PointTrack.new()
	_point_track.show_points(level, progress)
	level_panel.add_body(_point_track)

	match next_step:
		NextStep.SEAL:
			_add_panel(RewardPanel.Look.BLUE, "¡Tu sello está listo!", "Descubre el Sello de Valor de este nivel.", level.seal_icon)
			_set_actions("Volver al nivel", "¡Ver sello!")
		NextStep.NEXT_POINT:
			var next_point := progress.get_next_point(level) + 1
			_add_panel(RewardPanel.Look.BLUE, "Siguiente zona desafío disponible",
					"Zona Desafío %d · Continúa la expedición." % next_point, COMPASS_IMAGE)
			_set_actions("Volver al nivel", "¡Continuar!")
		NextStep.LEVEL:
			_add_panel(RewardPanel.Look.BLUE, "Nivel completado",
					"Tu sello ya está guardado en el cuaderno.", BOOK_IMAGE)
			_set_actions("Volver al nivel", "¡Continuar!")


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


func get_point_track() -> PointTrack:
	return _point_track
