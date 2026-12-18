class_name PointCompleteScreen
extends RewardScreen
## «¡Punto completado!» (recompensas.html, punto normal y último punto): el medallón verde, los
## ejercicios resueltos, el avance del nivel y qué sigue. Pie: «Volver al nivel» y la acción
## dorada, que según `NextStep` lleva a la pista recién ganada, al siguiente punto o al nivel.

enum NextStep {
	## Este punto completó el nivel y su pista aún no se entregó.
	CLUE,
	## Queda un punto por completar en el nivel.
	NEXT_POINT,
	## El nivel ya estaba completo y su pista entregada (repetición).
	LEVEL,
}

const MEDAL_IMAGE: Texture2D = preload("res://assets/ui/markers/medal-done.svg")
const SCROLL_IMAGE: Texture2D = preload("res://assets/ui/rewards/scroll.png")
const COMPASS_IMAGE: Texture2D = preload("res://assets/ui/rewards/compass.png")
const BOOK_IMAGE: Texture2D = preload("res://assets/ui/rewards/book.png")

var _next_step: NextStep = NextStep.LEVEL
var _point_track: PointTrack


func show_result(level: LevelData, point_index: int, progress: ExpeditionProgress, next_step: NextStep) -> void:
	_next_step = next_step
	_set_heading("Nivel %d · Punto %d" % [level.number, point_index + 1], "¡Punto completado!", "Volver al nivel")
	var art := CelebrationArt.new()
	art.texture = MEDAL_IMAGE
	art.image_scale = 0.8
	art.custom_minimum_size = Vector2(300, 250)
	_add_hero(art, "¡Gran trabajo!", "Resolviste los ejercicios del punto %d." % (point_index + 1))

	var exercise_count := level.get_point(point_index).get_exercise_count()
	_add_panel(RewardPanel.Look.GREEN, "Ejercicios completados",
			"%d de %d · ¡Lo lograste!" % [exercise_count, exercise_count], null, true)

	var completed := progress.count_completed_points(level)
	var level_panel := _add_panel(RewardPanel.Look.PAPER, level.title,
			"%d de %d puntos completados" % [completed, level.get_point_count()])
	_point_track = PointTrack.new()
	_point_track.show_points(level, progress)
	level_panel.add_body(_point_track)

	match next_step:
		NextStep.CLUE:
			_add_panel(RewardPanel.Look.BLUE, "¡Tu pista está lista!", "Descubre el fragmento de este nivel.", SCROLL_IMAGE)
			_set_actions("Volver al nivel", "¡Ver pista!")
		NextStep.NEXT_POINT:
			var next_point := progress.get_next_point(level) + 1
			_add_panel(RewardPanel.Look.BLUE, "Siguiente punto disponible",
					"Punto %d · Continúa la expedición." % next_point, COMPASS_IMAGE)
			_set_actions("Volver al nivel", "¡Continuar!")
		NextStep.LEVEL:
			_add_panel(RewardPanel.Look.BLUE, "Nivel completado",
					"Tu pista ya está guardada en el cuaderno.", BOOK_IMAGE)
			_set_actions("Volver al nivel", "¡Continuar!")


func get_next_step() -> NextStep:
	return _next_step


func get_point_track() -> PointTrack:
	return _point_track
