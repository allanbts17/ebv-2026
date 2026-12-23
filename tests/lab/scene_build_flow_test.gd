extends LabFlowTest
## Recorre «Arma la escena» en el laboratorio con clics de ratón enviados al viewport.
## Ejecutar: godot --path . res://tests/lab/scene_build_flow_test.tscn
## Guarda capturas (prefijo «arma_») en user://test_screenshots y termina con código 0 si todo pasa.
##
## En los dos ejemplos, el lugar 0 es el lado izquierdo, el 1 el techo y el 2 el lado derecho.
## Ejemplo de la tienda: pieza 0 = techo, piezas 1 y 2 = banderas intercambiables.
## Ejemplo de las banderas: pieza 0 = techo, 1 = azul (derecha), 2 = roja (izquierda).

const TENT_SAMPLE := 11
const FLAGS_SAMPLE := 12
const ARCA_SAMPLE := 20
const DISTRACTOR_SAMPLE := 26
const LEFT := 0
const ROOF := 1
const RIGHT := 2

const SS := BuildSlot.State
const TS := OrderBox.State


func _run() -> void:
	_check_data_and_slots()
	await _frames()
	await _open_sample(TENT_SAMPLE)
	_check(_view() != null and _round().get_title() == "Arma la escena", "abre «Arma la escena» desde el catálogo")
	_check(_slots().size() == 3 and _tiles().size() == 3, "muestra tres lugares y tres piezas")
	_check(_slot(LEFT).state == SS.EMPTY and _number(_slot(LEFT)) == "1" and _number(_slot(RIGHT)) == "3", "los lugares vacíos muestran su número")
	_check(_tiles()[0].state == TS.FILLED and _tiles()[0].shown_text == "Techo", "cada pieza muestra su nombre y dibujo")
	_check(_ready_button().disabled, "«Listo» espera a que todos los lugares tengan pieza")
	_check_layout()
	await _screenshot("arma_01_inicio")

	await _walk_selection()
	await _walk_place_replace_and_move()
	await _walk_first_error()
	await _walk_retry_and_help()
	await _walk_restart_and_double_taps()
	await _walk_distinct_pieces_and_layout()
	await _walk_arca_sample()
	await _walk_distractor_sample()
	get_window().size = WIDE_SIZE
	await _open_sample(TENT_SAMPLE)
	await _frames(6)
	_check_layout()
	_check_round_fits("«Arma la escena» ancho")
	await _screenshot("arma_08_ventana_ancha")
	get_window().size = PORTRAIT_SIZE
	_run_finished = true


## La base conserva su proporción, todo cabe en el escenario y cada pieza ocupa su zona real.
func _check_layout() -> void:
	var base := _view().get_shown_base_rect()
	var image_size := _view()._data.base_image.get_size()
	_check(is_equal_approx(base.size.x / base.size.y, image_size.x / image_size.y), "la base conserva su proporción")
	var stage := Rect2(Vector2.ZERO, _stage().size).grow(0.5)
	var inside := true
	var aligned := true
	var comfortable := true
	for slot in _slots():
		var piece_rect := ImageFitting.to_shown(_view()._data.slot_areas[slot.slot_index], base)
		var image := slot.find_child("PieceImage", true, false) as TextureRect
		inside = inside and stage.encloses(piece_rect)
		aligned = aligned and Rect2(slot.position + image.position, image.size).is_equal_approx(piece_rect)
		comfortable = comfortable and slot.size.x >= SceneBuildExerciseView.MIN_TOUCH_SIZE.x - 0.01 \
				and slot.size.y >= SceneBuildExerciseView.MIN_TOUCH_SIZE.y - 0.01
	_check(inside, "la base y todos los lugares caben en el escenario")
	_check(aligned, "cada pieza se dibuja en su zona sobre la base")
	_check(comfortable, "cada lugar tiene una zona táctil cómoda")


func _walk_selection() -> void:
	await _click(_slot(LEFT))
	_check(_slot(LEFT).state == SS.EMPTY and _feedback_state() == TriviaFeedback.State.NEUTRAL, "tocar un lugar sin pieza elegida no hace nada")
	await _click(_tiles()[1])
	_check(_tiles()[1].state == TS.SELECTED, "tocar una pieza la elige")
	_check(_slot(LEFT).state == SS.TARGETABLE and _slot(ROOF).state == SS.TARGETABLE, "con una pieza elegida, los lugares libres se resaltan")
	await _click(_tiles()[1])
	_check(_tiles()[1].state == TS.SELECTED, "tocarla de nuevo la mantiene elegida")
	await _click(_tiles()[0])
	_check(_tiles()[0].state == TS.SELECTED and _tiles()[1].state == TS.FILLED, "otra pieza cambia la elección")
	await _screenshot("arma_02_elegida")


func _walk_place_replace_and_move() -> void:
	await _click(_slot(ROOF))
	_check(_slot(ROOF).state == SS.FILLED and _slot(ROOF).shown_piece == _piece_image(0), "la pieza elegida ocupa el lugar tocado")
	_check(_tiles()[0].state == TS.USED and _tiles()[0].disabled, "la pieza colocada deja su hueco en la bandeja")
	_check(_slot(LEFT).state == SS.EMPTY, "tras colocar, ya no hay pieza elegida")
	await _place(1, LEFT)
	await _place(2, LEFT)
	_check(_piece_in(LEFT) == _piece_image(2) and _tiles()[1].state == TS.FILLED, "poner una pieza en un lugar ocupado devuelve la anterior")
	_check(_ready_button().disabled, "«Listo» sigue bloqueado con un lugar libre")
	await _wait_remove_guard()
	await _click(_slot(LEFT))
	_check(_slot(LEFT).state == SS.TARGETABLE and _tiles()[2].state == TS.SELECTED, "tocar una pieza colocada la devuelve ya elegida")
	await _click(_slot(RIGHT))
	_check(_piece_in(RIGHT) == _piece_image(2) and _slot(LEFT).state == SS.EMPTY, "el siguiente toque la mueve a otro lugar")
	await _wait_remove_guard()
	await _click(_slot(ROOF))
	await _click(_slot(LEFT))
	await _place(1, ROOF)
	_check(not _ready_button().disabled, "«Listo» se activa con todos los lugares ocupados")
	await _screenshot("arma_03_armada_mal")


## Techo a la izquierda y bandera en el techo: dos lugares mal, la bandera de la derecha bien.
func _walk_first_error() -> void:
	await _press_primary()
	_check(_feedback_state() == TriviaFeedback.State.WRONG and _feedback().get_message().contains(_sample(TENT_SAMPLE).hint),
			"un error muestra la pista")
	_check(_slot(LEFT).state == SS.WRONG and _slot(ROOF).state == SS.WRONG and _status(_slot(LEFT)) == "revisa", "marca los lugares mal ocupados")
	_check(_slot(RIGHT).state == SS.CORRECT and _status(_slot(RIGHT)) == "bien", "marca el lugar bien ocupado")
	_check(_help().disabled, "no ofrece ayuda tras un solo error")
	_check(_slot(RIGHT).disabled, "la pieza bien puesta queda fija")
	await _screenshot("arma_04_error")


func _walk_retry_and_help() -> void:
	await _click(_slot(LEFT))
	_check(_slot(LEFT).state == SS.TARGETABLE and _tiles()[0].state == TS.SELECTED, "tocar un lugar «revisa» devuelve su pieza ya elegida")
	_check(_slot(ROOF).state == SS.FILLED, "el siguiente toque quita las marcas")
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL, "el panel vuelve a la instrucción")
	await _click(_slot(RIGHT))
	_check(_piece_in(RIGHT) == _piece_image(2), "tocar una pieza fija no la retira")
	await _click(_slot(LEFT))
	_check(_piece_in(LEFT) == _piece_image(0), "la pieza elegida vuelve al lugar tocado")
	await _press_primary()
	_check(not _help().disabled, "ofrece ayuda tras dos errores")
	await _press_help()
	_check(_slot(LEFT).state == SS.HINTED and _status(_slot(LEFT)) == "aquí", "la ayuda vacía los lugares no fijos y señala el primero libre")
	_check(_tiles()[1].state == TS.HINTED and _tiles()[0].state == TS.FILLED, "la ayuda señala una pieza que encaja")
	await _screenshot("arma_05_ayuda")
	await _click(_tiles()[1])
	await _click(_slot(LEFT))
	_check(_slot(LEFT).state == SS.FILLED and _tiles()[1].state == TS.USED, "la ayuda se sigue con dos toques")
	await _place(0, ROOF)
	await _press_primary()
	_check(_feedback().get_message() == _sample(TENT_SAMPLE).explanation, "muestra la explicación al acertar")
	_check(_round().is_solved() and not _primary().disabled and _slot(LEFT).state == SS.CORRECT, "habilita «Continuar» y marca todo bien")
	await _screenshot("arma_06_acierto")


## Las banderas son intercambiables: aquí cada una va en el lado contrario al de antes.
func _walk_restart_and_double_taps() -> void:
	await _click(_restart_button())
	var all_empty := true
	for slot in _slots():
		all_empty = all_empty and slot.state == SS.EMPTY and not slot.disabled
	_check(_feedback_state() == TriviaFeedback.State.NEUTRAL and all_empty and _tiles().size() == 3, "el reinicio deja los lugares vacíos y activos")
	await _click(_tiles()[2])
	_double_click(_slot(RIGHT))
	await _frames()
	_check(_piece_in(RIGHT) == _piece_image(2) and _selected_count() == 0, "doble toque en un lugar no deshace la colocación")
	_double_click(_tiles()[1])
	await _frames()
	_check(_tiles()[1].state == TS.SELECTED, "doble toque en una pieza la deja elegida")
	await _click(_slot(LEFT))
	await _place(0, ROOF)
	# «Continuar» aparece donde estaba «Listo»: el segundo toque no debe saltar la explicación.
	await _wait_round_guard()
	_double_click(_ready_button())
	await _frames()
	_check(_completed_count == 0 and _round() != null, "doble toque en «Listo» no pulsa «Continuar»")
	if _round() == null:
		return
	_check(_round().is_solved(), "acepta las banderas intercambiadas")
	_push_mouse_button(_primary(), true)
	_push_mouse_button(_primary(), false)
	await _frames()
	_check(_completed_count == 0, "«Continuar» ignora un toque justo al aparecer")
	await _wait_round_guard()
	_double_click(_primary())
	await _frames()
	_check(_completed_count == 1, "«Continuar» avanza una sola vez (avances: %d)" % _completed_count)
	_check(_is_catalog_visible() and _label_text("StatusLabel").contains("sin ayuda"), "vuelve al catálogo sin ayuda registrada")


## Piezas que no son intercambiables y diseño con el panel de error abierto.
func _walk_distinct_pieces_and_layout() -> void:
	await _open_sample(FLAGS_SAMPLE)
	await _place(0, ROOF)
	await _place(2, RIGHT)
	await _place(1, LEFT)
	await _press_primary()
	await _frames(4)
	_check(_slot(LEFT).state == SS.WRONG and _slot(RIGHT).state == SS.WRONG and _slot(ROOF).state == SS.CORRECT, "las banderas cambiadas de lado no valen")
	_check_layout()
	_check_round_fits("escena, bandeja y panel de error")
	await _screenshot("arma_07_vertical_error")
	await _click(_back())


## Piezas aprobadas del Arca (datos de prueba): tapa y un querubín a cada lado.
func _walk_arca_sample() -> void:
	await _open_sample(ARCA_SAMPLE)
	var sample := _sample(ARCA_SAMPLE)
	_check(sample.base_image.resource_path == "res://assets/arca/arca-base.webp", "usa la base aprobada del Arca")
	_check(_slots().size() == 3 and _tiles()[0].shown_text == "Tapa", "muestra la tapa y los dos querubines")
	_check_layout()
	await _place(2, 1)
	await _place(1, 2)
	await _place(0, 0)
	await _press_primary()
	_check(_feedback_state() == TriviaFeedback.State.WRONG and _slot(0).state == SS.CORRECT, "los querubines no son intercambiables")
	await _click(_slot(1))
	await _click(_slot(2))
	_check(_piece_in(2) == _piece_image(2) and _tiles()[1].state == TS.FILLED, "mover un querubín devuelve el otro a la bandeja")
	await _place(1, 1)
	await _press_primary()
	_check(_round().is_solved(), "arma el Arca con cada querubín en su lado")
	await _screenshot("arma_09_arca")
	await _click(_back())


## Una pieza que no va en la escena: ponerla es un error, la ayuda no la señala y al acertar se
## queda en la bandeja.
func _walk_distractor_sample() -> void:
	await _open_sample(DISTRACTOR_SAMPLE)
	_check(_slots().size() == 1 and _tiles().size() == 2, "con un distractor hay más piezas que lugares")
	for attempt in 2:
		await _place(0, 0)
		await _press_primary()
		_check(_feedback_state() == TriviaFeedback.State.WRONG and not _round().is_solved(), "poner el distractor es un error (%d)" % (attempt + 1))
		await _click(_slot(0))
	await _press_help()
	_check(_tiles()[1].state == TS.HINTED and _tiles()[0].state == TS.FILLED, "la ayuda señala la pieza que sí va")
	await _place(1, 0)
	_check(not _ready_button().disabled, "«Listo» no espera al distractor")
	await _press_primary()
	_check(_round().is_solved() and _tiles()[0].state == TS.FILLED, "se resuelve con el distractor en la bandeja")
	await _click(_back())


func _check_touch_areas() -> void:
	var own := Rect2(0, 0, 50, 10)
	var neighbors: Array[Rect2] = [own, Rect2(0, 12, 50, 10)]
	_check(ImageFitting.owns_point(Vector2(5, 5), own, neighbors), "una zona recibe los toques de su zona real")
	_check(not ImageFitting.owns_point(Vector2(5, 15), own, neighbors), "una zona agrandada cede los toques de su vecina")
	_check(ImageFitting.owns_point(Vector2(5, 11), own, neighbors), "conserva el espacio entre las dos")


func _check_data_and_slots() -> void:
	_check_touch_areas()
	var texture := PlaceholderTexture2D.new()
	var data := SceneBuildExerciseData.new()
	data.prompt = "Prueba"
	data.piece_names = PackedStringArray(["a", "b"])
	data.piece_images = [texture, texture]
	data.piece_kinds = PackedStringArray(["x", "y"])
	data.slot_areas = [Rect2(0, -0.5, 1, 0.5), Rect2(1.0, 0.2, 0.3, 0.3)]
	data.slot_kinds = PackedStringArray(["y", "x"])
	_check(not data.is_valid(), "exige una ilustración base")
	data.base_image = texture
	_check(data.is_valid(), "datos completos son válidos")
	_check(data.fits(0, 1) and not data.fits(0, 0), "una pieza encaja en un lugar de su clase")
	_check(data.get_scene_bounds().is_equal_approx(Rect2(0, -0.5, 1.3, 1.5)), "la escena abarca los lugares que salen de la base")
	data.slot_kinds = PackedStringArray(["x", "x"])
	_check(not data.is_valid(), "rechaza lugares sin una pieza que encaje")
	data.slot_areas = [Rect2(0, 0, 1, 1)]
	data.slot_kinds = PackedStringArray(["x"])
	_check(data.is_valid() and data.get_slot_count() == 1, "acepta una pieza de más de otra clase")
	data.piece_kinds = PackedStringArray(["x", "x"])
	_check(not data.is_valid(), "rechaza una pieza de más que también encajaría")
	data.piece_kinds = PackedStringArray(["x", "y"])
	data.slot_areas = [Rect2(0, -0.5, 1, 0.5), Rect2(1.0, 0.2, 0.3, 0.3)]
	data.slot_kinds = PackedStringArray(["y", "x"])
	data.piece_images = [texture]
	_check(not data.is_valid(), "rechaza listas de distinto tamaño")

	var slots := OrderSlots.new(2)
	_check(slots.place_at(1, 1) == OrderSlots.EMPTY and slots.slot_of(1) == 1, "coloca una ficha en una casilla concreta")
	_check(slots.place_at(0, 1) == 1 and not slots.is_tile_placed(1), "devuelve la ficha desplazada")
	_check(slots.place_at(0, 0) == OrderSlots.EMPTY and slots.tile_at(0) == OrderSlots.EMPTY, "una ficha no ocupa dos casillas")
	slots.lock(1)
	_check(slots.place_at(1, 1) == OrderSlots.EMPTY and slots.tile_at(1) == 0, "una casilla bloqueada no se reemplaza")


# --- Ayudantes ---------------------------------------------------------------

func _place(piece_index: int, slot_index: int) -> void:
	await _click(_tiles()[piece_index])
	await _click(_slot(slot_index))


func _wait_remove_guard() -> void:
	await _wait(SceneBuildExerciseView.REMOVE_GUARD_MSEC / 1000.0 + 0.05)


func _view() -> SceneBuildExerciseView:
	return _lab.find_child("SceneBuildExercise", true, false) as SceneBuildExerciseView


func _sample(index: int) -> SceneBuildExerciseData:
	return _lab.samples[index] as SceneBuildExerciseData


func _stage() -> Control:
	return _view().find_child("Stage", true, false) as Control


func _ready_button() -> Button:
	return _primary()


func _slots() -> Array[BuildSlot]:
	var slots: Array[BuildSlot] = []
	for child in _view().find_child("Slots", true, false).get_children():
		if child is BuildSlot and not child.is_queued_for_deletion():
			slots.append(child)
	return slots


func _slot(index: int) -> BuildSlot:
	return _slots()[index]


func _tiles() -> Array[OrderBox]:
	var tiles: Array[OrderBox] = []
	for child in _view().find_child("Tray", true, false).get_children():
		if child is OrderBox and not child.is_queued_for_deletion():
			tiles.append(child)
	return tiles


func _selected_count() -> int:
	var count := 0
	for tile in _tiles():
		count += 1 if tile.state == TS.SELECTED else 0
	return count


func _piece_image(piece_index: int) -> Texture2D:
	return _view()._data.piece_images[piece_index]


func _piece_in(slot_index: int) -> Texture2D:
	return _slot(slot_index).shown_piece


func _number(slot: BuildSlot) -> String:
	return (slot.find_child("NumberText", true, false) as Label).text


func _status(slot: BuildSlot) -> String:
	return (slot.find_child("StatusText", true, false) as Label).text
