class_name LevelCompleteScreen
extends RewardScreen
## «¡Nivel completado!» (recompensas.html, pista guardada): entrega la pista del nivel, su
## fragmento del mapa con el símbolo, ya guardado en el cuaderno. Pie: «Mi cuaderno» y
## «¡Continuar!», o «¡Buscar tesoro!» con las cinco pistas.

const SCROLL_IMAGE: Texture2D = preload("res://assets/ui/rewards/scroll.png")
const FRAGMENT_SIZE := Vector2(470, 150)
const FRAGMENT_TILT_DEGREES := -3.0

var _fragment: ClueFragment


func show_level(expedition: ExpeditionData, level_index: int, progress: ExpeditionProgress) -> void:
	var level := expedition.get_level(level_index)
	_set_heading(level.get_caption(), "¡Nivel completado!", "Volver al nivel")
	var art := CelebrationArt.new()
	art.texture = SCROLL_IMAGE
	art.image_scale = 0.78
	art.sparkles = false
	art.custom_minimum_size = Vector2(240, 190)
	_add_hero(art, "¡Encontraste una pista!", "Completaste %s." % level.title)

	var clue_panel := _add_panel(RewardPanel.Look.PAPER, "Fragmento de %s" % level.clue_name,
			"¡Ya está guardado en tu cuaderno!")
	clue_panel.set_centered(true)
	_fragment = ClueFragment.new()
	_fragment.show_clue(expedition, level_index)
	_fragment.symbol_size = 66.0
	# Un Container pone en cero la rotación de sus hijos: el fragmento inclinado va dentro de un
	# Control simple, centrado por un CenterContainer.
	_fragment.size = FRAGMENT_SIZE
	_fragment.pivot_offset = FRAGMENT_SIZE / 2.0
	_fragment.rotation_degrees = FRAGMENT_TILT_DEGREES
	var tilt_holder := Control.new()
	tilt_holder.custom_minimum_size = FRAGMENT_SIZE
	tilt_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tilt_holder.add_child(_fragment)
	var holder := CenterContainer.new()
	holder.custom_minimum_size.y = FRAGMENT_SIZE.y + 30.0
	holder.add_child(tilt_holder)
	clue_panel.add_between(holder)

	var is_last := progress.has_all_clues(expedition)
	var detail := "Las cinco pistas abren la búsqueda final."
	if not is_last and level_index + 1 < expedition.get_level_count():
		detail = "Se desbloqueó %s." % expedition.get_level(level_index + 1).title
	_add_panel(RewardPanel.Look.GREEN, "%d de %d puntos" % [level.get_point_count(), level.get_point_count()],
			detail, null, true)
	_set_actions("Mi cuaderno", "¡Buscar tesoro!" if is_last else "¡Continuar!")


func get_fragment() -> ClueFragment:
	return _fragment
