class_name PointDialogs
extends RefCounted
## Los avisos de una zona desafío (auxiliares.html): pausa, tiempo agotado, salida, zona desafío bloqueada y repetición. Arma su
## contenido con el nivel y el reto reales; `GameFlow` da lo que hace cada botón.

const COMPASS_IMAGE: Texture2D = preload("res://assets/ui/rewards/compass.png")
const BOOK_IMAGE: Texture2D = preload("res://assets/ui/rewards/book.png")
const PADLOCK_IMAGE: Texture2D = preload("res://assets/ui/rewards/padlock.png")
const DONE_IMAGE: Texture2D = preload("res://assets/ui/markers/medal-done.svg")
const OPEN_IMAGE: Texture2D = preload("res://assets/ui/markers/medal-open-blank.svg")
const PANEL_WIDTH := 480.0
const EXIT_TEXT := "Volver al nivel"

const Look := FooterAction.Look


static func open_pause(dialog: InfoDialog, session: PointSession, on_resume: Callable, on_audio: Callable,
		on_exit: Callable, exit_text: String = EXIT_TEXT) -> void:
	var number := session.get_exercise_index() + 1
	var panel := _make_panel(RewardPanel.Look.PAPER, "Reto %d de %d" % [number, session.get_exercise_count()],
			"El reloj está detenido" if session.get_clock() != null else "Sin tiempo límite")
	panel.set_centered(true)
	var steps := StepProgress.new()
	steps.total = session.get_exercise_count()
	steps.filled = number
	steps.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.add_between(steps)
	dialog.open_choices("¿Necesitas una pausa?", "Tómate un momento. Tu aventura puede esperar.", [
		InfoDialog.Choice.new("Continuar reto", Look.GOLD, on_resume),
		InfoDialog.Choice.new("Ajustes de audio", Look.BLUE, on_audio),
		InfoDialog.Choice.new(exit_text, Look.NEUTRAL, on_exit),
	], COMPASS_IMAGE, panel)


static func open_time_up(dialog: InfoDialog, is_replay: bool, on_retry: Callable, on_leave: Callable,
		exit_text: String = EXIT_TEXT) -> void:
	dialog.open_choices("¡Se acabó la arena!",
			"Esta zona desafío empieza otra vez y ahora tendrás más tiempo."
			+ (" Tu mejor puntaje se conserva." if is_replay else " ¡Tú puedes!"), [
		InfoDialog.Choice.new("¡Intentar otra vez!", Look.GOLD, on_retry),
		InfoDialog.Choice.new(exit_text, Look.NEUTRAL, on_leave),
	], COMPASS_IMAGE)


static func open_exit(dialog: InfoDialog, is_replay: bool, on_resume: Callable, on_leave: Callable) -> void:
	dialog.open_choices("¿Volver al nivel?",
			"Esta zona desafío ya está completada y tu avance se conserva." if is_replay
			else "Los retos que ya completaste se conservan. Podrás continuar más tarde.", [
		InfoDialog.Choice.new("Seguir jugando", Look.GOLD, on_resume),
		InfoDialog.Choice.new("Volver al nivel", Look.NEUTRAL, on_leave),
	], BOOK_IMAGE)


## `next_point` es la zona desafío que sí se puede jugar.
static func open_locked(dialog: InfoDialog, point_index: int, next_point: int, is_in_progress: bool,
		on_go: Callable) -> void:
	var panel := _make_panel(RewardPanel.Look.PAPER, "Zona Desafío %d" % (next_point + 1),
			"En curso" if is_in_progress else "Disponible para explorar", OPEN_IMAGE)
	dialog.open_choices("¡Aún no está disponible!",
			"Primero completa la zona desafío %d." % point_index, [
		InfoDialog.Choice.new("Ir a la zona desafío disponible", Look.GOLD, on_go),
		InfoDialog.Choice.new("Entendido", Look.NEUTRAL),
	], PADLOCK_IMAGE, panel)


static func open_replay(dialog: InfoDialog, point_index: int, on_repeat: Callable) -> void:
	var panel := _make_panel(RewardPanel.Look.GREEN, "Zona Desafío %d completada" % (point_index + 1), "Tu avance se conserva.", DONE_IMAGE)
	dialog.open_choices("¿Explorar otra vez?", "Puedes mejorar tu puntaje sin perder tu progreso.", [
		InfoDialog.Choice.new("¡Repetir zona desafío!", Look.GOLD, on_repeat),
		InfoDialog.Choice.new("Volver al nivel", Look.NEUTRAL),
	], null, panel)


static func _make_panel(look: RewardPanel.Look, title: String, text: String, image: Texture2D = null) -> RewardPanel:
	var panel := RewardPanel.new(look)
	panel.custom_minimum_size.x = PANEL_WIDTH
	panel.set_texts(title, text)
	panel.set_image(image)
	return panel
