class_name LevelCompleteScreen
extends RewardScreen
## «¡Nivel completado!» (composición de recompensas.html, pista guardada): entrega el Sello de
## Valor del nivel, ya guardado en el cuaderno. Pie: «Mi cuaderno» y «¡Continuar!», o «¡Abrir la
## carta!» con los cinco sellos.

const SEAL_SIZE := 230.0

var _seal: SealBadge


func show_level(expedition: ExpeditionData, level_index: int, progress: ExpeditionProgress) -> void:
	var level := expedition.get_level(level_index)
	_set_heading(level.get_caption(), "¡Nivel completado!", "Volver al nivel")
	var art := CelebrationArt.new()
	art.custom_minimum_size = Vector2(380, 310)
	_seal = SealBadge.new()
	_seal.show_seal(level)
	_seal.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_seal.offset_left = -SEAL_SIZE / 2.0
	_seal.offset_top = -SEAL_SIZE / 2.0
	_seal.offset_right = SEAL_SIZE / 2.0
	_seal.offset_bottom = SEAL_SIZE / 2.0
	art.add_child(_seal)
	_add_hero(art, "¡Ganaste un sello!", "Completaste %s." % level.title)

	var seal_panel := _add_panel(RewardPanel.Look.PAPER, "Sello de %s" % level.seal_name,
			"¡Ya está guardado en tu cuaderno!")
	seal_panel.set_centered(true)

	var is_last := progress.has_all_seals(expedition)
	var detail := "Los cinco sellos abren la Carta Sellada."
	if not is_last and level_index + 1 < expedition.get_level_count():
		detail = "Se desbloqueó %s." % expedition.get_level(level_index + 1).title
	_add_panel(RewardPanel.Look.GREEN, "%d de %d zonas desafío" % [level.get_point_count(), level.get_point_count()],
			detail, null, true)
	_set_actions("Mi cuaderno", "¡Abrir la carta!" if is_last else "¡Continuar!")


func get_seal() -> SealBadge:
	return _seal
