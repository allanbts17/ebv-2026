extends FlowTestBase
## Las reglas de cada formato sin pantalla, llevadas al límite: fichas y casillas repetidas, bloqueadas o
## ya colocadas, parejas, búsquedas, la Carta Sellada, el memorama y los puntos.
## Ejecutar: godot --headless --path . res://tests/game/rule_models_test.tscn

func _run() -> void:
	_check_attempts()
	_check_baskets()
	_check_order_and_pairs()
	_check_search()
	_check_letter()
	_check_memory()
	_check_scoring()
	_run_finished = true


func _check_attempts() -> void:
	var attempts := AttemptTracker.new()
	_check(attempts.failures == 0 and not attempts.is_help_available(), "la ayuda empieza cerrada")
	attempts.register_failure()
	_check(attempts.failures == 1 and not attempts.is_help_available(), "un error no la abre")
	attempts.register_failure()
	_check(attempts.is_help_available(), "dos errores la abren")
	attempts.reset()
	_check(attempts.failures == 0 and not attempts.is_help_available(), "reiniciar la cierra")


func _check_baskets() -> void:
	var baskets := CountBaskets.new(2, 14)
	_check(baskets.get_counts() == [0, 0] and baskets.get_tray_size() == 14, "las canastas empiezan vacías")
	_check(range(11).all(func(token: int) -> bool: return baskets.take(token, 0)) and baskets.take(11, 1), "caben 11 y 1 fichas")
	_check(not baskets.take(11, 0) and baskets.get_counts() == [11, 1] and baskets.placed_count() == 12, "una ficha colocada no se repite")
	_check(baskets.give_back(1) and not baskets.give_back(1) and baskets.first_token_slot() == 0, "de una canasta vacía no se saca nada")


func _check_order_and_pairs() -> void:
	var slots := OrderSlots.new(3)
	_check(slots.place(2) == 0 and slots.place(2) == -1, "una ficha no ocupa dos casillas")
	_check(slots.place(1) == 1 and slots.place_at(0, 1) == 1, "una casilla ocupada devuelve su ficha")
	slots.lock(0)
	slots.remove(0)
	_check(slots.tile_at(0) == 2 and slots.place_at(3, 0) == -1, "la casilla de la ayuda no se cambia")
	slots.clear_unlocked()
	_check(slots.tile_at(0) == 2 and slots.tile_at(1) == -1, "vaciar respeta la de la ayuda")
	var pairs := PairingBoard.new(3)
	_check(pairs.first_free_left() == 0 and pairs.get_joined_count() == 0, "el pareo empieza sin uniones")
	pairs.join(0, 2)
	_check(pairs.is_left_joined(0) and pairs.is_right_joined(2) and pairs.left_for(2) == 0, "una unión se encuentra por los dos lados")
	pairs.join(1, 0)
	pairs.join(2, 1)
	_check(pairs.is_complete() and pairs.get_joined_count() == 3, "tres uniones completan el pareo")


func _check_search() -> void:
	var search := SceneSearchProgress.new(3)
	search.mark_found(0)
	search.mark_found(0)
	_check(search.found_count() == 1 and search.first_unfound() == 1, "encontrar dos veces lo mismo cuenta una")
	search.mark_found(1)
	search.mark_found(2)
	_check(search.is_complete() and search.total() == 3, "la búsqueda se completa")


func _check_letter() -> void:
	var letter := SealedLetter.new(5)
	_check(letter.touch_phrase(0) == SealedLetter.Outcome.IGNORED, "sin sello elegido no pasa nada")
	for attempt in 2:
		letter.select_seal(0)
		_check(letter.touch_phrase(1) == SealedLetter.Outcome.WRONG, "sello en otra frase (%d)" % attempt)
	_check(letter.is_help_available() and letter.get_help_seal() == 0, "dos errores abren la ayuda de la carta")
	for seal in 5:
		_check(letter.select_seal(seal) and letter.touch_phrase(seal) == SealedLetter.Outcome.CORRECT, "sello %d en su frase" % seal)
	_check(letter.is_open() and not letter.is_help_available() and not letter.select_seal(0), "la carta abierta ya no cambia")


func _check_memory() -> void:
	var memory := MemoryBoard.new(4)
	_check(memory.layout.size() == 8 and not memory.is_complete(), "cuatro parejas son ocho cartas")
	for index in 4:
		var pair := memory.next_pair()
		_check(memory.get_pair(pair[0]) == memory.get_pair(pair[1]), "la ayuda señala una pareja (%d)" % index)
		_check(memory.flip(pair[0]) == MemoryBoard.Flip.FIRST and memory.flip(pair[0]) == MemoryBoard.Flip.IGNORED
			and memory.flip(pair[1]) == MemoryBoard.Flip.MATCH, "tocar dos veces la misma carta no la empareja (%d)" % index)
	_check(memory.is_complete() and memory.matched_pairs() == 4, "el memorama se completa")


func _check_scoring() -> void:
	var rules := ScoringRules.load_default()
	_check(rules.is_valid(), "las reglas de puntaje son válidas")
	_check(rules.get_base_points(0, false) > rules.get_base_points(1, false)
		and rules.get_base_points(1, false) > rules.get_base_points(2, false)
		and rules.get_base_points(2, false) > rules.get_base_points(0, true), "más errores y la ayuda dan menos puntos")
	_check(rules.get_time_bonus(0, 100) == rules.max_time_bonus and rules.get_time_bonus(100, 100) == 0, "el premio por rapidez tiene límites")
	_check(rules.get_max_points(3) == 3 * (rules.get_base_points(0, false) + rules.max_time_bonus), "el máximo es resolver todo al instante")
