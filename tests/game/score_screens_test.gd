extends GameFlowTestBase
## Pantallas de puntaje: el total en el mapa, «Mis puntos» con el rango, las estrellas de la zona y el
## resumen final, también con el puntaje máximo.
## Ejecutar: godot --path . res://tests/game/score_screens_test.tscn


func _run() -> void:
	await _walk_score_screen()
	_clear_files()
	_run_finished = true


func _walk_score_screen() -> void:
	_complete_points(_game.get_progress(), _level(0), 2)
	for score: Array in [[0, 450], [1, 250]]:
		_game.get_progress().scores.submit(ExpeditionProgress.point_key(_level(0), score[0]), score[1])
		_game.get_progress().scores.submit_stars(ExpeditionProgress.point_key(_level(0), score[0]), 3)
	_game.show_map()
	await _wait_shield()
	_check(_map().get_score_button().get_detail() == "700 puntos", "el mapa muestra el total")
	var buttons: Array = [_map().get_notebook_button(), _map().get_score_button(), _map().get_letter_button()]
	_check(_none_overlap(buttons), "los botones del mapa no se tocan")
	for button: Control in buttons:
		_check_inside_screen(button, "mapa: %s" % button.name)
	_check_map_layout("mapa con puntos")
	await _screenshot("puntos_08_mapa")
	await _click(_map().get_score_button())
	var screen := _game.get_screen() as ScoreScreen
	_check(screen != null and screen.get_hero_title() == "700 puntos", "«Mis puntos» muestra el total")
	_check(screen.get_rank_panel().get_title() == "Ayudante de campo"
		and screen.get_rank_panel().get_text() == "Te faltan 800 puntos para ser Explorador.", "dice el rango y lo que falta")
	_check(screen.get_level_texts()[0] == "6 de 15 estrellas · 700", "suma por zona")
	_check_reward_layout(screen, "mis puntos")
	await _screenshot("puntos_09_mis_puntos")
	await _resize_window(WIDE_SIZE)
	_check_reward_layout(screen, "mis puntos en ancho")
	await _resize_window(PORTRAIT_SIZE)
	for level in _expedition().levels:
		_complete_points(_game.get_progress(), level, level.get_point_count())
		for point_index in level.get_point_count():
			_game.get_progress().scores.submit(ExpeditionProgress.point_key(level, point_index), 450)
			# Solo falta una estrella, en el último desafío.
			var is_last: bool = level == _expedition().levels.back() and point_index == level.get_point_count() - 1
			_game.get_progress().scores.submit_stars(ExpeditionProgress.point_key(level, point_index), 2 if is_last else 3)
	_game.show_score()
	screen = _game.get_screen() as ScoreScreen
	_check(screen.get_rank_panel().get_title() == "Arqueólogo"
		and screen.get_rank_panel().get_text() == "Te falta 1 estrella para ser Gran Arqueólogo.", "sin una estrella no hay rango más alto")
	await _wait_shield()
	_check_reward_layout(screen, "mis puntos sin una estrella")
	await _screenshot("puntos_12_falta_una")
	var last_level := _expedition().levels.back() as LevelData
	_game.get_progress().scores.submit_stars(ExpeditionProgress.point_key(last_level, last_level.get_point_count() - 1), 3)
	_game.show_score()
	screen = _game.get_screen() as ScoreScreen
	_check(screen.get_hero_title() == "11250 puntos" and screen.get_rank_panel().get_title() == "Gran Arqueólogo"
		and screen.get_rank_panel().get_text() == "¡Alcanzaste el rango más alto!", "el máximo alcanza el rango más alto")
	_game.show_map()
	await _wait_shield()
	_check(_none_overlap([_map().get_notebook_button(), _map().get_score_button(), _map().get_letter_button()]),
		"los botones caben con el puntaje máximo")
	_check_inside_screen(_map().get_letter_button(), "mapa con el máximo: Carta Sellada")
	await _screenshot("puntos_10_mapa_maximo")
	_game.show_level(0)
	await _wait_shield()
	_check_level_layout(_level_view(), "zona con todas las estrellas")
	_game.show_summary()
	await _wait_shield()
	_check((_game.get_screen() as ExpeditionSummaryScreen).get_stat_texts()[2] == "11250 puntos", "el resumen final muestra el puntaje")
	_check_reward_layout(_game.get_screen() as RewardScreen, "resumen con puntaje")
	await _screenshot("puntos_11_resumen")
