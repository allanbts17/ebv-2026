class_name LevelCompleteScreen
extends RewardScreen
## «¡Zona completada!» (composición de recompensas.html, pista guardada): entrega el Sello de
## Valor de la zona, ya guardado en el cuaderno. Pie: «Mi cuaderno» y «¡Continuar!», o «¡Abrir la
## carta!» con los cinco sellos.

const SEAL_SIZE := 230.0

var _seal: SealBadge


func show_level(expedition: ExpeditionData, level_index: int, progress: ExpeditionProgress) -> void:
	var level := expedition.get_level(level_index)
	_set_heading(level.get_caption(), "¡Zona completada!", "Volver a la zona")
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
	_add_panel(RewardPanel.Look.GREEN, "%d de %d desafíos" % [level.get_point_count(), level.get_point_count()],
			detail, null, true)
	_set_actions("Mi cuaderno", "¡Abrir la carta!" if is_last else "¡Continuar!")


## Esconde el sello mientras hablan Sofía y Mateo; `play_celebration()` lo muestra.
func hold_stamp() -> void:
	if not JuiceFx.reduce_motion:
		_seal.modulate.a = 0.0


## El sello cae y queda estampado.
func play_celebration() -> void:
	_seal.modulate.a = 1.0
	if JuiceFx.reduce_motion:
		AudioManager.play_sfx(&"seal_stamp")
		return
	# Solo cambia el dibujo: el sello conserva su sitio y su medida.
	_seal.offset_transform_visual_only = true
	_seal.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	_seal.offset_transform_scale = Vector2.ONE * 2.2
	_seal.offset_transform_enabled = true
	_seal.modulate.a = 0.0
	var tween := _seal.create_tween()
	tween.tween_property(_seal, ^"offset_transform_scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(_seal, ^"modulate:a", 1.0, 0.16)
	tween.tween_callback(_on_stamped)


func _on_stamped() -> void:
	_seal.offset_transform_enabled = false
	AudioManager.play_sfx(&"seal_stamp")
	JuiceFx.shake(_content, 0.008)
	JuiceFx.bounce(_seal, 0.08)
	JuiceFx.ripple(_seal, _seal.size / 2.0, JuiceFx.GOLD, 190.0, 0.5)
	JuiceFx.burst_over(_seal, JuiceFx.GOLD, 24)
	JuiceFx.confetti_rain(self)
	JuiceFx.add_sheen(_primary_button)


func get_seal() -> SealBadge:
	return _seal
