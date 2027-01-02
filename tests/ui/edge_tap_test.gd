extends FlowTestBase
## Un toque de duración normal cerca del borde de un botón cuenta, aunque el botón se encoja mientras
## está pulsado (`JuiceFx`). Un niño rara vez toca el centro.
## Ejecutar: godot --headless --path . res://tests/ui/edge_tap_test.tscn

const HOLD_SECONDS := 0.12
## Unidades hacia adentro desde el borde de la zona táctil.
const INSETS: Array[float] = [2.0, 6.0, 12.0]

var _presses: int = 0


func _run() -> void:
	JuiceFx.reduce_motion = false
	var small := IconTouchButton.new()
	var wide := Button.new()
	for button: Button in [small, wide]:
		button.position = Vector2(200.0, 300.0) if button == small else Vector2(120.0, 600.0)
		button.size = Vector2(84.0, 84.0) if button == small else Vector2(400.0, 96.0)
		add_child(button)
		JuiceFx.attach_button_feel(button)
		button.pressed.connect(func() -> void: _presses += 1)
	await _wait(0.2)
	for button: Button in [small, wide]:
		var label := "botón de ícono" if button == small else "botón ancho"
		var area := small.get_touch_rect() if button == small else Rect2(Vector2.ZERO, wide.size)
		area.position += button.position
		_check(await _tap(area.get_center()), "%s: cuenta un toque en el centro" % label)
		var lost := PackedStringArray()
		for inset in INSETS:
			if not await _tap(Vector2(area.position.x + inset, area.get_center().y)):
				lost.append("%d a un lado" % int(inset))
			if not await _tap(Vector2(area.get_center().x, area.position.y + inset)):
				lost.append("%d arriba" % int(inset))
		_check_known("BORDE", lost.is_empty(), "%s: se pierden los toques cerca del borde (unidades hacia adentro: %s)" % [label, ", ".join(lost)])
	_run_finished = true


func _tap(spot: Vector2) -> bool:
	var before := _presses
	_push_mouse_motion_at(spot)
	_push_mouse_button_at(spot, true)
	await _wait(HOLD_SECONDS)
	# Un dedo casi nunca queda del todo quieto: el teléfono avisa de un movimiento mínimo.
	_push_drag(spot)
	await get_tree().process_frame
	_push_mouse_button_at(spot, false)
	await _wait(0.4)
	return _presses == before + 1
