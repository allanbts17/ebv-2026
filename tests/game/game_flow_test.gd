extends GameFlowTestBase
## Recorre el juego con clics de ratón: portada, mapa general, las cinco vistas de nivel y las
## recompensas con la expedición de prueba. Comprueba los estados de niveles y zonas desafío, los
## bloqueos, que los medallones queden sobre la ilustración visible en vertical y en ancho, la
## reanudación de una zona desafío, «¡Zona desafío completada!», la entrega única de cada Sello de Valor, «¡Nuevo
## nivel!», el cuaderno, el avance tras cerrar el juego, los dobles toques y el botón de sonido.
## La Carta Sellada está en `sealed_letter_test` y las dificultades en `difficulty_test`.
## Ejecutar: godot --path . res://tests/game/game_flow_test.tscn

const TitleLogoScript = preload("res://scenes/title/title_logo.gd")
const State := ExpeditionProgress.PointState
const LevelState := ExpeditionProgress.LevelState
const NextStep := PointCompleteScreen.NextStep
const Mark := PointTrack.Mark


func _run() -> void:
	_check_data()
	_check_level_rules()
	_check_seal_rules()
	await _walk_title()
	await _walk_map_locked()
	await _walk_level_locked()
	await _walk_point_resume_and_finish()
	await _walk_reload()
	await _walk_next_point_from_reward()
	await _walk_level_completed()
	await _walk_seal_delivered_once()
	await _walk_notebook()
	await _walk_all_levels_layout()
	await _walk_wide()
	await _walk_sound()
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), false)
	_clear_files()
	_run_finished = true


# --- Datos y reglas --------------------------------------------------------------

func _check_data() -> void:
	var expedition := _expedition()
	_check(expedition.is_valid(), "la expedición de prueba es válida")
	_check(expedition.get_level_count() == 5, "la expedición tiene cinco niveles")
	var titles: Array[String] = []
	for level in expedition.levels:
		titles.append(level.title)
		_check(String(level.id).begins_with("prueba_"), "el nivel %d se identifica como prueba" % level.number)
	_check(titles == ["El Campamento Base", "El Valle de las Aguas", "La Cumbre de Piedra", "El Oasis Escondido", "El Santuario"],
		"los niveles siguen el orden aprobado")
	_check(expedition.get_level(0).point_positions[0] == Vector2(0.54, 0.89), "El Campamento Base usa los centros de DESIGN.md")
	var level := LevelData.new()
	level.id = &"x"
	level.points = expedition.get_level(0).points.duplicate()
	level.background = expedition.get_level(0).background
	_check(not level.is_valid(), "un nivel con escenario necesita una posición por zona desafío")
	level.point_positions = expedition.get_level(0).point_positions.duplicate()
	_check(level.is_valid(), "con las posiciones el nivel es válido")
	level.point_positions[0] = Vector2(1.2, 0.5)
	_check(not level.is_valid(), "una posición fuera de la ilustración no es válida")
	_check(expedition.get_level(0).get_caption() == "NIVEL 1 · REVERENCIA", "el subtítulo une número y tema")


func _check_level_rules() -> void:
	var expedition := _expedition()
	var progress := ExpeditionProgress.new()
	_check(progress.get_level_state(expedition, 0) == LevelState.AVAILABLE, "el primer nivel empieza disponible")
	_check(progress.get_level_state(expedition, 1) == LevelState.LOCKED, "el segundo nivel empieza bloqueado")
	_check(progress.get_next_point(expedition.get_level(0)) == 0, "la siguiente zona desafío es la primera")
	_complete_points(progress, expedition.get_level(0), 4)
	_check(progress.get_next_point(expedition.get_level(0)) == 4, "la siguiente zona desafío es la primera sin completar")
	_check(progress.get_level_state(expedition, 1) == LevelState.LOCKED, "con una zona desafío pendiente el nivel sigue abierto")
	_complete_points(progress, expedition.get_level(0), 5)
	_check(progress.get_level_state(expedition, 0) == LevelState.COMPLETED, "con todas sus zonas desafío el nivel se completa")
	_check(progress.get_next_point(expedition.get_level(0)) == -1, "un nivel completo no tiene siguiente zona desafío")
	_check(progress.get_level_state(expedition, 1) == LevelState.AVAILABLE, "completar un nivel desbloquea el siguiente")
	_check(progress.get_level_state(expedition, 2) == LevelState.LOCKED, "solo se desbloquea el nivel siguiente")
	_check(progress.count_completed_levels(expedition) == 1, "cuenta los niveles completados")


func _check_seal_rules() -> void:
	var expedition := _expedition()
	var names: Array[String] = []
	for level in expedition.levels:
		names.append(level.seal_name)
	_check(names == ["Reverencia", "Perdón", "Amor y Respeto", "Servicio", "Confianza"],
		"los niveles entregan los cinco Sellos de Valor en orden")
	var level := expedition.get_level(0)
	var saved_icon := level.seal_icon
	level.seal_icon = null
	_check(not expedition.is_valid(), "un nivel de la expedición necesita el símbolo de su sello")
	level.seal_icon = saved_icon

	var progress := ExpeditionProgress.new()
	_check(not progress.has_seal(level) and not progress.is_seal_pending(level), "sin completar el nivel no hay sello")
	_check(not progress.deliver_seal(level), "no se entrega un sello que no se ganó")
	_complete_points(progress, level, 5)
	_check(progress.has_seal(level) and progress.is_seal_pending(level), "al completar el nivel el sello espera su entrega")
	_check(progress.count_seals(expedition) == 1 and not progress.has_all_seals(expedition), "cuenta el sello ganado")
	_check(progress.deliver_seal(level) and not progress.is_seal_pending(level), "el sello se entrega")
	_check(not progress.deliver_seal(level), "el sello se entrega una sola vez")
	_check(progress.has_seal(level), "el sello entregado sigue en el cuaderno")

	var store := _store()
	store.save(progress)
	var loaded := store.load_progress()
	_check(loaded.has_seal(level) and not loaded.is_seal_pending(level), "la entrega del sello se guarda")
	var old_format := FileAccess.open(store.path, FileAccess.WRITE)
	old_format.store_string(JSON.stringify({ "version": 1, "points": progress.to_dict() }))
	old_format.close()
	_check(store.load_progress().is_seal_pending(level), "un archivo sin sellos entregados se lee y el sello queda por entregar")
	store.clear()


# --- Recorrido -------------------------------------------------------------------

func _walk_title() -> void:
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE, "el juego empieza en la portada")
	var logo := _find(&"Logo") as TitleLogoScript
	_check(logo != null, "la portada usa la composición animada del logo")
	_check(logo.get_title_art().texture.resource_path.ends_with("logo-titulo.webp"), "la portada muestra el título original")
	_check(logo.get_ribbon_art().texture.resource_path.ends_with("logo-cinta.webp"), "la portada muestra la cinta del lema")
	var boy := logo.get_boy()
	var girl := logo.get_girl()
	_check(boy.base_texture.resource_path.ends_with("explorador-nino-base.webp") and boy.get_bone_count() >= 6 and boy.is_animating(),
		"el niño explorador se anima con Skeleton2D de 6+ huesos y AnimationPlayer")
	_check(girl.base_texture.resource_path.ends_with("exploradora-nina-base.webp") and girl.get_bone_count() >= 6 and girl.is_animating(),
		"la niña exploradora se anima con Skeleton2D de 6+ huesos y AnimationPlayer")
	_check(not is_equal_approx(boy.get_animation_player().current_animation_position, girl.get_animation_player().current_animation_position),
		"los dos exploradores están desfasados")
	_check_title_logo_layout(logo, "portada vertical")
	_check_inside_screen(_find(&"PlayButton") as Control, "portada: «¡A explorar!»")
	await _screenshot("juego_00_portada")

	# Comprueba que los huesos se mueven realmente y que ambos recorren todos los estados de parpadeo (0..3).
	var boy_head_start := boy.get_bone("Head").rotation
	var girl_mag_start := girl.get_bone("Magnifier").rotation
	var boy_seen := {}
	var girl_seen := {}
	var boy_moved := false
	var girl_moved := false
	for _tick in 150:
		boy_seen[boy.get_current_blink_frame()] = true
		girl_seen[girl.get_current_blink_frame()] = true
		if absf(boy.get_bone("Head").rotation - boy_head_start) > 0.005:
			boy_moved = true
		if absf(girl.get_bone("Magnifier").rotation - girl_mag_start) > 0.01:
			girl_moved = true
		boy.advance(0.035)
		girl.advance(0.035)
	_check(boy_moved and girl_moved, "los huesos Head (niño) y Magnifier (niña) se animan en tiempo real")
	_check(boy_seen.size() == 4 and girl_seen.size() == 4, "ambos exploradores recorren los 4 estados de parpadeo (0..3)")

	# Captura un instante real del AnimationPlayer con gesto intermedio + niño cerrado (2) y niña semicerrada (1).
	boy.get_animation_player().seek(1.1, true)
	girl.get_animation_player().seek(1.2, true)
	boy.set_blink_for_preview(2)
	girl.set_blink_for_preview(1)
	await _frames(2)
	await _screenshot("juego_00b_portada_parpadeo")
	boy.clear_blink_preview()
	girl.clear_blink_preview()

	await _click(_find(&"HelpButton") as Control)
	_check(_game.get_screen_kind() == GameFlow.Screen.HELP, "«Cómo jugar» abre las instrucciones")
	await _click(_header_back())

	await _wait_shield()
	_double_click(_find(&"PlayButton") as Control)
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "«¡A explorar!» abre el mapa")
	_check(not _dialog().is_open(), "el segundo toque no toca nada en el mapa")


func _check_title_logo_layout(logo: TitleLogoScript, context: String) -> void:
	var shown := logo.get_shown_rect()
	var expected_ratio := TitleLogoScript.REFERENCE_SIZE.x / TitleLogoScript.REFERENCE_SIZE.y
	var actual_ratio := shown.size.x / maxf(shown.size.y, 1.0)
	_check(absf(actual_ratio - expected_ratio) < 0.01, "%s: el logo conserva su proporción" % context)
	_check_inside_screen(logo.get_title_art(), "%s: título" % context)
	_check_inside_screen(logo.get_boy(), "%s: explorador" % context)
	_check_inside_screen(logo.get_girl(), "%s: exploradora" % context)
	_check_inside_screen(logo.get_ribbon_art(), "%s: cinta" % context)
	var play_button := _find(&"PlayButton") as Control
	_check(logo.get_boy().get_global_rect().end.y <= play_button.get_global_rect().position.y + 1.0
		and logo.get_girl().get_global_rect().end.y <= play_button.get_global_rect().position.y + 1.0,
		"%s: los exploradores no tapan el botón principal" % context)


func _walk_map_locked() -> void:
	var map := _map()
	_check(map.get_header().get_title() == "Mapa de la aventura", "el mapa tiene su título")
	_check(map.get_header().get_progress_text() == "0 de 5 niveles", "el mapa empieza con 0 de 5 niveles")
	_check(map.get_marker(0).get_look() == Look.AVAILABLE and map.get_marker(0).get_status_text() == "Nivel 1 · Disponible",
		"el nivel 1 está disponible")
	_check(map.get_marker(0).get_medal().is_number_visible(), "el medallón disponible muestra su número")
	var all_locked := true
	for level_index in range(1, 5):
		all_locked = all_locked and map.get_marker(level_index).get_look() == Look.LOCKED
	_check(all_locked and map.get_marker(1).get_status_text() == "Nivel 2 · Bloqueado", "los demás niveles están bloqueados")
	_check(not map.get_marker(1).get_medal().is_number_visible(), "el medallón bloqueado muestra el candado sin número")
	_check(map.get_notebook_button().get_detail() == "0 de 5 sellos", "el cuaderno muestra 0 de 5 sellos")
	_check(map.get_letter_button().look == FooterAction.Look.NEUTRAL and map.get_letter_button().get_detail() == "Bloqueada",
		"la Carta Sellada empieza bloqueada")
	_check_map_layout("mapa vertical")
	await _screenshot("juego_02_mapa")

	await _click(map.get_marker(1))
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "un nivel bloqueado no se abre")
	_check(_dialog().is_open() and _dialog().get_title() == "El Valle de las Aguas"
		and _dialog().get_text().contains("nivel 1"), "explica qué nivel hay que completar")
	await _screenshot("juego_03_nivel_bloqueado")
	await _close_dialog()
	await _click(map.get_notebook_button())
	var notebook := _notebook()
	_check(notebook != null and notebook.get_count_text() == "0 de 5 sellos", "«Mi cuaderno» abre el cuaderno con 0 de 5 sellos")
	_check(_row_seals(notebook) == [false, false, false, false, false], "los cinco sellos están por ganar")
	_check(notebook.get_rows()[0].get_badge().look == SealBadge.Look.LOCKED and notebook.get_rows()[0].get_seal_name() == "Reverencia",
		"un sello que falta se ve tenue y dice su valor")
	_check(notebook.get_primary_button().disabled and notebook.get_letter_panel().get_title() == "Carta Sellada"
		and notebook.get_letter_panel().get_text() == "Faltan 5 sellos para abrirla.", "la carta está bloqueada y dice cuántos sellos faltan")
	_check_reward_layout(notebook, "cuaderno vacío")
	await _screenshot("juego_02b_cuaderno_vacio")
	await _click(notebook.get_rows()[0])
	_check(_dialog().get_title() == "Sello bloqueado" and _dialog().get_text() == "Completa El Campamento Base para ganarlo.",
		"un sello que falta explica dónde ganarlo")
	await _close_dialog()
	await _click(notebook.get_secondary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "«Mapa» vuelve al mapa")
	map = _map()
	await _click(map.get_letter_button())
	_check(_dialog().get_title() == "Carta Sellada" and _dialog().get_text().begins_with("Reúne"), "la carta pide los cinco sellos")
	_check(_dialog().get_text().ends_with("Te faltan 5."), "la carta dice cuántos sellos faltan")
	await _close_dialog()

	await _click(map.get_header().find_child("LeftButton", true, false) as Control)
	_check(_game.get_screen_kind() == GameFlow.Screen.TITLE, "«Volver» del mapa lleva a la portada")
	await _click(_find(&"PlayButton") as Control)
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "se vuelve a entrar al mapa")


func _walk_level_locked() -> void:
	await _wait_shield()
	_double_click(_map().get_marker(0))
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "el nivel 1 se abre desde el mapa")
	var view := _level_view()
	_check(view.get_level() == _expedition().get_level(0), "abre El Campamento Base")
	_check(view.get_board().texture.resource_path.ends_with("mapa-campamento-base.webp"), "usa el fondo aprobado de El Campamento Base")
	_check(view.get_header().get_caption() == "NIVEL 1 · REVERENCIA" and view.get_header().get_title() == "El Campamento Base",
		"la cabecera dice nivel, tema y nombre")
	_check(view.get_header().get_progress_text() == "0 de 5 zonas desafío", "el nivel empieza con 0 de 5 zonas desafío")
	_check(_point_looks(view) == [Look.AVAILABLE, Look.LOCKED, Look.LOCKED, Look.LOCKED, Look.LOCKED],
		"la zona desafío 1 está disponible y las demás bloqueadas")
	_check(view.get_seal_button().look == FooterAction.Look.NEUTRAL and view.get_seal_button().has_badge()
		and view.get_seal_button().get_detail() == "Bloqueado", "el sello del nivel empieza bloqueado con candado")
	_check(view.get_play_button().get_title() == "¡A explorar!" and view.get_play_button().get_detail() == "Zona Desafío 1",
		"la acción principal invita a explorar la zona desafío 1")
	_check(_game.get_dialog().is_open() == false, "el segundo toque no abre una zona desafío")
	_check_level_layout(view, "nivel 1 vertical")
	await _screenshot("juego_04_nivel_1")

	await _click(view.get_marker(2))
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and _dialog().get_text() == "Primero completa la zona desafío 2.",
		"una zona desafío bloqueada explica qué completar")
	await _choose(1)
	await _click(view.get_seal_button())
	_check(_dialog().get_text().begins_with("Completa las 5 zonas desafío"), "el sello bloqueado pide las cinco zonas desafío")
	await _close_dialog()


func _walk_point_resume_and_finish() -> void:
	await _wait_shield()
	_double_click(_level_view().get_marker(0))
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT, "el medallón disponible abre la zona desafío")
	_check(_session().get_point_index() == 0 and _session().get_exercise_index() == 0, "empieza en el primer reto")
	_check(_round().find_child("Header", true, false).get_caption() == "Nivel 1 · Zona Desafío 1", "la ronda se ubica en el nivel")
	await _solve_and_continue()
	_check(_session().get_exercise_index() == 1, "avanza al segundo reto")
	await _leave_point()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "salir de la zona desafío lleva al nivel")
	var view := _level_view()
	_check(view.get_marker(0).get_state() == State.IN_PROGRESS and view.get_marker(0).get_look() == Look.CURRENT
		and view.get_marker(0).get_status_text() == "En curso", "la zona desafío queda en curso con su resplandor")
	_check(view.get_play_button().get_title() == "¡Continuar!" and view.get_play_button().get_detail() == "Zona Desafío 1",
		"la acción principal invita a continuar la zona desafío")
	await _screenshot("juego_05_punto_en_curso")

	await _wait_shield()
	_double_click(view.get_play_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT and _session().get_exercise_index() == 1,
		"«¡Continuar!» reanuda en el reto pendiente")
	await _solve_and_continue()
	await _solve_and_continue()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT_DONE, "al completar la zona desafío aparece «¡Zona desafío completada!»")
	var done := _point_done()
	_check(done.get_header().get_title() == "¡Zona desafío completada!" and done.get_header().get_caption() == "NIVEL 1 · ZONA DESAFÍO 1",
		"la cabecera ubica la zona desafío completada")
	_check(done.get_hero_title() == "¡Gran trabajo!" and done.get_hero_text() == "Resolviste los retos de la zona desafío 1.",
		"felicita por la zona desafío")
	var panels := done.get_panels()
	_check(panels[0].get_title().ends_with(" puntos") and panels[0].get_text() == "¡Lo lograste!" and panels[0].has_mark(), "muestra el puntaje")
	_check(panels[1].get_title() == "El Campamento Base" and panels[1].get_text() == "1 de 5 zonas desafío completadas",
		"muestra el avance del nivel")
	_check(done.get_point_track().get_marks() == [Mark.DONE, Mark.NEXT, Mark.PENDING, Mark.PENDING, Mark.PENDING],
		"la fila de zonas desafío marca la completada y la siguiente")
	_check(done.get_next_step() == NextStep.NEXT_POINT and panels[2].get_text() == "Zona Desafío 2 · Continúa la expedición."
		and done.get_primary_button().get_title() == "¡Continuar!", "anuncia la siguiente zona desafío")
	_check(done.get_secondary_button().get_title() == "Volver al nivel", "ofrece volver al nivel")
	_check(_saved().is_point_completed(_level(0), 0), "la zona desafío ya está guardada al mostrar la recompensa")
	_check_reward_layout(done, "zona desafío completada")
	await _screenshot("juego_06a_punto_completado")
	await _wait_shield()
	_double_click(done.get_secondary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "«Volver al nivel» lleva al nivel")
	view = _level_view()
	_check(_point_looks(view).slice(0, 3) == [Look.COMPLETED, Look.AVAILABLE, Look.LOCKED],
		"la zona desafío 1 queda completada y se desbloquea la 2")
	_check(view.get_header().get_progress_text() == "1 de 5 zonas desafío" and view.get_header().get_steps().filled == 1,
		"la cabecera cuenta la zona desafío completada")
	_check(view.get_play_button().get_title() == "¡A explorar!" and view.get_play_button().get_detail() == "Zona Desafío 2",
		"la acción principal pasa a la zona desafío 2")
	_check(not _dialog().is_open() and _game.get_screen_kind() == GameFlow.Screen.LEVEL,
		"el segundo toque no abre nada en el nivel")
	await _screenshot("juego_06_punto_completado")


func _walk_reload() -> void:
	await _reopen_game()
	await _click(_find(&"PlayButton") as Control)
	await _click(_map().get_marker(0))
	_check(_point_looks(_level_view()).slice(0, 2) == [Look.COMPLETED, Look.AVAILABLE], "el avance sigue tras cerrar el juego")


## Desde «¡Zona desafío completada!», «¡Continuar!» abre la siguiente zona desafío.
func _walk_next_point_from_reward() -> void:
	await _click(_level_view().get_marker(1))
	await _solve_and_continue()
	await _solve_and_continue()
	var done := _point_done()
	_check(done != null and done.get_header().get_caption() == "NIVEL 1 · ZONA DESAFÍO 2", "la zona desafío 2 termina en su recompensa")
	_check(done.get_point_track().get_marks().slice(0, 3) == [Mark.DONE, Mark.DONE, Mark.NEXT], "la fila marca dos zonas desafío")
	await _wait_shield()
	_double_click(done.get_primary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT and _session().get_point_index() == 2
		and _session().get_exercise_index() == 0, "«¡Continuar!» abre la zona desafío 3 desde su primer reto")
	await _wait_shield()
	_check(_session().get_exercise_index() == 0, "el segundo toque no resuelve nada en la zona desafío nueva")
	await _leave_point()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "se sale de la zona desafío 3 al nivel")


## Completa el nivel 1 jugando su último reto: entrega del sello y nuevo nivel.
func _walk_level_completed() -> void:
	var level := _level(0)
	_complete_points(_game.get_progress(), level, 4)
	_game.get_progress().record_exercise(level, 4, 0)
	_save()
	_game.show_level(0)
	await _click(_level_view().get_play_button())
	_check(_session().get_point_index() == 4 and _session().get_exercise_index() == 1, "se juega el último reto del nivel")
	await _solve_and_continue()
	var done := _point_done()
	_check(done != null and done.get_next_step() == NextStep.SEAL, "la última zona desafío anuncia el sello")
	var seal_panel := done.get_panels()[2]
	_check(seal_panel.get_title() == "¡Tu sello está listo!" and seal_panel.get_image() == level.seal_icon
		and done.get_primary_button().get_title() == "¡Ver sello!", "invita a ver el sello")
	_check(done.get_point_track().get_marks().all(func(mark: Mark) -> bool: return mark == Mark.DONE),
		"las cinco zonas desafío quedan completadas")
	_check(_saved().is_seal_pending(level), "el sello está ganado y aún sin entregar")
	await _screenshot("juego_07a_ultimo_punto")

	await _wait_shield()
	_double_click(done.get_primary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL_DONE, "«¡Ver sello!» abre «¡Nivel completado!»")
	var complete := _game.get_screen() as LevelCompleteScreen
	_check(complete.get_header().get_caption() == "NIVEL 1 · REVERENCIA" and complete.get_hero_title() == "¡Ganaste un sello!"
		and complete.get_hero_text() == "Completaste El Campamento Base.", "celebra el sello del nivel")
	var seal := complete.get_seal()
	_check(seal.symbol == level.seal_icon and seal.look == SealBadge.Look.EARNED, "muestra el sello del nivel")
	_check(complete.get_panels()[0].get_title() == "Sello de Reverencia"
		and complete.get_panels()[0].get_text() == "¡Ya está guardado en tu cuaderno!", "nombra el sello y dice que está guardado")
	_check(complete.get_panels()[1].get_text() == "Se desbloqueó El Valle de las Aguas.", "anuncia el nivel desbloqueado")
	_check(complete.get_primary_button().get_title() == "¡Continuar!" and complete.get_secondary_button().get_title() == "Mi cuaderno",
		"ofrece continuar o abrir el cuaderno")
	_check(not _saved().is_seal_pending(level) and _saved().has_seal(level), "la entrega queda guardada")
	_check_inside_screen(seal, "el sello")
	_check_reward_layout(complete, "nivel completado")
	await _screenshot("juego_07b_sello")

	await _wait_shield()
	_double_click(complete.get_primary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL_UNLOCKED, "«¡Continuar!» anuncia el nuevo nivel")
	var unlocked := _game.get_screen() as LevelUnlockedScreen
	_check(unlocked.get_header().get_title() == "¡Nuevo nivel!" and unlocked.get_hero_text() == "Ahora puedes explorar El Valle de las Aguas.",
		"nombra el nivel que se abre")
	_check(unlocked.get_preview().texture == _level(1).background and unlocked.get_badge_text() == "Nivel 2 disponible",
		"muestra la ilustración del nivel 2")
	_check(unlocked.get_panels()[0].get_title() == "1 de 5 sellos", "cuenta los sellos reunidos")
	_check(unlocked.get_collection().get_earned() == [true, false, false, false, false], "la colección marca el sello del nivel 1")
	_check_reward_layout(unlocked, "nuevo nivel")
	await _screenshot("juego_07c_nuevo_nivel")
	await _click(unlocked.get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and _level_view().get_level() == _level(1),
		"«¡Explorar nivel!» abre el nivel 2")
	_check(_level_view().get_board().texture.resource_path.ends_with("mapa-valle-aguas.webp"), "usa el fondo de El Valle de las Aguas")
	await _click(_level_view().get_header().find_child("LeftButton", true, false) as Control)
	var map := _map()
	_check(map.get_marker(0).get_status_text() == "Nivel 1 · Completado" and map.get_marker(0).get_look() == Look.COMPLETED,
		"el mapa marca el nivel 1 completado")
	_check(map.get_marker(1).get_look() == Look.AVAILABLE and map.get_marker(2).get_look() == Look.LOCKED,
		"se desbloquea el nivel 2")
	_check(map.get_header().get_progress_text() == "1 de 5 niveles" and map.get_notebook_button().get_detail() == "1 de 5 sellos",
		"el mapa cuenta el nivel y el sello")
	await _screenshot("juego_08_mapa_nivel_2")


## Un sello entregado se consulta, pero no se vuelve a entregar: ni al repetir una zona desafío ni al
## volver a abrir el juego.
func _walk_seal_delivered_once() -> void:
	await _click(_map().get_marker(0))
	var view := _level_view()
	_check(view.get_seal_button().look == FooterAction.Look.GREEN and view.get_seal_button().get_detail() == "Disponible"
		and view.get_play_button().get_title() == "¡Ver sello!", "el nivel completo ofrece ver su sello")
	await _screenshot("juego_09a_nivel_completado")
	await _click(view.get_play_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and _dialog().is_open() and _dialog().get_title() == "Sello de Reverencia",
		"«¡Ver sello!» muestra el sello ya entregado, sin volver a entregarlo")
	var badge := _dialog().get_extra() as SealBadge
	_check(badge != null and badge.symbol == _level(0).seal_icon, "el aviso muestra el sello")
	await _screenshot("juego_09b_consulta_sello")
	await _close_dialog()

	await _click(view.get_marker(0))
	await _choose(0)
	_check(_session().is_replay(), "una zona desafío completada se repite")
	for exercise in 3:
		await _solve_and_continue()
	var done := _point_done()
	_check(done != null and done.get_next_step() == NextStep.LEVEL, "al repetir la zona desafío no se vuelve a entregar el sello")
	_check(done.get_panels()[2].get_title() == "Nivel completado" and done.get_primary_button().get_title() == "¡Continuar!",
		"recuerda que el nivel ya está completo")
	await _click(done.get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "«¡Continuar!» vuelve al nivel")

	await _reopen_game()
	await _click(_find(&"PlayButton") as Control)
	await _click(_map().get_marker(0))
	await _click(_level_view().get_seal_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and _dialog().get_title() == "Sello de Reverencia",
		"tras cerrar el juego el sello sigue entregado")
	await _close_dialog()
	await _click(_level_view().get_header().find_child("LeftButton", true, false) as Control)


func _walk_notebook() -> void:
	await _click(_map().get_notebook_button())
	var notebook := _notebook()
	_check(notebook.get_count_text() == "1 de 5 sellos" and _row_seals(notebook) == [true, false, false, false, false],
		"el cuaderno tiene el sello del nivel 1")
	_check(notebook.get_rows()[0].get_badge().look == SealBadge.Look.EARNED
		and notebook.get_rows()[1].get_badge().look == SealBadge.Look.LOCKED, "el sello ganado se ve completo y los demás tenues")
	_check(notebook.get_letter_panel().get_text() == "Faltan 4 sellos para abrirla." and notebook.get_primary_button().disabled,
		"la carta sigue bloqueada")
	_check_reward_layout(notebook, "cuaderno con un sello")
	await _screenshot("juego_09c_cuaderno")
	await _click(notebook.get_rows()[0])
	_check(_dialog().get_title() == "Sello de Reverencia" and _dialog().get_text() == "Lo ganaste en El Campamento Base. Úsalo para abrir la Carta Sellada."
		and _dialog().get_extra() is SealBadge, "tocar un sello ganado lo muestra")
	await _close_dialog()
	await _click(notebook.get_rows()[2])
	_check(_dialog().get_text() == "Completa La Cumbre de Piedra para ganarlo.", "tocar un sello que falta dice dónde está")
	await _close_dialog()
	await _click(notebook.get_header().find_child("LeftButton", true, false) as Control)
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "«Volver» del cuaderno lleva al mapa")


## Cada nivel con su fondo y sus cinco medallones en la parte visible de la ilustración.
func _walk_all_levels_layout() -> void:
	for level_index in 5:
		_game.show_level(level_index)
		await _wait_shield()
		_check_level_layout(_level_view(), "nivel %d vertical" % (level_index + 1))
		await _screenshot("juego_10_nivel_%d" % (level_index + 1))


func _walk_wide() -> void:
	await _resize_window(WIDE_SIZE)
	var column := _game.find_child("Column", true, false) as Control
	_check(absf(column.get_global_rect().get_center().x - get_viewport().get_visible_rect().get_center().x) < 1.0
		and column.size.x <= 720.5, "la columna de juego queda centrada en ventana ancha")
	_game.show_level(0)
	await _wait_shield()
	_check_level_layout(_level_view(), "nivel 1 ancho")
	await _screenshot("juego_11_nivel_ancho")
	_game.show_map()
	await _wait_shield()
	_check_map_layout("mapa ancho")
	await _screenshot("juego_12_mapa_ancho")
	_game.show_notebook()
	await _wait_shield()
	_check_reward_layout(_notebook(), "cuaderno ancho")
	await _screenshot("juego_12b_cuaderno_ancho")
	_game.show_title()
	await _wait_shield()
	_check_title_logo_layout(_find(&"Logo") as TitleLogoScript, "portada ancha")
	_check_inside_screen(_find(&"PlayButton") as Control, "portada ancha: «¡A explorar!»")
	await _screenshot("juego_13_portada_ancha")
	await _resize_window(PORTRAIT_SIZE)


func _walk_sound() -> void:
	_game.show_title()
	await _wait_shield()
	var master := AudioServer.get_bus_index(&"Master")
	_check(_game.get_settings().sound_enabled and not AudioServer.is_bus_mute(master), "el sonido empieza activado")
	var sound := _find(&"SoundButton") as Button
	await _click(sound)
	_check(not _game.get_settings().sound_enabled and AudioServer.is_bus_mute(master), "el botón de sonido silencia el juego")
	_check(sound.icon == ScreenSound.SOUND_OFF_ICON, "el botón muestra el sonido desactivado")
	_check(not GameSettings.load_from(_settings_path()).sound_enabled, "el ajuste de sonido se guarda")
	await _click(_find(&"PlayButton") as Control)
	var right := _map().get_header().find_child("RightButton", true, false) as Button
	_check(right.icon == ScreenSound.SOUND_OFF_ICON, "el mapa muestra el mismo ajuste de sonido")
	await _reopen_game()
	_check(not _game.get_settings().sound_enabled and (_find(&"SoundButton") as Button).icon == ScreenSound.SOUND_OFF_ICON,
		"el ajuste de sonido sigue tras cerrar el juego")
	await _click(_find(&"SoundButton") as Control)
	_check(_game.get_settings().sound_enabled and not AudioServer.is_bus_mute(master), "el botón vuelve a activar el sonido")


func _row_seals(notebook: NotebookScreen) -> Array:
	return notebook.get_rows().map(func(row: NotebookRow) -> bool: return row.has_seal)
