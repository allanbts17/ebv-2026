extends GameFlowTestBase
## Recorre el juego con clics de ratón: portada, mapa general, las cinco vistas de zona y las
## recompensas con la expedición de prueba. Comprueba los estados de zonas y desafíos, los
## bloqueos, que los medallones queden sobre la ilustración visible en vertical y en ancho, la
## reanudación de un desafío, «¡Desafío completado!», la entrega única de cada Sello de Valor, «¡Nuevo
## zona!», el cuaderno, el avance tras cerrar el juego, los dobles toques y el botón de sonido.
## La Carta Sellada está en `sealed_letter_test` y las dificultades en `difficulty_test`.
## Ejecutar: godot --path . res://tests/game/game_flow_test.tscn

const TitleLogoScript = preload("res://scenes/title/title_logo.gd")
const State := ExpeditionProgress.PointState
const LevelState := ExpeditionProgress.LevelState
const NextStep := PointCompleteScreen.NextStep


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
	_check(expedition.get_level_count() == 5, "la expedición tiene cinco zonas")
	var titles: Array[String] = []
	for level in expedition.levels:
		titles.append(level.title)
		_check(String(level.id).begins_with("prueba_"), "la zona %d se identifica como prueba" % level.number)
	_check(titles == ["El Campamento Base", "El Valle de las Aguas", "La Cumbre de Piedra", "El Oasis Escondido", "El Santuario"],
		"las zonas siguen el orden aprobado")
	_check(expedition.get_level(0).point_positions[0] == Vector2(0.54, 0.89), "El Campamento Base usa los centros de la expedición de prueba")
	var level := LevelData.new()
	level.id = &"x"
	level.points = expedition.get_level(0).points.duplicate()
	level.background = expedition.get_level(0).background
	_check(not level.is_valid(), "una zona con escenario necesita una posición por desafío")
	level.point_positions = expedition.get_level(0).point_positions.duplicate()
	_check(level.is_valid(), "con las posiciones la zona es válida")
	level.point_positions[0] = Vector2(1.2, 0.5)
	_check(not level.is_valid(), "una posición fuera de la ilustración no es válida")
	_check(expedition.get_level(0).get_caption() == "ZONA 1 · REVERENCIA", "el subtítulo une número y tema")


func _check_level_rules() -> void:
	var expedition := _expedition()
	var progress := ExpeditionProgress.new()
	_check(progress.get_level_state(expedition, 0) == LevelState.AVAILABLE, "la primera zona empieza disponible")
	_check(progress.get_level_state(expedition, 1) == LevelState.LOCKED, "la segunda zona empieza bloqueada")
	_check(progress.get_next_point(expedition.get_level(0)) == 0, "el siguiente desafío es el primero")
	_complete_points(progress, expedition.get_level(0), 4)
	_check(progress.get_next_point(expedition.get_level(0)) == 4, "el siguiente desafío es el primero sin completar")
	_check(progress.get_level_state(expedition, 1) == LevelState.LOCKED, "con un desafío pendiente la zona sigue abierta")
	_complete_points(progress, expedition.get_level(0), 5)
	_check(progress.get_level_state(expedition, 0) == LevelState.COMPLETED, "con todos sus desafíos la zona se completa")
	_check(progress.get_next_point(expedition.get_level(0)) == -1, "una zona completa no tiene siguiente desafío")
	_check(progress.get_level_state(expedition, 1) == LevelState.AVAILABLE, "completar una zona desbloquea la siguiente")
	_check(progress.get_level_state(expedition, 2) == LevelState.LOCKED, "solo se desbloquea la zona siguiente")
	_check(progress.count_completed_levels(expedition) == 1, "cuenta las zonas completadas")


func _check_seal_rules() -> void:
	var expedition := _expedition()
	var names: Array[String] = []
	for level in expedition.levels:
		names.append(level.seal_name)
	_check(names == ["Reverencia", "Perdón", "Amor y Respeto", "Servicio", "Confianza"],
		"las zonas entregan los cinco Sellos de Valor en orden")
	var level := expedition.get_level(0)
	var saved_icon := level.seal_icon
	level.seal_icon = null
	_check(not expedition.is_valid(), "una zona de la expedición necesita el símbolo de su sello")
	level.seal_icon = saved_icon

	var progress := ExpeditionProgress.new()
	_check(not progress.has_seal(level) and not progress.is_seal_pending(level), "sin completar la zona no hay sello")
	_check(not progress.deliver_seal(level), "no se entrega un sello que no se ganó")
	_complete_points(progress, level, 5)
	_check(progress.has_seal(level) and progress.is_seal_pending(level), "al completar la zona el sello espera su entrega")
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
	_check(logo.get_title_art().texture.resource_path.ends_with("logo-portada.webp"), "la portada muestra la marca adaptada")
	_check((logo.get_ribbon_art().get_node("Tagline") as Label).text == "Una promesa de amor para ti", "la portada muestra el lema editable")
	_check(logo.get_ribbon_art().get_theme_stylebox("panel") is StyleBoxEmpty, "el lema evita la apariencia de botón")
	_check(logo.get_ribbon_art().get_script().resource_path.ends_with("title_ribbon.gd"), "la portada dibuja una cinta decorativa escalable")
	var boy := logo.get_boy()
	var girl := logo.get_girl()
	_check(boy.base_texture.resource_path.ends_with("personajes/mateo/base.webp") and boy.has_modular_face() and boy.get_bone_count() >= 6 and boy.is_animating(),
		"el niño explorador se anima con Skeleton2D de 6+ huesos y AnimationPlayer")
	_check(girl.base_texture.resource_path.ends_with("personajes/sofia/base.webp") and girl.has_modular_face() and girl.get_bone_count() >= 6 and girl.is_animating(),
		"la niña exploradora se anima con Skeleton2D de 6+ huesos y AnimationPlayer")
	_check(not is_equal_approx(boy.get_animation_player().current_animation_position, girl.get_animation_player().current_animation_position),
		"los dos exploradores están desfasados")
	_check_title_logo_layout(logo, "portada vertical")
	_check_inside_screen(_find(&"PlayButton") as Control, "portada: «¡A explorar!»")
	await _screenshot("juego_00_portada")

	# Comprueba que los huesos se mueven realmente y que ambos recorren todos los estados modulares de parpadeo (0..2).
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
	_check(boy_seen.size() == 3 and girl_seen.size() == 3, "ambos exploradores recorren los 3 estados modulares de parpadeo (0..2)")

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
	var centered := shown.get_center().distance_to(logo.size * 0.5) < 1.0
	var same_ratio := true
	for rig: ExplorerRig in [logo.get_boy(), logo.get_girl()]:
		same_ratio = same_ratio and absf(rig.size.x / rig.size.y - float(rig.base_texture.get_width()) / rig.base_texture.get_height()) < 0.01
	_check(centered and same_ratio and logo.get_title_art().stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED, "%s: composición centrada y arte sin deformación" % context)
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
	_check(map.get_header().get_progress_text() == "0 de 5 zonas", "el mapa empieza con 0 de 5 zonas")
	_check(map.get_marker(0).get_look() == Look.AVAILABLE and map.get_marker(0).get_status_text() == "Zona 1 · Disponible",
		"la zona 1 está disponible")
	_check(map.get_marker(0).get_medal().is_number_visible(), "el medallón disponible muestra su número")
	var all_locked := true
	for level_index in range(1, 5):
		all_locked = all_locked and map.get_marker(level_index).get_look() == Look.LOCKED
	_check(all_locked and map.get_marker(1).get_status_text() == "Zona 2 · Bloqueada", "las demás zonas están bloqueadas")
	_check(not map.get_marker(1).get_medal().is_number_visible(), "el medallón bloqueado muestra el candado sin número")
	_check(map.get_notebook_button().get_detail() == "0 de 5 sellos", "el cuaderno muestra 0 de 5 sellos")
	_check(map.get_letter_button().look == FooterAction.Look.NEUTRAL and map.get_letter_button().get_detail() == "Bloqueada",
		"la Carta Sellada empieza bloqueada")
	_check_map_layout("mapa vertical")
	await _screenshot("juego_02_mapa")

	await _click(map.get_marker(1))
	_check(_game.get_screen_kind() == GameFlow.Screen.MAP, "una zona bloqueada no se abre")
	_check(_dialog().is_open() and _dialog().get_title() == "El Valle de las Aguas"
		and _dialog().get_text().contains("zona 1"), "explica qué zona hay que completar")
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
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "la zona 1 se abre desde el mapa")
	var view := _level_view()
	_check(view.get_level() == _expedition().get_level(0), "abre El Campamento Base")
	_check(view.get_board().texture.resource_path.ends_with("mapa-campamento-base.webp"), "usa el fondo aprobado de El Campamento Base")
	_check(view.get_header().get_caption() == "ZONA 1 · REVERENCIA" and view.get_header().get_title() == "El Campamento Base",
		"la cabecera dice zona, tema y nombre")
	_check(view.get_header().get_progress_text() == "0 de 5 desafíos", "la zona empieza con 0 de 5 desafíos")
	_check(_point_looks(view) == [Look.AVAILABLE, Look.LOCKED, Look.LOCKED, Look.LOCKED, Look.LOCKED],
		"el desafío 1 está disponible y los demás bloqueados")
	_check(view.get_seal_button().look == FooterAction.Look.NEUTRAL and view.get_seal_button().has_badge()
		and view.get_seal_button().get_detail() == "Bloqueado", "el sello de la zona empieza bloqueado con candado")
	_check(view.get_play_button().get_title() == "¡A explorar!" and view.get_play_button().get_detail() == "Desafío 1",
		"la acción principal invita a explorar el desafío 1")
	_check(_game.get_dialog().is_open() == false, "el segundo toque no abre un desafío")
	_check_level_layout(view, "zona 1 vertical")
	await _screenshot("juego_04_nivel_1")

	await _click(view.get_marker(2))
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and _dialog().get_text() == "Primero completa el desafío 2.",
		"un desafío bloqueado explica qué completar")
	await _choose(1)
	await _click(view.get_seal_button())
	_check(_dialog().get_text().begins_with("Completa los 5 desafíos"), "el sello bloqueado pide los cinco desafíos")
	await _close_dialog()


func _walk_point_resume_and_finish() -> void:
	await _wait_shield()
	_double_click(_level_view().get_marker(0))
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT, "el medallón disponible abre el desafío")
	_check(_session().get_point_index() == 0 and _session().get_exercise_index() == 0, "empieza en el primer reto")
	_check(_round().find_child("Header", true, false).get_caption() == "Zona 1 · Desafío 1", "la ronda se ubica en la zona")
	await _solve_and_continue()
	_check(_session().get_exercise_index() == 1, "avanza al segundo reto")
	await _leave_point()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "salir del desafío lleva a la zona")
	var view := _level_view()
	_check(view.get_marker(0).get_state() == State.IN_PROGRESS and view.get_marker(0).get_look() == Look.CURRENT
		and view.get_marker(0).get_status_text() == "En curso", "el desafío queda en curso con su resplandor")
	_check(view.get_play_button().get_title() == "¡Continuar!" and view.get_play_button().get_detail() == "Desafío 1",
		"la acción principal invita a continuar el desafío")
	await _screenshot("juego_05_punto_en_curso")

	await _wait_shield()
	_double_click(view.get_play_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT and _session().get_exercise_index() == 1,
		"«¡Continuar!» reanuda en el reto pendiente")
	await _solve_and_continue()
	await _solve_and_continue()
	_check(_game.get_screen_kind() == GameFlow.Screen.POINT_DONE, "al completar el desafío aparece «¡Desafío completado!»")
	var done := _point_done()
	_check(done.get_header().get_title() == "¡Desafío completado!" and done.get_header().get_caption() == "ZONA 1 · DESAFÍO 1",
		"la cabecera ubica el desafío completado")
	_check(done.get_hero_title() == "¡Gran trabajo!" and done.get_hero_text() == "Resolviste los retos del desafío 1.",
		"felicita por el desafío")
	var panels := done.get_panels()
	_check(panels[0].get_title().ends_with(" puntos") and panels[0].get_text() == "¡Lo lograste!" and panels[0].has_mark(), "muestra el puntaje")
	_check(panels.size() == 1 and done.get_next_step() == NextStep.LEVEL, "no muestra la lista de desafíos ni el siguiente")
	_check(done.get_primary_button().get_title() == "¡Continuar!" and not done.get_secondary_button().visible,
		"«¡Continuar!» es la única acción")
	_check(_saved().is_point_completed(_level(0), 0), "el desafío ya está guardado al mostrar la recompensa")
	_check_reward_layout(done, "desafío completado")
	await _screenshot("juego_06a_punto_completado")
	await _wait_shield()
	_double_click(done.get_primary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "«¡Continuar!» vuelve al mapa de la zona")
	view = _level_view()
	_check(_point_looks(view).slice(0, 3) == [Look.COMPLETED, Look.AVAILABLE, Look.LOCKED],
		"el desafío 1 queda completado y se desbloquea el 2")
	_check(view.get_header().get_progress_text() == "1 de 5 desafíos" and view.get_header().get_steps().filled == 1,
		"la cabecera cuenta el desafío completado")
	_check(view.get_play_button().get_title() == "¡A explorar!" and view.get_play_button().get_detail() == "Desafío 2",
		"la acción principal pasa al desafío 2")
	_check(not _dialog().is_open() and _game.get_screen_kind() == GameFlow.Screen.LEVEL,
		"el segundo toque no abre nada en la zona")
	await _screenshot("juego_06_punto_completado")


func _walk_reload() -> void:
	await _reopen_game()
	await _click(_find(&"PlayButton") as Control)
	await _click(_map().get_marker(0))
	_check(_point_looks(_level_view()).slice(0, 2) == [Look.COMPLETED, Look.AVAILABLE], "el avance sigue tras cerrar el juego")


## «¡Continuar!» de «¡Desafío completado!» vuelve siempre al mapa de la zona.
func _walk_next_point_from_reward() -> void:
	await _click(_level_view().get_marker(1))
	await _solve_and_continue()
	await _solve_and_continue()
	var done := _point_done()
	_check(done != null and done.get_header().get_caption() == "ZONA 1 · DESAFÍO 2", "el desafío 2 termina en su recompensa")
	await _wait_shield()
	_double_click(done.get_primary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and _point_looks(_level_view())[2] == Look.AVAILABLE,
		"«¡Continuar!» vuelve a la zona con el desafío 3 desbloqueado")
	await _wait_shield()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and not _dialog().is_open(), "el segundo toque no abre nada")


## Completa la zona 1 jugando su último reto: entrega del sello y nueva zona.
func _walk_level_completed() -> void:
	var level := _level(0)
	_complete_points(_game.get_progress(), level, 4)
	_game.get_progress().record_exercise(level, 4, 0)
	_save()
	_game.show_level(0)
	await _click(_level_view().get_play_button())
	_check(_session().get_point_index() == 4 and _session().get_exercise_index() == 1, "se juega el último reto de la zona")
	await _solve_and_continue()
	var done := _point_done()
	_check(done != null and done.get_next_step() == NextStep.SEAL, "el último desafío anuncia el sello")
	var seal_panel := done.get_panels()[1]
	_check(seal_panel.get_title() == "¡Tu sello está listo!" and seal_panel.get_image() == level.seal_icon
		and done.get_primary_button().get_title() == "¡Ver sello!", "invita a ver el sello")
	_check(_saved().is_seal_pending(level), "el sello está ganado y aún sin entregar")
	await _screenshot("juego_07a_ultimo_punto")

	await _wait_shield()
	_double_click(done.get_primary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL_DONE, "«¡Ver sello!» abre «¡Zona completada!»")
	var complete := _game.get_screen() as LevelCompleteScreen
	_check(complete.get_header().get_caption() == "ZONA 1 · REVERENCIA" and complete.get_hero_title() == "¡Ganaste un sello!"
		and complete.get_hero_text() == "Completaste El Campamento Base.", "celebra el sello de la zona")
	var seal := complete.get_seal()
	_check(seal.symbol == level.seal_icon and seal.look == SealBadge.Look.EARNED, "muestra el sello de la zona")
	_check(complete.get_panels()[0].get_title() == "Sello de Reverencia"
		and complete.get_panels()[0].get_text() == "¡Ya está guardado en tu cuaderno!", "nombra el sello y dice que está guardado")
	_check(complete.get_panels()[1].get_text() == "Se desbloqueó El Valle de las Aguas.", "anuncia la zona desbloqueada")
	_check(complete.get_primary_button().get_title() == "¡Continuar!" and complete.get_secondary_button().get_title() == "Mi cuaderno",
		"ofrece continuar o abrir el cuaderno")
	_check(not _saved().is_seal_pending(level) and _saved().has_seal(level), "la entrega queda guardada")
	_check_inside_screen(seal, "el sello")
	_check_reward_layout(complete, "zona completada")
	await _screenshot("juego_07b_sello")

	await _wait_shield()
	_double_click(complete.get_primary_button())
	await _frames()
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL_UNLOCKED, "«¡Continuar!» anuncia la nueva zona")
	var unlocked := _game.get_screen() as LevelUnlockedScreen
	_check(unlocked.get_header().get_title() == "¡Nueva zona!" and unlocked.get_hero_text() == "Ahora puedes explorar El Valle de las Aguas.",
		"nombra la zona que se abre")
	_check(unlocked.get_preview().texture == _level(1).get_background() and unlocked.get_badge_text() == "Zona 2 disponible",
		"muestra la ilustración de la zona 2")
	_check(unlocked.get_panels()[0].get_title() == "1 de 5 sellos", "cuenta los sellos reunidos")
	_check(unlocked.get_collection().get_earned() == [true, false, false, false, false], "la colección marca el sello de la zona 1")
	_check_reward_layout(unlocked, "nueva zona")
	await _screenshot("juego_07c_nuevo_nivel")
	await _click(unlocked.get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL and _level_view().get_level() == _level(1),
		"«¡Explorar zona!» abre la zona 2")
	_check(_level_view().get_board().texture.resource_path.ends_with("mapa-valle-aguas.webp"), "usa el fondo de El Valle de las Aguas")
	await _click(_level_view().get_header().find_child("LeftButton", true, false) as Control)
	var map := _map()
	_check(map.get_marker(0).get_status_text() == "Zona 1 · Completada" and map.get_marker(0).get_look() == Look.COMPLETED,
		"el mapa marca la zona 1 completada")
	_check(map.get_marker(1).get_look() == Look.AVAILABLE and map.get_marker(2).get_look() == Look.LOCKED,
		"se desbloquea la zona 2")
	_check(map.get_header().get_progress_text() == "1 de 5 zonas" and map.get_notebook_button().get_detail() == "1 de 5 sellos",
		"el mapa cuenta la zona y el sello")
	await _screenshot("juego_08_mapa_nivel_2")


## Un sello entregado se consulta, pero no se vuelve a entregar: ni al repetir un desafío ni al
## volver a abrir el juego.
func _walk_seal_delivered_once() -> void:
	await _click(_map().get_marker(0))
	var view := _level_view()
	_check(view.get_seal_button().look == FooterAction.Look.GREEN and view.get_seal_button().get_detail() == "Disponible"
		and view.get_play_button().get_title() == "¡Ver sello!", "la zona completa ofrece ver su sello")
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
	_check(_session().is_replay(), "un desafío completado se repite")
	for exercise in 3:
		await _solve_and_continue()
	var done := _point_done()
	_check(done != null and done.get_next_step() == NextStep.LEVEL, "al repetir el desafío no se vuelve a entregar el sello")
	_check(done.get_panels().size() == 1 and done.get_primary_button().get_title() == "¡Continuar!",
		"la repetición muestra solo el puntaje")
	await _click(done.get_primary_button())
	_check(_game.get_screen_kind() == GameFlow.Screen.LEVEL, "«¡Continuar!» vuelve a la zona")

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
		"el cuaderno tiene el sello de la zona 1")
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


## Cada zona con su fondo y sus cinco medallones en la parte visible de la ilustración.
func _walk_all_levels_layout() -> void:
	for level_index in 5:
		_game.show_level(level_index)
		await _wait_shield()
		_check_level_layout(_level_view(), "zona %d vertical" % (level_index + 1))
		await _screenshot("juego_10_nivel_%d" % (level_index + 1))


func _walk_wide() -> void:
	await _resize_window(WIDE_SIZE)
	var column := _game.find_child("Column", true, false) as Control
	_check(absf(column.get_global_rect().get_center().x - get_viewport().get_visible_rect().get_center().x) < 1.0
		and column.size.x <= 720.5, "la columna de juego queda centrada en ventana ancha")
	_game.show_level(0)
	await _wait_shield()
	_check_level_layout(_level_view(), "zona 1 ancha")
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
	var sfx := AudioServer.get_bus_index(&"SFX")
	var music := AudioServer.get_bus_index(&"Music")
	var voice := AudioServer.get_bus_index(&"Voice")
	var master := AudioServer.get_bus_index(&"Master")
	_check(_game.get_settings().sound_enabled and not AudioServer.is_bus_mute(sfx), "el sonido empieza activado")
	var sound := _find(&"SoundButton") as Button
	await _click(sound)
	var modal := _game.get_audio_modal()
	_check(modal.is_open(), "el botón de bocina abre el modal de ajustes de audio")
	await _click(modal.get_sound_switch())
	_check(not _game.get_settings().sound_enabled and AudioServer.is_bus_mute(sfx)
		and not AudioServer.is_bus_mute(master) and not AudioServer.is_bus_mute(music)
		and not AudioServer.is_bus_mute(voice), "«Sonidos» silencia solo los efectos de sonido")
	_check(sound.icon == ScreenSound.SOUND_ON_ICON, "la bocina sigue activa mientras haya música o lectura")
	await _click(modal.get_music_switch())
	await _click(modal.get_voice_switch())
	_check(AudioServer.is_bus_mute(music) and AudioServer.is_bus_mute(voice) and sound.icon == ScreenSound.SOUND_OFF_ICON,
		"al apagar los tres canales la bocina muestra silencio")
	_check(not GameSettings.load_from(_settings_path()).sound_enabled, "el ajuste de sonido se guarda")
	await _wait(AudioSettingsModal.CLOSE_GUARD_MSEC / 1000.0)
	await _click(modal.get_close_button())
	_check(not modal.is_open(), "«Listo» cierra el modal de audio")
	await _click(_find(&"PlayButton") as Control)
	var right := _map().get_header().find_child("RightButton", true, false) as Button
	_check(right.icon == ScreenSound.SOUND_OFF_ICON, "el mapa muestra el mismo estado de audio")
	await _reopen_game()
	_check(not _game.get_settings().sound_enabled and (_find(&"SoundButton") as Button).icon == ScreenSound.SOUND_OFF_ICON,
		"el ajuste de audio sigue tras cerrar el juego")
	await _click(_find(&"SoundButton") as Control)
	modal = _game.get_audio_modal()
	await _click(modal.get_sound_switch())
	await _click(modal.get_music_switch())
	await _click(modal.get_voice_switch())
	await _wait(AudioSettingsModal.CLOSE_GUARD_MSEC / 1000.0)
	await _click(modal.get_close_button())
	_check(_game.get_settings().sound_enabled and not AudioServer.is_bus_mute(sfx)
		and not AudioServer.is_bus_mute(music) and not AudioServer.is_bus_mute(voice),
		"el modal vuelve a activar los tres canales de audio")


func _row_seals(notebook: NotebookScreen) -> Array:
	return notebook.get_rows().map(func(row: NotebookRow) -> bool: return row.has_seal)
