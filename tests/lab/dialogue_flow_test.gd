extends DialogueTestBase
## La ventana de diálogo por sí sola, en su laboratorio, con toques: escritura del texto, avance,
## doble toque, saltar, voz, expresiones y las tres disposiciones. El guion completo está en
## `dialogue_script_test`.
## Ejecutar: godot --path . res://tests/lab/dialogue_flow_test.tscn

const Layout := DialogueStyle.PortraitLayout


func _run() -> void:
	await _walk_typing_and_advance()
	await _walk_double_tap()
	await _walk_skip()
	await _walk_keyboard()
	await _walk_voice()
	await _walk_expressions()
	await _walk_modular_face_and_lipsync()
	await _walk_layouts()
	_run_finished = true


func _walk_typing_and_advance() -> void:
	_lab.open_scene(_scene(&"intro_juego"))
	_check(_overlay.is_open() and _overlay.is_typing(), "el texto empieza a escribirse")
	await _wait(0.35)
	var partial := _overlay.get_text_label().visible_characters
	_check(partial > 0 and partial < _overlay.get_text_label().get_total_character_count(), "se escribe poco a poco")
	_check(_overlay.get_speaker_name() == "Sofía" and _overlay.get_speaker_portrait().is_active()
		and not _overlay.get_listener_portrait().is_active() and _overlay.get_listener_portrait().visible, "habla Sofía y Mateo escucha")
	await _check_line("mientras se escribe")
	var height := _overlay.get_box().size.y
	await _screenshot("dialogo_01_escribiendo")
	await _tap()
	_check(not _overlay.is_typing() and _overlay.get_line_index() == 0, "el primer toque completa el texto")
	_check(is_equal_approx(_overlay.get_box().size.y, height) and height < 480.0, "la ventana mide lo mismo mientras se escribe y al completarse (%d)" % height)
	await _tap()
	_check(_overlay.get_line_index() == 1 and _overlay.get_speaker_name() == "Mateo", "el siguiente pasa a Mateo")
	_check(_overlay.get_next_button().text == DialogueOverlay.NEXT_TEXT, "el botón dice «Siguiente»")
	await _tap()
	await _ready_for_tap()
	await _click(_overlay.get_next_button())
	_check(_overlay.get_line_index() == 2 and _overlay.get_next_button().text == "¡Vamos!", "el botón avanza y en la última línea cambia")
	await _ready_for_tap()
	await _click(_overlay.get_next_button())
	_check(not _overlay.is_typing() and _overlay.is_open(), "el botón también completa el texto")
	await _ready_for_tap()
	await _click(_overlay.get_next_button())
	_check(not _overlay.is_open() and _finished == [[&"intro_juego", false]] and _shown == [0, 1, 2], "termina y avisa una sola vez")


func _walk_double_tap() -> void:
	_lab.open_scene(_scene(&"n1_inicio"))
	await _tap()
	await _ready_for_tap()
	_double_click(_overlay.get_next_button())
	await _frames()
	_check(_overlay.get_line_index() == 1 and _overlay.is_typing(), "un doble toque pasa una sola línea")
	_overlay.stop()


func _walk_skip() -> void:
	_finished.clear()
	_lab.open_scene(_scene(&"n1_fin"))
	await _ready_for_tap()
	await _click(_overlay.get_skip_button())
	_check(not _overlay.is_open() and _finished == [[&"n1_fin", true]], "«Saltar» cierra y avisa que se saltó")
	var fixed := _scene(&"n1_fin").duplicate() as DialogueSequence
	fixed.skippable = false
	_lab.open_scene(fixed)
	_check(not _overlay.get_skip_button().visible, "una escena puede no ofrecer «Saltar»")
	_overlay.stop()
	_check(_finished.size() == 1, "cerrarla al cambiar de pantalla no avisa")


func _walk_keyboard() -> void:
	_lab.open_scene(_scene(&"n1_inicio"))
	await _ready_for_tap()
	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	key.physical_keycode = KEY_ENTER
	key.pressed = true
	get_viewport().push_input(key)
	await _frames()
	_check(not _overlay.is_typing() and _overlay.get_line_index() == 0, "la tecla Enter equivale a un toque")
	_overlay.stop()


func _walk_voice() -> void:
	var sequence := _scene(&"n1_inicio").duplicate(true) as DialogueSequence
	var silent := DialogueLine.new()
	silent.speaker = sequence.lines[0].speaker
	silent.text = "Sin voz."
	sequence.id = &"prueba_voz"
	sequence.lines = [_with_voice(sequence.lines[0], 3.0), silent]
	_lab.open_scene(sequence)
	_check(_overlay.is_speaking() and _overlay.get_listen_button().visible
		and _overlay.get_listen_button().text == DialogueOverlay.SPEAKING_TEXT, "la voz suena al aparecer la línea y se indica")
	await _tap()
	_check(_overlay.is_speaking() and _overlay.get_line_index() == 0, "completar el texto no corta la voz")
	await _click(_overlay.get_listen_button())
	_check(_overlay.is_speaking() and _overlay.get_line_index() == 0, "«Repetir» la reproduce sin avanzar")
	await _tap()
	_check(_overlay.get_line_index() == 1 and not _overlay.is_speaking() and not _overlay.get_listen_button().visible,
		"al avanzar se detiene; una línea sin voz no ofrece repetirla")
	_lab.open_scene(sequence)
	_overlay.stop()
	_check(not _overlay.is_speaking(), "al cerrar se detiene la voz")
	_overlay.voice_enabled = false
	_lab.open_scene(sequence)
	_check(_overlay.is_open() and not _overlay.is_speaking() and not _overlay.get_listen_button().visible,
		"con la lectura desactivada se ve el diálogo sin voz")
	_overlay.stop()
	_overlay.voice_enabled = true
	var style := DialogueLab.CATALOG.default_style.duplicate() as DialogueStyle
	style.auto_advance_after_voice = true
	sequence.style = style
	sequence.lines[0].voice_audio = _tone(0.3)
	_lab.open_scene(sequence)
	await _wait(1.0)
	_check(_overlay.get_line_index() == 1, "con avance automático pasa sola al terminar la voz")
	_overlay.stop()


func _walk_expressions() -> void:
	var sofia := _scene(&"intro_juego").lines[0].speaker
	_check(sofia.get_portrait(&"no_dibujada") == sofia.default_portrait, "sin dibujo de la expresión se usa la figura base")
	var actor := sofia.duplicate() as DialogueCharacter
	var drawing := GradientTexture2D.new()
	drawing.width = 200
	drawing.height = 200
	actor.portraits = { &"prueba": drawing }
	var sequence := DialogueSequence.new()
	sequence.id = &"prueba_expresion"
	for expression: StringName in [&"default", &"prueba", &"no_dibujada"]:
		var line := DialogueLine.new()
		line.speaker = actor
		line.expression = expression
		line.text = "Una frase larga para que dé tiempo a tocar mientras se escribe."
		sequence.lines.append(line)
	_lab.open_scene(sequence)
	_check(_overlay.get_speaker_portrait().is_animated(), "la figura base está animada")
	_check(not _overlay.get_listener_portrait().visible, "sin otro personaje no se muestra a nadie más")
	await _tap()
	await _tap()
	_check(_overlay.get_speaker_portrait().get_texture() == drawing, "cambia al dibujo de la expresión")
	await _tap()
	await _tap()
	_check(_overlay.get_speaker_portrait().is_animated(), "y vuelve a la figura base si falta otro")
	_overlay.stop()


func _walk_modular_face_and_lipsync() -> void:
	_lab.open_scene(_scene(&"n3_inicio"))
	var mateo_rig := _overlay.get_speaker_portrait().get_rig()
	_check(mateo_rig != null and mateo_rig.has_modular_face(), "Mateo tiene rostro modular en diálogo")
	_check(mateo_rig != null and mateo_rig.get_expression() == &"cansancio", "Mateo adopta la expresión cansancio del guion")
	await _tap()
	await _tap()
	var sofia_rig := _overlay.get_speaker_portrait().get_rig()
	_check(sofia_rig != null and sofia_rig.has_modular_face(), "Sofía tiene rostro modular en diálogo")
	_check(sofia_rig != null and sofia_rig.get_expression() == &"alegre", "Sofía adopta la expresión alegre del guion")
	var lipsync := VoiceLipSync.new()
	_check(lipsync.update_from_db(-60.0, 0.1) == 0, "lipsync mantiene boca cerrada en silencio")
	_check(lipsync.update_from_db(-8.0, 0.2) == 3, "lipsync abre la boca al máximo con voz fuerte")
	_check(lipsync.sample_from_bus(0.016, false) == -1, "lipsync vuelve a reposo cuando deja de hablar")
	lipsync.set_clip("intro_juego_01_sofia")
	_check(lipsync.has_viseme_cues(), "lipsync carga los visemas precalculados de Sofía")
	var seen_o := false
	for step in 80:
		if lipsync.sample(0.05, true, step * 0.05) == 4:
			seen_o = true
			break
	_check(seen_o, "el modo caricatura usa el visema O en el diálogo de Sofía")
	_overlay.stop()


func _walk_layouts() -> void:
	for layout: Layout in [Layout.ABOVE_BOX, Layout.FLOATING_SIDE, Layout.INSIDE_LEFT_RIGHT]:
		_lab.set_portrait_layout(layout)
		_lab.open_scene(_scene(&"n1_inicio"))
		await _tap()
		await _check_line("disposición %d, Mateo" % layout)
		await _screenshot("dialogo_02_disposicion_%d_a" % layout)
		await _tap()
		await _tap()
		await _check_line("disposición %d, Sofía" % layout)
		_check(_overlay.get_listener_portrait().visible == (layout == Layout.ABOVE_BOX) or layout == Layout.INSIDE_LEFT_RIGHT,
			"disposición %d: muestra a quien corresponde" % layout)
		await _screenshot("dialogo_02_disposicion_%d_b" % layout)
		_overlay.stop()
	_lab.set_portrait_layout(Layout.ABOVE_BOX)


func _with_voice(line: DialogueLine, seconds: float) -> DialogueLine:
	var copy := line.duplicate() as DialogueLine
	copy.voice_audio = _tone(seconds)
	return copy


## Silencio con duración, en lugar de una voz grabada.
func _tone(seconds: float) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var data := PackedByteArray()
	data.resize(int(seconds * 22050.0) * 2)
	stream.data = data
	return stream
