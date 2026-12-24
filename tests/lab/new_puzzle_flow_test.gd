extends NewTriviaFlowTest
## Recorre las pruebas nuevas de memoria y armado: memorama y rompecabezas.
## Ejecutar: godot --path . res://tests/lab/new_puzzle_flow_test.tscn (capturas «nueva_»).


func _run() -> void:
	_check_memory_rules()
	await _frames()
	await _walk_memory()
	await _walk_jigsaw()
	_run_finished = true


# --- Reglas sin interfaz -------------------------------------------------------

func _check_memory_rules() -> void:
	var board := MemoryBoard.new(3)
	board.layout = [0, 1, 2, 3, 4, 5]
	_check(board.flip(0) == MemoryBoard.Flip.FIRST and board.flip(0) == MemoryBoard.Flip.IGNORED, "memorama: la misma carta no cuenta dos veces")
	_check(board.flip(1) == MemoryBoard.Flip.MISS, "memorama: fallar sin conocer la pareja no es un error")
	_check(board.flip(2) == MemoryBoard.Flip.IGNORED, "memorama: no se abre una tercera carta")
	board.close_open()
	board.flip(3)
	_check(board.flip(2) == MemoryBoard.Flip.MISTAKE, "memorama: fallar con la pareja ya vista sí es un error")
	board.close_open()
	board.flip(0)
	_check(board.flip(3) == MemoryBoard.Flip.MATCH and board.matched_pairs() == 1, "memorama: reconoce la pareja")


# --- Memorama ------------------------------------------------------------------

func _walk_memory() -> void:
	await _open_new("memorama_conceptos", true)
	var view := _view() as MemoryExerciseView
	await _wait(0.5)
	_check(view.is_showing() and view._cards.all(func(card: MemoryCard) -> bool: return card.is_face_up), "con pistas, muestra todas al empezar")
	await _screenshot("nueva_20_memorama_vistazo")
	await _wait(2.0)
	_check(not view.is_showing() and view._cards.all(func(card: MemoryCard) -> bool: return not card.is_face_up), "después las tapa")

	await _open_new("memorama_iguales")
	view = _view() as MemoryExerciseView
	var board := view.get_board()
	board.layout = [0, 1, 2, 3, 4, 5]
	for i in 2:
		await _wait_round_guard()
		await _click(view._cards[0])
		await _click(view._cards[1 if i == 0 else 2])
		await _wait(0.3)
		if i == 0:
			await _screenshot("nueva_21_memorama_fallo")
		await _wait(0.9)
	_check(not _is_wrong(), "fallar explorando no se marca como error")
	await _click(view._cards[3])
	await _click(view._cards[1])
	_check(_is_wrong(), "olvidar una pareja ya vista muestra el aviso")
	await _wait(1.1)
	await _click(view._cards[3])
	await _click(view._cards[2])
	await _wait(1.1)
	_check(not _help().disabled, "ofrece ayuda tras dos olvidos")
	await _press_help()
	_check(view._cards.filter(func(card: MemoryCard) -> bool: return HintOutline.is_marked(card)).size() == 2, "la ayuda señala una pareja")
	await _screenshot("nueva_22_memorama_ayuda")
	for pair in 3:
		await _click(view._cards[pair])
		await _click(view._cards[pair + 3])
	await _wait(0.4)
	await _screenshot("nueva_23_memorama_final")
	await _check_solved("memorama")


# --- Rompecabezas ----------------------------------------------------------------

func _walk_jigsaw() -> void:
	await _open_new("rompecabezas_9")
	await _screenshot("nueva_24_rompecabezas")
	var view := _view() as JigsawExerciseView
	_check(view.get_pieces().all(func(piece: JigsawPiece) -> bool: return minf(piece.size.x, piece.size.y) >= 96.0), "las piezas de la bandeja son cómodas de tocar")
	_check(view.get_pieces().all(func(piece: JigsawPiece) -> bool: return Rect2(Vector2.ZERO, view._stage.size).grow(1.0).encloses(piece.get_rect())), "todas las piezas caben")
	await _drag_piece(0, 4)
	_check(view.get_pieces()[0].cell == 4 and not _is_wrong(), "una pieza equivocada se queda donde se coloca, sin error")
	_check(_primary().text == "Listo" and _primary().disabled, "«Listo» espera a que el tablero esté lleno")
	await _drag_piece(1, 4)
	_check(view.get_pieces()[1].cell == 4 and view.get_pieces()[0].cell == -1, "sobre una ocupada, la anterior vuelve a la bandeja")
	await _drag_piece(0, 0)
	await _drag_piece(0, 4)
	_check(view.get_pieces()[0].cell == 4 and view.get_pieces()[1].cell == 0, "dos piezas del tablero se intercambian")
	await _wait(0.3)
	await _drag([_piece_center(1), _at(view._stage, Vector2(-15, 10))])
	_check(view.get_pieces()[1].cell == -1 and not _is_wrong(), "sacarla del tablero la devuelve a la bandeja")
	await _wait(0.3)
	# Orden 1,0,2,3,5,4,6,7,8: cuatro piezas cambiadas.
	var order: Array[int] = [1, 0, 2, 3, 5, 4, 6, 7, 8]
	for index in 8:
		await _drag_piece(index, order[index])
	await _wait(0.3)
	await _click_at(_piece_center(8))
	await _click(view.get_cells()[8])
	_check(view.placed_count() == 9 and not _primary().disabled, "tocar pieza y casilla también coloca; tablero lleno habilita «Listo»")
	await _wait(0.3)
	await _screenshot("nueva_25_rompecabezas_lleno")
	await _press_primary()
	_check(_is_wrong() and view.locked_count() == 5, "«Listo» marca las equivocadas y fija las correctas")
	_check(_primary().disabled, "no se comprueba dos veces lo mismo")
	await _screenshot("nueva_25_rompecabezas_revisado")
	await _drag_piece(0, 2)
	_check(view.get_pieces()[0].cell == 1, "no desplaza una pieza ya fija")
	await _wait(0.3)
	await _drag_piece(0, 5)
	await _press_primary()
	_check(not _help().disabled, "ofrece ayuda tras dos comprobaciones fallidas")
	await _press_help()
	await _wait(0.3)
	await _screenshot("nueva_26_rompecabezas_ayuda")
	var guard := 9
	while view._next_piece() != -1 and guard > 0:
		var next := view._next_piece()
		var target := view._piece_in(next)
		if view._selected != next:
			await _click_at(_piece_center(next))
		await _click_at(_piece_center(target.piece_index))
		await _wait(0.3)
		guard -= 1
	_check(view._next_piece() == -1, "tocar dos piezas las intercambia hasta ordenarlas")
	await _press_primary()
	await _wait(1.0)
	_check(range(9).all(func(index: int) -> bool: return view.get_pieces()[index].get_rect().is_equal_approx(view.get_cells()[index].get_rect())),
			"las piezas siguen en su casilla aunque cambie el alto del tablero")
	await _screenshot("nueva_27_rompecabezas_final")
	await _check_solved("rompecabezas")
	await _open_new("rompecabezas_4")
	await _screenshot("nueva_28_rompecabezas_4")


func _piece_center(index: int) -> Vector2:
	var piece := (_view() as JigsawExerciseView).get_pieces()[index]
	return _at(piece, piece.size / 2.0)


func _drag_piece(piece: int, cell: int) -> void:
	await _wait_round_guard()
	var target := (_view() as JigsawExerciseView).get_cells()[cell]
	await _drag([_piece_center(piece), _at(target, target.size / 2.0)])
